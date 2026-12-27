# 02. Consultas Eficientes y Eliminación de N+1

## Concepto
La causa #1 de páginas lentas en aplicaciones Rails no es Ruby, sino **hacer demasiadas consultas SQL (N+1)** o **cargar miles de objetos innecesarios en memoria**. Con cuatro herramientas de ActiveRecord (`includes`, `strict_loading`, `pluck` y `find_each`) resuelves el 90% de los cuellos de botella.

---

## 1. ¿Qué es el problema N+1? (Explicado fácil)

Imagina que quieres mostrar los últimos 50 artículos y el nombre de su autor:

```ruby
# ❌ MALO: genera 1 consulta para artículos + 50 consultas para los autores = 51 queries (N+1)
@articles = Article.limit(50)
@articles.each do |article|
  puts "#{article.title} por #{article.user.name}"
  # Cada `article.user` dispara: SELECT * FROM users WHERE id = ?
end
```

### Solución: Eager Loading (precargar asociaciones)

```ruby
# ✅ BUENO: genera solo 2 queries sin importar si hay 50 o 500 artículos
@articles = Article.includes(:user).limit(50)
@articles.each do |article|
  puts "#{article.title} por #{article.user.name}"
end
# Query 1: SELECT * FROM articles LIMIT 50
# Query 2: SELECT * FROM users WHERE id IN (1, 2, 3, ...)
```

---

## 2. `includes` vs `preload` vs `eager_load` vs `joins`

Esta tabla despeja una de las preguntas más frecuentes en entrevistas y en producción:

| Método | SQL que genera | ¿Precarga en memoria? | ¿Sirve para filtrar (`where`) por tabla hija? | Cuándo usarlo |
| :--- | :--- | :---: | :---: | :--- |
| **`preload`** | 2+ `SELECT` separados (`WHERE id IN (...)`) | Sí | No | Por defecto cuando solo necesitas leer datos asociados |
| **`eager_load`** | 1 solo `LEFT OUTER JOIN` | Sí | **Sí** | Cuando necesitas precargar **y** filtrar/ordenar por columnas de la asociación |
| **`includes`** | Decide automáticamente entre `preload` o `eager_load` (si detecta `references` o `where` sobre la tabla asociada) | Sí | Sí (con `references` si usas SQL string) | Uso general diario |
| **`joins`** | `INNER JOIN` (solo trae filas que coincidan) | **No** (no evita N+1 si luego lees `article.user`) | **Sí** | Solo filtrar/agregar sin leer los atributos del objeto asociado |

```ruby
# Filtrar por una columna de la asociación Y además precargarla:
Article.eager_load(:user).where(users: { active: true })

# Solo filtrar (sin imprimir datos de user después):
Article.joins(:user).where(users: { active: true })
```

### Atrapa los N+1 antes de producción: `strict_loading`

Rails puede lanzar un error en desarrollo/test en cuanto accidentalmente dispares una carga perezosa (*lazy load*):

```ruby
# Por consulta:
articles = Article.strict_loading.limit(10)
articles.first.user # => ActiveRecord::StrictLoadingViolationError!

# O en un modelo específico:
class Article < ApplicationRecord
  self.strict_loading_by_default = true
end
```

*(También puedes usar la gema `bullet` o `prosopite` en desarrollo y test).*

---

## 3. Ahorra memoria y CPU en consultas diarias

### `select` y `pluck`: no traigas columnas ni objetos que no necesitas

```ruby
# ❌ Trae TODAS las columnas (textos largos, JSONs) e instancia 10,000 objetos User
emails = User.all.map(&:email)

# ✅ `pluck` devuelve un Array directo de strings sin instanciar modelos ActiveRecord
emails = User.pluck(:email) # => ["a@x.com", "b@x.com"]

# ✅ `ids` es el atajo de pluck(:id)
user_ids = User.active.ids

# ✅ `select` instancia modelos pero solo pide esas columnas a la DB
User.select(:id, :name).limit(20)
```

### `find_each` e `in_batches`: procesa tablas grandes sin explotar la RAM

```ruby
# ❌ Si tienes 500,000 usuarios, `User.all.each` intenta meterlos TODOS en RAM → OOM crash
# User.all.each { |u| ... }

# ✅ `find_each` los trae en lotes de 1,000 (configurable con batch_size:)
User.active.find_each(batch_size: 1000) do |user|
  NewsletterMailer.weekly(user).deliver_later
end

# ✅ `in_batches` para actualizaciones masivas por lote (evita locks gigantes)
User.inactive.in_batches(of: 1000) do |batch|
  batch.update_all(archived: true)
end
```

### Trampas clásicas: `count` vs `size` vs `length` y `exists?` vs `any?`

| Método | Comportamiento | Cuándo usarlo |
| :--- | :--- | :--- |
| `.count` | Siempre ejecuta `SELECT COUNT(*)` en la DB | Cuando necesitas el conteo fresco en SQL |
| `.length` | Carga **todos** los registros en memoria y cuenta el Array | Solo si ya ibas a iterar todos los registros |
| `.size` | Inteligente: usa memoria si ya está cargado; si no, hace `COUNT(*)` | **La opción más segura por defecto** |
| `.exists?` | Ejecuta `SELECT 1 ... LIMIT 1` (ultrarrápido) | Solo saber si hay al menos 1 registro |
| `.present?` | ¡Carga **todos** los registros en memoria para verificar si no está vacío! | Evítalo en relaciones ActiveRecord; usa `.exists?` o `.any?` |

---

## 4. Índices SQL y `EXPLAIN`

Sin un índice, la base de datos tiene que leer la tabla fila por fila (*Sequential Scan*).

**Regla práctica de qué indexar:**
1. Todas las llaves foráneas (`user_id`, `article_id`).
2. Columnas usadas frecuentemente en `WHERE`, `ORDER BY` o `UNIQUE`.
3. Índices compuestos cuando filtras siempre por 2 columnas juntas (`add_index :orders, [:user_id, :status]`) — **el orden importa**: pon primero la columna de igualdad (`=`) y al final la de rango (`>`, `BETWEEN`).

Puedes inspeccionar cómo ejecuta PostgreSQL/MySQL tu consulta desde `bin/rails console`:

```ruby
puts Article.where(status: "published").order(created_at: :desc).explain
```

---

## Síntoma → Causa → Solución

### 1. Una página tarda varios segundos y el log muestra cientos de `SELECT` casi idénticos
- **Síntoma:** Al renderizar una tabla o JSON, el servidor dispara decenas o cientos de queries por cada fila.
- **Causa:** Problema N+1 al acceder a una asociación dentro de un bucle o serializer.
- **Solución:** Precarga la asociación con `.includes(:asociacion)` (o `.preload`) y activa `strict_loading` para detectar regresiones automáticamente.

### 2. Un script o job nocturno muere por falta de memoria (*Out of Memory / R14*)
- **Síntoma:** El proceso Ruby crece a varios GB de RAM y el sistema lo mata.
- **Causa:** Usar `.all.each` o `.map` sobre cientos de miles de registros cargándolos todos a la vez.
- **Solución:** Usa `.find_each(batch_size: 1000)` para iterar en lotes, o `.pluck` si solo necesitas ciertos campos.

---

[⬅️ 01. Modelos y Asociaciones](./01-modelos-asociaciones-y-validaciones.md) · [🏠 Índice General](../README.md) · [Siguiente: 03. Migraciones y Transacciones ➡️](./03-migraciones-y-transacciones.md)
