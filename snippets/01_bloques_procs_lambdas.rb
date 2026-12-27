# frozen_string_literal: true

# ==========================================================
# Snippet 01: Enumerable, Bloques, Proc vs Lambda y Errores
# Ejecutar: ruby snippets/01_bloques_procs_lambdas.rb
# ==========================================================

puts "--- 1. Enumerable en acción ---"
precios = [100, 250, 50, 400]
con_iva = precios.map { |p| (p * 1.16).round(2) }
caros   = precios.select { |p| p >= 200 }
total   = precios.reduce(0, :+)

puts "Original: #{precios}"
puts "Con IVA:  #{con_iva}"
puts "Caros:    #{caros}"
puts "Total:    #{total}"

puts "\n--- 2. yield y block_given? ---"
def con_banner(titulo)
  puts "== #{titulo} =="
  yield if block_given?
end

con_banner("Ejemplo de bloque") { puts "Ejecutado dentro del bloque!" }

puts "\n--- 3. Diferencia de return entre Lambda y Proc ---"
def probar_lambda
  fn = -> { return "valor de la lambda" }
  res = fn.call
  "El método continuó tras recibir: #{res}"
end

def probar_proc
  fn = Proc.new { return "salí del método completo" }
  fn.call
  "Esta línea nunca corre"
end

puts "Lambda: #{probar_lambda}"
puts "Proc:   #{probar_proc}"

puts "\n--- 4. Clase PriceFormatter + Guard Clause ---"
class PriceFormatter
  def initialize(currency: "USD")
    @currency = currency
  end

  def call(cents)
    return "N/A" if cents.nil?

    format("%.2f %s", cents / 100.0, @currency)
  end
end

formatter = PriceFormatter.new(currency: "USD")
puts "1999 centavos => #{formatter.call(1999)}"
puts "nil centavos  => #{formatter.call(nil)}"

puts "\n--- 5. Excepción personalizada y begin/rescue/ensure ---"
class SaldoInsuficienteError < StandardError; end

def retirar(saldo:, monto:)
  raise SaldoInsuficienteError, "Faltan #{monto - saldo}" if monto > saldo

  saldo - monto
rescue SaldoInsuficienteError => e
  puts "Rescatado: #{e.message}"
  saldo
ensure
  puts "(Bloque ensure ejecutado siempre)"
end

puts "Nuevo saldo: #{retirar(saldo: 100, monto: 150)}"
