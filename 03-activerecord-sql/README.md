# 03. ActiveRecord y Bases de Datos

**ActiveRecord** es el ORM de Rails: conecta tus clases Ruby con las tablas de tu base de datos (`Article` ↔ tabla `articles`). Es muy cómodo de usar, pero esa misma comodidad puede esconder consultas lentas o datos corruptos si no entiendes el SQL que genera por debajo.

Esta sección te da las bases para modelar datos sólidos y escribir consultas que aguanten tráfico real.

---

## Contenido de esta sección

| # | Guía | Qué vas a aprender |
| :---: | :--- | :--- |
| 01 | [Modelos, Asociaciones y Validaciones vs Constraints](./01-modelos-asociaciones-y-validaciones.md) | `belongs_to`, `has_many`, `has_many :through`, polimorfismo, `inverse_of`, `dependent:` y por qué validar tanto en Ruby como en la DB. |
| 02 | [Consultas y Rendimiento (Adiós N+1)](./02-consultas-y-rendimiento.md) | Detectar y eliminar N+1 con `includes`/`preload`/`eager_load`/`strict_loading`, `pluck`, `select`, `find_each` e índices SQL. |
| 03 | [Migraciones Seguras, Transacciones y Locks](./03-migraciones-y-transacciones.md) | Índices concurrentes sin bloquear tablas, cambios reversibles, `transaction`, lock pesimista (`lock!`) y lock optimista (`lock_version`). |

---

[⬅️ Sección 02: Rails MVC](../02-rails-mvc/README.md) · [🏠 Índice General](../README.md) · [Siguiente: 01. Modelos y Asociaciones ➡️](./01-modelos-asociaciones-y-validaciones.md)
