# 04. Background Jobs, APIs y Caching

Cuando tu aplicación crece, ya no todo ocurre en un simple `GET`/`POST` síncrono. Necesitas controlar quién entra y qué puede hacer, mover tareas lentas a segundo plano sin duplicar acciones, exponer APIs limpias y acelerar las respuestas con caché.

---

## Contenido de esta sección

| # | Guía | Qué vas a aprender |
| :---: | :--- | :--- |
| 01 | [Autenticación y Autorización](./01-auth-y-autorizacion.md) | Sesiones vs tokens, `has_secure_password`, generador nativo de Rails 8 y políticas explícitas con **Pundit** / **ActionPolicy**. |
| 02 | [Background Jobs, Mailers y ActiveStorage](./02-jobs-mailers-y-storage.md) | **ActiveJob** (Solid Queue / Sidekiq / GoodJob), diseño **idempotente**, colas por prioridad, `deliver_later` y subidas seguras con **ActiveStorage**. |
| 03 | [APIs REST y Estrategias de Caching](./03-apis-y-caching.md) | `ActionController::API`, versionado `/api/v1`, paginación, rate limiting, formato de error consistente, Russian doll caching y HTTP caching (`ETag`). |

---

[⬅️ Sección 03: ActiveRecord y SQL](../03-activerecord-sql/README.md) · [🏠 Índice General](../README.md) · [Siguiente: 01. Auth y Autorización ➡️](./01-auth-y-autorizacion.md)
