# 02. Sintaxis, Variables, Tipos y Operadores

## Concepto
La sintaxis de Ruby busca que el código sea limpio y fácil de leer en voz alta. No usa punto y coma al final de cada línea, cierra los bloques con `end` en lugar de llaves `{}` y tiene reglas muy simples (y sorprendentes si vienes de otros lenguajes) sobre qué valores se consideran verdaderos o falsos.

---

## 1. Reglas básicas de sintaxis y convenciones

```ruby
# Esto es un comentario de una sola línea.
# Ruby usa 2 espacios de indentación (nunca tabs).

=begin
Esto es un comentario multilínea,
aunque en la práctica casi siempre se usa `#` en cada línea.
=end

# No se usa punto y coma al final de las líneas:
saludo = "Hola"
puts saludo
```

### Convenciones de nombres (muy importantes en Ruby y Rails)

| Elemento | Convención | Ejemplo |
| :--- | :--- | :--- |
| Variables locales y métodos | `snake_case` | `precio_total`, `calcular_iva` |
| Archivos y carpetas | `snake_case` | `price_formatter.rb` |
| Clases y Módulos | `PascalCase` (`CamelCase`) | `UserProfile`, `OrderMailer` |
| Constantes | `SCREAMING_SNAKE_CASE` | `MAX_RETRIES = 3`, `IVA = 0.16` |

> **Nota sobre Rails:** Respetar estas convenciones no es solo estética. En Rails, si una clase se llama `OrderItem`, Rails espera encontrarla automáticamente en `order_item.rb`.

---

## 2. Tipos de variables (según su prefijo)

En Ruby, **el primer carácter del nombre** te dice el alcance (*scope*) de la variable:

| Prefijo | Tipo de variable | Dónde vive | Ejemplo |
| :--- | :--- | :--- | :--- |
| ninguno | **Local** | Solo dentro del método o bloque actual | `edad = 25` |
| `@` | **De instancia** | Vive en un objeto específico (ver OOP) | `@nombre = "Ana"` |
| `@@` | **De clase** | Compartida por la clase y subclases (evítala) | `@@contador = 0` |
| `$` | **Global** | En todo el programa (evítala casi siempre) | `$debug = true` |
| MAYÚSCULA | **Constante** | Valor que no debería reasignarse | `TAXA = 0.16` |

> **Dato curioso:** Ruby es de **tipado dinámico y fuerte**.
> - **Dinámico:** no declaras `int x = 5`; simplemente escribes `x = 5`.
> - **Fuerte:** no suma un texto con un número en secreto (`"5" + 2` lanza un `TypeError`, en vez de devolverte `"52"` como en JavaScript).

---

## 3. Tipos de datos fundamentales

### Números (`Integer` y `Float`)

```ruby
entero = 42
millon = 1_000_000   # Puedes usar guiones bajos para leer números grandes
decimal = 3.14

# ¡OJO con la división entre enteros!
5 / 2       # => 2     (división entera, trunca los decimales)
5 / 2.0     # => 2.5   (si uno es Float, el resultado es Float)
5.fdiv(2)   # => 2.5   (forma explícita de dividir con decimales)
```

> **En dinero, nunca uses `Float`:** `0.1 + 0.2 # => 0.30000000000000004`. Para montos reales usa **centavos como `Integer`** (`1999` para \$19.99) o **`BigDecimal`**.

### Textos (`String`): comillas simples vs dobles

```ruby
nombre = "Carlos"

# Comillas dobles: permiten interpolación #{...} y saltos de línea \n
puts "Hola, #{nombre}.\nTu nombre tiene #{nombre.length} letras."

# Comillas simples: texto literal, NO interpolan
puts 'Hola, #{nombre}'
# Salida literal: Hola, #{nombre}
```

Métodos diarios de `String`:

```ruby
texto = "  hola ruby  "
texto.strip        # => "hola ruby"       (quita espacios a los lados)
texto.strip.upcase # => "HOLA RUBY"
"ruby".capitalize  # => "Ruby"
"a,b,c".split(",") # => ["a", "b", "c"]
"hola".include?("ol") # => true
```

### Booleanos (`true`, `false`) y Ausencia de valor (`nil`)

