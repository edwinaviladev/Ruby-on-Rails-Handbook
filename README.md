# Ruby & Ruby on Rails Handbook

> Guía práctica, clara y progresiva de **Ruby** y **Ruby on Rails (RoR)** — desde cero absoluto en sintaxis hasta arquitectura, rendimiento, testing y operación en producción.

Este repositorio está diseñado como un **manual de estudio y referencia rápida** fácil de leer, con explicaciones directas, analogías, ejemplos cortos y una sección práctica de **errores comunes (Síntoma → Causa → Solución)** en cada tema para ayudarte tanto cuando estás aprendiendo como cuando necesitas resolver un problema real en el trabajo.

---

## Cómo usar esta guía

- **Si vienes de cero en Ruby (o de otro lenguaje):** empieza por la [Sección 00 — Primeros pasos y sintaxis de Ruby](./00-ruby-basics/) y sigue el orden numérico.
- **Si ya programas en Ruby y quieres dominar Rails:** salta a la [Sección 02 — Rails MVC](./02-rails-mvc/) y usa las secciones 00 y 01 como consulta rápida.
- **Si buscas resolver un problema de producción (N+1, locks, jobs, seguridad):** ve directo a la [Sección 03](./03-activerecord-sql/), [Sección 04](./04-background-and-apis/) o [Sección 05](./05-architecture-prod/).
- **Si quieres experimentar código ya mismo:** revisa los scripts ejecutables en [snippets/](./snippets/).

---

## Mapa de Contenido

| Sección | Enfoque | Nivel | Estado |
| :--- | :--- | :--- | :---: |
| [00. Ruby desde Cero](./00-ruby-basics/) | Instalación, `irb`, sintaxis, tipos, variables, control de flujo y métodos | Principiante | [x] Completo |
| [01. Ruby Core](./01-ruby-core/) | Todo es un objeto, colecciones, bloques, `Proc`/`Lambda`, OOP, mixins, modismos y errores | Principiante → Intermedio | [x] Completo |
| [02. Rails MVC](./02-rails-mvc/) | Flujo HTTP, routing RESTful, controllers, Strong Params, vistas ERB, Hotwire e I18n | Intermedio | [x] Completo |
| [03. ActiveRecord & SQL](./03-activerecord-sql/) | Asociaciones, validaciones vs constraints, N+1, rendimiento, migraciones seguras y locks | Intermedio → Avanzado | [x] Completo |
| [04. Background Jobs & APIs](./04-background-and-apis/) | Auth/Autorización, ActiveJob e idempotencia, Mailers, ActiveStorage, APIs REST y Caching | Intermedio → Avanzado | [x] Completo |
| [05. Arquitectura & Producción](./05-architecture-prod/) | Patrones de diseño, seguridad OWASP, Puma/memoria, observabilidad y deploys zero-downtime | Avanzado | [x] Completo |
| [06. Testing & Calidad](./06-testing-and-quality/) | Pirámide de pruebas, Minitest vs RSpec, FactoryBot, RuboCop, Brakeman y bundler-audit | Todos | [x] Completo |
| [Snippets](./snippets/) | Scripts `.rb` ejecutables y ejemplos mínimos reproducibles | Práctico | [x] Completo |

---

## Ruta visual de aprendizaje

```mermaid
flowchart LR
  S0["00. Ruby desde Cero<br/>Sintaxis y bases"] --> S1["01. Ruby Core<br/>Objetos, Bloques, OOP"]
  S1 --> S2["02. Rails MVC<br/>HTTP, Routes, Hotwire"]
  S2 --> S3["03. ActiveRecord & SQL<br/>Modelos, N+1, Locks"]
  S3 --> S4["04. Jobs, APIs & Cache<br/>Async, Auth, REST"]
  S4 --> S5["05. Arquitectura & Prod<br/>Patrones, OWASP, Puma"]
  S2 --> S6["06. Testing & Calidad<br/>RSpec, Minitest, QA"]
  S6 --> S5
```

---

## Índice rápido por archivo

<details>
<summary><strong>00. Ruby desde Cero</strong> — Sintaxis y fundamentos generales</summary>

1. [Instalación, entorno e `irb`](./00-ruby-basics/01-instalacion-y-entorno.md)
2. [Sintaxis, variables, tipos y operadores](./00-ruby-basics/02-sintaxis-y-variables.md)
3. [Control de flujo, bucles y métodos](./00-ruby-basics/03-control-de-flujo-y-metodos.md)

</details>

