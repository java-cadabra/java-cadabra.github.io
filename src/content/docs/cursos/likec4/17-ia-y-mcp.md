---
title: "IA y MCP"
description: "Cómo consulta un asistente de IA tu modelo de LikeC4: el servidor MCP y sus herramientas, su conexión a Claude Code en un proyecto, las skills que enseñan a escribir el DSL y cómo revisar lo que escribe un agente."
sidebar: {"order": 17, "label": "17 · IA y MCP", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es MCP y qué hace el servidor MCP de LikeC4.
- Conectarlo a Claude Code en un proyecto, con la versión fijada.
- Hacer preguntas sobre tu modelo y saber cuándo desconfiar de la respuesta.
- Qué añade una skill de LikeC4 y cuál elegir.
- Revisar lo que un agente escribe en tus `.c4`.

</div>

## Dos ayudas distintas

Un **agente** es un asistente de IA que, además de contestar, lee archivos, los cambia y ejecuta órdenes. Claude Code es uno. LikeC4 le ofrece dos ayudas:

| | Servidor MCP | Skill |
|---|---|---|
| Le da | tu modelo | la sintaxis |
| Sirve para | preguntar | escribir `.c4` |
| Qué es | un programa | archivos de texto |

Son independientes: puedes usar una, las dos o ninguna.

<div class="aviso info">
<p class="aviso-titulo">Qué es MCP</p>

*Model Context Protocol*, un protocolo abierto para que un asistente de IA use programas externos. Se parece a JDBC: tu aplicación habla siempre igual y cada base de datos pone su driver. Aquí el asistente habla siempre igual y cada programa pone su **servidor MCP**. Lo que un servidor sabe hacer se llama **herramientas**: funciones con nombre y parámetros, como los métodos de una interfaz.

</div>

## Qué hace el servidor de LikeC4

Sin él, Claude Code puede leer tus `.c4` como texto, pero tiene que deducir el modelo por su cuenta: unir los `extend`, resolver los nombres y seguir las flechas. El servidor le da el modelo ya resuelto.

<pre class="mermaid">flowchart LR
  tu[&quot;Tú&quot;] --&gt;|&quot;¿quién usa la pasarela?&quot;| cc[&quot;Claude Code&quot;]
  cc --&gt;|&quot;query-incomers-graph&quot;| mcp[&quot;Servidor MCP&quot;]
  mcp --&gt;|&quot;lee&quot;| c4[&quot;arquitectura/*.c4&quot;]</pre>

*Tú preguntas en español. Claude Code elige la herramienta, el servidor responde con datos y Claude Code te los cuenta.*

Las herramientas que más vas a aprovechar:

| Herramienta | Responde a |
|---|---|
| `read-project-summary` | ¿Qué hay en el modelo? |
| `search-element` | ¿Dónde está esto? |
| `read-element` | ¿Cómo es esta pieza? |
| `query-incomers-graph` | ¿Quién depende de ella? |
| `find-relationship-paths` | ¿Cómo se llega de A a B? |
| `query-by-metadata` | ¿Qué puerto tiene cada una? |
| `removal-impact` | ¿Qué se pierde si la quito? |
| `list-diffs` | ¿Qué cambios hay previstos? |

No tienes que aprenderte los nombres: los elige el agente. Si quieres uno concreto, díselo («usa `removal-impact`»).

El servidor da 22 herramientas, y 21 se declaran de solo lectura. La otra, `apply-semantic-layout`, recoloca una vista y la guía no la menciona. La guía sí cita `open-view`, que solo existe en la extensión del editor (observado con la 1.61.1).

## Conectarlo a Claude Code

Claude Code lee los servidores de un proyecto en el archivo `.mcp.json` de su raíz. Este es el tuyo:

```json
{
  "mcpServers": {
    "likec4": {
      "command": "npx",
      "args": ["-y", "@likec4/mcp@1.61.1"],
      "env": {
        "LIKEC4_WORKSPACE": "arquitectura"
      }
    }
  }
}
```

- **`likec4`** es el nombre con el que lo verás en Claude Code.
- **`command`** y **`args`** son la orden que lo arranca. `@likec4/mcp` es un paquete oficial más pequeño que la CLI, solo con el servidor. Con `-y`, `npx` lo descarga sin preguntar.
- **`@1.61.1`** fija la versión, la misma que tu CLI. Sin ella, `npx` puede traer otra que entienda el modelo de forma distinta.
- **`LIKEC4_WORKSPACE`** es la carpeta del modelo, desde la raíz del proyecto.

<div class="aviso info">
<p class="aviso-titulo">Qué es stdio</p>

Claude Code arranca el servidor como un proceso hijo y se hablan por la entrada y la salida estándar, como dos órdenes unidas con `|` en la terminal. No hay puerto ni nada que arrancar a mano. La otra forma es HTTP: arrancas tú el servidor con `likec4 mcp --http` y escucha en el puerto 33335. Es la que usa la guía con Cursor y Windsurf.

</div>

El archivo no lleva secretos y sirve a todo el equipo, así que va a git. Por seguridad, Claude Code pide permiso antes de usar por primera vez un servidor que viene en el proyecto.

La guía propone también `claude mcp add likec4 -- npx -y @likec4/mcp`. Sin más opciones, eso lo guarda en tu configuración personal (`~/.claude.json`) y no en el proyecto: tus compañeros no lo tendrían.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>${workspaceFolder}</code>, el servidor arranca pero no encuentra el modelo</p>

El ejemplo de la guía para Claude Code lleva `"LIKEC4_WORKSPACE": "${workspaceFolder}"`. Es una variable de VS Code. Claude Code solo sustituye variables de entorno y, si no existe, deja el texto tal cual. El servidor busca entonces una carpeta que se llama así, literalmente, y arranca con el modelo vacío. Claude Code avisa en `/mcp` de que falta la variable, y el servidor lo dice solo en su registro:

```text
WRN likec4·server·workspace No likec4 documents found in workspace
ERR likec4·lang no LikeC4 sources found
```

Con una errata en la carpeta el modelo también queda vacío, y ahí `/mcp` no avisa de ninguna variable. Se arregla con `arquitectura` y abriendo Claude Code en la raíz del proyecto. Para comprobarlo, pregunta «¿qué proyectos de LikeC4 ves y con qué archivos?»: si la lista de archivos sale vacía, es esto.

</div>

## Cuándo desconfiar de la respuesta

El servidor responde con datos de tu modelo, pero hay dos casos en los que una respuesta vacía engaña.

<div class="aviso ojo">
<p class="aviso-titulo">Con un error en el modelo, el servidor calla lo que no entiende</p>

Cambia el destino de la relación entre Camunda 8 y Pagos por uno que no existe, `reservas.servicio-cobros`, y pregunta quién llama a Pagos. La herramienta responde que nadie, sin ningún error (observado con la 1.61.1). `likec4 validate` sí lo dice:

```text
Could not resolve reference to Referenceable named 'servicio-cobros'.
Target not resolved
```

Antes de fiarte de una respuesta rara, valida el modelo. No hace falta reiniciar el servidor: vuelve a leer los archivos al guardarlos.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">«No hay camino» puede querer decir «no he buscado tan lejos»</p>

Si nadie le pide más, `find-relationship-paths` encuentra caminos de tres saltos, no de cuatro (observado con la 1.61.1). De `cliente` a `pasarela` hay cuatro, y la respuesta sale vacía. Se arregla pidiéndolo: «busca caminos de hasta 5 saltos». Para saber quién depende de una pieza, `query-incomers-graph` sí llega hasta el cliente.

</div>

Y una tercera, que no es del servidor: el agente solo sabe lo que dice el **modelo**. Si en el código los servicios se llaman de otra forma y nadie actualizó los `.c4`, la respuesta será correcta para el modelo y falsa para el sistema.

## Skills: enseñarle a escribir

Para escribir `.c4`, un agente necesita la sintaxis. Si no la conoce bien, se inventa opciones que suenan verdaderas.

<div class="aviso info">
<p class="aviso-titulo">Qué es una skill</p>

Una carpeta con instrucciones en Markdown, `SKILL.md`, y sus archivos de consulta. El agente la lee cuando el trabajo lo pide, por ejemplo, al tocar un `.c4`. Es como la guía de estilo del equipo, pero escrita para el agente. En Claude Code, las de un proyecto van en `.claude/skills/`.

</div>

Hay dos para elegir:

| | `likec4-dsl` | `likec4-extended` |
|---|---|---|
| De quién es | LikeC4 | `agent-paradise/skills` |
| Referencia del DSL | ✅ | ✅ (la oficial) |
| Letra pequeña comprobada | — | ✅ |
| Versión | la publicada hoy | 1.61.1 |

`likec4-extended`, que antes se llamaba `likec4-forja`, es la oficial sin cambios más una capa con los detalles en los que los agentes fallaban aun teniendo la oficial: vistas dinámicas, despliegue, varios archivos y proyectos, CLI en integración continua, y `extend` con metadatos y diffs.

En cinco casos de esos temas, la nota pasó del 36,8 % con la oficial sola al 100 % con la capa. Es una medida pequeña y buscada: un solo evaluador y justo los temas flojos. No dice nada del resto, donde las dos saben lo mismo.

- **Con la oficial basta** para elementos, relaciones y vistas normales.
- **Usa la ampliada** si tocas alguno de los cinco temas de arriba.
- **No instales las dos**: la ampliada ya incluye la oficial.

La ampliada se instala desde la raíz del proyecto:

```bash
npx skills add agent-paradise/skills --skill likec4-extended
```

Y la oficial:

```bash
npx skills add https://likec4.dev/
```

La guía solo nombra `likec4-dsl`, pero ese sitio ofrece también `code-to-likec4`, que genera un modelo a partir de código. Lanzada por un agente, sin menú para elegir, la orden instala las dos (observado el 2026-12-29).

<div class="aviso ojo">
<p class="aviso-titulo">Una skill de fuera se lee antes de usarla</p>

El propio instalador lo avisa al terminar:

```text
Review skills before use; they run with full agent permissions.
```

Son instrucciones que tu agente va a seguir con tus permisos, y algunas traen scripts. Trátala como una dependencia nueva: mira de quién es y qué hace.

</div>

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

La práctica no instala ninguna skill: solo conecta el servidor.

</div>

## Revisar lo que escribe un agente

Con o sin skill, un agente se equivoca, y un modelo roto no siempre se nota. Trata su cambio como el de un compañero en una *pull request*:

1. **Haz un commit antes** de pedir el cambio. Así, lo que salga en el diff es solo suyo.
2. **Valida**, siempre. Es lo que detecta tipos inventados y referencias que no existen:

   ```bash
   npx likec4 validate
   ```

3. **Lee el diff**. `validate` comprueba que el modelo está bien escrito, no que sea verdad: una relación inventada entre dos piezas que existen es válida.

   ```bash
   git diff
   ```

4. **Mira las vistas** que cambian con `npx likec4 start`.

Puedes pedir el paso 2 en el mismo encargo («y ejecuta `npx likec4 validate` al terminar»), pero vuelve a lanzarlo tú. Y si seguiste el capítulo 13, el workflow también lo comprueba al abrir la *pull request*.

## Práctica

Parte de tu proyecto del capítulo 16. Solo creas un archivo, y los `.c4` no cambian. Necesitas Claude Code para la segunda parte.

### Conectar el servidor

- [ ] En la raíz de `sistema-reservas-viaje`, junto a `arquitectura/` y no dentro, crea el archivo `.mcp.json`. El nombre empieza por un punto.
- [ ] Dentro de `mcpServers`, define un servidor llamado `likec4`.
- [ ] Haz que se arranque con `npx`, con dos argumentos: `-y` y el paquete `@likec4/mcp` con la versión 1.61.1.
- [ ] En `env`, pon `LIKEC4_WORKSPACE` con la carpeta `arquitectura`.
- [ ] Desde la raíz del proyecto, comprueba que el JSON está bien escrito. Si lo está, la orden lo imprime; si no, dice en qué línea falla:

  ```bash
  python3 -m json.tool .mcp.json
  ```

### Preguntar

- [ ] Desde la raíz del proyecto, abre Claude Code y acepta el servidor `likec4` cuando te pregunte:

  ```bash
  claude
  ```

- [ ] Escribe `/mcp` y comprueba que `likec4` está conectado. La primera vez tarda más, porque se descarga.
- [ ] Haz estas preguntas, de una en una, y compara con la tabla. Las palabras cambiarán; los datos, no.

| Pregunta | Tiene que salir |
|---|---|
| ¿Qué proyectos de LikeC4 ves y con qué archivos? | `reservas-viaje` y tus `.c4` |
| ¿Qué puerto tiene cada microservicio según el modelo? | 9080 a 9084 y 9090 |
| ¿Quién depende de la pasarela, directa o indirectamente? | Clientes; detrás, Camunda 8, Reservas y Cliente |
| ¿Qué cambia el diff `notificaciones`? | un servicio y dos relaciones más |
| ¿Qué se perdería al quitar Pagos? No cambies nada | su relación con Camunda 8, su instancia en el despliegue y pasos de `reservar` y `pago` |

### Corregir

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

El archivo `.mcp.json`, en la raíz del proyecto:

```json
{
  "mcpServers": {
    "likec4": {
      "command": "npx",
      "args": ["-y", "@likec4/mcp@1.61.1"],
      "env": {
        "LIKEC4_WORKSPACE": "arquitectura"
      }
    }
  }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre el servidor MCP y una skill de LikeC4?</summary>

El servidor le da al agente tu modelo, para preguntar. La skill le enseña la sintaxis, para escribir. Uno es un programa en marcha; la otra, archivos de texto.

</details>

<details class="aviso pregunta">
<summary>Claude Code dice que <code>likec4</code> está conectado, pero también que no hay ningún elemento. ¿Qué miras?</summary>

`LIKEC4_WORKSPACE`. Si la carpeta no existe, el servidor arranca igual, con el modelo vacío. Suele ser una errata, `${workspaceFolder}` o haber abierto Claude Code fuera de la raíz.

</details>

<details class="aviso pregunta">
<summary>Preguntas quién llama a Pagos y responde que nadie. Tú sabes que Camunda 8 lo hace. ¿Qué haces?</summary>

Validar el modelo con `npx likec4 validate`. Si la relación tiene un error, el servidor la omite sin avisar.

</details>

<details class="aviso pregunta">
<summary>Un agente añade una relación y <code>likec4 validate</code> pasa. ¿Está bien el cambio?</summary>

Está bien escrito, pero puede ser falso. Hay que leer el diff y comprobar que esa llamada existe en el sistema.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>@likec4/mcp@1.61.1</code> y no <code>@likec4/mcp</code>?</summary>

Para que el servidor lea el modelo con la misma versión que tu CLI y que todo el equipo use la misma, como al fijar una versión en el `pom.xml`.

</details>

## Qué has construido

Empezaste con dos cajas y una flecha. Ahora `sistema-reservas-viaje` tiene:

- **Un modelo** de sus seis microservicios, Camunda 8 y la pasarela, repartido en varios archivos.
- **Vistas** para cada pregunta: el panorama, los servicios, lo que encarga Camunda, dos recorridos paso a paso y el despliegue con Docker.
- **Un proyecto que se cuida solo**: configuración, órdenes para validar y exportar, y un workflow que lo comprueba en GitHub.
- **Un cambio propuesto**, `notificaciones`, listo para debatir sin tocar el modelo.
- **Tres formas de usarlo fuera de los diagramas**: una web que los incrusta, un script que lee el modelo y un agente que responde preguntas sobre él.

Lo que queda es la costumbre: cuando cambie una llamada entre servicios, cambia también su flecha, en el mismo commit.

## Para la chuleta

<img src="/img/cursos/likec4/comunes/17-chuleta.svg" alt="Lo que añade el capítulo 17 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `.mcp.json` | Servidores del proyecto |
| `@likec4/mcp@1.61.1` | Servidor MCP |
| `LIKEC4_WORKSPACE` | Carpeta del modelo |
| `likec4 mcp --http` | Servidor en el 33335 |
| `/mcp` | Ver si está conectado |
| `npx skills add <origen>` | Instalar una skill |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Herramientas de IA](https://likec4.dev/tooling/ai-tools/)
- Conectar Claude Code a servidores MCP · [oficial](https://code.claude.com/docs/en/mcp)
- [likec4-extended](https://github.com/agent-paradise/skills/tree/main/skills/likec4-extended)

</details>
