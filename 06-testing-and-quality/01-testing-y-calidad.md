# 01. Pirámide de Testing, Minitest/RSpec y Herramientas de Calidad

## Concepto
No todos los tests cuestan lo mismo en velocidad ni en mantenimiento. La **pirámide de testing** te ayuda a equilibrar **muchos tests rápidos y enfocados** en la base con **pocos tests de navegador completos** en la cima, apoyados por análisis automático de estilo y seguridad en cada commit.

---

## 1. La Pirámide de Testing en Rails

```text
          /\
         /  \        System Tests (pocos, lentos, navegador real)
        /----\       → Flujos críticos end-to-end: login, checkout, Hotwire/JS
       /      \
      /--------\     Request / Integration Tests (medios, muy valiosos)
     /          \    → Prueban routing + controller + auth + DB + respuesta HTTP/JSON
    /------------\
   /              \  Unit / Model / Service Tests (muchos, ultrarrápidos)
  /________________\ → Reglas de negocio, validaciones, políticas, POROs
```

| Nivel | Qué prueba | Velocidad | Cuántos tener |
| :--- | :--- | :---: | :--- |
| **Unit / Model / Service** | Reglas de negocio, cálculos, validaciones, Policies, Queries | Muy rápida (ms) | **La mayoría** |
| **Request / Integration** | Petición HTTP real (`get`, `post`, `patch`), status codes, auth, JSON/HTML | Rápida | **Bastantes** (todos tus endpoints clave) |
| **System Tests** | Flujo completo en navegador real (Playwright / Capybara + Chrome headless) | Lenta (segundos) | **Solo los flujos críticos** (registro, pago, JS complejo) |

---

## 2. Minitest vs RSpec (lado a lado)

- **Minitest:** Viene instalado por defecto en Rails. Es Ruby puro, súper rápido y con mínima curva de aprendizaje.
- **RSpec:** Es el estándar más popular en empresas Rails. Ofrece un DSL muy expresivo (`describe`, `context`, `it`, `expect`).

El mismo test escrito en ambos para que compares:

### En Minitest (`test/models/price_formatter_test.rb`)

```ruby
require "test_helper"

class PriceFormatterTest < ActiveSupport::TestCase
  test "formatea centavos con la moneda indicada" do
    formatter = PriceFormatter.new(currency: "USD")
    assert_equal "19.99 USD", formatter.call(1999)
  end

  test "devuelve N/A cuando recibe nil" do
    assert_equal "N/A", PriceFormatter.new.call(nil)
  end
end
```

### En RSpec (`spec/models/price_formatter_spec.rb`)

```ruby
require "rails_helper"

RSpec.describe PriceFormatter do
  describe "#call" do
    it "formatea centavos con la moneda indicada" do
      formatter = described_class.new(currency: "USD")
      expect(formatter.call(1999)).to eq("19.99 USD")
    end

    context "cuando recibe nil" do
      it "devuelve N/A" do
        expect(described_class.new.call(nil)).to eq("N/A")
      end
    end
  end
end
```

---

## 3. FactoryBot sin ralentizar tu suite

**FactoryBot** crea datos de prueba legibles en lugar de fixtures rígidos, pero un mal uso puede hacer que tus tests tarden minutos en vez de segundos.

| Estrategia | ¿Toca la base de datos? | Cuándo usarla |
| :--- | :---: | :--- |
| `build_stubbed(:user)` | **No** (simula un registro ya guardado con `id`) | Tests unitarios, Policies, Presenters — **la más rápida** |
| `build(:user)` | **No** (instancia en memoria sin guardar) | Tests de validaciones (`expect(user).not_to be_valid`) |
| `create(:user)` | **Sí** (`INSERT` real en DB + asociaciones) | Solo cuando realmente pruebas consultas SQL o Request specs |

```ruby
# spec/factories/articles.rb
FactoryBot.define do
  factory :article do
    association :user
    title { "Guía práctica de Rails" }
    body  { "Contenido de ejemplo..." }

    trait :published do
      published_at { 1.day.ago }
    end
  end
end

# Uso limpio con traits:
article = build_stubbed(:article, :published)
```

> **Consejo:** Evita crear 5 asociaciones por defecto dentro de una factory si no son obligatorias; usa **traits** (`:with_comments`, `:published`) solo en los tests que las necesiten.

---

## 4. Herramientas esenciales de calidad y seguridad (CI)

Agrega estos tres comandos a tu pipeline de Integración Continua (GitHub Actions) para detectar problemas antes de cada merge:

```bash
# 1. Estilo, legibilidad y bugs sutiles en Ruby/Rails (Rails 8 incluye rubocop-rails-omakase)
bundle exec rubocop
bundle exec rubocop -a            # Autocorrige problemas seguros de formato

# 2. Análisis estático de seguridad (detecta SQLi, XSS, Mass Assignment, etc.)
bundle exec brakeman --no-pager

# 3. Auditoría de vulnerabilidades (CVEs) en tus gemas del Gemfile.lock
bundle exec bundler-audit check --update
```

### Checklist rápido antes de abrir un Pull Request

- [ ] Los tests nuevos y existentes pasan (`bin/rails test` o `bundle exec rspec`).
- [ ] `bundle exec rubocop` pasa sin ofensas.
- [ ] `bundle exec brakeman` no reporta nuevas alertas de seguridad.
- [ ] `bundle exec bundler-audit` está limpio.
- [ ] Si hay migraciones, revisaste `bin/rails db:migrate:status` y que sean seguras para producción.

---

## Síntoma → Causa → Solución

### 1. Los tests pasan a veces y fallan otras veces (*flaky tests*)
- **Síntoma:** Un test pasa en tu máquina pero falla aleatoriamente en CI.
- **Causa:** Dependencia del reloj real (`Time.current`), del orden de ejecución en DB (`ORDER BY` faltante) o de una API externa sin mockear.
- **Solución:** Congela el tiempo con `travel_to Time.zone.local(2026, 1, 1)` (helper nativo de Rails), no asumas orden sin `.order(...)`, y bloquea peticiones HTTP reales en tests usando **WebMock / VCR**.

### 2. La suite de tests tarda 15 minutos en correr
- **Síntoma:** Nadie quiere correr los tests en local porque son lentísimos.
- **Causa:** Abuso de `create(...)` en tests unitarios que podrían usar `build_stubbed`, demasiados System Tests para probar simples validaciones, y ejecución en un solo núcleo.
- **Solución:** Cambia `create` por `build`/`build_stubbed` donde no haga falta DB, mueve validaciones a tests unitarios/request y paraleliza tests (`parallelize(workers: :number_of_processors)` en Minitest o `parallel_tests` en RSpec).

---

[⬅️ Índice Sección 06](./README.md) · [🏠 Índice General](../README.md) · [Siguiente: Snippets Ejecutables ➡️](../snippets/README.md)
