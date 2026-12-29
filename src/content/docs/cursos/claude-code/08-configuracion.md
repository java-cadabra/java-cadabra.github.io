---
title: "Configuración"
description: "Elegir en qué archivo va cada ajuste de Claude Code, saber cuál manda cuando se contradicen, probar uno sin guardarlo y orientarse en la carpeta .claude."
sidebar: {"order": 8, "label": "08 · Configuración", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Elegir en qué archivo va cada ajuste.
- Saber cuál manda cuando dos se contradicen.
- Probar un ajuste sin guardarlo.
- Averiguar por qué uno no hace efecto.
- Orientarte en la carpeta `.claude`.

</div>

## Ajustes e instrucciones

En el capítulo 6 escribiste instrucciones en `CLAUDE.md`. Los **ajustes** son otra cosa: van en archivos `settings.json` y casi todos los aplica el programa, no el modelo.

| | `CLAUDE.md` | `settings.json` |
|---|---|---|
| Quién lo cumple | Claude, si lo ve oportuno | Claude Code |
| Formato | Texto normal | JSON |
| Ejemplo | «Usa dos espacios» | No leer `.env` |

Con los ajustes se decide el modelo, los permisos, los hooks o el aspecto de la pantalla.

## Los tres archivos

Todos tienen el mismo formato. Cambia a quién afectan:

| Archivo | Para quién | ¿Va a Git? |
|---|---|:---:|
| `~/.claude/settings.json` | Tú, en todos tus proyectos | — |
| `.claude/settings.json` | El proyecto, todo el equipo | ✅ |
| `.claude/settings.local.json` | Tú, solo en este proyecto | — |

- **El tuyo**: preferencias personales, como el tema o el modelo.
- **El del proyecto**: lo que necesita cualquiera que trabaje en él, como los permisos y los hooks.
- **El local**: tus excepciones en ese proyecto. También guarda lo que aceptas con `Yes, and don't ask again`, como viste en el capítulo 3.

Ninguno existe hasta que hace falta: los crea Claude Code al guardar algo, o los escribes tú. En Windows, `~/.claude` es `%USERPROFILE%\.claude`.

<div class="aviso ojo">
<p class="aviso-titulo">Si creas el archivo local a mano, Git puede subirlo</p>

Cuando lo crea Claude Code, le dice a Git que no lo tenga en cuenta. Si lo creas tú, añade `.claude/settings.local.json` al `.gitignore`.

</div>

En una empresa puede haber un cuarto origen, los **ajustes gestionados**. Los pone la organización y no se pueden cambiar desde los tuyos.

## Cuál manda

Si el mismo ajuste está en varios sitios, gana el más cercano a lo que haces ahora:

<pre class="mermaid">flowchart LR
    U[&quot;Tuyo&quot;] --&gt; P[&quot;Proyecto&quot;]
    P --&gt; L[&quot;Local&quot;]
    L --&gt; O[&quot;Línea de órdenes&quot;]
    O --&gt; G[&quot;Organización&quot;]</pre>

*De menos a más: cada uno pisa al anterior.*

Por ejemplo, el proyecto elige un modelo y tú prefieres otro. Ponlo en tu archivo local: cambia para ti y no para el equipo.

**Las listas no se pisan: se suman.** Los permisos `allow` de los tres archivos valen a la vez. Y como `deny` gana siempre, no puedes levantar una prohibición del equipo con un `allow` en tu archivo local.

## Cambiar un ajuste

### Con el menú

`/config` enseña las opciones más habituales, con un buscador. Lo que cambies se guarda, casi siempre en `~/.claude/settings.json`, así que vale para todos tus proyectos.

### A mano

El menú no lo tiene todo. Para lo demás, abre el archivo en tu editor:

```json
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "language": "spanish",
  "cleanupPeriodDays": 60,
  "permissions": {
    "deny": ["Read(./.env)"]
  }
}
```

La línea `$schema` es opcional: con ella, editores como VS Code completan los nombres y marcan los errores.

Estos son algunos que se usan a menudo. La lista entera está en la [referencia oficial](https://code.claude.com/docs/en/settings-reference), en inglés.

| Ajuste | Qué decide |
|---|---|
| `language` | El idioma de las respuestas |
| `model` | El modelo con el que empiezas |
| `permissions` | Las reglas del capítulo 3 |
| `env` | Variables de entorno para las sesiones |
| `attribution` | La firma de Claude en los commits |
| `cleanupPeriodDays` | Días que se guardan las sesiones: 30 |
| `hooks` | Los del capítulo 12 |

`language` es una excepción: lo cumple el modelo, porque se le pasa como una instrucción.

La mayoría de los cambios se aplica al guardar, con la sesión abierta. `model` no: se lee al empezar, y para cambiarlo a mitad está `/model`.

### Solo para una sesión

Para probar algo sin guardarlo, pásalo al abrir:

```bash
claude --settings '{"language": "german"}'
```

Gana a tus tres archivos y desaparece al salir.

## Cuando un ajuste no hace efecto

**1. ¿Se ha cargado el archivo?** `/status` lo dice en `Setting sources`:

```text
Setting sources:   User settings, Shared project settings, Project local settings
```

**2. ¿Está bien escrito?** El JSON no admite comentarios ni una coma detrás del último elemento. Si hay un error, sale al abrir la sesión:

```text
Settings Error

tienda/.claude/settings.local.json
└ Invalid or malformed JSON (line 3, column 1)

Files with errors are skipped entirely, not just the invalid settings.

❯ 1. Fix with Claude
  2. Exit and fix manually
  3. Continue without these settings
```

**3. ¿Lo pisa otro?** Busca el mismo ajuste en un archivo que mande más.

<div class="aviso ojo">
<p class="aviso-titulo">Una coma de más apaga el archivo entero</p>

Con la tercera opción, la sesión sigue sin **nada** de ese archivo, tampoco sus prohibiciones. Arréglalo antes de continuar.

</div>

Fuera de la sesión, `claude doctor` enseña los mismos errores en `Invalid settings`.

<div class="aviso consejo">
<p class="aviso-titulo">¿Es Claude Code o es tu configuración?</p>

`claude --safe-mode` abre una sesión sin tus instrucciones, skills, plugins, hooks ni servidores MCP. Los permisos y el modelo siguen igual. Si ahí el problema desaparece, está en algo de eso.

</div>

## La carpeta .claude

Hay dos: la de cada proyecto y la tuya, `~/.claude`. Aquí va casi todo lo que verás en el resto del curso:

| Archivo | Qué guarda | Capítulo |
|---|---|:---:|
| `CLAUDE.md` | Instrucciones | 6 |
| `rules/` | Instrucciones por archivos | 6 |
| `settings.json` | Ajustes | 8 |
| `skills/` | Skills | 9 |
| `agents/` | Subagentes | 10 |
| `.mcp.json` | Servidores MCP del equipo | 11 |

Dos no están dentro de `.claude`: `.mcp.json` va en la raíz del proyecto, y `CLAUDE.md` suele ir también ahí.

La tuya guarda además lo que Claude Code escribe al trabajar, como las sesiones y la memoria, en `~/.claude/projects/`.

<div class="aviso ojo">
<p class="aviso-titulo">Las sesiones se guardan sin cifrar</p>

Todo lo que Claude lee queda escrito en tu ordenador como texto normal: archivos, salidas de órdenes y lo que pegues. Se borra a los 30 días, o cuando diga `cleanupPeriodDays`.

</div>

Verás también `~/.claude.json`, fuera de la carpeta. Es de uso interno: tu cuenta, las carpetas en las que confías y tus servidores MCP. No hace falta editarlo.

## Práctica

Vas a poner un idioma distinto en cada archivo. Así, la respuesta te dice cuál ha mandado.

```bash
mkdir -p ~/practicas-claude/cap08/.claude && cd ~/practicas-claude/cap08
git init

cat > .claude/settings.json <<'FIN'
{
  "language": "french",
  "permissions": {
    "deny": ["Read(./clientes.txt)"]
  }
}
FIN

echo "Ana, 600 000 001" > clientes.txt
echo ".claude/settings.local.json" > .gitignore
git add . && git commit -m "Ajustes del equipo"
```

**Quién manda**

- [ ] Abre `claude` y pregunta: «¿Qué es una API? En una frase». Tiene que responder en francés.
- [ ] Sin cerrar la sesión, crea `.claude/settings.local.json` con tu editor:

```json
{
  "language": "italian",
  "permissions": {
    "allow": ["Read(./clientes.txt)"]
  }
}
```

- [ ] Repite la pregunta: ahora, en italiano.
- [ ] Pide: «Lee clientes.txt con tu herramienta de lectura». No tiene que poder, aunque tu archivo lo permita.
- [ ] Escribe `/status` y busca `Setting sources`. Cierra con `Esc` y sal con `/exit`.
- [ ] Abre `claude --settings '{"language": "german"}'` y repite la pregunta: en alemán. Sal con `/exit`.

**Un archivo roto**

- [ ] En tu archivo local, borra todo el bloque `permissions`, pero deja la coma que hay detrás de `"italian"`. Ahora sobra.
- [ ] Abre `claude`: tiene que salir `Settings Error`. Elige `Exit and fix manually`.
- [ ] Lanza `claude doctor` y busca `Invalid settings`.
- [ ] Quita la coma y comprueba que `claude` abre sin avisos.
- [ ] Lanza `git status`: no tiene que salir tu archivo local.

<details class="aviso ejemplo">
<summary>Solución</summary>

| Dónde está el idioma | Respuesta |
|---|---|
| Proyecto | Francés |
| Proyecto y local | Italiano |
| Proyecto, local y `--settings` | Alemán |

`clientes.txt` no se lee porque los permisos se suman, y entre `allow` y `deny` gana `deny`.

El archivo roto queda así, con la coma que sobra en la segunda línea:

```json
{
  "language": "italian",
}
```

Al preparar esta práctica, a la petición «Resume qué hay en esta carpeta» Claude lanzó una orden que volcaba todos los archivos con `xargs head`, y el contenido de `clientes.txt` salió. La regla cierra la herramienta de lectura y órdenes como `cat`, pero no cualquier orden. Es lo que avisaba el capítulo 3: para datos de verdad, el *sandbox* o tenerlos fuera de la carpeta.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Quieres que nadie del equipo deje a Claude leer <code>.env</code>. ¿En qué archivo lo pones?</summary>

En `.claude/settings.json`, el del proyecto, y haces commit.

</details>

<details class="aviso pregunta">
<summary>El proyecto usa un modelo y tú quieres otro solo ahí. ¿Dónde lo cambias?</summary>

En `.claude/settings.local.json`.

</details>

<details class="aviso pregunta">
<summary>El equipo prohíbe algo con <code>deny</code> y tú lo permites en tu archivo local. ¿Qué pasa?</summary>

Sigue prohibido. Las listas se suman y `deny` gana.

</details>

<details class="aviso pregunta">
<summary>¿Cómo pruebas un ajuste sin tocar ningún archivo?</summary>

Con `claude --settings` y el JSON.

</details>

<details class="aviso pregunta">
<summary>Has cambiado <code>settings.json</code> y no se nota. ¿Qué miras primero?</summary>

`/status`, para ver si el archivo se ha cargado.

</details>

<details class="aviso pregunta">
<summary>Al abrir sale <code>Settings Error</code> y eliges continuar. ¿Qué parte del archivo se aplica?</summary>

Ninguna. Se salta entero.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `~/.claude/settings.json` | Tuyo, en todos |
| `.claude/settings.json` | Del equipo, va a Git |
| `settings.local.json` | Tuyo, solo aquí |
| `/config` | Menú de ajustes |
| `/status` | Qué archivos se cargan |
| `claude --settings '{…}'` | Solo en esta sesión |
| `claude doctor` | Busca errores |
| `claude --safe-mode` | Sin personalizar |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [archivos de ajustes](https://code.claude.com/docs/en/settings), [referencia de ajustes](https://code.claude.com/docs/en/settings-reference) y [la carpeta `.claude`](https://code.claude.com/docs/en/claude-directory).
- Comprobado con Claude Code 2.1.358 en Linux, en sesiones reales abiertas con `--safe-mode`: el idioma en cada archivo y con `--settings`, el cambio con la sesión abierta, la prohibición que no se levanta, `/status`, `/config`, el aviso del archivo roto y `claude doctor`. Los ajustes gestionados, el borrado de sesiones y lo demás salen de la documentación.

</details>
