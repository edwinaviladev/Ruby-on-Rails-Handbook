# 03. Control de Flujo, Bucles y Métodos

## Concepto
Controlar el flujo en Ruby se siente casi como escribir frases en inglés: además de `if/elsif/else`, existe `unless` ("a menos que"), condicionales en una sola línea, `case/when` muy expresivo y métodos que devuelven automáticamente su última línea sin escribir `return`.

---

## 1. Condicionales: `if`, `elsif`, `else` y `unless`

```ruby
nota = 85

if nota >= 90
  puts "Excelente"
elsif nota >= 70        # Nota: se escribe `elsif`, NO `elseif` ni `elif`
  puts "Aprobado"
else
  puts "Necesita reforzar"
end
```

### `unless`: el inverso legible de `if !condicion`

```ruby
autenticado = false

# En lugar de: if !autenticado
unless autenticado
  puts "Por favor inicia sesión."
end
```

> **Buena práctica:** nunca uses `unless` combinado con `else` ni con condiciones negativas (`unless !activo`), porque confunde al lector. Si hay `else`, usa `if`.

### Modificadores en una línea (muy idiomático en Ruby)

```ruby
puts "Envío gratis" if total >= 500
return "Sin datos" if usuario.nil?
```

### Operador ternario

```ruby
estado = edad >= 18 ? "Mayor de edad" : "Menor de edad"
```

### `case / when` (más poderoso que un `switch` tradicional)

En Ruby no necesitas escribir `break`, y además soporta rangos, clases y múltiples valores por rama:

```ruby
codigo_http = 404

mensaje = case codigo_http
when 200..299
  "Éxito"
when 301, 302
  "Redirección"
when 400..499
  "Error del cliente"
when 500..599
  "Error del servidor"
else
  "Código desconocido"
end

puts mensaje # => "Error del cliente"
```

> **Nota:** En Ruby, `if` y `case` son **expresiones** (devuelven un valor), por eso puedes asignar directamente `mensaje = case ... end`.

---

## 2. Bucles e iteración

Aunque existen `while` y `until`, en Ruby casi nunca se escribe el clásico `for (i = 0; i < n; i++)`. En su lugar se prefieren **iteradores** legibles.

```ruby
# while: se repite MIENTRAS sea verdadero
intentos = 0
while intentos < 3
  puts "Intento #{intentos + 1}"
  intentos += 1
end

# until: se repite HASTA que sea verdadero
listo = false
until listo
  puts "Procesando..."
  listo = true
end
```

### Iteradores idiomáticos (los que usarás el 95% del tiempo)

```ruby
# Repetir N veces
3.times do |i|
  puts "Vuelta número #{i}" # 0, 1, 2
end

# Recorrer un rango
(1..3).each { |n| puts "Paso #{n}" }

# Recorrer una lista (Array)
frutas = ["manzana", "pera", "uva"]
frutas.each do |fruta|
  puts "Me gusta la #{fruta}"
end
```

*(En la [Sección 01](../01-ruby-core/01-objetos-y-colecciones.md) verás `map`, `select`, `reduce` y el resto de `Enumerable`, que son el verdadero superpoder de Ruby).*

---

## 3. Definir Métodos (`def ... end`)

Un método es un bloque reutilizable de lógica. En Ruby:
1. **Los paréntesis al llamar son opcionales**, aunque se recomienda usarlos cuando pasas argumentos.
2. **Retorno implícito:** la última expresión evaluada es lo que el método devuelve automáticamente. Solo usa `return` para salidas tempranas (*guard clauses*).

```ruby
def saludar(nombre)
  "Hola, #{nombre}!" # Se devuelve automáticamente, sin escribir `return`
end

puts saludar("Sofía") # => "Hola, Sofía!"
```

### Tipos de parámetros que te encontrarás en todo código Ruby/Rails

```ruby
# 1. Parámetros con valor por defecto
def bienvenida(nombre, rol = "invitado")
  "#{nombre} (#{rol})"
end

bienvenida("Luis")          # => "Luis (invitado)"
bienvenida("Luis", "admin") # => "Luis (admin)"

# 2. Keyword arguments (argumentos con nombre) — ¡MUY usados en Rails!
def calcular_envio(peso_kg:, expreso: false)
  base = peso_kg * 5
  expreso ? base * 2 : base
end

# Puedes pasarlos en cualquier orden y el código se autodocumenta:
calcular_envio(peso_kg: 3)                 # => 15
calcular_envio(expreso: true, peso_kg: 3)  # => 30

# 3. Splat (*args) para recibir cantidad variable de argumentos
def sumar(*numeros)
  numeros.sum
end

sumar(1, 2, 3, 4) # => 10
```

> **¿Cuándo usar keyword arguments?**
> Cuando un método recibe 2 o más parámetros (sobre todo booleanos como `expreso: true`). Compara `enviar_email(user, true, false)` contra `enviar_email(user, urgente: true, con_copia: false)`. El segundo se entiende sin abrir la definición del método.

---

## 4. Entrada y salida rápida por consola

| Método | Qué hace | Cuándo usarlo |
| :--- | :--- | :--- |
| `puts x` | Imprime `x` y agrega un salto de línea al final | Salida normal para el usuario |
| `print x` | Imprime `x` **sin** salto de línea | Prompts o barras de progreso |
| `p x` | Imprime la representación exacta (`inspect`) y devuelve `x` | **Depurar** (ves comillas, `nil`, tipos exactos) |
| `gets.chomp` | Lee texto del teclado y quita el `\n` del Enter | Scripts interactivos en terminal |

```ruby
print "¿Cómo te llamas? "
nombre = gets.chomp
puts "Mucho gusto, #{nombre}"

# Diferencia entre puts y p al depurar:
puts nil   # Imprime una línea en blanco (parece vacío)
p nil      # Imprime: nil (ves exactamente qué es)
```

---

## Síntoma → Causa → Solución

### 1. Tu método devuelve `nil` inesperadamente
- **Síntoma:** `resultado = calcular_precio(100)` guarda `nil` en vez de `116`.
- **Causa:** La última línea del método fue `puts total` (y `puts` siempre devuelve `nil`).
- **Solución:** Deja el valor calculado como última línea del método y haz `puts` fuera de él.

### 2. `SyntaxError` al escribir `else if` o `elif`
- **Síntoma:** Ruby marca error de sintaxis en un condicional encadenado.
- **Causa:** En Ruby la palabra clave es `elsif` (sin la segunda `e` y todo junto).
- **Solución:** Cambia `else if` / `elif` por `elsif`.

### 3. `ArgumentError: missing keyword: :peso_kg`
- **Síntoma:** Llamaste `calcular_envio(3)` y falló.
- **Causa:** El método define un *keyword argument* obligatorio (`peso_kg:`), no posicional.
- **Solución:** Pasa el nombre explícito: `calcular_envio(peso_kg: 3)`.

---

[⬅️ 02. Sintaxis y variables](./02-sintaxis-y-variables.md) · [🏠 Índice General](../README.md) · [Siguiente: Sección 01 — Ruby Core ➡️](../01-ruby-core/README.md)
