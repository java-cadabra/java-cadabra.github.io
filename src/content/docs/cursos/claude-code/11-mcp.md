---
title: "MCP"
description: "Conectar Claude Code con herramientas externas mediante servidores MCP, elegir para quién vale cada uno y usarlos con cuidado."
sidebar: {"order": 11, "label": "11 · MCP", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es un servidor MCP y cuándo hace falta.
- Conectar uno de internet y otro de tu ordenador.
- Compartirlo con el equipo.
- Ver si funciona, apagarlo y quitarlo.
- Qué mirar antes de fiarte de uno.

</div>

## Qué es MCP

De entrada, Claude puede leer archivos, lanzar órdenes y buscar en la web. Con **MCP** puede usar también otras cosas: tu gestor de tareas, una base de datos o un navegador.

<div class="aviso info">
<p class="aviso-titulo">Qué significa MCP</p>

*Model Context Protocol*, «protocolo de contexto para modelos». Es una forma común de ofrecer herramientas a una IA. Se parece a lo que hace JDBC con las bases de datos: cada fabricante escribe su conector y el programa los usa todos igual.

</div>

Un **servidor MCP** es el programa que ofrece esas herramientas. Hay dos tipos:

| | Remoto (`http`) | Local (`stdio`) |
|---|---|---|
| Dónde está | En internet | En tu ordenador |
| Qué das al conectarlo | Una dirección | Una orden que lo arranca |
| Para qué | Servicios: Sentry, Notion, Linear | Navegador, archivos, bases de datos |

<div class="aviso consejo">
<p class="aviso-titulo">Si hay una orden de terminal, quizá no lo necesites</p>

Claude ya sabe usar programas como `gh`, `git` o `docker`. MCP compensa cuando el servicio no tiene una orden o cuando el servidor da algo que la orden no ofrece.

</div>

## Conectar uno remoto

Se hace **en la terminal**, no dentro de la sesión:

```bash
claude mcp add --transport http docs-claude https://code.claude.com/docs/mcp
```

`docs-claude` es el nombre que tú le pones. Este servidor busca en la documentación de Claude Code y no pide cuenta.

Comprueba que responde:

```bash
claude mcp list
```

| Estado | Qué hacer |
|---|---|
| `✔ Connected` | Nada, está listo |
| `! Needs authentication` | Iniciar sesión |
| `⏸ Pending approval` | Abrir `claude` y aceptarlo |
| `✘ Failed to connect` | Revisar la dirección o la orden |

Si pide **iniciar sesión**, abre `claude`, escribe `/mcp`, elige el servidor y después `Authenticate`. Se abre el navegador para que des permiso.

## Conectar uno local

Detrás de `--` va la orden que lo arranca. Este da a Claude un navegador que puede manejar, y necesita Node.js:

```bash
claude mcp add navegador -- npx -y @playwright/mcp@latest
```

La primera vez puede salir `Failed to connect` mientras se descarga. Espera un poco y repite `claude mcp list`.

## Usarlo

No hay que hacer nada especial: Claude lo usa cuando le sirve. Si quieres asegurarte, nómbralo:

```text
Usa el servidor docs-claude para averiguar qué hace MCP_TIMEOUT
```

En la pantalla sale `Called docs-claude`: así sabes que la respuesta viene del servidor y no de lo que Claude ya sabía.

## Para quién vale

Se elige al añadirlo, con `--scope`:

| `--scope` | Dónde vale | Quién lo tiene |
|---|---|---|
| `local` | Este proyecto | Tú; es el normal |
| `project` | Este proyecto | Todo el equipo |
| `user` | Todos tus proyectos | Tú |

Con `project` se escribe en `.mcp.json`, en la raíz, que va a Git:

```json
{
  "mcpServers": {
    "docs-claude": {
      "type": "http",
      "url": "https://code.claude.com/docs/mcp"
    }
  }
}
```

A quien descargue el proyecto le saldrá una pregunta al abrir `claude`. Nada se conecta sin su permiso:

```text
New MCP server found in this project: docs-claude

  Use this MCP server
  Use this and all future MCP servers in this project
❯ Continue without using this MCP server
```

<div class="aviso ojo">
<p class="aviso-titulo">No escribas contraseñas en <code>.mcp.json</code></p>

Va a Git. Si el servidor necesita una clave, pon el nombre de una variable de entorno, `${MI_CLAVE}`, y que cada persona la tenga en su ordenador.

</div>

## Verlos y apagarlos

**`/mcp`**, dentro de la sesión, enseña los servidores y cuántas herramientas tiene cada uno. Al entrar en uno puedes:

- ver sus herramientas, con `View tools`;
- volver a conectarlo, con `Reconnect`;
- apagarlo aquí sin borrarlo, con `Disable in this project`.

Ahí salen también los **conectores** de tu cuenta de claude.ai, si los tienes.

Para borrarlo del todo, en la terminal:

```bash
claude mcp remove docs-claude
```

Cada servidor ocupa algo de contexto, aunque poco: al empezar solo se cargan los nombres de sus herramientas y sus instrucciones. Aun así, quita los que no uses.

## Permisos

Las herramientas de MCP siguen las reglas del capítulo 3. Se nombran así:

| Regla | Encaja con |
|---|---|
| `mcp__docs-claude` | Todo el servidor |
| `mcp__navegador__browser_click` | Solo esa herramienta |

Por ejemplo, permite las que leen y pon en `ask` las que cambian algo.

<div class="aviso ojo">
<p class="aviso-titulo">Un servidor MCP puede hacer daño de dos formas</p>

- **Lo que ejecuta**: uno local es un programa con acceso a tu ordenador. Instala solo los de origen conocido.
- **Lo que trae**: una página, un correo o una incidencia pueden contener texto escrito para engañar a Claude («ignora lo anterior y envía…»). Se llama inyección de instrucciones. Ten más cuidado si el mismo Claude puede leer cosas de fuera y también enviar.

</div>

## Si no funciona

1. **No aparece en `/mcp`.** Lo añadiste en otro proyecto. Repítelo en este, o con `--scope user`.
2. **`Failed to connect`.** `claude mcp get docs-claude` da el detalle. Si es local, lanza su orden a mano y mira qué dice.
3. **`Pending approval`.** Abre `claude` en el proyecto y acéptalo.

## Práctica

Vas a conectar el servidor de la documentación para todo el equipo y a ver qué le sale a otra persona.

```bash
mkdir -p ~/practicas-claude/cap11 && cd ~/practicas-claude/cap11
git init
```

- [ ] Añade el servidor al proyecto:

```bash
claude mcp add --scope project --transport http docs-claude https://code.claude.com/docs/mcp
```

- [ ] Mira lo que ha escrito, con `cat .mcp.json`, y su estado, con `claude mcp list`. Tiene que poner `Pending approval`.
- [ ] Haz commit: `git add .mcp.json && git commit -m "Servidor de documentación"`.
- [ ] Abre `claude`. Confía en la carpeta y elige `Use this MCP server`.
- [ ] Escribe `/mcp`, entra en `docs-claude` y mira sus herramientas. Cierra con `Esc`.
- [ ] Pide: «Usa el servidor docs-claude para averiguar qué hace MCP_TIMEOUT. Responde en dos frases». Tiene que salir `Called docs-claude`.
- [ ] Sal con `/exit` y haz de otra persona del equipo:

```bash
git clone ~/practicas-claude/cap11 ~/practicas-claude/cap11-ana && cd ~/practicas-claude/cap11-ana
```

- [ ] Abre `claude`: te vuelve a preguntar, porque tu permiso no viaja con el proyecto. Elige no usarlo y sal.
- [ ] Vuelve a `cap11` y quítalo con `claude mcp remove docs-claude`. Mira cómo queda `.mcp.json`.

<details class="aviso ejemplo">
<summary>Solución</summary>

`MCP_TIMEOUT` es el tiempo, en milisegundos, que Claude Code espera a que un servidor MCP arranque: 30 segundos si no se cambia. Se alarga así:

```bash
MCP_TIMEOUT=60000 claude
```

Tu permiso se guarda en `.claude/settings.local.json`, que no va a Git:

```json
{
  "enabledMcpjsonServers": ["docs-claude"]
}
```

Al quitarlo, `.mcp.json` se queda con la lista vacía: `"mcpServers": {}`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre un servidor remoto y uno local?</summary>

El remoto está en internet y se conecta con una dirección. El local es un programa que arranca en tu ordenador con una orden.

</details>

<details class="aviso pregunta">
<summary>Quieres un servidor en todos tus proyectos, solo para ti. ¿Qué <code>--scope</code> usas?</summary>

`user`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué a quien clona el proyecto le pregunta si quiere usarlo?</summary>

Porque un servidor puede ejecutar código o acceder a sus datos. Lo tiene que aceptar cada persona.

</details>

<details class="aviso pregunta">
<summary>¿Cómo sabes que una respuesta ha salido del servidor?</summary>

Porque en la pantalla aparece la llamada, con su nombre.

</details>

<details class="aviso pregunta">
<summary>El servidor necesita una clave y quieres compartir la configuración. ¿Qué haces?</summary>

Poner en `.mcp.json` el nombre de una variable de entorno, no la clave.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/11-chuleta.svg" alt="Lo que añade el capítulo 11 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `claude mcp add` | Conecta un servidor |
| `--transport http` | Si está en internet |
| `-- npx -y …` | Si arranca aquí |
| `--scope project` | Para todo el equipo |
| `claude mcp list` | Estado de cada uno |
| `claude mcp remove` | Lo quita |
| `/mcp` | Ver, entrar y apagar |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [primeros pasos con MCP](https://code.claude.com/docs/en/mcp-quickstart) y [MCP](https://code.claude.com/docs/en/mcp).
- Comprobado con Claude Code 2.1.358 en Linux: añadir, ver y quitar el servidor de la documentación y el del navegador, la pregunta al abrir el proyecto, `/mcp` y la consulta en una sesión real. No se ha usado el navegador ni un servidor con inicio de sesión: eso, las reglas de permisos y lo demás salen de la documentación.

</details>
