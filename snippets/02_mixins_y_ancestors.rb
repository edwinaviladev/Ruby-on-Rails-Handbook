# frozen_string_literal: true

# ==========================================================
# Snippet 02: Mixins (include, extend, prepend) y ancestors
# Ejecutar: ruby snippets/02_mixins_y_ancestors.rb
# ==========================================================

module Saludable
  def saludar
    "Hola desde el mixin `include` (método de instancia)"
  end
end

module MetodosDeClase
  def descripcion_clase
    "Soy un método de clase agregado con `extend`"
  end
end

module Auditoria
  def procesar
    puts "[Auditoria via prepend] Antes de procesar..."
    resultado = super
    puts "[Auditoria via prepend] Después de procesar."
    resultado
  end
end

class Pedido
  include Saludable
  extend MetodosDeClase
  prepend Auditoria

  def procesar
    puts "  -> Ejecutando Pedido#procesar"
    :ok
  end
end

puts "--- 1. Método de clase (extend) ---"
puts Pedido.descripcion_clase

puts "\n--- 2. Método de instancia (include) ---"
pedido = Pedido.new
puts pedido.saludar

puts "\n--- 3. Interceptando con prepend + super ---"
puts "Resultado final: #{pedido.procesar}"

puts "\n--- 4. Cadena de búsqueda (ancestors) ---"
p Pedido.ancestors
