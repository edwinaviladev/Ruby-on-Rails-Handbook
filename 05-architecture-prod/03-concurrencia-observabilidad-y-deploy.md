# 03. Concurrencia (Puma), Memoria, Observabilidad y Deploys

## Concepto
Correr Rails en producción consiste en tres pilares: **configurar bien Puma y la memoria** para aprovechar tus CPUs sin quedarte sin RAM, **ver qué está pasando en tiempo real** (observabilidad) y **desplegar sin tirar la app ni romper usuarios conectados** (*zero-downtime*).

---

## 1. Concurrencia y Memoria

### Puma: Workers vs Threads (explicado simple)
**Puma** es el servidor web por defecto de Rails y tiene dos niveles de concurrencia:
- **Workers (procesos OS):** copias independientes de tu app. Aprovechan múltiples núcleos de CPU en paralelo, pero cada worker consume su propia RAM (ej. 150–300 MB).
- **Threads (hilos dentro de cada worker):** comparten memoria y atienden otras peticiones mientras un hilo espera I/O (base de datos, Redis, APIs externas).

```ruby
# config/puma.rb (ejemplo orientativo)
# En Rails 8 el default son 3 threads para evitar contención excesiva de CPU/GVL
threads_count = ENV.fetch("RAILS_MAX_THREADS", 3)
threads threads_count, threads_count

# Workers ≈ número de vCPUs disponibles (si tienes suficiente RAM)
workers ENV.fetch("WEB_CONCURRENCY", 2)
preload_app!
```

> **¡Regla vital de `database.yml`!** El `pool` de conexiones a la base de datos debe ser **al menos igual a `RAILS_MAX_THREADS`** (`pool: <%= ENV.fetch("RAILS_MAX_THREADS") { 5 } %>`), de lo contrario los threads fallarán con `ActiveRecord::ConnectionTimeoutError`.

### `# frozen_string_literal: true` y salud de memoria
En Ruby, cada vez que se evalúa un literal `"hola"` en un bucle, por defecto crea un nuevo objeto `String` en memoria (que luego el *Garbage Collector* tiene que limpiar).

Poner el comentario mágico en la primera línea de cada archivo `.rb`:

```ruby
# frozen_string_literal: true
```

Hace que todos los strings literales de ese archivo sean inmutables y reutilizados — reduciendo asignaciones de memoria y trabajo del GC.

**Causas típicas de fugas / bloat de memoria en Rails:**
- Cargar tablas enormes sin `find_each` o sin paginar.
- Guardar datos por petición en variables de clase (`@@cache`) o constantes mutables que crecen sin límite.
- Usar **jemalloc** (`LD_PRELOAD`) en contenedores Linux suele reducir el consumo de RAM de Ruby entre un 20% y 40%.

---

## 2. Observabilidad (No vueles a ciegas en producción)

La observabilidad responde *"¿qué está pasando ahora mismo y por qué?"* con 4 piezas:

1. **Logs estructurados (JSON):** En producción los logs de múltiples líneas de Rails son difíciles de filtrar. Con gemas como **`lograge`** (o `Rails.event` / structured logging) cada petición genera **1 sola línea JSON** con `method`, `path`, `status`, `duration`, `db`, `view`, `request_id` y `user_id`.
2. **Instrumentación nativa (`ActiveSupport::Notifications`):** Rails emite eventos internos para casi todo (queries SQL, vistas, jobs, caché) y puedes suscribirte o emitir los tuyos:

```ruby
ActiveSupport::Notifications.instrument("checkout.completed", order_id: order.id) do
  # lógica medida automáticamente con duración
end
```

3. **Métricas y Tracing distribuido (OpenTelemetry):** Te permite ver desglosado en milisegundos cuánto tiempo pasó una petición en Ruby vs PostgreSQL vs Redis vs Stripe (enviado a Datadog, Grafana Tempo, Honeycomb, New Relic, etc.).
4. **Error Tracking (Sentry / Honeybadger / Bugsnag):** Captura excepciones con stacktrace, parámetros filtrados y usuario afectado, avisándote en Slack antes de que escriba un cliente.

---

## 3. Operación y Deploys sin Downtime

### A) Health Check (`/up`)
Rails 7.1+ incluye automáticamente el endpoint `GET /up` (`rails/health#show`). Devuelve `200 OK` verde si la app arrancó sin errores — perfecto para tu load balancer, Kubernetes o Kamal.

### B) Migraciones *Expand-and-Contract* (Zero-Downtime)
Durante un deploy continuo (*rolling deploy*), durante unos minutos conviven servidores con el **código viejo** y servidores con el **código nuevo** usando la **misma base de datos**.

Para cambiar o borrar una columna sin tirar la app, divide el cambio en fases (*Expand → Migrate → Contract*):

```mermaid
flowchart LR
  P1["1. Expand<br/>Agregar columna nueva<br/>(nullable) y escribir en ambas"] --> P2["2. Backfill<br/>Copiar datos viejos<br/>en segundo plano"]
  P2 --> P3["3. Switch<br/>Leer de la nueva<br/>e ignorar la vieja<br/>(ignored_columns)"]
  P3 --> P4["4. Contract<br/>Borrar columna vieja<br/>en deploy posterior"]
```

### C) *Graceful Shutdown* (Apagado ordenado)
Cuando despliegas una nueva versión, el orquestador envía `SIGTERM` al proceso Puma viejo. Puma deja de aceptar conexiones nuevas, **termina de responder las peticiones que ya estaban en vuelo** (dales 15–30 segundos de margen antes de `SIGKILL`) y cierra limpiamente las conexiones a la base de datos. Lo mismo aplica a workers de ActiveJob para no cortar un job a la mitad.

---

## Síntoma → Causa → Solución

### 1. En picos de tráfico aparece `ActiveRecord::ConnectionTimeoutError`
- **Síntoma:** Las peticiones fallan diciendo *"could not obtain a connection from the pool within 5.000 seconds"*.
- **Causa:** Tienes más threads concurrentes (`RAILS_MAX_THREADS`) o threads manuales que el tamaño de `pool:` en `config/database.yml`, o hay transacciones abiertas demasiado tiempo esperando APIs externas.
- **Solución:** Alinea `pool >= RAILS_MAX_THREADS` (en Puma y en workers de Sidekiq/Solid Queue) y saca las llamadas HTTP externas fuera de bloques `transaction`.

### 2. Errores `PG::UndefinedColumn` justo durante un deploy
- **Síntoma:** Durante 1-2 minutos tras desplegar, fallan peticiones diciendo que una columna no existe.
- **Causa:** Borraste o renombraste una columna en la misma migración del deploy mientras los servidores viejos aún tenían en caché el esquema anterior.
- **Solución:** Aplica *Expand-and-Contract*: añade `self.ignored_columns += ["columna_vieja"]` en el modelo en el deploy 1, y ejecuta `remove_column` recién en el deploy 2.

---

[⬅️ 02. Seguridad Web (OWASP)](./02-seguridad-owasp.md) · [🏠 Índice General](../README.md) · [Siguiente: Sección 06 — Testing y Calidad ➡️](../06-testing-and-quality/README.md)