<details>
<summary><strong>01. Ruby Core</strong> — El corazón del lenguaje</summary>

1. [Objetos, `Symbol` vs `String`, colecciones y `Enumerable`](./01-ruby-core/01-objetos-y-colecciones.md)
2. [Bloques, `Proc` y `Lambda`](./01-ruby-core/02-bloques-procs-y-lambdas.md)
3. [OOP, Mixins, Modismos y Manejo de Errores](./01-ruby-core/03-oop-mixins-y-modismos.md)

</details>

<details>
<summary><strong>02. Rails MVC</strong> — Cómo funciona una app web en Rails</summary>

1. [Ciclo de vida HTTP y Routing](./02-rails-mvc/01-ciclo-http-y-routing.md)
2. [Controllers delgados y Strong Parameters](./02-rails-mvc/02-controllers-y-strong-params.md)
3. [Vistas ERB, Hotwire (Turbo + Stimulus) e I18n](./02-rails-mvc/03-vistas-hotwire-e-i18n.md)

</details>

<details>
<summary><strong>03. ActiveRecord & SQL</strong> — Datos íntegros y consultas rápidas</summary>

1. [Modelos, Asociaciones y Validaciones vs Constraints](./03-activerecord-sql/01-modelos-asociaciones-y-validaciones.md)
2. [Consultas eficientes y eliminación de N+1](./03-activerecord-sql/02-consultas-y-rendimiento.md)
3. [Migraciones seguras, Transacciones y Locks](./03-activerecord-sql/03-migraciones-y-transacciones.md)

</details>

<details>
<summary><strong>04. Background Jobs, APIs y Caching</strong> — Escalando la aplicación</summary>

1. [Autenticación y Autorización (Pundit / ActionPolicy)](./04-background-and-apis/01-auth-y-autorizacion.md)
2. [Background Jobs (ActiveJob), Mailers y ActiveStorage](./04-background-and-apis/02-jobs-mailers-y-storage.md)
3. [APIs REST y Estrategias de Caching](./04-background-and-apis/03-apis-y-caching.md)

</details>

<details>
<summary><strong>05. Arquitectura, Seguridad y Producción</strong> — Software mantenible y robusto</summary>

1. [Patrones de Diseño en Rails](./05-architecture-prod/01-patrones-de-diseno.md)
2. [Seguridad Web (OWASP) en Rails](./05-architecture-prod/02-seguridad-owasp.md)
3. [Concurrencia (Puma), Memoria, Observabilidad y Deploys](./05-architecture-prod/03-concurrencia-observabilidad-y-deploy.md)

</details>

<details>
<summary><strong>06. Testing y Calidad</strong> — Confianza al desplegar</summary>

1. [Pirámide de Testing, Minitest/RSpec y Herramientas de Calidad](./06-testing-and-quality/01-testing-y-calidad.md)

</details>

---

## Comandos frecuentes de bolsillo

```bash
# Ruby
ruby -v                         # Ver versión de Ruby
irb                             # Consola interactiva de Ruby
ruby archivo.rb                 # Ejecutar un script Ruby
bundle install                  # Instalar gemas del Gemfile

# Rails — desarrollo diario
bin/rails server                # Levantar servidor local (o bin/dev)
bin/rails console               # Consola interactiva conectada a Rails
bin/rails routes                # Listar todas las rutas disponibles
bin/rails db:migrate            # Ejecutar migraciones pendientes
bin/rails db:migrate:status     # Ver estado de migraciones

# Calidad y seguridad
bundle exec rubocop             # Estilo y calidad de código
bundle exec brakeman            # Análisis estático de seguridad
bundle exec bundler-audit       # Vulnerabilidades conocidas en gemas
```

---

## Cómo agregar o documentar nuevas notas

Si quieres contribuir o añadir tus propios apuntes a este handbook, usa esta plantilla para mantener las notas claras y útiles incluso bajo presión:

```markdown
## Concepto
Resumen claro en 2-3 líneas, sin jerga innecesaria.

## Ejemplo mínimo
Código corto, comentado y fácil de copiar/ejecutar.

## Síntoma → Causa → Solución
- **Síntoma:** Qué falla, confunde o se vuelve lento.
- **Causa:** Por qué ocurre realmente.
- **Solución:** Cómo resolverlo y evitar que vuelva a pasar.
```

---

## Licencia

Este handbook se publica bajo licencia [MIT](./LICENSE). Siéntete libre de estudiarlo, hacer fork, adaptarlo a tus apuntes o compartirlo con tu equipo.
