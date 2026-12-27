# 03. Migraciones Seguras, Transacciones y Locks

## Concepto
Cambiar una tabla con 100 filas en desarrollo toma 2 milisegundos. Hacer el mismo cambio en una tabla con 20 millones de filas en producción puede **bloquear toda tu aplicación y tumbar el sitio**. Aquí aprendes a migrar sin downtime y a proteger operaciones críticas (como cobros o inventario) con transacciones y locks.

---

## 1. Migraciones seguras en producción

### A) Índices concurrentes (PostgreSQL)

Por defecto, `add_index` bloquea escrituras (`INSERT`/`UPDATE`/`DELETE`) en la tabla mientras construye el índice. En tablas grandes eso detiene tu app.

```ruby
class AddIndexToOrdersStatus < ActiveRecord::Migration[8.0]
  disable_ddl_transaction! # Obligatorio para algorithm: :concurrently en Postgres

  def change
    add_index :orders, :status, algorithm: :concurrently
  end
end
```

### B) Cambios reversibles (`change` vs `up` / `down`)

- Rails sabe revertir automáticamente `create_table`, `add_column`, `add_index`, `rename_column`.
- Si cambias un tipo de columna (`change_column`) o ejecutas SQL manual (`execute`), Rails **no sabe cómo deshacerlo**. Define `up` y `down` explícitamente:

```ruby
class ChangePriceToBigint < ActiveRecord::Migration[8.0]
  def up
    change_column :orders, :total_cents, :bigint
  end

  def down
    change_column :orders, :total_cents, :integer
  end
end
```

### C) Operaciones peligrosas que debes evitar en un solo paso

| Operación peligrosa | Por qué bloquea o rompe producción | Alternativa segura |
| :--- | :--- | :--- |
| Borrar o renombrar una columna en uso | Los servidores viejos durante el deploy siguen consultándola y fallan | Patrón *Expand-and-Contract*: primero `self.ignored_columns += ["vieja"]`, despliega, y en otro deploy bórrala |
| `add_index` sin `concurrently` (Postgres) | Bloquea escrituras mientras indexa | `disable_ddl_transaction!` + `algorithm: :concurrently` |
| Backfill masivo de datos dentro de la migración | Mantiene la transacción/deploy abierto por minutos u horas | Haz el backfill en un job en segundo plano con `in_batches` |
| `change_column` a un tipo incompatible | Reescribe toda la tabla con un lock exclusivo | Crea nueva columna, sincroniza datos y cambia el código por fases |

> **Tip de oro:** Instala la gema **`strong_migrations`**. Actúa como un copiloto que te avisa en desarrollo si una migración podría bloquear producción y te muestra exactamente el código seguro a usar.

---

## 2. Transacciones (`ActiveRecord::Base.transaction`)

Una **transacción** sigue la regla del *"todo o nada"* (atomicidad): si transfieres dinero de la cuenta A a la cuenta B y algo falla en medio, se deshacen ambos cambios.

```ruby
ActiveRecord::Base.transaction do
  cuenta_origen.update!(balance: cuenta_origen.balance - monto)
  cuenta_destino.update!(balance: cuenta_destino.balance + monto)
  Transfer.create!(from: cuenta_origen, to: cuenta_destino, amount: monto)
end
```

### ¡Ojo con estas 2 reglas de las transacciones!
1. **Usa métodos con `!` (`save!`, `update!`, `create!`)** dentro de la transacción. Si usas `update` sin `!` y falla la validación, solo devuelve `false` y **NO hace rollback**.
2. **No hagas llamadas externas (APIs, correos, Stripe) dentro de una transacción**: mantienes la conexión y locks de la DB secuestrados mientras esperas internet, y si luego hay rollback el correo ya se envió.

---

## 3. Concurrencia: Lock Pesimista vs Lock Optimista

Imagina que queda **1 boleto** disponible y dos usuarios presionan "Comprar" al mismo instante. Si ambos leen `stock == 1`, ambos compran y terminas con `stock == -1` (*overselling*).

### A) Lock Pesimista (`with_lock` / `lock!`)
Bloquea la fila en la base de datos (`SELECT ... FOR UPDATE`) hasta que termine la transacción. El segundo usuario espera su turno y ve el stock actualizado.

- **Cuándo usarlo:** alta contención (cobros, inventario, saldos de billetera).

```ruby
# `with_lock` abre una transacción, recarga el registro y hace SELECT ... FOR UPDATE
product.with_lock do
  raise "Sin stock" if product.stock < 1

  product.update!(stock: product.stock - 1)
  Order.create!(user: current_user, product: product)
end
```

### B) Lock Optimista (`lock_version`)
No bloquea filas en la DB. En su lugar, agregas una columna entera `lock_version` (default `0`, `null: false`) a la tabla. Rails añade automáticamente `WHERE id = X AND lock_version = 3` al `UPDATE`. Si alguien modificó la fila mientras tú editabas el formulario, Rails lanza `ActiveRecord::StaleObjectError`.

- **Cuándo usarlo:** baja contención, formularios largos donde dos personas podrían editar el mismo artículo al mismo tiempo.

```ruby
# Migración:
# add_column :articles, :lock_version, :integer, default: 0, null: false

# Controller:
begin
  @article.update!(article_params)
rescue ActiveRecord::StaleObjectError
  flash.now[:alert] = "Otro usuario modificó este artículo mientras editabas. Recarga y revisa los cambios."
  render :edit, status: :conflict
end
```

---

## Síntoma → Causa → Solución

### 1. Dos compras simultáneas dejan el inventario en negativo (`stock = -1`)
- **Síntoma:** Con poco tráfico funciona perfecto, pero en una promoción se venden más unidades de las existentes.
- **Causa:** Condición de carrera (*read-modify-write* sin bloqueo) entre dos procesos Puma.
- **Solución:** Envuelve la verificación y descuento en `product.with_lock do ... end` (y agrega un `CHECK (stock >= 0)` en la base de datos como red de seguridad).

### 2. Una transacción no revirtió el primer cambio aunque el segundo falló
- **Síntoma:** Se descontó el saldo de `cuenta_origen`, falló la creación de `Transfer`, pero el descuento quedó guardado en DB.
- **Causa:** Usaste `Transfer.create` (sin `!`) o rescataste la excepción dentro del bloque `transaction`, por lo que ActiveRecord nunca vio un error que disparara `ROLLBACK`.
- **Solución:** Usa siempre `create!`/`update!`/`save!` dentro de transacciones y maneja el `rescue` **por fuera** del bloque `transaction`.

---

[⬅️ 02. Consultas y Rendimiento](./02-consultas-y-rendimiento.md) · [🏠 Índice General](../README.md) · [Siguiente: Sección 04 — Background Jobs y APIs ➡️](../04-background-and-apis/README.md)
