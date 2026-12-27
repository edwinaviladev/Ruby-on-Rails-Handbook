# 03. OOP, Mixins, Modismos y Manejo de Errores

## Concepto
Ruby es un lenguaje puramente orientado a objetos, pero en lugar de herencia múltiple (que suele crear caos) usa **Módulos (Mixins)** para compartir comportamiento limpiamente. Además, tiene modismos muy reconocibles (`?`, `!`, `tap`, `then`, `dig`, `freeze`) y un sistema claro para manejar errores.

---

## 1. Clases, `initialize` y `attr_*`

En Ruby, las variables de instancia (`@variable`) son **privadas por defecto**. Para exponerlas de lectura o escritura, Ruby te da tres atajos:

| Atajo | Qué genera automáticamente |
| :--- | :--- |
| `attr_reader :precio` | Solo método de lectura (`obj.precio`) |
| `attr_writer :precio` | Solo método de escritura (`obj.precio = 10`) |
| `attr_accessor :precio` | Ambos: lectura y escritura |

```ruby
class Producto
  attr_reader :nombre
  attr_accessor :precio

  def initialize(nombre:, precio:)
    @nombre = nombre
    @precio = precio
  end

  def descripcion
    "#{nombre} - $#{precio}"
  end

  private # Todo lo que va debajo solo se puede llamar desde dentro de la clase

  def margen_interno
    @precio * 0.2
  end
end

laptop = Producto.new(nombre: "Laptop", precio: 1200)
laptop.nombre        # => "Laptop"
laptop.precio = 1150 # Permitido por attr_accessor
```

> **Consejo:** Prefiere `attr_reader` sobre `attr_accessor` salvo que realmente necesites mutar el atributo desde fuera. Menos mutabilidad = menos bugs.

---

## 2. Módulos y Mixins: `include`, `extend` y `prepend`

Un **Módulo** cumple dos roles en Ruby:
1. **Namespace** (organizar clases sin colisiones de nombres): `Payments::StripeClient`.
2. **Mixin** (inyectar métodos reutilizables en una clase).

La diferencia entre `include`, `extend` y `prepend` se entiende al instante mirando la tabla y la cadena de búsqueda (`ancestors`):

| Palabra clave | Qué agrega | Posición en `ancestors` |
| :--- | :--- | :--- |
| **`include`** | Métodos de **instancia** (`obj.metodo`) | **Después** de la clase (la clase tiene prioridad si sobreescribe el método) |
| **`extend`** | Métodos de **clase** (`MiClase.metodo`) | En la singleton class de la clase |
| **`prepend`** | Métodos de **instancia** (`obj.metodo`) | **Antes** de la clase (el módulo intercepta primero y puede llamar `super`) |

```ruby
module Saludable
  def saludar
    "Hola desde el módulo"
  end
end

module Auditoria
  def procesar
    puts "[LOG] Antes de procesar"
    super # Llama al método `procesar` de la clase original
  end
end

module MetodosDeClase
  def version
    "1.0"
  end
end

class Pedido
  include Saludable
  extend MetodosDeClase
  prepend Auditoria

  def procesar
    puts "Procesando pedido..."
  end
end

Pedido.version        # => "1.0"                  (gracias a extend)
Pedido.new.saludar    # => "Hola desde el módulo" (gracias a include)
Pedido.new.procesar   # Imprime [LOG] Antes... y luego Procesando pedido... (gracias a prepend)

Pedido.ancestors
# => [Auditoria, Pedido, Saludable, Object, Kernel, BasicObject]
```

Fíjate en `Pedido.ancestors`: cuando llamas un método en una instancia de `Pedido`, Ruby busca de izquierda a derecha hasta encontrarlo. `Auditoria` está **antes** de `Pedido` por `prepend`, y `Saludable` **después** por `include`.

---

## 3. Modismos de Ruby que verás en todos lados

### A) Sufijos `?` y `!`
- **Métodos terminados en `?`**: devuelven un booleano (`true`/`false`). Ejemplo: `empty?`, `valid?`, `admin?`.
- **Métodos terminados en `!` ("bang")**: advierten que el método es **"peligroso"** — ya sea porque **muta el objeto original** (`texto.upcase!`) o porque **lanza una excepción en lugar de devolver `false`** (en Rails: `user.save!` vs `user.save`).

