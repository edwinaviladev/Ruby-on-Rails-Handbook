# 01. Instalación, Entorno e `irb`

## Concepto
Antes de escribir código, necesitas dos cosas: **tener Ruby instalado sin pelearte con permisos del sistema** y saber cómo **ejecutar código** tanto de forma interactiva (`irb`) como desde archivos (`.rb`). También conviene entender desde hoy qué es una **gema** y qué hace **Bundler**, porque los verás en absolutamente cualquier proyecto Ruby o Rails.

---

## 1. Cómo instalar Ruby (sin dolores de cabeza)

> **Regla de oro:** evita usar el Ruby preinstalado del sistema operativo (especialmente en macOS o Linux). Usa un gestor de versiones para poder cambiar entre proyectos sin romper nada.

| Sistema Operativo | Herramienta recomendada | Por qué |
| :--- | :--- | :--- |
| **macOS / Linux** | **`mise`** (moderno, ultrarrápido) o **`rbenv`** | Te deja tener una versión de Ruby por carpeta de proyecto. |
| **Windows** | **[RubyInstaller (with Devkit)](https://rubyinstaller.org/)** o **WSL2 + `mise`** | RubyInstaller funciona nativo en Windows; WSL2 es ideal si luego quieres una experiencia Linux idéntica a producción. |

### Verificar que todo quedó bien instalado

Abre tu terminal y corre:

```bash
ruby -v
# Ejemplo: ruby 3.4.x o ruby 4.x.x

gem -v
# Gestor de paquetes de Ruby (RubyGems)

bundle -v
# Gestor de dependencias por proyecto (Bundler)
```

---

## 2. Dos formas de ejecutar código Ruby

### A) Consola interactiva: `irb` (Interactive Ruby)

`irb` es un laboratorio en vivo. Escribes una línea, presionas Enter y ves el resultado al instante.

```bash
$ irb
irb(main):001> 2 + 2
=> 4
irb(main):002> "hola mundo".upcase
=> "HOLA MUNDO"
irb(main):003> exit
```

> **Tip:** La flecha `=>` significa *"esto fue lo que devolvió la expresión"*. Es diferente a lo que se imprime en pantalla con `puts`.

### B) Ejecutar un archivo `.rb`

Crea un archivo llamado `hola.rb`:

```ruby
# hola.rb
nombre = "Ana"
puts "¡Hola, #{nombre}! Bienvenida a Ruby."
```

Y ejecútalo desde la terminal:

```bash
ruby hola.rb
# Salida: ¡Hola, Ana! Bienvenida a Ruby.
```

---

## 3. Gemas y Bundler (explicado sin rodeos)

Si vienes de otro ecosistema, esta tabla te traduce todo en 5 segundos:

| Concepto en Ruby | Equivalente en JS / Node | Equivalente en Python |
| :--- | :--- | :--- |
| **Gem** (gema) | Paquete npm | Paquete PyPI |
| **RubyGems** (`gem`) | `npm` registry / CLI | `pip` |
| **Bundler** (`bundle`) | `npm` / `pnpm` / `yarn` | `poetry` / `uv` |
| **`Gemfile`** | `package.json` | `pyproject.toml` |
| **`Gemfile.lock`** | `package-lock.json` | `poetry.lock` / `uv.lock` |

### ¿Cómo se ve un `Gemfile`?

```ruby
# Gemfile
source "https://rubygems.org"

gem "httparty", "~> 0.22"   # Cliente HTTP sencillo
gem "pry"                   # Consola de depuración avanzada

group :development, :test do
  gem "rspec"               # Framework de pruebas
  gem "rubocop"             # Linter / estilo de código
end
```

### Flujo básico con Bundler

```bash
bundle init                  # Crea un Gemfile vacío en tu carpeta
bundle add httparty          # Agrega una gema al Gemfile y la instala
bundle install               # Instala todas las gemas exactas del proyecto
bundle exec rspec            # Ejecuta un comando usando las versiones del Gemfile.lock
```

> **¿Por qué usar `bundle exec`?**
> Porque puedes tener dos versiones de una misma gema instaladas en tu máquina (ej. `rspec 3.12` y `3.13`). `bundle exec` garantiza que ejecutes exactamente la versión que pide el `Gemfile.lock` de ese proyecto.

---

## 4. Estructura mínima de un proyecto Ruby

```text
mi-proyecto/
├── Gemfile           # Lista de gemas que necesitas
├── Gemfile.lock      # Versiones exactas fijadas (siempre se sube a Git en apps)
├── lib/              # Tu código fuente (.rb)
│   └── calculadora.rb
└── spec/             # Tus pruebas automatizadas
    └── calculadora_spec.rb
```

---

## Síntoma → Causa → Solución

### 1. Error `Permission denied` al instalar una gema
- **Síntoma:** `gem install rails` falla pidiendo `sudo` o diciendo que no tienes permisos en `/Library/Ruby/...` o `/usr/lib/ruby/...`.
- **Causa:** Estás intentando modificar el Ruby del sistema operativo en lugar de un Ruby gestionado en tu usuario.
- **Solución:** Instala Ruby con `mise` o `rbenv` (macOS/Linux) o RubyInstaller (Windows) y asegúrate de que `which ruby` (o `where.exe ruby`) apunte a tu carpeta de usuario, nunca a `/usr/bin/ruby`.

### 2. `Could not find gem ...` o conflicto de versiones al correr un comando
- **Síntoma:** `You have already activated X 2.0, but your Gemfile requires X 1.9`.
- **Causa:** Ejecutaste `rspec` o `rubocop` directo en vez de usar el entorno del proyecto.
- **Solución:** Antepón `bundle exec` al comando (ejemplo: `bundle exec rubocop`) o usa los binstubs en Rails (`bin/rails`).

---

[⬅️ Índice Sección 00](./README.md) · [🏠 Índice General](../README.md) · [Siguiente: 02. Sintaxis y variables ➡️](./02-sintaxis-y-variables.md)
