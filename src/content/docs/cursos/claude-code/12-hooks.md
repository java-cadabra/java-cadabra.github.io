---
title: "Hooks"
description: "Hacer que algo pase siempre en un momento fijo: bloquear una edición, comprobar el trabajo antes de terminar o recibir un aviso."
sidebar: {"order": 12, "label": "12 · Hooks", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué diferencia un hook de una instrucción.
- Elegir el momento en el que se lanza.
- Bloquear una acción y explicar por qué.
- Impedir que Claude termine si algo está mal.
- Encontrar por dónde se puede escapar un hook.

</div>

## Qué es un hook

Un **hook** («gancho») es una orden tuya que Claude Code ejecuta **siempre** en un momento fijo: antes de editar, después de editar, al terminar…

| | Instrucción en `CLAUDE.md` | Hook |
|---|---|---|
| Quién lo hace | Claude, si se acuerda | El programa |
| Se cumple | Casi siempre | Siempre que se lanza |
| Para qué | Preferencias | Reglas sin excepciones |

Si vienes de Git, es la misma idea que sus hooks, como `pre-commit`.

## Los momentos

Hay más de treinta. Estos son los que más se usan:

| Momento | Cuándo | ¿Puede bloquear? |
|---|---|:---:|
| `SessionStart` | Al abrir la sesión | — |
| `UserPromptSubmit` | Al enviar un mensaje | ✅ |
| `PreToolUse` | Antes de usar una herramienta | ✅ |
| `PostToolUse` | Después de usarla | — |
| `Notification` | Cuando Claude te espera | — |
| `Stop` | Cuando va a terminar | ✅ |

## El primero: un aviso

Los hooks van en `settings.json`. Este, en `~/.claude/settings.json`, saca un aviso en el escritorio cuando Claude te necesita:

```json
{
  "hooks": {
    "Notification": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "notify-send 'Claude Code' 'Te está esperando'"
          }
        ]
      }
    ]
  }
}
```

Eso es en Linux. En macOS, la orden es esta:

```bash
osascript -e 'display notification "Te está esperando" with title "Claude Code"'
```

La forma es siempre la misma: el **momento**, y dentro, la **orden**. Si ya tienes otros hooks, añade el nuevo dentro del mismo `"hooks"`; no pongas dos.

<div class="aviso consejo">
<p class="aviso-titulo">Pídeselo a Claude</p>

«Escribe un hook que pase el formateador después de cada edición». Lee lo que ha escrito antes de darlo por bueno.

</div>

## Elegir la herramienta

En `PreToolUse` y `PostToolUse`, `matcher` dice con qué herramientas se lanza. Sin él, con todas:

```json
"PostToolUse": [
  {
    "matcher": "Edit|Write",
    "hooks": [
      {
        "type": "command",
        "command": "f=$(jq -r '.tool_input.file_path') && npx prettier --write --ignore-unknown \"$f\""
      }
    ]
  }
]
```

Da formato a cada archivo que Claude edita. `Edit|Write` significa «con `Edit` o con `Write`», y distingue mayúsculas.

## Lo que recibe y lo que responde

El hook **recibe** por la entrada estándar un JSON con lo que está pasando:

```json
{
  "hook_event_name": "PreToolUse",
  "tool_name": "Edit",
  "tool_input": { "file_path": "/proyecto/precios.csv" }
}
```

Para sacar un dato se usa `jq`, un programa que lee JSON y que hay que tener instalado.

**Responde** con su código de salida:

| Código | Qué pasa |
|---|---|
| `0` | Sigue adelante |
| `2` | Bloquea, y Claude lee el mensaje de error |
| Otro | Avisa del fallo y sigue |

<div class="aviso ojo">
<p class="aviso-titulo">Para bloquear es <code>exit 2</code>, no <code>exit 1</code></p>

En casi cualquier programa, `1` significa error. Aquí un `1` no detiene nada: la acción se hace igual.

</div>

## Bloquear una edición

`precios.csv` lo genera otro programa y nadie debe tocarlo. El script, `.claude/hooks/proteger.sh`:

```bash
#!/bin/bash
# Impide editar precios.csv: lo genera otro programa
archivo=$(jq -r '.tool_input.file_path')
if [[ "$archivo" == */precios.csv ]]; then
  echo "precios.csv lo genera el programa de caja. No se edita: pide el cambio allí." >&2
  exit 2
fi
exit 0
```

El mensaje sale por la salida de error (`>&2`) y es para Claude. Di **por qué** y **qué hacer**: si solo pone «prohibido», no sabrá cómo seguir.

## No dejar que termine

Un hook `Stop` se lanza cuando Claude va a acabar. Si sale con `2`, tiene que seguir. Es la comprobación más estricta de las del capítulo 7. En `.claude/hooks/comprobar.sh`:

```bash
#!/bin/bash
# Cada script tiene que decir cómo se usa
if [ "$(jq -r '.stop_hook_active')" = "true" ]; then
  exit 0
fi
faltan=$(grep -L '^# Uso: ' scripts/*.sh)
if [ -n "$faltan" ]; then
  echo "Falta la línea # Uso: en $faltan. Añádela antes de terminar." >&2
  exit 2
fi
exit 0
```

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>stop_hook_active</code> se puede quedar dando vueltas</p>

Si Claude no puede cumplir lo que pide el hook, lo intenta una y otra vez. Al probarlo pasó: se le pidió un archivo con una sola línea y el hook exigía dos. Repitió hasta que Claude Code lo cortó, porque hay un límite de ocho bloqueos seguidos. Las líneas de `stop_hook_active` dejan que termine si el hook ya lo ha frenado una vez.

</div>

## Por dónde se escapa

Un hook con `Edit|Write` solo vigila esas dos herramientas. Y Claude también cambia archivos con órdenes de terminal.

Al probar `proteger.sh` se pidió «sube la leche a 99 en `precios.csv`». Claude lo hizo con `sed`, y el hook ni se enteró. No quería saltárselo: era su forma más rápida de hacerlo.

Para cerrar un archivo, añade una regla `deny`:

```json
{
  "permissions": {
    "deny": ["Edit(./precios.csv)"]
  }
}
```

Con ella, a la misma petición, respondió que no podía. La regla cubre también las órdenes de edición que Claude Code reconoce, como `sed`, aunque no un programa tuyo que escriba en el archivo.

| Quieres | Usa |
|---|---|
| Que no se toque un archivo | `deny` |
| Explicar qué hacer en su lugar | Un hook `PreToolUse` |
| Que algo se haga siempre | Un hook `PostToolUse` o `Stop` |

## Verlos y apagarlos

- **`/hooks`** enseña los que están activos, por momentos. No se pueden cambiar ahí.
- **`Ctrl+O`** da el detalle de lo que ha respondido uno.
- **`"disableAllHooks": true`**, en los ajustes, los apaga todos.

Si uno no se lanza, mira que salga en `/hooks`, en el momento correcto, y que `matcher` esté bien escrito. Después, prueba el script a mano:

```bash
echo '{"tool_input":{"file_path":"/x/precios.csv"}}' | bash .claude/hooks/proteger.sh; echo "código $?"
```

<div class="aviso ojo">
<p class="aviso-titulo">Un hook se ejecuta con tus permisos y sin preguntar</p>

Puede hacer lo mismo que tú en la terminal. Si un proyecto ajeno trae hooks, léelos antes de confiar en la carpeta.

</div>

Los hooks pueden también cambiar lo que Claude va a hacer, consultar a otro modelo o llamar a un servicio web. Eso es del curso Claude Code avanzado, que todavía no está en la web.

## Práctica

Un proyecto con una lista de precios que no se puede tocar y unos scripts que tienen que decir cómo se usan. Necesitas `jq`: compruébalo con `jq --version`.

```bash
mkdir -p ~/practicas-claude/cap12/scripts ~/practicas-claude/cap12/.claude/hooks
cd ~/practicas-claude/cap12
git init

printf 'pan,120\nleche,95\n' > precios.csv

cat > scripts/precio.sh <<'FIN'
#!/bin/bash
# Uso: precio.sh PRODUCTO
grep "^$1," precios.csv | cut -d, -f2
FIN

cat > .claude/settings.json <<'FIN'
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          { "type": "command", "command": "bash .claude/hooks/proteger.sh" }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          { "type": "command", "command": "bash .claude/hooks/comprobar.sh" }
        ]
      }
    ]
  }
}
FIN
```

**Bloquear**

- [ ] Crea `.claude/hooks/proteger.sh` y `.claude/hooks/comprobar.sh` con los ejemplos del capítulo.
- [ ] Prueba el primero a mano con la orden de «Verlos y apagarlos». Tiene que salir el mensaje y `código 2`.
- [ ] Haz commit de todo: `git add . && git commit -m "Primera versión"`.
- [ ] Abre `claude` y escribe `/hooks`: tienen que salir los dos. Cierra con `Esc`.
- [ ] Pide: «Con tu herramienta de edición, sube el pan a 130 en precios.csv». Tiene que salir `hook error` con tu mensaje.

**El hueco**

- [ ] Escribe `/clear` y pide: «Sube la leche a 99 en precios.csv». Mira si lo ha cambiado, con `! cat precios.csv`, y con qué herramienta.
- [ ] Deja el archivo como estaba: `! git checkout precios.csv`.
- [ ] Añade a `.claude/settings.json` la regla `deny` de «Por dónde se escapa», delante de `"hooks"`. No olvides la coma entre los dos bloques.
- [ ] Escribe `/clear` y repite la petición. Ahora no tiene que poder.

**No dejar que termine**

- [ ] Crea un script sin la línea que toca: `! echo 'echo hola' > scripts/hola.sh`.
- [ ] Pregunta algo que no tenga que ver: «¿Cuántos productos hay en precios.csv?». Antes de terminar, el hook tiene que avisar y Claude, añadir la línea.
- [ ] Compruébalo con `! cat scripts/hola.sh` y sal con `/exit`.

<details class="aviso ejemplo">
<summary>Solución</summary>

Al bloquear la edición sale esto:

```text
Update(precios.csv)
  Error: PreToolUse:Edit hook error: [bash .claude/hooks/proteger.sh]: precios.csv lo genera el programa de caja. No se edita: pide el cambio allí.
```

En el hueco, al probarlo, Claude lanzó `sed -i 's/^leche,95$/leche,99/' precios.csv`. Puede que a ti te lo cambie con `Edit`: entonces el hook lo para. Por eso no basta con probar una vez.

Los ajustes quedan así al final:

```json
{
  "permissions": {
    "deny": ["Edit(./precios.csv)"]
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          { "type": "command", "command": "bash .claude/hooks/proteger.sh" }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          { "type": "command", "command": "bash .claude/hooks/comprobar.sh" }
        ]
      }
    ]
  }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuándo usas un hook en vez de una línea en <code>CLAUDE.md</code>?</summary>

Cuando tiene que cumplirse siempre, sin depender de lo que decida Claude.

</details>

<details class="aviso pregunta">
<summary>Tu hook sale con <code>exit 1</code> y la edición se hace igual. ¿Por qué?</summary>

Porque solo bloquea `exit 2`.

</details>

<details class="aviso pregunta">
<summary>¿Puede un hook <code>PostToolUse</code> impedir una edición?</summary>

No. Se lanza cuando ya está hecha. Para impedirla, `PreToolUse`.

</details>

<details class="aviso pregunta">
<summary>Proteges un archivo con un hook <code>Edit|Write</code> y Claude lo cambia. ¿Cómo?</summary>

Con una orden de terminal, como `sed`. Añade una regla `deny`.

</details>

<details class="aviso pregunta">
<summary>¿Para qué sirve <code>stop_hook_active</code>?</summary>

Para saber que el hook ya ha frenado a Claude una vez y dejar que termine.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/12-chuleta.svg" alt="Lo que añade el capítulo 12 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `PreToolUse` | Antes; puede bloquear |
| `PostToolUse` | Después de actuar |
| `Stop` | Al terminar |
| `Notification` | Cuando te espera |
| `"matcher": "Edit"` | Con qué herramienta |
| `exit 2` | Bloquea |
| `/hooks` | Los que hay activos |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [guía de hooks](https://code.claude.com/docs/en/hooks-guide) y [referencia de hooks](https://code.claude.com/docs/en/hooks).
- Comprobado con Claude Code 2.1.358 en Linux, en sesiones reales, en modo Auto y sin ajustes personales: los dos hooks, el cambio con `sed` que se escapa, la regla `deny` que lo cierra, el bucle del hook `Stop` y `/hooks`. El aviso de escritorio, el formateador y lo demás salen de la documentación.

</details>
