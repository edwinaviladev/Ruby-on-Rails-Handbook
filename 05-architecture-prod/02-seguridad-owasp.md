# 02. Seguridad Web (OWASP) en Rails

## Concepto
Rails trae defensas muy fuertes activadas por defecto (contra XSS, CSRF y SQL Injection), **pero es fácil desactivarlas por accidente** si interpolas strings en SQL, usas `.html_safe` sin cuidado o confías en URLs que envía el usuario. Aquí tienes los riesgos más críticos del OWASP Top 10 y cómo evitarlos en Rails.

---

## 1. SQL Injection (Inyección SQL)

**Nunca** interpoles variables de usuario (`#{params[...]}`) directamente dentro de un string SQL.

```ruby
# ❌ VULNERABLE: un atacante puede enviar "' OR '1'='1"
User.where("email = '#{params[:email]}'")

# ✅ SEGURO: usa hashes o placeholders parametrizados (? o :clave)
User.where(email: params[:email])
User.where("email = ?", params[:email])
User.where("created_at >= :date", date: params[:since])

# ⚠️ OJO con `order`: los placeholders no sirven para nombres de columnas.
# Usa SIEMPRE una lista blanca (allowlist):
ALLOWED_SORTS = %w[created_at title].freeze
sort_col = ALLOWED_SORTS.include?(params[:sort]) ? params[:sort] : "created_at"
Article.order(sort_col => :desc)
```

---

## 2. Mass Assignment (Asignación masiva)

- **Riesgo:** El usuario añade `role=admin` en el cuerpo de una petición `PATCH /profile`.
- **Defensa:** Usa siempre **Strong Parameters** (`params.expect(...)` o `params.require(...).permit(...)`) y **jamás** hagas `params.permit!`.

---

## 3. CSRF (Cross-Site Request Forgery)

- **Riesgo:** Otra página maliciosa engaña al navegador del usuario logueado para que envíe un `POST` oculto a tu aplicación (ej. cambiar su email o transferir fondos).
- **Defensa en Rails:** Activada por defecto en `ApplicationController` mediante el token `authenticity_token` en cada formulario y header `X-CSRF-Token`.
- **Regla de oro:** **No** pongas `skip_before_action :verify_authenticity_token` en endpoints que usen autenticación por cookie de sesión. Solo omítelo en endpoints stateless autenticados explícitamente por `Authorization: Bearer <token>` o webhooks verificados con firma criptográfica (HMAC).

---

## 4. XSS (Cross-Site Scripting)

- **Riesgo:** Un atacante guarda `<script>alert('hack')</script>` en su biografía y se ejecuta en el navegador de otros usuarios.
- **Defensa en Rails:** ERB escapa automáticamente todo lo que imprimes con `<%= ... %>`.
- **Trampa mortal:** Llamar `.html_safe` o `raw(...)` sobre texto ingresado por usuarios. Si necesitas permitir HTML limitado (negritas, enlaces), usa `sanitize(contenido, tags: %w[p b i a])`.

---

## 5. SSRF (Server-Side Request Forgery)

- **Riesgo:** Tu app acepta una URL del usuario (por ejemplo, *"importar avatar desde URL"* o *"configurar webhook"*) y el atacante pasa `http://169.254.169.254/latest/meta-data/` (metadatos internos de AWS/GCP) o `http://127.0.0.1:6379` (Redis interno).
- **Defensa:**
  1. Permite solo esquemas `https://` (y `http://` si aplica).
  2. Resuelve el DNS y **bloquea IPs privadas/internas** (`127.0.0.0/8`, `10.0.0.0/8`, `169.254.0.0/16`, `172.16.0.0/12`, `192.168.0.0/16`, `::1`).
  3. Valida redirecciones (un dominio público podría redirigir a `169.254.169.254`) y define timeouts cortos. Gemas como `ssrf_filter` simplifican esto en Ruby.

---

## 6. Secretos y `credentials.yml.enc`

**Regla absoluta:** Nunca subas llaves de API, contraseñas de DB ni `config/master.key` a Git.

Rails incluye gestión cifrada de secretos:
- `config/credentials.yml.enc` → archivo **cifrado** que SÍ se sube a Git.
- `config/master.key` → llave maestra para descifrarlo (**en `.gitignore`**, jamás en Git). En producción se inyecta como variable de entorno `RAILS_MASTER_KEY`.

```bash
# Editar secretos de forma segura (descifra temporalmente y vuelve a cifrar al cerrar)
EDITOR="code --wait" bin/rails credentials:edit
```

```ruby
# Leer un secreto en Ruby:
Rails.application.credentials.dig(:stripe, :secret_key)
```

---

## Síntoma → Causa → Solución

### 1. Brakeman reporta una advertencia de *SQL Injection* o *Mass Assignment*
- **Síntoma:** `bundle exec brakeman` falla en CI señalando un controller o modelo.
- **Causa:** Concatenaste parámetros en un `where`/`order`, usaste `permit!`, o pasaste input directo a `redirect_to` (*Open Redirect*).
- **Solución:** Reemplaza por placeholders (`where("col = ?", val)`), listas blancas (*allowlists*) y `allow_other_host: false` en redirecciones (default en Rails 7+).

### 2. Se filtró una API key en un commit antiguo de Git
- **Síntoma:** Subiste por error `.env` o `master.key` al repositorio.
- **Causa:** Faltó ignorarlo en `.gitignore` o no se usó `credentials.yml.enc`.
- **Solución:** **Rota/revoca la llave inmediatamente** en el proveedor (borrarla en un nuevo commit NO sirve porque sigue en el historial de Git). Luego limpia el historial si aplica y guárdala en `credentials.yml.enc` o variables de entorno.

---

[⬅️ 01. Patrones de Diseño](./01-patrones-de-diseno.md) · [🏠 Índice General](../README.md) · [Siguiente: 03. Concurrencia, Observabilidad y Deploys ➡️](./03-concurrencia-observabilidad-y-deploy.md)
