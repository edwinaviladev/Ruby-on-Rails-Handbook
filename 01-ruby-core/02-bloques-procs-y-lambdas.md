# 02. Bloques, `Proc` y `Lambda`

## Concepto
En Ruby puedes pasar **fragmentos de código como si fueran datos** a un método. Los **bloques** son la forma anónima y rápida que ves en `each` o `map`. Cuando necesitas guardar ese código en una variable o pasar varios bloques a la vez, lo conviertes en un objeto `Proc` o `Lambda`.

---

## 1. Bloques (`do ... end` vs `{ ... }`)

Un bloque es un trozo de código delimitado por `do ... end` o `{ ... }` que se le adjunta a una llamada de método.

**Convención de estilo en Ruby:**
- Usa `{ ... }` para bloques de **una sola línea**.
- Usa `do ... end` para bloques de **múltiples líneas**.

```ruby
# Una línea: llaves { }
nombres = ["ana", "luis"].map { |n| n.capitalize }

# Múltiples líneas: do ... end
nombres.each do |nombre|
  saludo = "Hola, #{nombre}"
  puts saludo
end
```

### Atajo famoso: símbolo a proc (`&:metodo`)

Cuando tu bloque solo llama a un método sin argumentos sobre cada elemento, puedes acortarlo así:

```ruby
# Estas dos líneas hacen exactamente lo mismo:
["ana", "luis"].map { |n| n.upcase }
["ana", "luis"].map(&:upcase)
# => ["ANA", "LUIS"]
```

### Cómo escribir un método que acepte un bloque (`yield`)

```ruby
def medir_tiempo
  inicio = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  yield if block_given? # Ejecuta el bloque que pasó quien llamó al método
  fin = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  puts "Tardó #{(fin - inicio).round(4)}s"
end

medir_tiempo do
  sleep(0.05)
end
```

También puedes capturar el bloque explícitamente como objeto con `&bloque`:

```ruby
def ejecutar_dos_veces(&bloque)
  bloque.call("primera")
  bloque.call("segunda")
end

ejecutar_dos_veces { |vez| puts "Ejecución: #{vez}" }
```

---

## 2. `Proc` vs `Lambda`: ¿en qué se diferencian realmente?

Tanto un `Proc` como un `Lambda` son instancias de la clase `Proc` (un código guardado en una variable que ejecutas con `.call(...)`). **Solo hay 2 diferencias prácticas entre ellos**, y recordarlas es muy fácil:

```ruby
# Crear un Proc
mi_proc = Proc.new { |a, b| "#{a} y #{b}" }

# Crear una Lambda (sintaxis moderna "stabby lambda" ->)
mi_lambda = ->(a, b) { "#{a} y #{b}" }
# También válida: lambda { |a, b| "#{a} y #{b}" }
```

### Diferencia 1: Rigidez con los argumentos (aridad)

- **`Lambda` se comporta como un método:** si esperabas 2 argumentos y pasas 1, lanza `ArgumentError`.
- **`Proc` es permisivo:** los argumentos faltantes se vuelven `nil` y los sobrantes se ignoran.

```ruby
mi_proc.call("solo uno")    # => "solo uno y "   (no falla, b es nil)
mi_lambda.call("solo uno")  # => ArgumentError: wrong number of arguments (given 1, expected 2)
```

### Diferencia 2: Comportamiento de `return`

- En una **`Lambda`**, `return` sale **solo de la lambda** y el método que la llamó sigue ejecutándose.
- En un **`Proc`**, `return` intenta salir **del método que lo contiene**.

```ruby
def probar_lambda
  fn = -> { return "salí de la lambda" }
  resultado = fn.call
  "El método continuó tras: #{resultado}"
end

def probar_proc
  fn = Proc.new { return "salí del método entero" }
  fn.call
  "Esta línea NUNCA se ejecuta"
end

probar_lambda # => "El método continuó tras: salí de la lambda"
probar_proc   # => "salí del método entero"
```

### Tabla resumen rápida

| Característica | Bloque | `Proc` | `Lambda` (`->`) |
| :--- | :---: | :---: | :---: |
| Es un objeto guardable en variable | No (a menos que uses `&`) | Sí | Sí |
| Puedes pasar varios a un método | No (solo uno por llamada) | Sí | Sí |
| Valida número de argumentos | No (flexible) | No (flexible) | **Sí (estricto)** |
| Qué hace `return` dentro | Sale del método contenedor | Sale del método contenedor | **Sale solo de la lambda** |
| ¿Cuál prefiero por defecto? | Para iteradores y DSLs | Casos avanzados | **Casi siempre que guardes lógica** |

---

## Ejemplo real en Rails: `scope` con lambda

En ActiveRecord los *scopes* siempre usan `->` (lambda) para que la expresión (como `Time.current`) se evalúe **en el momento de la consulta** y no cuando arrancó el servidor:

```ruby
class Article < ApplicationRecord
  # ✅ Se evalúa cada vez que llamas Article.published
  scope :published, -> { where("published_at <= ?", Time.current) }
end
```

---

## Síntoma → Causa → Solución

### 1. `LocalJumpError: no block given (yield)`
- **Síntoma:** Tu método falla con `LocalJumpError` cuando alguien lo llama sin pasar un bloque.
- **Causa:** Usaste `yield` sin comprobar si realmente se envió un bloque.
- **Solución:** Protege la llamada con `yield if block_given?` o documenta que el bloque es obligatorio.

### 2. Un `scope` en Rails siempre filtra con la fecha de ayer
- **Síntoma:** Un filtro por `Time.current` devuelve resultados congelados desde que se desplegó la app.
- **Causa:** Evaluaste `Time.current` fuera de una lambda al cargar la clase.
- **Solución:** Envuelve siempre el scope en `-> { ... }`.

---

[⬅️ 01. Objetos y colecciones](./01-objetos-y-colecciones.md) · [🏠 Índice General](../README.md) · [Siguiente: 03. OOP, Mixins y Modismos ➡️](./03-oop-mixins-y-modismos.md)
