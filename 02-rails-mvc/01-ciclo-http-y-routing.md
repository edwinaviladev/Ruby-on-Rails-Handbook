# 01. Ciclo de Vida HTTP y Routing

## Concepto
Cada vez que un usuario abre una URL o envía un formulario en Rails, la petición atraviesa una tubería muy ordenada: **Rack/Middleware → Router (`routes.rb`) → Controller → Model/Service → View/Serializer → Response**. Entender este recorrido te permite saber exactamente en qué archivo investigar cualquier bug.

---

## 1. El viaje de una petición HTTP en Rails

```mermaid
flowchart LR
  Browser["Navegador / Cliente"] --> Puma["Servidor Web (Puma)"]
  Puma --> Rack["Middleware / Rack<br/>(SSL, Cookies, Session, Logs)"]
  Rack --> Router["Router (config/routes.rb)"]
  Router --> Controller["Controller (app/controllers)"]
  Controller --> Model["Model / Service<br/>(Reglas + DB)"]
  Model --> Controller
  Controller --> View["View / Serializer<br/>(ERB / Turbo / JSON)"]
  View --> Browser
```

1. **Puma** recibe la conexión HTTP.
2. **Rack Middleware** procesa capas transversales (cookies, sesión, CORS, compresión, logs).
3. **Router (`config/routes.rb`)** lee el verbo HTTP (`GET`, `POST`, `PATCH`, `DELETE`) + la ruta (`/articles/42`) y decide qué `Controller#acción` atiende la petición.
4. **Controller** lee `params`, valida permisos, llama al **Model** o **Service**, y elige qué **View** o código HTTP devolver.
5. **View / Serializer** genera el HTML o JSON final y lo devuelve al navegador.

---

## 2. Routing RESTful con `resources`

Una sola línea en `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  resources :articles
end
```

Genera automáticamente las **7 rutas REST estándar**:

| Verbo HTTP | Ruta | `Controller#acción` | Helper de ruta | Para qué sirve |
| :--- | :--- | :--- | :--- | :--- |
| `GET` | `/articles` | `articles#index` | `articles_path` | Listar todos |
| `GET` | `/articles/new` | `articles#new` | `new_article_path` | Mostrar formulario de creación |
| `POST` | `/articles` | `articles#create` | `articles_path` | Guardar nuevo registro |
| `GET` | `/articles/:id` | `articles#show` | `article_path(a)` | Ver un registro |
| `GET` | `/articles/:id/edit` | `articles#edit` | `edit_article_path(a)` | Mostrar formulario de edición |
| `PATCH/PUT` | `/articles/:id` | `articles#update` | `article_path(a)` | Actualizar registro |
| `DELETE` | `/articles/:id` | `articles#destroy` | `article_path(a)` | Eliminar registro |

> **Buena práctica:** si no necesitas las 7 acciones, limítalas siempre con `only:` (ejemplo: `resources :articles, only: %i[index show create]`).

---

## 3. Herramientas clave en `config/routes.rb`

```ruby
Rails.application.routes.draw do
  root "articles#index"

  # 1. member vs collection
  resources :articles do
    member do
      # Actúa sobre UN artículo específico: POST /articles/:id/publish
      post :publish
    end

    collection do
      # Actúa sobre la colección completa: GET /articles/archived
      get :archived
    end
  end

  # 2. Shallow nesting (evita URLs monstruosas como /orgs/1/projects/2/tasks/3/comments/4)
  resources :articles do
    resources :comments, shallow: true
    # Crea:
    #   POST /articles/:article_id/comments   (necesita el padre)
    #   GET  /comments/:id                    (ya tiene ID propio, no necesita /articles/:id)
    #   DELETE /comments/:id
  end

  # 3. namespace (agrupa URL + módulo Ruby: Admin::UsersController en /admin/users)
  namespace :admin do
    resources :users, only: %i[index show update]
  end

  # 4. constraints (restringir formato de parámetros o subdominios)
  resources :invoices, constraints: { id: /\d+/ }
end
```

### ¿Cómo inspeccionar tus rutas en la terminal?

```bash
bin/rails routes                  # Todas las rutas
bin/rails routes -c articles      # Solo las del controlador articles
bin/rails routes -g publish       # Buscar rutas que contengan "publish"
```

---

## Síntoma → Causa → Solución

### 1. `ActionController::RoutingError: No route matches [GET] "/articles/archived"`
- **Síntoma:** Agregaste una ruta custom `/articles/archived`, pero Rails intenta buscar un artículo con `id = "archived"` y lanza `RecordNotFound` o `RoutingError`.
- **Causa:** En `routes.rb` las rutas se evalúan **de arriba hacia abajo**. Si definiste `get "/articles/archived"` *debajo* de `resources :articles`, `GET /articles/:id` capturó `"archived"` como si fuera un `:id`.
- **Solución:** Declárala dentro de un bloque `collection` dentro de `resources :articles`, o colócala **antes** de `resources :articles`.

### 2. URLs demasiado anidadas y difíciles de mantener
- **Síntoma:** Helpers como `edit_company_project_task_comment_path(@company, @project, @task, @comment)`.
- **Causa:** Anidar `resources` a 3 o 4 niveles de profundidad.
- **Solución:** Regla de Rails: **nunca anides más de 1 nivel**, y usa `shallow: true` para acciones que ya tienen su propio `:id` (`show`, `edit`, `update`, `destroy`).

---

[⬅️ Índice Sección 02](./README.md) · [🏠 Índice General](../README.md) · [Siguiente: 02. Controllers y Strong Parameters ➡️](./02-controllers-y-strong-params.md)
