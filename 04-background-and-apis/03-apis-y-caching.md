# 03. APIs REST y Estrategias de Caching

## Concepto
Rails es un framework sobresaliente tanto para apps HTML como para **APIs JSON** (`rails new mi_api --api`). Combinado con una estrategia de **caching** por capas (HTTP, fragmentos y `Rails.cache`), puedes servir respuestas en pocos milisegundos sin castigar la base de datos.

---

## 1. Diseño limpio de APIs REST en Rails

### A) `ActionController::API` y Versionado (`/api/v1`)
`ActionController::API` es una versión ligera de `ActionController::Base` sin middlewares innecesarios para APIs (como cookies/flash/vistas HTML).

Versionar desde el día 1 evita romper clientes móviles o integraciones antiguas cuando evoluciona tu contrato JSON:

```ruby
# config/routes.rb
namespace :api do
  namespace :v1 do
    resources :articles, only: %i[index show create]
  end
end
```

### B) Paginación obligatoria
**Nunca** devuelvas `Article.all` sin límite en un endpoint de listado.
- Usa **Pagy** (ultraligera y rápida) o **paginación por cursor** para feeds muy grandes (evita que `OFFSET 100000` degrade la base de datos).

### C) Rate Limiting (protege contra abusos y fuerza bruta)
Desde **Rails 8**, el *rate limiting* viene integrado sin gemas externas (en versiones anteriores usa `Rack::Attack`):

```ruby
class Api::V1::SessionsController < Api::V1::BaseController
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> {
    render json: { error: { code: "rate_limited", message: "Demasiados intentos. Intenta más tarde." } },
           status: :too_many_requests
  }
end
```

### D) Formato de error consistente
Elige **un solo formato JSON de errores** para toda tu API (por ejemplo, siguiendo RFC 9457 *Problem Details* o una estructura simple uniforme) y centralízalo en tu `Api::V1::BaseController`:

```ruby
# app/controllers/api/v1/base_controller.rb
class Api::V1::BaseController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do |e|
    render json: {
      error: { code: "not_found", message: "Recurso no encontrado" }
    }, status: :not_found
  end

  rescue_from ActiveRecord::RecordInvalid do |e|
    render json: {
      error: {
        code: "validation_failed",
        message: "Datos inválidos",
        details: e.record.errors.to_hash(true)
      }
    }, status: :unprocessable_entity
  end
end
```

---

## 2. Estrategias de Caching (de lo más simple a lo más poderoso)

### Capa 1: HTTP Caching (`ETag` / `Last-Modified`)
Si el recurso no cambió desde la última visita del cliente, el servidor responde `304 Not Modified` sin enviar el cuerpo ni renderizar la vista:

```ruby
class ArticlesController < ApplicationController
  def show
    @article = Article.find(params[:id])
    # Rails calcula un ETag usando @article.cache_key_with_version
    fresh_when(@article)
  end
end
```

### Capa 2: Fragment Caching y *Russian Doll Caching* (en vistas)
Guarda en caché trozos de HTML renderizado usando `cache @objeto`. Rails genera la clave automáticamente con `id + updated_at + digest del template`, así que **cuando editas el registro o la vista, la caché se invalida sola**.

**Russian Doll Caching** consiste en anidar cachés (como muñecas rusas) usando `touch: true` en el hijo para invalidar al padre solo cuando cambia un hijo:

```ruby
# app/models/comment.rb
class Comment < ApplicationRecord
  belongs_to :article, touch: true # Al cambiar un comentario, actualiza article.updated_at
end
```

```erb
<%# app/views/articles/show.html.erb %>
<% cache @article do %>
  <h1><%= @article.title %></h1>

  <%# Cada comentario tiene su propia caché interna: si se edita 1, los otros 49 salen de caché %>
  <%= render partial: "comments/comment", collection: @article.comments, cached: true %>
<% end %>
```

### Capa 3: Caché de bajo nivel (`Rails.cache.fetch`)
Útil para cálculos pesados o respuestas de APIs externas (usando **Solid Cache** en Rails 8 o **Redis/Memcached**):

```ruby
def tasa_cambio_usd
  Rails.cache.fetch("fx_rate/usd_mxn", expires_in: 15.minutes, race_condition_ttl: 10.seconds) do
    ExchangeRateClient.fetch_usd_to_mxn
  end
end
```

> **¿Qué hace `race_condition_ttl`?** Evita el efecto *thundering herd* (stampede): si la caché expira mientras llegan 200 peticiones simultáneas, solo **1 petición** recalcula el valor mientras las otras 199 reciben brevemente el valor anterior en vez de saturar tu DB o API externa.

---

## Síntoma → Causa → Solución

### 1. El usuario ve datos desactualizados después de guardar un cambio
- **Síntoma:** Agregaste un comentario pero la página del artículo sigue mostrando la lista anterior.
- **Causa:** Usaste fragment caching en el padre (`@article`), pero faltó `touch: true` en `belongs_to :article` o usaste `update_all` (que no actualiza `updated_at`).
- **Solución:** Agrega `touch: true` en la asociación hija y usa `updated_at` (vía `cache_key_with_version`) en la clave de caché.

### 2. La caché crece sin control o un endpoint devuelve datos de otro usuario
- **Síntoma:** El usuario B ve el botón "Editar" o el nombre del usuario A en una vista cacheada.
- **Causa:** Se metió contenido dependiente de `current_user` dentro de un bloque `cache @article` compartido por todos.
- **Solución:** Nunca metas contenido específico del usuario dentro de una caché global; inclúyelo en la clave (`cache [@article, current_user]`) o carga esa pequeña pieza por separado (Turbo Frame / Stimulus).

---

[⬅️ 02. Background Jobs, Mailers y Storage](./02-jobs-mailers-y-storage.md) · [🏠 Índice General](../README.md) · [Siguiente: Sección 05 — Arquitectura y Producción ➡️](../05-architecture-prod/README.md)
