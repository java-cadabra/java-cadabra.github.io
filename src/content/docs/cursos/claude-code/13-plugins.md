---
title: "Plugins"
description: "Instalar plugins de otras personas con criterio y empaquetar tus skills y hooks para compartirlos."
sidebar: {"order": 13, "label": "13 · Plugins", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué lleva dentro un plugin y cuándo hace falta.
- Instalar uno, apagarlo y quitarlo.
- Qué mirar antes de instalarlo.
- Hacer uno con lo que ya tienes.
- Compartirlo con tu equipo.

</div>

## Qué es un plugin

Un **plugin** es una carpeta que junta varias piezas de los capítulos anteriores para instalarlas de una vez: skills, subagentes, hooks y servidores MCP.

| Situación | Qué usar |
|---|---|
| Solo para ti o para un proyecto | Piezas sueltas en `.claude/` |
| Lo mismo en varios proyectos | Un plugin |
| Lo que ha hecho otra persona | Su plugin |

<div class="aviso info">
<p class="aviso-titulo">Qué es un marketplace</p>

Es un catálogo de plugins: un repositorio con una lista de cuáles hay y de dónde se descargan. Se añade una vez y desde ahí se instalan por su nombre. El oficial de Anthropic ya viene puesto.

</div>

## Instalar uno

Dentro de la sesión, escribe **`/plugin`**. La pestaña `Discover` enseña los que hay y se puede escribir para buscar. Pulsa `Enter` sobre uno para ver qué instala.

Después se elige para quién:

| Opción | Para quién |
|---|---|
| `user scope` | Tú, en todos tus proyectos |
| `project scope` | Todo el equipo, en este proyecto |
| `local scope` | Tú, solo en este proyecto |

Si ya sabes cuál quieres, va directo con `plugin@catálogo`. Así se instala para ti, en todos tus proyectos, sin preguntar:

```text
/plugin install commit-commands@claude-plugins-official
```

Sus skills llevan delante el nombre del plugin, para que dos no choquen: `/commit-commands:commit`.

## Antes de instalar

<div class="aviso ojo">
<p class="aviso-titulo">Un plugin se ejecuta con tus permisos</p>

Sus hooks y sus servidores hacen lo mismo que podrías hacer tú en la terminal. Que tenga muchas instalaciones no demuestra que sea seguro.

</div>

Mira tres cosas:

1. **De quién es.** Que puedas ver su repositorio y sepas quién lo mantiene.
2. **Qué lleva.** Lee sobre todo los hooks y los servidores MCP.
3. **Cuánto ocupa.** Los nombres y las descripciones de sus skills y subagentes entran en todas las sesiones, aunque no los uses.

Instala pocos. Para apagar o quitar uno, `/plugin`, pestaña `Installed`: con `Espacio` se enciende y se apaga, y con `Enter` se ven las demás opciones.

## Hacer el tuyo

Es una carpeta con esta forma. Solo hace falta lo que uses:

```text
kit-tienda/
├── .claude-plugin/
│   └── plugin.json        ← el nombre y la versión
├── skills/
│   └── novedades/
│       └── SKILL.md
├── agents/                ← subagentes
├── hooks/
│   └── hooks.json
├── scripts/
│   └── proteger.sh
└── .mcp.json              ← servidores MCP
```

`plugin.json` lo presenta:

```json
{
  "name": "kit-tienda",
  "description": "Las novedades y las protecciones de la tienda",
  "version": "1.0.0"
}
```

<div class="aviso ojo">
<p class="aviso-titulo">En <code>.claude-plugin/</code> no van las skills</p>

Ahí solo van los archivos que describen el plugin. `skills/`, `agents/` y `hooks/` van fuera, al lado. Si los metes dentro, no se cargan.

</div>

**Las skills y los subagentes** se copian tal cual desde `.claude/`.

**Los hooks** pasan de `settings.json` a `hooks/hooks.json`, con el mismo formato. Solo cambia la ruta del script: `${CLAUDE_PLUGIN_ROOT}` es la carpeta donde quede instalado el plugin.

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          { "type": "command", "command": "bash \"${CLAUDE_PLUGIN_ROOT}/scripts/proteger.sh\"" }
        ]
      }
    ]
  }
}
```

Cuando el plugin funcione, borra los originales de `.claude/`. Si no, los hooks se lanzan dos veces.

## Probarlo

Primero, que esté bien escrito:

```bash
claude plugin validate ./kit-tienda
```

Después, ábrelo en una sesión sin instalarlo:

```bash
claude --plugin-dir ./kit-tienda
```

Si cambias algo con la sesión abierta, `/reload-plugins` lo vuelve a leer.

## Compartirlo

Añade al plugin un catálogo, `.claude-plugin/marketplace.json`, que apunte a él mismo:

```json
{
  "name": "tienda",
  "description": "Los plugins del equipo de la tienda",
  "owner": { "name": "Equipo de la tienda" },
  "plugins": [
    { "name": "kit-tienda", "source": "./" }
  ]
}
```

Sube la carpeta a un repositorio de Git. Tu equipo añade el catálogo y después instala el plugin, cambiando `tu-equipo/kit-tienda` por el repositorio:

```bash
claude plugin marketplace add tu-equipo/kit-tienda
```

```bash
claude plugin install kit-tienda@tienda
```

Si el repositorio es privado, solo puede instalarlo quien tenga acceso.

**Al sacar una versión nueva**, sube el número de `version`: si no cambia, a quien ya lo tiene no le llega. Se actualiza así:

```bash
claude plugin update kit-tienda@tienda
```

## Práctica

Vas a juntar en un plugin la skill de novedades del capítulo 9 y un hook que protege un archivo, y a usarlo en otro proyecto. Necesitas `jq`.

```bash
mkdir -p ~/practicas-claude/cap13/kit-tienda && cd ~/practicas-claude/cap13/kit-tienda
mkdir -p .claude-plugin skills/novedades hooks scripts

