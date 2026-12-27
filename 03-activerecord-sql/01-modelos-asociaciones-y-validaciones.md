# 01. Modelos, Asociaciones y Validaciones vs Constraints

## Concepto
Un buen modelado en ActiveRecord define con claridad cómo se relacionan tus tablas (asociaciones), qué pasa cuando borras un registro padre (`dependent:`) y protege la integridad de tus datos **en dos capas**: validaciones amigables en Ruby para el usuario y restricciones reales (`NOT NULL`, `UNIQUE`, `FOREIGN KEY`) en la base de datos.

---

## 1. Asociaciones esenciales

Regla mental rápida: **la tabla que tiene la columna `*_id` (llave foránea) SIEMPRE lleva `belongs_to`.**

```ruby
class User < ApplicationRecord
  has_one :profile, dependent: :destroy
  has_many :articles, dependent: :destroy
  has_many :enrollments, dependent: :destroy
  has_many :courses, through: :enrollments   # Muchos-a-muchos con tabla intermedia rica
end

class Article < ApplicationRecord
  belongs_to :user, inverse_of: :articles    # Tabla `articles` tiene columna `user_id`
  has_many :comments, as: :commentable, dependent: :destroy
end

# Asociación polimórfica: un Comment puede pertenecer a un Article o a un Video
class Comment < ApplicationRecord
  belongs_to :commentable, polymorphic: true # Tabla `comments` tiene `commentable_id` y `commentable_type`
end
```

### `inverse_of` y `dependent:` (pequeños detalles que evitan bugs grandes)

- **`inverse_of:`** le indica a Rails que `user.articles.first.user` es exactamente el mismo objeto `user` que ya tienes en memoria, evitando una consulta extra a la DB y manteniendo sincronizados los cambios en memoria. (Rails lo infiere en casos simples, pero en nombres custom o `foreign_key:` conviene declararlo).
- **`dependent:`** define qué ocurre con los hijos al borrar el padre (¡nunca lo omitas en un `has_many` / `has_one`!):

| Opción | Qué hace al borrar el padre | Cuándo usarla |
| :--- | :--- | :--- |
| `:destroy` | Carga cada hijo y ejecuta sus callbacks y `dependent:` en cascada | Cuando los hijos tienen lógica al borrarse o archivos en ActiveStorage |
| `:delete_all` | Ejecuta un solo `DELETE FROM ... WHERE ...` en SQL (ultrarrápido, sin callbacks) | Registros simples/logs masivos sin callbacks |
| `:nullify` | Pone `parent_id = NULL` en los hijos sin borrarlos | Historial que debe conservarse aunque borres el autor |
| `:restrict_with_error` | Impide borrar el padre si tiene hijos y agrega un error al modelo | Ej. no borrar una Categoría si aún tiene Productos |

---

## 2. Integridad en dos capas: Modelo + Base de Datos

> **Regla de oro:** Las validaciones de Rails son para darle **buenos mensajes al usuario**. Los constraints de la base de datos son para garantizar que **los datos jamás se corrompan** (ni por race conditions, ni por `update_all`, ni por otro servicio).

### Capa 1: Validaciones en el Modelo (`app/models/user.rb`)

```ruby
class User < ApplicationRecord
  normalizes :email, with: ->(e) { e.strip.downcase } # Rails 7.1+

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, inclusion: { in: %w[member admin] }
end
```

### Capa 2: Constraints reales en la Migración (`db/migrate/...`)

```ruby
class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :role,  null: false, default: "member"
      t.timestamps
    end

    # Índice único real en la base de datos:
    add_index :users, :email, unique: true
  end
end
```

### ¿Por qué `validates :email, uniqueness: true` NO basta por sí solo?

Imagina que dos peticiones con `ana@ejemplo.com` llegan en el mismo milisegundo:
1. Petición A pregunta a la DB: *"¿Existe `ana@ejemplo.com`?"* → No.
2. Petición B pregunta a la DB: *"¿Existe `ana@ejemplo.com`?"* → No.
3. Ambas hacen `INSERT` → **¡Tienes dos usuarios duplicados!**

Con `add_index :users, :email, unique: true` en la DB, el segundo `INSERT` es rechazado con `ActiveRecord::RecordNotUnique` y tus datos quedan intactos.

---

## 3. Callbacks con moderación

Callbacks como `before_validation`, `after_create` o `after_commit` son útiles para normalizar datos internos, pero **evita disparar correos, cobros o llamadas HTTP dentro de `after_save`**, porque:
- Se ejecutan inesperadamente en tests, seeds o consola.
- Si fallan, pueden romper transacciones o enviar un email de algo que luego hizo `ROLLBACK`.
- Si necesitas disparar un Job tras guardar, usa siempre **`after_commit`** (nunca `after_save`), o mejor aún, coordínalo desde un **Service Object**.

---

## Síntoma → Causa → Solución

### 1. Registros duplicados pese a tener `validates :uniqueness`
- **Síntoma:** Hay dos filas con el mismo correo o código de orden en producción.
- **Causa:** Condición de carrera (*race condition*) entre dos peticiones simultáneas, o una inserción directa (`insert_all`).
- **Solución:** Agrega un índice único en la DB (`add_index :tabla, :columna, unique: true`) y rescata `ActiveRecord::RecordNotUnique` si necesitas responder con error amigable.

### 2. Error `PG::ForeignKeyViolation` al intentar borrar un registro
- **Síntoma:** `user.destroy` falla con error de llave foránea en PostgreSQL/MySQL.
- **Causa:** Existen registros hijos apuntando a `user_id` y faltó configurar `dependent:` en el `has_many`.
- **Solución:** Decide la regla de negocio y declara explícitamente `dependent: :destroy`, `:nullify` o `:restrict_with_error`.

---

[⬅️ Índice Sección 03](./README.md) · [🏠 Índice General](../README.md) · [Siguiente: 02. Consultas y Rendimiento ➡️](./02-consultas-y-rendimiento.md)
