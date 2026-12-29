---
title: "Automatización e integraciones"
description: "Usar Claude Code sin abrir una sesión, desde un script o desde GitHub, y conectarlo con IntelliJ."
sidebar: {"order": 14, "label": "14 · Automatización e integraciones", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Preguntar a Claude desde la terminal con una sola orden.
- Pasarle el resultado de otro programa.
- Darle los permisos justos cuando no hay nadie delante.
- Usarlo dentro de un script.
- Qué hace falta para que trabaje en GitHub.
- Conectarlo con IntelliJ.

</div>

## Una pregunta, una respuesta

Con **`-p`**, Claude hace lo que le pides, escribe la respuesta y termina. No abre la pantalla de siempre:

```bash
claude -p "¿Qué hace precio.sh? Una frase"
```

También puede recibir lo que saca otra orden, con `|`:

```bash
cat errores.log | claude -p "Agrupa estos errores por causa y di cuántos hay de cada una"
```

Y su respuesta se puede guardar en un archivo, con `>`. Así Claude pasa a ser una orden más de la terminal.

Para seguir con la última conversación, añade `--continue`:

```bash
claude --continue -p "Ahora explícame la primera causa"
```

## Los permisos, por adelantado

Con `-p` no hay nadie que responda «sí». Leer los archivos del proyecto se puede siempre. Lo que necesite permiso **se deniega**, salvo que lo des al lanzarlo:

```bash
claude -p "Arregla el fallo de precio.sh" --allowedTools "Read,Edit,Bash(bash precio.sh *)"
```

Son las mismas reglas del capítulo 3. Da solo lo que haga falta: aquí puede editar y lanzar ese script, y ninguna otra orden que pida permiso.

<div class="aviso ojo">
<p class="aviso-titulo">Que termine sin error no significa que lo haya hecho</p>

Al probarlo sin `--allowedTools`, Claude explicó que no tenía permiso y no cambió nada. Aun así, la orden terminó con código `0`, como si todo hubiera ido bien. En un script, comprueba el resultado: que los tests pasan o que el archivo ha cambiado.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>-p</code> no pregunta si confías en la carpeta</p>

Los hooks y los servidores MCP del proyecto se ponen en marcha directamente. No lo uses en un proyecto ajeno sin mirar antes su `.claude/` y su `.mcp.json`.

</div>

## Una respuesta que entienda un programa

Con `--output-format json` llega la respuesta con datos sobre ella. Se leen con `jq`:

```bash
claude -p "¿Cuántos productos hay en precios.csv? Solo el número" --output-format json > respuesta.json
jq '{result, is_error, total_cost_usd}' respuesta.json
```

```json
{
  "result": "2",
  "is_error": false,
  "total_cost_usd": 0.0768624
}
```

- `result` es la respuesta.
- `is_error` dice si algo ha fallado, por ejemplo la conexión. Míralo antes de usar `result`.
- `total_cost_usd` es lo que costaría pagando por uso. Con una suscripción, se descuenta de tu límite.

Si necesitas siempre los mismos campos, descríbelos con `--json-schema`. Llegan en `structured_output`.

## Dentro de un script

Este revisa los cambios antes del commit y falla si encuentra algo:

```bash
#!/bin/bash
# Uso: revisar.sh
# Revisa los cambios sin commit y falla si hay algún problema
cambios=$(git diff)
if [ -z "$cambios" ]; then
  echo "No hay cambios que revisar"
  exit 0
fi
respuesta=$(echo "$cambios" | claude -p "Revisa este cambio. Si no hay fallos, responde solo OK. Si los hay, una línea por fallo." --allowedTools "Read")
echo "$respuesta"
[ "$respuesta" = "OK" ]
```

La última línea decide cómo termina el script: bien solo si la respuesta es exactamente `OK`. Si Claude no puede responder, también falla, que es lo prudente.

<div class="aviso consejo">
<p class="aviso-titulo">Para lo que tiene una respuesta exacta, usa un programa normal</p>

Claude puede contestar distinto dos veces y cada llamada gasta. Un test o un analizador de código son más rápidos y fiables. Deja a Claude lo que ellos no ven, como un comentario que ya no dice la verdad.

</div>

## En GitHub

**GitHub Actions** ejecuta tareas en los servidores de GitHub cuando pasa algo en tu repositorio. Con la acción de Claude Code puedes escribir esto en una incidencia o en un *pull request*, y Claude responde ahí:

```text
@claude corrige el error de redondeo que se describe arriba
```

Para montarlo tienes que ser administrador del repositorio y haber entrado en `gh`. Abre `claude` en el proyecto y escribe:

```text
/install-github-app
```

Te guía por estos pasos:

1. Instalar la aplicación de Claude en tu repositorio.
2. Elegir qué quieres: responder a `@claude`, revisar los *pull requests* o las dos cosas.
3. Elegir con qué se paga: tu suscripción o una clave de la API.
4. Aceptar el *pull request* que crea, con los archivos de `.github/workflows/`.

El archivo que responde a `@claude` se parece a este:

```yaml
name: Claude Code
on:
  issue_comment:
    types: [created]
  pull_request_review_comment:
    types: [created]
jobs:
  claude:
    if: contains(github.event.comment.body, '@claude')
    runs-on: ubuntu-latest
    permissions:
      contents: write
      pull-requests: write
      issues: write
      id-token: write
      actions: read
    steps:
      - uses: actions/checkout@v6
        with:
          fetch-depth: 1
      - uses: anthropics/claude-code-action@v1
        with:
          anthropic_api_key: ${{ secrets.ANTHROPIC_API_KEY }}
```

<div class="aviso ojo">
<p class="aviso-titulo">La clave va en los secretos de GitHub, nunca en el archivo</p>

`secrets.ANTHROPIC_API_KEY` es solo el nombre. El valor se guarda en el repositorio, en `Settings` → `Secrets and variables` → `Actions`. El asistente lo hace por ti.

</div>

De entrada, solo puede llamar a Claude quien tiene permiso de escritura en el repositorio. Revisa sus cambios antes de unirlos, como los de cualquier persona. Y ten en cuenta el gasto: cada ejecución usa minutos de GitHub y tokens de Claude.

## En IntelliJ

Hay un plugin para los programas de JetBrains: IntelliJ IDEA, PyCharm, WebStorm y otros. Usa el `claude` que ya tienes instalado.

1. Abre `Settings` → `Plugins` → `Marketplace` y busca **Claude Code**.
2. Pulsa `Install` y reinicia IntelliJ.
3. Abre la terminal de IntelliJ y escribe `claude`.

| Qué ganas | Cómo |
|---|---|
| Abrir Claude | `Ctrl+Esc` (en Mac, `Cmd+Esc`) |
| Ver los cambios en el comparador | Solo, al proponer una edición |
| Que sepa qué has seleccionado | Solo |
| Citar el archivo y las líneas | `Alt+Ctrl+K` (en Mac, `Cmd+Option+K`) |
| Que lea los errores que marca el editor | Pídeselo |

Si prefieres tu terminal de siempre, abre `claude` en la carpeta del proyecto y escribe `/ide` para conectarlo.

<div class="aviso consejo">
<p class="aviso-titulo">Si <code>Esc</code> no interrumpe a Claude</p>

En la terminal de IntelliJ, esa tecla devuelve el cursor al editor. Se cambia en `Settings` → `Tools` → `Terminal`, quitando `Move focus to the editor with Escape`.

</div>

## Práctica

Un script que calcula el precio con IVA, con un fallo, y una revisión automática. Necesitas `jq`.

```bash
mkdir -p ~/practicas-claude/cap14 && cd ~/practicas-claude/cap14
git init

cat > precio.sh <<'FIN'
#!/bin/bash
# Uso: precio.sh PRODUCTO
# Escribe el precio con IVA (21 %) en céntimos
sin_iva=$(grep "^$1," precios.csv | cut -d, -f2)
echo $((sin_iva * 121 / 10))
FIN

printf 'pan,100\nleche,200\n' > precios.csv

cat > errores.log <<'FIN'
10:02 ERROR pago rechazado: tarjeta caducada
10:05 ERROR pago rechazado: tarjeta caducada
10:09 ERROR no se encuentra precios.csv
FIN

git add . && git commit -m "Primera versión"
```

**Preguntar**

- [ ] Pasa `errores.log` a Claude y pide que agrupe los errores por causa.
- [ ] Pregunta cuántos productos hay en `precios.csv`, en JSON, y saca solo `result` con `jq -r .result`.

**Arreglar con los permisos justos**

- [ ] Lanza esto y mira que `git diff` no enseña nada:

```bash
claude -p "Arregla el fallo de precio.sh: el pan tiene que dar 121. Compruébalo"
```

- [ ] Mira con qué código terminó, con `echo $?` justo después de lanzarlo.
- [ ] Repítelo dando permiso para leer, editar y lanzar `bash precio.sh`. Comprueba que `bash precio.sh pan` da `121`.

**Revisar**

- [ ] Crea `revisar.sh` con el ejemplo del capítulo y lánzalo: `bash revisar.sh; echo "código $?"`. Con el arreglo bien hecho, tiene que salir `OK` y `código 0`.
- [ ] Estropéalo: `sed -i 's/121/112/' precio.sh` (en Mac, `sed -i '' …`). Lanza otra vez la revisión: tiene que decir el fallo y `código 1`.

<details class="aviso ejemplo">
<summary>Solución</summary>

Las órdenes:

```bash
cat errores.log | claude -p "Agrupa estos errores por causa y di cuántos hay de cada una"

claude -p "¿Cuántos productos hay en precios.csv? Solo el número" --output-format json | jq -r .result

claude -p "Arregla el fallo de precio.sh: el pan tiene que dar 121. Compruébalo con bash precio.sh pan" --allowedTools "Read,Edit,Bash(bash precio.sh *)"
```

El arreglo es dividir entre 100 y no entre 10. Sin permiso no se cambia nada, y el código es `0`.

Al estropearlo, la revisión respondió esto:

```text
precio.sh:5: el multiplicador está mal, con las cifras bailadas: 112 aplica un 12 % de IVA en lugar del 21 % que indica el comentario
código 1
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué hace <code>-p</code>?</summary>

Claude responde a una petición y termina, sin abrir la sesión.

</details>

<details class="aviso pregunta">
<summary>Lanzas <code>claude -p</code> para editar un archivo, termina con código <code>0</code> y el archivo sigue igual. ¿Qué ha pasado?</summary>

Que no tenía permiso. Hay que dárselo con `--allowedTools` y comprobar siempre el resultado.

</details>

<details class="aviso pregunta">
<summary>¿Por qué hay que mirar un proyecto ajeno antes de usar <code>-p</code> en él?</summary>

Porque no pregunta si confías en la carpeta: sus hooks y sus servidores MCP se ponen en marcha directamente.

</details>

<details class="aviso pregunta">
<summary>¿Dónde se guarda la clave para usar Claude en GitHub Actions?</summary>

En los secretos del repositorio.

</details>

<details class="aviso pregunta">
<summary>Tienes <code>claude</code> abierto en una terminal aparte. ¿Cómo lo conectas con IntelliJ?</summary>

Con `/ide`, en la misma carpeta del proyecto y con el plugin instalado.

</details>

## Has terminado el curso

Ya sabes usar cada pieza de Claude Code. Para no perderte, añádelas cuando las eches en falta y no antes:

1. Empieza con `CLAUDE.md` y los permisos.
2. Si repites la misma petición, haz una skill.
3. Si algo tiene que cumplirse siempre, pon un hook.
4. Si lo quieren otros proyectos, haz un plugin.

Para hacer bien estas piezas habrá otro curso, Claude Code avanzado, que todavía no está en la web.

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/14-chuleta.svg" alt="Lo que añade el capítulo 14 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `claude -p "…"` | Responde y termina |
| `cat x \| claude -p "…"` | Le pasa un texto |
| `--allowedTools "Edit"` | Permisos de antemano |
| `--output-format json` | Para un programa |
| `/install-github-app` | Claude en GitHub |
| `/ide` | Conecta con IntelliJ |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [uso desde programas](https://code.claude.com/docs/en/headless), [GitHub Actions](https://code.claude.com/docs/en/github-actions) y [JetBrains](https://code.claude.com/docs/en/jetbrains).
- Comprobado con Claude Code 2.1.358 en Linux y sin ajustes personales: las respuestas con `-p`, los permisos, el JSON y el script de revisión. `--continue`, GitHub Actions y el plugin de IntelliJ no se han probado: salen de la documentación.

</details>