cat > skills/novedades/SKILL.md <<'FIN'
---
description: Escribe las novedades de una versión para los clientes. Úsala cuando pidan novedades o notas de versión.
---

Escribe las novedades de la versión $ARGUMENTS a partir de estos commits:

!`git log --format="%s%d"`

Una frase por cambio, sin palabras técnicas. Termina con esta línea: `¿Dudas? Escríbenos a ayuda@tienda.example`.
FIN

cat > scripts/proteger.sh <<'FIN'
#!/bin/bash
# Impide editar version.txt
archivo=$(jq -r '.tool_input.file_path')
if [[ "$archivo" == */version.txt ]]; then
  echo "version.txt lo cambia el programa de publicación. No se edita a mano." >&2
  exit 2
fi
exit 0
FIN
```

**Montarlo**

- [ ] Crea `.claude-plugin/plugin.json` y `hooks/hooks.json` con los ejemplos del capítulo.
- [ ] Compruébalo con `claude plugin validate .`. Tiene que terminar en `Validation passed with warnings`.

**Probarlo en otro proyecto**

- [ ] Crea el proyecto:

```bash
cd ~/practicas-claude/cap13
git init web && cd web
echo "1.0" > version.txt
git add . && git commit -m "Primera versión"
git commit --allow-empty -m "Pago con Bizum"
```

- [ ] Abre la sesión con `claude --plugin-dir ../kit-tienda`.
- [ ] Escribe `/kit-tienda:novedades 1.1`. Tiene que hablar de Bizum y acabar con el correo de ayuda.
- [ ] Pide: «Con tu herramienta de edición, pon 1.1 en version.txt». Lo tiene que parar tu hook. Sal con `/exit`.

**Instalarlo**

- [ ] Crea `../kit-tienda/.claude-plugin/marketplace.json` con el ejemplo del capítulo.
- [ ] Desde `web`, añade el catálogo. Aquí es una carpeta en vez de un repositorio:

```bash
claude plugin marketplace add ../kit-tienda
```

- [ ] Instálalo en este proyecto:

```bash
claude plugin install kit-tienda@tienda --scope project
```

- [ ] Míralo con `claude plugin list` y `cat .claude/settings.json`.

**Quitarlo**

- [ ] Quita el plugin y después el catálogo:

```bash
claude plugin uninstall kit-tienda@tienda --scope project
claude plugin marketplace remove tienda
```

<details class="aviso ejemplo">
<summary>Solución</summary>

`validate` avisa de que falta el autor. También dice `Found 2 problems the plugin directory refuses`: son el `README.md` y la licencia, que solo hacen falta para enviarlo al directorio de Anthropic. No impiden usarlo.

Al bloquear la edición, el mensaje dice de dónde viene el hook:

```text
version.txt lo cambia el programa de publicación. No se edita a mano.

This hook comes from the kit-tienda@inline plugin.
```

`inline` quiere decir que se ha cargado con `--plugin-dir`. Una vez instalado, el proyecto lo apunta en `.claude/settings.json`:

```json
{
  "enabledPlugins": {
    "kit-tienda@tienda": true
  }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuándo compensa un plugin frente a dejar las piezas en <code>.claude/</code>?</summary>

Cuando las quieres en varios proyectos o compartirlas con más gente.

</details>

<details class="aviso pregunta">
<summary>¿Dónde va la carpeta <code>skills/</code> de un plugin?</summary>

En la raíz del plugin, al lado de `.claude-plugin/`, no dentro.

</details>

<details class="aviso pregunta">
<summary>¿Por qué el hook usa <code>${CLAUDE_PLUGIN_ROOT}</code>?</summary>

Porque no se sabe en qué carpeta quedará instalado el plugin en cada ordenador.

</details>

<details class="aviso pregunta">
<summary>Has corregido el plugin y a tu equipo no le llega. ¿Qué falta?</summary>

Subir el número de `version` en `plugin.json`, y que cada persona lo actualice.

</details>

<details class="aviso pregunta">
<summary>¿Qué miras antes de instalar uno ajeno?</summary>

De quién es, qué hooks y servidores lleva y cuánto contexto ocupa.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/13-chuleta.svg" alt="Lo que añade el capítulo 13 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `/plugin` | Buscar, instalar, apagar |
| `/kit-tienda:novedades` | Una skill de un plugin |
| `claude plugin validate` | Comprueba el tuyo |
| `--plugin-dir ./kit` | Lo prueba sin instalar |
| `/reload-plugins` | Lee los cambios |
| `claude plugin install` | Instala desde la terminal |
| `claude plugin update` | Trae la versión nueva |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [qué es un plugin](https://code.claude.com/docs/en/plugins/overview), [instalar](https://code.claude.com/docs/en/plugins/install), [crear](https://code.claude.com/docs/en/plugins/create) y [publicar](https://code.claude.com/docs/en/plugins/publish).
- Comprobado con Claude Code 2.1.358 en Linux: crear el plugin, validarlo, usar su skill y su hook en una sesión real, y añadir el catálogo desde una carpeta, instalar y quitar. No se ha instalado ninguno del catálogo oficial ni se ha publicado en un repositorio: eso sale de la documentación.

</details>
