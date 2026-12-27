# Snippets Ejecutables

Aquí tienes scripts pequeños, comentados y **100% ejecutables sin dependencias externas** (solo necesitas Ruby instalado) para experimentar en vivo con los conceptos de la guía.

## Cómo ejecutarlos

Desde la raíz del repositorio:

```bash
ruby snippets/00_sintaxis_basica.rb
ruby snippets/01_bloques_procs_lambdas.rb
ruby snippets/02_mixins_y_ancestors.rb
ruby snippets/03_service_object_pattern.rb
```

## Índice de snippets

| Archivo | Tema que demuestra | Sección relacionada |
| :--- | :--- | :--- |
| [`00_sintaxis_basica.rb`](./00_sintaxis_basica.rb) | Tipos, *truthiness*, `\|\|=`, `&. `, `case`, métodos y *keyword arguments* | [00. Ruby desde Cero](../00-ruby-basics/) |
| [`01_bloques_procs_lambdas.rb`](./01_bloques_procs_lambdas.rb) | `Enumerable`, `yield`, `Proc` vs `Lambda`, `PriceFormatter` y `begin/rescue` | [01. Ruby Core](../01-ruby-core/) |
| [`02_mixins_y_ancestors.rb`](./02_mixins_y_ancestors.rb) | Diferencia práctica entre `include`, `extend`, `prepend` y `ancestors` | [01. Ruby Core](../01-ruby-core/03-oop-mixins-y-modismos.md) |
| [`03_service_object_pattern.rb`](./03_service_object_pattern.rb) | Patrón Service Object con `Data.define`, guard clauses e idempotencia simulada | [05. Arquitectura](../05-architecture-prod/01-patrones-de-diseno.md) |

---

[⬅️ Sección 06: Testing y Calidad](../06-testing-and-quality/README.md) · [🏠 Índice General](../README.md)
