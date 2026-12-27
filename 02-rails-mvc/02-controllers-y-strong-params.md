# 02. Controllers Delgados y Strong Parameters

## Concepto
Un **Controller** debe comportarse como un buen director de orquesta: recibe la petición, filtra los parámetros seguros (*Strong Parameters*), autoriza la acción, delega la lógica real a un Modelo o Servicio y devuelve una respuesta HTTP clara. Cuando un controller tiene cientos de líneas de lógica de negocio, se vuelve difícil de probar y reutilizar.

---

## 1. Ejemplo de un Controller delgado y limpio

```ruby
class ArticlesController < ApplicationController
  before_action :authenticate_user!, except: %i[index show]
  before_action :set_article, only: %i[show edit update destroy]

  def index
    @articles = Article.published.order(created_at: :desc)
  end

  def show
  end

  def create
    @article = current_user.articles.new(article_params)

    if @article.save
      redirect_to @article, notice: "Artículo creado correctamente."
    else
      # 422 indica error de validación (clave para Turbo / APIs)
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @article.update(article_params)
      redirect_to @article, notice: "Artículo actualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @article.destroy!
    redirect_to articles_path, status: :see_other, notice: "Artículo eliminado."
  end

  private

  def set_article
    @article = Article.find(params[:id])
  end

  # Strong Parameters (ver sección siguiente)
  def article_params
    params.expect(article: %i[title body published_at])
  end
end
```

---

## 2. Strong Parameters: protege tu app de *Mass Assignment*

Si pasaras `Article.create(params[:article])` sin filtrar, un atacante podría inyectar `admin: true` o `user_id: 1` en el formulario y robar datos o escalar privilegios.

Rails exige declarar explícitamente qué campos están permitidos:

```ruby
# ✅ Rails 8+ (recomendado: más seguro y estricto con la estructura)
def article_params
  params.expect(article: [:title, :body, tag_ids: []])
end

# ✅ Rails 7 y anteriores (sigue funcionando en Rails 8)
def article_params
  params.require(:article).permit(:title, :body, tag_ids: [])
end
```

> **¿Por qué `params.expect` es mejor en Rails 8?**
> Con `params.require(:article).permit(:title)`, si alguien envía `?article=texto` en lugar de un objeto `{ article: { title: "..." } }`, lanzaba un error 500 inesperado. `params.expect` valida tanto las claves como la estructura y responde limpiamente con `400 Bad Request`.

---

## 3. `before_action` sin abusar

`before_action` ejecuta un método antes de las acciones indicadas. Es excelente para:
- Cargar el recurso (`set_article`).
- Verificar autenticación o autorización (`authenticate_user!`).

**Evita:** cadenas ocultas de 8 `before_action` heredados de múltiples clases donde nadie sabe de dónde salió `@order`. Siempre usa `only:` en vez de `except:` cuando sea posible para ser explícito.

---

## 4. Códigos HTTP claros (no todo es `200 OK`)

Usar el código HTTP correcto hace felices tanto a los clientes de tu API como a **Hotwire/Turbo**:

| Situación | Código | Cómo escribirlo en Rails |
| :--- | :---: | :--- |
| Éxito leyendo o mostrando algo | `200` | `render :index` (default) |
| Recurso creado (en API) | `201` | `render json: @article, status: :created` |
| Éxito sin cuerpo (ej. `DELETE` en API) | `204` | `head :no_content` |
| Redirección tras `DELETE` (Turbo) | `303` | `redirect_to articles_path, status: :see_other` |
| Parámetros mal formados | `400` | `head :bad_request` |
| No autenticado (sin sesión) | `401` | `head :unauthorized` |
| Autenticado pero sin permiso | `403` | `head :forbidden` |
| No encontrado | `404` | `head :not_found` |
| Error de validación en formulario/JSON | `422` | `render :new, status: :unprocessable_entity` *(o `:unprocessable_content` en Rack 3+)* |

---

## Síntoma → Causa → Solución

### 1. Un campo de tu formulario nunca se guarda en la base de datos
- **Síntoma:** `article.save` devuelve `true`, pero el campo `subtitle` queda `nil` en la DB.
- **Causa:** Olvidaste agregar `:subtitle` en `article_params` (en el log verás `Unpermitted parameter: :subtitle`).
- **Solución:** Agrégalo explícitamente en `params.expect(article: %i[title subtitle body])`.

### 2. Con Hotwire/Turbo, al fallar una validación el formulario no muestra los errores
- **Síntoma:** El servidor procesa el `POST`, falla la validación, pero la pantalla no actualiza los mensajes de error.
- **Causa:** Turbo requiere un estado `422` (o `4xx`/`5xx`) para reemplazar el cuerpo en una respuesta de formulario fallida; `render :new` sin `status:` devuelve `200 OK`.
- **Solución:** Usa `render :new, status: :unprocessable_entity`.

### 3. `AbstractController::DoubleRenderError`
- **Síntoma:** Error diciendo *"Render and/or redirect were called multiple times in this action"*.
- **Causa:** Llamaste `redirect_to` o `render` dentro de un `if` pero olvidaste `return`, así que Ruby siguió ejecutando el resto de la acción.
- **Solución:** Usa `return` inmediatamente después (`redirect_to root_path and return` o mejor: `return redirect_to root_path`).

---

[⬅️ 01. Ciclo HTTP y Routing](./01-ciclo-http-y-routing.md) · [🏠 Índice General](../README.md) · [Siguiente: 03. Vistas, Hotwire e I18n ➡️](./03-vistas-hotwire-e-i18n.md)
