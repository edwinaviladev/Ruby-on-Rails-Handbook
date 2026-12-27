# 01. Autenticación y Autorización

## Concepto
Aunque suenan parecido, son dos responsabilidades totalmente distintas:
- **Autenticación (*AuthN*):** ¿**Quién** eres? (Login con email/contraseña, OAuth, token API). Si falla → `401 Unauthorized`.
- **Autorización (*AuthZ*):** ¿**Qué** tienes permiso de hacer? (¿Puede este usuario editar *este* artículo o borrar a otro usuario?). Si falla → `403 Forbidden`.

---

## 1. Autenticación: Sesiones vs Tokens

| Mecanismo | Cómo funciona | Ideal para |
| :--- | :--- | :--- |
| **Cookies de sesión firmadas/cifradas (`HttpOnly`, `Secure`, `SameSite`)** | El navegador envía la cookie automáticamente en cada request. | Apps web Rails + Hotwire y SPAs en el mismo dominio |
| **Bearer Token / API Keys** | El cliente envía `Authorization: Bearer <token>` en el header. | Apps móviles (iOS/Android), CLIs, integraciones servidor-a-servidor |

### Opciones modernas en Rails
1. **Generador nativo de Rails 8:** `bin/rails generate authentication` crea un flujo limpio con `has_secure_password` (bcrypt), modelo `Session`, cookies firmadas y reseteo de contraseña, 100% tuyo para leer y modificar.
2. **Devise:** gema madura todo-en-uno si necesitas confirmación de correo, bloqueo de cuenta y OAuth con muy poca configuración inicial.

> **Nunca guardes contraseñas en texto plano ni con MD5/SHA256.** Usa `has_secure_password` (bcrypt) o Argon2. Y si generas API tokens propios, guarda el **hash (digest)** del token en la base de datos, no el token plano.

---

## 2. Autorización explícita con Pundit o ActionPolicy

El error más común en apps jóvenes es validar permisos con `if current_user.admin? || @article.user_id == current_user.id` desperdigado por controllers y vistas. Rápidamente alguien olvida una validación en un endpoint y aparece una vulnerabilidad **IDOR** (un usuario accede a recursos ajenos cambiando el `:id` en la URL).

La solución es centralizar las reglas en **clases Policy** (una clase Ruby simple por recurso).

### Ejemplo con **Pundit**

```ruby
# app/policies/article_policy.rb
class ArticlePolicy < ApplicationPolicy
  def show?
    record.published? || owner_or_admin?
  end

  def update?
    owner_or_admin?
  end

  def destroy?
    user.admin?
  end

  # Scope: controla QUÉ registros puede listar el usuario en index
  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.admin?
        scope.all
      else
        scope.where(published: true).or(scope.where(user: user))
      end
    end
  end

  private

  def owner_or_admin?
    user.admin? || record.user_id == user.id
  end
end
```

Uso limpio en el controller:

```ruby
class ArticlesController < ApplicationController
  include Pundit::Authorization
  after_action :verify_authorized, except: :index
  after_action :verify_policy_scoped, only: :index

  def index
    @articles = policy_scope(Article)
  end

  def update
    @article = Article.find(params[:id])
    authorize @article # Lanza Pundit::NotAuthorizedError si devuelve false

    if @article.update(article_params)
      redirect_to @article
    else
      render :edit, status: :unprocessable_entity
    end
  end
end
```

### ¿Y **ActionPolicy**?
Sigue la misma filosofía de clases Policy explícitas, añadiendo caché de reglas por request, razones detalladas de rechazo (muy útil en APIs) y gran rendimiento. Tanto Pundit como ActionPolicy son excelentes opciones estándar en Rails.

---

## Síntoma → Causa → Solución

### 1. Un usuario normal puede ver o borrar facturas de otro cambiando el ID (`/invoices/99`)
- **Síntoma:** Vulnerabilidad IDOR (*Insecure Direct Object Reference*).
- **Causa:** El controller buscó `Invoice.find(params[:id])` sin verificar que pertenezca a `current_user` ni pasar por una Policy.
- **Solución:** Usa `authorize @invoice` (con `after_action :verify_authorized`) y/o acota la búsqueda con `current_user.invoices.find(params[:id])`.

### 2. La app devuelve `500 Internal Server Error` cuando falla una autorización
- **Síntoma:** Un usuario sin permisos ve una página de error 500 en vez de un mensaje amigable o `403`.
- **Causa:** No se rescató `Pundit::NotAuthorizedError` (o `ActionPolicy::Unauthorized`) en `ApplicationController`.
- **Solución:** Agrega `rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized` en `ApplicationController` respondiendo con `403 Forbidden` (API) o redirección con alerta (HTML).

---

[⬅️ Índice Sección 04](./README.md) · [🏠 Índice General](../README.md) · [Siguiente: 02. Background Jobs, Mailers y Storage ➡️](./02-jobs-mailers-y-storage.md)