### B) Duck Typing ("si camina como pato y hace cuac...")
A Ruby no le importa de qué clase hereda un objeto, sino **si responde al método que necesitas** (`respond_to?`):

```ruby
def imprimir_etiqueta(objeto)
  # Funciona con cualquier objeto que tenga un método `etiqueta`
  puts objeto.etiqueta
end
```

### C) Guard Clauses (salidas tempranas)
Evita anidar 4 niveles de `if/else`. Descarta los casos inválidos al inicio del método:

```ruby
class PriceFormatter
  def initialize(currency: "USD")
    @currency = currency
  end

  def call(cents)
    return "N/A" if cents.nil? # Guard clause limpia

    format("%.2f %s", cents / 100.0, @currency)
  end
end

formatter = PriceFormatter.new(currency: "MXN")
formatter.call(1999) # => "19.99 MXN"
formatter.call(nil)  # => "N/A"
```

### D) `dig`, `tap`, `then` y `freeze`

```ruby
# dig: navegar Hashes/Arrays anidados sin explotar si algo intermedio es nil
respuesta = { usuario: { direccion: { ciudad: "Madrid" } } }
respuesta.dig(:usuario, :direccion, :ciudad) # => "Madrid"
respuesta.dig(:usuario, :telefono, :codigo)  # => nil (sin NoMethodError)

# tap: inspeccionar o configurar un objeto y devolver EL MISMO objeto
usuario = {}.tap do |h|
  h[:nombre] = "Sofía"
  h[:activo] = true
end
# => { nombre: "Sofía", activo: true }

# then (o yield_self): encadenar transformaciones devolviendo el RESULTADO del bloque
"  hola mundo  "
  .strip
  .then { |s| s.split(" ").map(&:capitalize).join(" ") }
# => "Hola Mundo"

# freeze: vuelve inmutable un objeto para evitar cambios accidentales
ESTADOS_VALIDOS = %w[pendiente pagado cancelado].freeze
# ESTADOS_VALIDOS << "otro" # => FrozenError
```

---

## 4. Manejo de errores (`begin / rescue / ensure / retry`)

Cuando algo sale mal, Ruby lanza una **excepción** con `raise`. La estructura completa para manejarla es:

```ruby
class PagoRechazadoError < StandardError; end

def cobrar(monto)
  intentos = 0

  begin
    intentos += 1
    raise PagoRechazadoError, "Saldo insuficiente" if monto <= 0

    "Cobro exitoso de #{monto}"
  rescue PagoRechazadoError => e
    puts "Error de pago: #{e.message}"
    retry if intentos < 2 # Reintenta desde `begin` (¡siempre pon un límite!)
    nil
  ensure
    # Se ejecuta SIEMPRE (haya o no error): ideal para cerrar archivos o conexiones
    puts "Fin de transacción."
  end
end
```

### Reglas de oro sobre excepciones

1. **Hereda tus errores propios de `StandardError`**, nunca de `Exception`.
2. **Nunca hagas `rescue Exception`**: atraparías señales del sistema como `Ctrl+C` (`Interrupt`) o errores de memoria (`NoMemoryError`), impidiendo detener el proceso.
3. **Rescata errores específicos** (`rescue Net::ReadTimeout, SocketError => e`) en lugar de un `rescue` vacío que oculta bugs reales.

---

## Síntoma → Causa → Solución

### 1. Mutaste un Array o String y cambió otro objeto sin querer
- **Síntoma:** Modificaste `nuevo = original.upcase!` y `original` también cambió.
- **Causa:** Los métodos con `!` mutan el objeto *in-place* (y además devuelven `nil` si no hubo cambios).
- **Solución:** Usa la versión sin `!` (`original.upcase`) que devuelve un objeto nuevo, o congela constantes compartidas con `.freeze`.

### 2. Un `retry` dejó el programa colgado en un bucle infinito
- **Síntoma:** El script nunca termina cuando falla una API externa.
- **Causa:** `retry` vuelve al inicio de `begin` indefinidamente si no llevas un contador máximo de intentos.
- **Solución:** Incrementa un contador y limita explícitamente (`retry if intentos < MAX_RETRIES`), idealmente con *backoff* (espera creciente).

---

[⬅️ 02. Bloques, Proc y Lambda](./02-bloques-procs-y-lambdas.md) · [🏠 Índice General](../README.md) · [Siguiente: Sección 02 — Rails MVC ➡️](../02-rails-mvc/README.md)
