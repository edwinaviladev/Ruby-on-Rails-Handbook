# 02. Fundamentos de Ruby on Rails (MVC)

Ruby on Rails se apoya en dos principios famosos:
1. **Convention over Configuration (CoC):** si sigues las convenciones de nombres y carpetas de Rails, te ahorras cientos de líneas de configuración.
2. **DRY (Don't Repeat Yourself):** cada pieza de conocimiento debería tener una sola fuente de verdad.

Rails organiza una aplicación web con el patrón **MVC (Model-View-Controller)**:
- **Model (`app/models/`):** datos, reglas de negocio y comunicación con la base de datos.
- **View (`app/views/`):** presentación (HTML con ERB, Turbo Streams, JSON).
- **Controller (`app/controllers/`):** el "recepcionista" que recibe la petición HTTP, coordina modelos/servicios y devuelve la respuesta.

---

## Mapa rápido de carpetas en un proyecto Rails

```text
mi-app/
├── app/
│   ├── controllers/   # Reciben requests HTTP y responden
│   ├── models/        # Entidades ActiveRecord y lógica de dominio
│   ├── views/         # Plantillas ERB / JSON
│   ├── jobs/          # Tareas en segundo plano (ActiveJob)
│   ├── mailers/       # Envío de correos (ActionMailer)
│   ├── helpers/       # Pequeñas ayudas de formato para vistas
│   └── javascript/    # Controladores Stimulus / Hotwire
├── config/
│   ├── routes.rb      # Mapa de URLs → Controllers#acciones
│   ├── database.yml   # Conexión a PostgreSQL / SQLite / MySQL
│   └── locales/       # Traducciones (I18n)
├── db/
│   ├── migrate/       # Historial de cambios de tablas
│   └── schema.rb      # Foto actual de tu base de datos
└── test/ o spec/      # Pruebas automatizadas
```

---

## Contenido de esta sección

| # | Guía | Qué vas a aprender |
| :---: | :--- | :--- |
| 01 | [Ciclo de vida HTTP y Routing](./01-ciclo-http-y-routing.md) | Qué pasa desde que el navegador hace clic hasta que recibe HTML/JSON, y cómo diseñar rutas limpias en `config/routes.rb`. |
| 02 | [Controllers delgados y Strong Parameters](./02-controllers-y-strong-params.md) | Cómo mantener controllers pequeños, validar entrada con `params.expect` / `require.permit`, `before_action` y códigos HTTP claros. |
| 03 | [Vistas ERB, Hotwire e I18n](./03-vistas-hotwire-e-i18n.md) | ERB, partials, helpers, interactividad sin SPA pesada con **Hotwire** (Turbo + Stimulus) y soporte multi-idioma con **I18n**. |

---

[⬅️ Sección 01: Ruby Core](../01-ruby-core/README.md) · [🏠 Índice General](../README.md) · [Siguiente: 01. Ciclo HTTP y Routing ➡️](./01-ciclo-http-y-routing.md)
