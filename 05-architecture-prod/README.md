# 05. Arquitectura, Seguridad y Producción

Escribir una app Rails que funcione en `localhost` es rápido. Mantenerla limpia cuando tiene 50 modelos, segura ante ataques reales y estable con miles de usuarios concurrentes requiere **patrones sencillos, higiene de seguridad y buenas prácticas de operación**.

---

## Contenido de esta sección

| # | Guía | Qué vas a aprender |
| :---: | :--- | :--- |
| 01 | [Patrones de Diseño en Rails](./01-patrones-de-diseno.md) | Cómo evitar *Fat Models* y *Fat Controllers* usando Service Objects, Form Objects, Query Objects y Presenters/ViewComponents con criterio. |
| 02 | [Seguridad Web (OWASP) en Rails](./02-seguridad-owasp.md) | Prevenir SQL Injection, Mass Assignment, CSRF, XSS, SSRF y gestionar secretos con `credentials.yml.enc`. |
| 03 | [Concurrencia, Observabilidad y Deploys](./03-concurrencia-observabilidad-y-deploy.md) | Puma (workers/threads), `frozen_string_literal`, memoria, logs estructurados, OpenTelemetry, `/up`, *expand-and-contract* y *graceful shutdown*. |

---

[⬅️ Sección 04: Jobs, APIs y Caching](../04-background-and-apis/README.md) · [🏠 Índice General](../README.md) · [Siguiente: 01. Patrones de Diseño ➡️](./01-patrones-de-diseno.md)
