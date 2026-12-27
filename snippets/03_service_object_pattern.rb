# frozen_string_literal: true

# ==========================================================
# Snippet 03: Service Object con Result + Idempotencia simple
# Ejecutar: ruby snippets/03_service_object_pattern.rb
# ==========================================================

require "set"

class ProcessPayment
  Result = Data.define(:success?, :status, :message)

  def initialize(processed_keys: Set.new)
    @processed_keys = processed_keys
  end

  def call(idempotency_key:, amount_cents:)
    # Guard clause 1: validación básica
    if amount_cents.nil? || amount_cents <= 0
      return Result.new(success?: false, status: :invalid, message: "El monto debe ser mayor a 0")
    end

    # Guard clause 2: idempotencia (si ya se procesó esta llave, no cobrar dos veces)
    if @processed_keys.include?(idempotency_key)
      return Result.new(success?: true, status: :already_processed, message: "Cobro ya registrado anteriormente")
    end

    # Simulación de cobro exitoso
    @processed_keys.add(idempotency_key)
    Result.new(
      success?: true,
      status: :charged,
      message: format("Cobrado %.2f USD (key=%s)", amount_cents / 100.0, idempotency_key)
    )
  end
end

service = ProcessPayment.new

puts "1) Monto inválido:"
p service.call(idempotency_key: "order-100", amount_cents: 0)

puts "\n2) Primer intento válido:"
p service.call(idempotency_key: "order-101", amount_cents: 2500)

puts "\n3) Reintento del mismo job/petición (idempotente):"
p service.call(idempotency_key: "order-101", amount_cents: 2500)
