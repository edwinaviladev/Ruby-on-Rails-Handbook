# frozen_string_literal: true

# ==========================================================
# Snippet 00: Sintaxis básica, truthiness y métodos en Ruby
# Ejecutar: ruby snippets/00_sintaxis_basica.rb
# ==========================================================

puts "--- 1. Variables, interpolación y división ---"
nombre = "Ana"
puts "Hola, #{nombre}. 5 / 2 = #{5 / 2}, pero 5 / 2.0 = #{5 / 2.0}"

puts "\n--- 2. Truthiness en Ruby (solo nil y false son falsy) ---"
[0, "", [], false, nil].each do |valor|
  estado = valor ? "truthy" : "falsy"
  puts "#{valor.inspect.ljust(8)} => #{estado}"
end

puts "\n--- 3. Operadores ||= y &. ---"
config_rol = nil
config_rol ||= "invitado"
config_rol ||= "admin" # No sobreescribe porque ya tiene valor
puts "Rol resuelto: #{config_rol}"

usuario = nil
puts "Ciudad con safe navigation (&.): #{usuario&.dig(:direccion, :ciudad).inspect}"

puts "\n--- 4. case / when como expresión ---"
def clasificar_http(codigo)
  case codigo
  when 200..299 then "Éxito"
  when 400..499 then "Error del cliente"
  when 500..599 then "Error del servidor"
  else "Desconocido"
  end
end

[201, 422, 503].each { |code| puts "HTTP #{code} => #{clasificar_http(code)}" }

puts "\n--- 5. Métodos con keyword arguments ---"
def calcular_envio(peso_kg:, expreso: false)
  base = peso_kg * 5
  expreso ? base * 2 : base
end

puts "Normal (3 kg):  $#{calcular_envio(peso_kg: 3)}"
puts "Expreso (3 kg): $#{calcular_envio(expreso: true, peso_kg: 3)}"
