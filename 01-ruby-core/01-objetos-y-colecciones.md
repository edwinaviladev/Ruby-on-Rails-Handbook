# 01. Objetos, `Symbol` vs `String` y Colecciones

## Concepto
En Ruby **todo es un objeto** (números, textos, `nil`, clases e incluso los operadores como `+` son métodos). Sobre esa base viven colecciones muy expresivas (`Array`, `Hash`, `Set`, `Range`) que comparten un vocabulario común gracias al módulo `Enumerable`.

---

## 1. Todo es un objeto

A diferencia de Java o C donde `5` es un primitivo sin métodos, en Ruby hasta un número y `nil` son objetos completos que heredan de `Object` y `BasicObject`:

```ruby
42.class          # => Integer
42.even?          # => true
-7.abs            # => 7
nil.class         # => NilClass
nil.to_s          # => ""
Integer.class     # => Class (¡hasta las clases son objetos!)

# Incluso 2 + 3 es azúcar sintáctico para llamar al método `+`:
2.+(3)            # => 5
```

Jerarquía simplificada:

```text
BasicObject
  └── Object (incluye Kernel: puts, require, raise...)
        ├── Integer, Float, String, Symbol, Array, Hash, NilClass...
        └── TusPropiasClases
```

---

## 2. `Symbol` (`:id`) vs `String` (`"id"`)

Esta es una de las primeras dudas de cualquiera que llega a Ruby.

- **`String` (`"hola"`):** texto para mostrar, editar, concatenar o recibir del usuario. Cada literal crea (por defecto) un objeto en memoria.
- **`Symbol` (`:hola`):** una **etiqueta interna inmutable y única**. Siempre que escribes `:activo` en cualquier parte del programa, Ruby apunta exactamente al mismo objeto en memoria.

```ruby
"id".object_id == "id".object_id   # => false (dos objetos distintos, salvo frozen_string_literal)
:id.object_id  == :id.object_id    # => true  (siempre el mismo objeto, comparación instantánea)
```

### ¿Cuándo usar cada uno?

| Usa `Symbol` (`:clave`) cuando... | Usa `String` (`"texto"`) cuando... |
| :--- | :--- |
| Es una clave fija de un `Hash` (`{ nombre: "Ana" }`) | Es texto para humanos (nombres, mensajes, direcciones) |
| Representa un estado o etiqueta interna (`:pending`, `:paid`) | Vas a transformarlo (`upcase`, `gsub`, concatenar) |
| Nombra un método o parámetro (`attr_reader :email`) | Viene de entrada externa del usuario (nunca conviertas input no confiable a símbolos masivamente) |

---

## 3. Colecciones fundamentales

### `Array` (lista ordenada)

```ruby
tareas = ["estudiar", "practicar", "descansar"]

tareas[0]         # => "estudiar"
tareas[-1]        # => "descansar" (índice negativo cuenta desde el final)
tareas.first      # => "estudiar"
tareas.last       # => "descansar"
tareas << "leer"  # Agrega al final (muta el array)
tareas.length     # => 4
```

### `Hash` (diccionario clave → valor)

En Ruby moderno se usa la sintaxis corta cuando las claves son `Symbol`:

```ruby
usuario = {
  id: 1,
  nombre: "Elena",
  rol: :admin
}

usuario[:nombre]            # => "Elena"
usuario[:edad]              # => nil (si no existe, devuelve nil)
usuario.fetch(:edad, 18)    # => 18  (valor por defecto; sin default lanza KeyError)
usuario.key?(:rol)          # => true

# Si la clave es un String (ej. al parsear JSON), usa la "hash rocket" =>
json_data = { "nombre" => "Elena", "activo" => true }
json_data["nombre"]         # => "Elena"
```

### `Set` (colección sin duplicados y búsqueda O(1))

Ideal cuando necesitas verificar rápido si un elemento existe (`include?`) sin permitir repetidos:

```ruby
require "set" # En Ruby moderno Set está disponible casi de inmediato, pero requerirlo es claro

permisos = Set[:leer, :escribir, :leer]
permisos                  # => #<Set: {:leer, :escribir}>
permisos.include?(:leer)  # => true (muy rápido incluso con miles de elementos)
```

### `Range` (rangos inclusivos vs exclusivos)

Dos puntos (`..`) **incluyen** el final; tres puntos (`...`) **excluyen** el final.

```ruby
(1..5).to_a    # => [1, 2, 3, 4, 5]   (incluye el 5)
(1...5).to_a   # => [1, 2, 3, 4]      (excluye el 5)

(1..10).cover?(7)   # => true  (O(1), solo compara extremos)
("a".."e").to_a     # => ["a", "b", "c", "d", "e"]
```

---

## 4. El superpoder diario: `Enumerable`

`Array`, `Hash`, `Set` y `Range` incluyen `Enumerable`. Dominar estos 7 métodos cubre casi toda la transformación de datos en Ruby:

```ruby
precios = [100, 250, 50, 400]

# 1. each: recorre para hacer un efecto secundario (imprimir, guardar). Devuelve el original.
precios.each { |p| puts p }

# 2. map: transforma cada elemento y devuelve un NUEVO array del mismo tamaño.
con_iva = precios.map { |p| p * 1.16 }
# => [116.0, 290.0, 58.0, 464.0]

# 3. select (o filter): se queda solo con los elementos que cumplen la condición.
caros = precios.select { |p| p >= 200 }
# => [250, 400]

# 4. reject: lo contrario de select (descarta los que cumplen la condición).
baratos = precios.reject { |p| p >= 200 }
# => [100, 50]

# 5. find (o detect): devuelve el PRIMER elemento que cumple (o nil).
primero_caro = precios.find { |p| p >= 200 }
# => 250

# 6. reduce (o inject): acumula todos los elementos en un solo valor.
total = precios.reduce(0) { |acumulado, p| acumulado + p }
# => 800   (para sumar números directamente también existe: precios.sum)

# 7. any? / all? / none?
precios.any? { |p| p > 300 }  # => true
precios.all? { |p| p > 0 }    # => true
```

Dos extras que te encantarán:

```ruby
# group_by: agrupa en un Hash por criterio
["ana", "alberto", "bruno"].group_by { |n| n[0] }
# => { "a" => ["ana", "alberto"], "b" => ["bruno"] }

# tally: cuenta frecuencias en una línea
[:rojo, :azul, :rojo, :verde, :rojo].tally
# => { rojo: 3, azul: 1, verde: 1 }
```

---

## Síntoma → Causa → Solución

### 1. `hash[:nombre]` devuelve `nil` aunque el dato sí está en el Hash
- **Síntoma:** Parseaste un JSON (`JSON.parse(...)`) y `data[:email]` devuelve `nil`.
- **Causa:** En Ruby puro, `:email` (Symbol) y `"email"` (String) son claves **distintas** en un `Hash`. `JSON.parse` devuelve claves como `String` por defecto.
- **Solución:** Accede con `data["email"]`, o usa `JSON.parse(texto, symbolize_names: true)` (en Rails también existe `with_indifferent_access`).

### 2. Usar `each` intentando construir un nuevo array
- **Síntoma:** `dobles = [1, 2, 3].each { |n| n * 2 }` sigue devolviendo `[1, 2, 3]`.
- **Causa:** `each` ignora el valor que devuelve el bloque y siempre retorna la colección original.
- **Solución:** Usa `map` cuando quieras transformar elementos: `[1, 2, 3].map { |n| n * 2 }` → `[2, 4, 6]`.

---

[⬅️ Índice Sección 01](./README.md) · [🏠 Índice General](../README.md) · [Siguiente: 02. Bloques, Proc y Lambda ➡️](./02-bloques-procs-y-lambdas.md)
