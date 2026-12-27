# 01. Patrones de Diseño en Rails (Sin Sobreingeniería)

## Concepto
En proyectos pequeños, el MVC estándar basta. Pero cuando un proceso involucra **múltiples modelos, pagos, correos y validaciones complejas**, meterlo todo en el Controller o en un Modelo de 1,200 líneas vuelve el código frágil. Estos 4 patrones (todos son clases Ruby simples — POROs) mantienen cada responsabilidad en su lugar.

> **Regla de oro:** No introduzcas un patrón "por si acaso". Extrae la clase cuando el Controller o el Modelo empieza a hacer demasiado o cuando necesitas reutilizar esa lógica desde un Controller, un Job y una API.

---

## 1. Service / Command Object (`app/services/`)

**Cuándo usarlo:** Una acción de negocio que coordina varios pasos (ej. *procesar un pedido*: validar stock, cobrar, crear orden, enviar correo).

```ruby
# app/services/orders/checkout.rb
module Orders
  class Checkout
    Result = Data.define(:success?, :order, :error)

    def initialize(user:, cart:, payment_gateway: StripeGateway.new)
      @user = user
      @cart = cart
      @payment_gateway = payment_gateway
    end

    def call
      return Result.new(success?: false, order: nil, error: "Carrito vacío") if @cart.empty?

      order = ActiveRecord::Base.transaction do
        Order.create!(user: @user, total_cents: @cart.total_cents)
      end

      @payment_gateway.charge!(order)
      SendInvoiceJob.perform_later(order.id)

      Result.new(success?: true, order: order, error: nil)
    rescue PaymentError => e
      Result.new(success?: false, order: nil, error: e.message)
    end
  end
end

# En el controller queda limpísimo:
result = Orders::Checkout.new(user: current_user, cart: @cart).call
if result.success?
  redirect_to result.order, notice: "¡Compra exitosa!"
else
  redirect_to cart_path, alert: result.error
end
```

---

## 2. Form Object (`app/forms/`)

**Cuándo usarlo:** Un formulario que no corresponde 1 a 1 con una sola tabla (ej. un registro que crea `Company` + `User` + `Subscription` al mismo tiempo, o un formulario de contacto sin tabla).

Usa `ActiveModel::Model` + `ActiveModel::Attributes` y se integra de forma nativa con `form_with` y las validaciones de Rails:

```ruby
# app/forms/signup_form.rb
class SignupForm
  include ActiveModel::Model
  include ActiveModel::Attributes

  attribute :company_name, :string
  attribute :email, :string
  attribute :password, :string

  validates :company_name, :email, :password, presence: true

  def save
    return false unless valid?

    ActiveRecord::Base.transaction do
      company = Company.create!(name: company_name)
      company.users.create!(email: email, password: password, role: "admin")
    end
    true
  end
end
```

---

## 3. Query Object (`app/queries/`)

**Cuándo usarlo:** Consultas complejas de reportes, filtros combinados o búsquedas con varios `joins` que llenarían tu modelo de 20 scopes confusos.

```ruby
# app/queries/articles/search_query.rb
module Articles
  class SearchQuery
    def initialize(relation = Article.all)
      @relation = relation
    end

    def call(params = {})
      scope = @relation
      scope = scope.where(status: params[:status]) if params[:status].present?
      scope = scope.where("published_at >= ?", params[:since]) if params[:since].present?
      scope.order(published_at: :desc)
    end
  end
end
```

---

## 4. Presenters y ViewComponents (`app/components/` o `app/presenters/`)

**Cuándo usarlo:** Cuando tus vistas ERB tienen demasiada lógica visual (`if ... elsif ...`) o helpers globales que ya nadie sabe dónde se usan.

- **Presenter:** envuelve un modelo para agregar métodos solo de presentación (`full_address`, `formatted_price`).
- **ViewComponent** (gema de GitHub): componentes de UI encapsulados en Ruby + plantilla ERB que puedes **testear en milisegundos** de forma unitaria, ideales para botones, tarjetas, badges y modales reutilizables.

### Mapa rápido: ¿qué patrón elijo?

| Problema que tienes | Patrón recomendado |
| :--- | :--- |
| "Esta acción toca 3 modelos, cobra en Stripe y encola un job" | **Service Object** |
| "Este formulario guarda datos en 2 tablas distintas o en ninguna" | **Form Object** |
| "Esta búsqueda tiene 6 filtros dinámicos y 3 joins" | **Query Object** |
| "Esta tarjeta/tabla tiene demasiada lógica en ERB y quiero testearla" | **Presenter / ViewComponent** |

---

## Síntoma → Causa → Solución

### 1. Crear Service Objects de 3 líneas para todo (`CreateUserService` que solo hace `User.create`)
- **Síntoma:** Tienes que abrir 6 archivos para entender un simple CRUD.
- **Causa:** Aplicar patrones por dogma en vez de por necesidad real.
- **Solución:** Deja los CRUDs simples en el modelo/controller y extrae un Service/Form/Query solo cuando la complejidad o reutilización lo justifique.

---

[⬅️ Índice Sección 05](./README.md) · [🏠 Índice General](../README.md) · [Siguiente: 02. Seguridad Web (OWASP) ➡️](./02-seguridad-owasp.md)
