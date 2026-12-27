# 02. Background Jobs, Mailers y ActiveStorage

## Concepto
Una petición HTTP debe responder en milisegundos (idealmente < 200ms). Todo lo que tarde o dependa de terceros —enviar correos, generar PDFs, procesar imágenes, sincronizar webhooks o cobrar pagos— debe moverse a **Background Jobs** con **ActiveJob**, diseñados para ser **idempotentes** (seguros de reintentar).

---

## 1. ActiveJob y Backends modernos

**ActiveJob** es la interfaz unificada de Rails. Tu código de jobs no cambia sin importar qué motor elijas debajo:

| Backend | Infraestructura requerida | Ideal cuando... |
| :--- | :--- | :--- |
| **Solid Queue** (default en Rails 8) | Solo tu base de datos SQL | Quieres simplicidad operativa sin mantener Redis extra |
| **GoodJob** | PostgreSQL | Ya usas Postgres y quieres jobs transaccionales y dashboard integrado |
| **Sidekiq** | Redis | Tienes altísimo volumen de jobs por segundo y necesitas ecosistema enterprise |

### Las 3 reglas de oro de un buen Job

1. **Pasa argumentos pequeños (IDs o GlobalIDs), nunca hashes gigantes ni objetos no serializables.**
2. **Separa colas por prioridad** (`critical`, `default`, `mailers`, `low`) para que 50,000 correos de marketing no bloqueen el correo de "Restablecer contraseña".
3. **Diseña cada job para ser IDEMPOTENTE:** asume que el mismo job puede ejecutarse **2 o más veces** (por reintentos de red o reinicios del worker) y el resultado final debe ser exactamente el mismo (no cobrar doble ni enviar el mismo recibo 3 veces).

```ruby
# app/jobs/send_invoice_job.rb
class SendInvoiceJob < ApplicationJob
  queue_as :critical

  # Reintenta fallos temporales de red con espera polinomial
  retry_on Net::OpenTimeout, wait: :polynomially_longer, attempts: 5
  # Si el registro ya fue borrado, descarta el job en vez de fallar infinitamente
  discard_on ActiveJob::DeserializationError

  def perform(invoice_id)
    invoice = Invoice.find_by(id: invoice_id)
    return if invoice.nil?

    # ✅ Idempotencia: verificamos y marcamos de forma atómica antes/después de actuar
    return if invoice.sent_at.present?

    InvoiceMailer.receipt(invoice).deliver_now
    invoice.update!(sent_at: Time.current)
  end
end

# Encolar desde un controller o servicio:
SendInvoiceJob.perform_later(@invoice.id)
```

> **Tip para pagos externos (Stripe, MercadoPago, etc.):** Envía siempre una **`Idempotency-Key`** determinista (ej. `"charge_order_#{order.id}"`) al proveedor de pagos para que, incluso si tu servidor se cae justo después del cobro, un reintento jamás genere un cobro duplicado.

---

## 2. ActionMailer (`deliver_later` siempre)

```ruby
# app/mailers/user_mailer.rb
class UserMailer < ApplicationMailer
  default from: "hola@miapp.com"

  def welcome(user)
    @user = user
    mail(to: @user.email, subject: "¡Bienvenido a bordo!")
  end
end

# ❌ Bloquea el request HTTP esperando al servidor SMTP
# UserMailer.welcome(@user).deliver_now

# ✅ Encola el correo en ActiveJob y responde al usuario al instante
UserMailer.welcome(@user).deliver_later
```

> **Previews:** Usa `test/mailers/previews/` para diseñar y revisar tus correos en el navegador en `/rails/mailers` sin enviar emails reales.

---

## 3. ActiveStorage (Archivos, Imágenes y Seguridad)

**ActiveStorage** gestiona subidas a disco local (desarrollo) o nube (Amazon S3, Google Cloud Storage, Cloudflare R2) con la misma API.

```ruby
class User < ApplicationRecord
  has_one_attached :avatar do |attachable|
    # Variantes predefinidas (usa libvips / image_processing)
    attachable.variant :thumb, resize_to_fill: [150, 150], format: :webp
  end

  # ✅ Siempre valida tipo MIME real y tamaño máximo
  validate :acceptable_avatar

  private

  def acceptable_avatar
    return unless avatar.attached?

    unless avatar.blob.byte_size <= 5.megabytes
      errors.add(:avatar, "debe pesar menos de 5 MB")
    end

    allowed = %w[image/jpeg image/png image/webp]
    unless allowed.include?(avatar.blob.content_type)
      errors.add(:avatar, "debe ser JPG, PNG o WebP")
    end
  end
end
```

### Buenas prácticas en producción con ActiveStorage
- **Subidas directas (`direct_upload: true`):** el navegador sube el archivo directo a S3/R2 sin saturar tus workers de Puma.
- **URLs firmadas con expiración:** por defecto Rails genera URLs firmadas que expiran (configurable con `config.active_storage.service_urls_expire_in = 5.minutes`) para no exponer documentos privados permanentemente.
- **Evita N+1 al listar adjuntos:** usa `User.with_attached_avatar` en tu consulta.

---

## Síntoma → Causa → Solución

### 1. El Job falla con `ActiveRecord::RecordNotFound` justo después de crear el registro
- **Síntoma:** Encolas `ProcessOrderJob.perform_later(order.id)` dentro de una transacción o `after_create`, y el worker dice que el ID no existe.
- **Causa:** El worker recogió el job en 2ms, **antes** de que la base de datos hiciera `COMMIT` de la transacción.
- **Solución:** Encola jobs **fuera** de la transacción (o usando `after_commit`, o activando `enqueue_after_transaction_commit = :default` en Rails 7.2+).

### 2. Un mismo usuario recibió 4 correos de bienvenida iguales
- **Síntoma:** Al haber un pico de latencia o error de red, el mismo job se reintentó y duplicó el efecto.
- **Causa:** El job no era idempotente (no guardaba estado de "ya enviado" antes/junto con el envío).
- **Solución:** Registra una columna (`welcomed_at`) o tabla de auditoría con índice único y verifica ese estado al inicio del job.

---

[⬅️ 01. Auth y Autorización](./01-auth-y-autorizacion.md) · [🏠 Índice General](../README.md) · [Siguiente: 03. APIs REST y Caching ➡️](./03-apis-y-caching.md)