```ruby
activo = true
eliminado = false
usuario_actual = nil   # Equivale a null / None

usuario_actual.nil?    # => true
```

---

## 4. Truthiness y Falsiness (¡Regla clave de Ruby!)

Esta regla te ahorrará muchísimos bugs:

> **En Ruby, SOLO DOS cosas son falsas (`falsy`): `false` y `nil`.**
> **ABSOLUTAMENTE TODO LO DEMÁS es verdadero (`truthy`), incluyendo `0`, `""` (string vacío) y `[]` (array vacío).**

```ruby
puts "0 es truthy"   if 0      # Se imprime ✅
puts '"" es truthy'  if ""     # Se imprime ✅
puts "[] es truthy"  if []     # Se imprime ✅
puts "nil es falsy"  if nil    # NO se imprime ❌
puts "false es falsy" if false # NO se imprime ❌
```

Si vienes de JavaScript o Python, ten esto muy presente: para saber si un texto o lista está vacío, usa `.empty?` (o en Rails `.blank?` / `.present?`), **no** `if lista`.

---

## 5. Operadores esenciales y joyas de Ruby

### Comparación y lógica

```ruby
5 == 5      # => true   (igualdad de valor)
5 != 3      # => true   (distinto)
5 > 3       # => true
5 <=> 3     # => 1      (operador "nave espacial": -1 menor, 0 igual, 1 mayor)

true && false  # => false  (Y lógico)
true || false  # => true   (O lógico)
!true          # => false  (NO lógico)
```

> **Evita `and` / `or` en condicionales:** En Ruby, `&&` y `||` tienen mayor precedencia que `=`. Usa siempre `&&`, `||` y `!` para lógica booleana.

### Asignación condicional: `||=` ("asigna solo si está vacío/nil")

Es uno de los patrones más comunes en todo Ruby y Rails (especialmente para *memoization*):

```ruby
nombre = nil
nombre ||= "Invitado"  # Como es nil, asigna "Invitado"
# => "Invitado"

nombre ||= "Otro"      # Como ya tiene valor, NO lo sobreescribe
# => "Invitado"
```

### Navegación segura (*Safe Navigation*): `&.`

Evita el famoso error `NoMethodError: undefined method ... for nil` cuando un objeto puede ser `nil`:

```ruby
usuario = nil

# ❌ Explota con NoMethodError
# usuario.perfil.ciudad

# ✅ Devuelve nil limpiamente si usuario o perfil son nil
ciudad = usuario&.perfil&.ciudad
# => nil
```

### Conversión explícita de tipos

```ruby
"42".to_i    # => 42     (a Integer)
"3.14".to_f  # => 3.14   (a Float)
42.to_s      # => "42"   (a String)
"id".to_sym  # => :id    (a Symbol)
```

---

## Síntoma → Causa → Solución

### 1. Una división da un número sin decimales
- **Síntoma:** `porcentaje = 3 / 4` devuelve `0` en vez de `0.75`.
- **Causa:** Ambos operandos son `Integer`, así que Ruby hace división entera.
- **Solución:** Convierte al menos uno a `Float` (`3.0 / 4` o `3.fdiv(4)`).

### 2. Un `if ""` o `if []` entra al bloque cuando esperabas que no lo hiciera
- **Síntoma:** Tu condición `if comentarios` se ejecuta aunque `comentarios` sea `[]`.
- **Causa:** En Ruby solo `nil` y `false` son *falsy*; `[]`, `""` y `0` son *truthy*.
- **Solución:** Verifica explícitamente con `if !comentarios.empty?` o `if comentarios.any?`.

### 3. `NoMethodError: undefined method 'upcase' for nil`
- **Síntoma:** El programa se cae al encadenar métodos sobre un dato que vino vacío.
- **Causa:** Una variable o consulta devolvió `nil` y llamaste un método directamente sobre él.
- **Solución:** Usa `&.` (`nombre&.upcase`) o provee un valor por defecto (`(nombre || "").upcase`).

---

[⬅️ 01. Instalación y entorno](./01-instalacion-y-entorno.md) · [🏠 Índice General](../README.md) · [Siguiente: 03. Control de flujo y métodos ➡️](./03-control-de-flujo-y-metodos.md)
