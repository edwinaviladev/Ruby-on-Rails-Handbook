# 03. Vistas ERB, Hotwire e I18n

## Concepto
Rails te permite construir interfaces modernas, rápidas e interactivas enviando HTML renderizado desde el servidor sin tener que mantener un frontend SPA separado. Para lograrlo combina **ERB + Partials**, **Hotwire (Turbo + Stimulus)** e **I18n** para textos y traducciones limpias.

---

## 1. ERB, Partials y Helpers

**ERB (Embedded Ruby)** mezcla HTML con etiquetas Ruby muy simples:

| Etiqueta | Qué hace | Ejemplo |
| :--- | :--- | :--- |
| `<%= ... %>` | Evalúa Ruby e **imprime** el resultado (escapado contra XSS) | `<%= @article.title %>` |
| `<% ... %>` | Evalúa Ruby **sin imprimir** (bucles, `if`) | `<% if @articles.any? %>` |
| `<%# ... %>` | Comentario (no llega al HTML del navegador) | `<%# Pendiente refactor %>` |

### Partials: reutilizar bloques de HTML

Los partials llevan un guion bajo al principio del nombre del archivo (ej. `app/views/articles/_article.html.erb`), pero al invocarlos **no** se escribe el guion bajo.

```erb
<%# app/views/articles/index.html.erb %>
<h1>Artículos</h1>

<%# Rails renderiza automáticamente _article.html.erb por cada elemento %>
<%= render @articles %>

<%# O de forma explícita pasando variables locales (evita usar @variables dentro de partials): %>
<%= render partial: "article", locals: { article: @featured_article, highlighted: true } %>
```

> **Tip moderno (Rails 7.1+):** Puedes declarar qué variables acepta un partial en su primera línea usando *strict locals*:
> `<%# locals: (article:, highlighted: false) -%>`

### Helpers (`app/helpers/`)
Úsalos para pequeños formateos de presentación (fechas, badges de estado, monedas). **No** metas consultas SQL ni lógica de negocio en un helper.

```ruby
# app/helpers/articles_helper.rb
module ArticlesHelper
  def status_badge(article)
    css = article.published? ? "badge-green" : "badge-gray"
    tag.span(article.status.humanize, class: css)
  end
end
```

---

## 2. Hotwire (HTML-over-the-Wire) explicado en 2 minutos

**Hotwire** viene incluido por defecto en Rails y se compone de dos librerías complementarias: **Turbo** (navegación y actualizaciones del servidor sin recargar la página completa) y **Stimulus** (pequeños comportamientos en JavaScript en el navegador).

| Pieza | Qué hace | Cuándo usarla |
| :--- | :--- | :--- |
| **Turbo Drive** | Intercepta clics en enlaces y envíos de formularios con `fetch`, cambiando solo el `<body>` | Automático en toda tu app (navegación instantánea) |
| **Turbo Frames** | Encapsula una sección de la página para que enlaces/formularios dentro solo actualicen esa cajita | Edición inline, pestañas, modales, paginación local |
| **Turbo Streams** | Permite al servidor enviar instrucciones puntuales (`append`, `prepend`, `replace`, `remove`) sobre múltiples partes de la página (incluso en tiempo real con WebSockets) | Agregar un comentario a una lista y actualizar el contador sin recargar |
| **Stimulus** | Conecta clases JS pequeñas a tu HTML usando atributos `data-controller` | Copiar al portapapeles, dropdowns, contador de caracteres, tooltips |

### Ejemplo rápido de Turbo Frame (edición inline)

```erb
<%# app/views/articles/show.html.erb %>
<%= turbo_frame_tag dom_id(@article) do %>
  <h2><%= @article.title %></h2>
  <%= link_to "Editar", edit_article_path(@article) %>
<% end %>
```

Al hacer clic en "Editar", Turbo busca un `turbo_frame_tag` con el mismo `id` en la respuesta de `edit.html.erb` y reemplaza **únicamente ese bloque**.

### Ejemplo rápido de Turbo Stream (agregar comentario sin recargar)

```erb
<%# app/views/comments/create.turbo_stream.erb %>
<%= turbo_stream.prepend "comments_list", @comment %>
<%= turbo_stream.update "comments_count", @article.comments.count %>
```

### Ejemplo rápido de Stimulus (copiar al portapapeles)

```html
<div data-controller="clipboard">
  <input type="text" value="https://miapp.com/promo" data-clipboard-target="source" readonly>
  <button data-action="click->clipboard#copy">Copiar</button>
</div>
```

```javascript
// app/javascript/controllers/clipboard_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source"]

  copy() {
    navigator.clipboard.writeText(this.sourceTarget.value)
  }
}
```

---

## 3. I18n (Internacionalización)

Aunque tu app esté en un solo idioma, usar **I18n** centraliza todos los textos, errores de validación y formatos de fechas en `config/locales/`.

```yaml
# config/locales/es.yml
es:
  articles:
    index:
      title: "Últimos artículos"
      count:
        zero: "Aún no hay artículos"
        one: "1 artículo publicado"
        other: "%{count} artículos publicados"
  activerecord:
    attributes:
      article:
        title: "Título"
```

Cómo usarlo en vistas y Ruby:

```erb
<%# Lazy lookup dentro de app/views/articles/index.html.erb (el punto busca articles.index.title) %>
<h1><%= t(".title") %></h1>

<%# Pluralización automática e interpolación %>
<p><%= t(".count", count: @articles.size) %></p>

<%# Formato de fecha localizado %>
<time><%= l(@article.created_at, format: :short) %></time>
```

```ruby
# Desde Ruby (controllers, servicios, tests):
I18n.t("articles.index.title")
```

---

## Síntoma → Causa → Solución

### 1. Un enlace dentro de un `turbo_frame_tag` dice `"Content missing"`
- **Síntoma:** Haces clic en un enlace dentro de un frame y la sección desaparece mostrando *"Content missing"*.
- **Causa:** La página destino no contiene un `<turbo-frame id="...">` con el mismo ID.
- **Solución:** Incluye el mismo `turbo_frame_tag` en la vista destino, o agrega `data: { turbo_frame: "_top" }` al enlace si querías navegar a página completa.

### 2. La vista muestra `translation missing: es.articles.index.title`
- **Síntoma:** En lugar del texto aparece una etiqueta gris o el mensaje *translation missing*.
- **Causa:** La clave no existe en `config/locales/es.yml`, hay un error de indentación YAML o `I18n.default_locale` sigue en `:en`.
- **Solución:** Verifica `config.i18n.default_locale = :es` en `config/application.rb` y revisa que la jerarquía YAML coincida exactamente con la clave solicitada.

---

[⬅️ 02. Controllers y Strong Parameters](./02-controllers-y-strong-params.md) · [🏠 Índice General](../README.md) · [Siguiente: Sección 03 — ActiveRecord y SQL ➡️](../03-activerecord-sql/README.md)
