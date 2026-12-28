---
title: "Sesiones y puntos de control"
description: "Dar nombre a las sesiones, reabrirlas, ramificar una conversación y deshacer cambios con los puntos de control, sabiendo qué no se puede deshacer."
sidebar: {"order": 4, "label": "04 · Sesiones y puntos de control", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Dar nombre a una sesión y volver a ella.
- Ramificar una conversación para probar otro camino.
- Deshacer cambios y volver atrás con `/rewind`.
- Reconocer qué no se puede deshacer así.

</div>

## Qué es una sesión

Una **sesión** es una conversación guardada, unida a la carpeta en la que la abriste. Se guarda sola, en tu ordenador, mientras trabajas: puedes cerrar la terminal y seguir otro día.

Las sesiones están en `~/.claude/projects/` y se borran pasados unos 30 días. Si una conversación te importa, expórtala:

```text
/export charla.txt
```

<div class="aviso info">
<p class="aviso-titulo">Una sesión no guarda tus archivos</p>

Guarda la conversación. Los archivos son los que haya en la carpeta cuando vuelvas, aunque hayas cambiado de rama de Git entre medias.

</div>

## Dar nombre

Si no le pones nombre, Claude Code se inventa un título a partir de tu primer mensaje. Con uno tuyo la encuentras antes:

| Cuándo | Cómo |
|---|---|
| Al abrirla | `claude -n iva` |
| Dentro | `/rename iva` |

El nombre aparece en la línea de encima del cuadro de escribir.

## Volver a una sesión

Ya conoces `claude -c`, que sigue la última, y `claude -r`, que deja elegir. Con un nombre vas directo:

```bash
claude -r iva
```

Dentro de una sesión, `/resume` abre la misma lista. Estas teclas ayudan cuando es larga:

| Tecla | Qué hace |
|---|---|
| Escribir | Filtra |
| `Espacio` | Enseña el contenido |
| `Ctrl+R` | Cambia el nombre |
| `Ctrl+A` | Enseña las de todos los proyectos |
| `Enter` | La abre |

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: no abras la misma sesión en dos terminales</p>

Las dos escriben en el mismo archivo, y al volver pueden faltar mensajes. Si quieres seguir por dos caminos, ramifica.

</div>

## Ramificar

`/branch` hace una copia de la conversación y te pasa a ella. La original se queda como estaba:

```text
/branch iva-decimales
```

Sirve para probar otra solución sin perder el hilo de la primera. Para volver a la original, `/resume` y la eliges. Desde la terminal, lo mismo se hace con `claude -c --fork-session`.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: se copia la conversación, no los archivos</p>

`/branch` no es una rama de Git. Las dos conversaciones ven la misma carpeta y los mismos archivos. Si vas a cambiar código en las dos, crea también una rama de Git.

</div>

## Los puntos de control

Cada vez que envías un mensaje, Claude Code guarda un **punto de control**: cómo estaban, antes de ese mensaje, los archivos que Claude ha ido editando. Con `/rewind` vuelves a uno. También se abre pulsando `Esc` dos veces con el cuadro vacío.

Primero eliges el mensaje. Vuelves al momento **anterior** a enviarlo:

```text
Rewind
Restore the code and/or conversation to the point before…

  Arregla precio.sh para que el IVA sea del 21 %
  precio.sh +1 -1
  Añade a README.md una línea con un ejemplo de uso
  README.md +2
❯ (current)
```

Después, qué recuperar:

| Opción | Archivos | Conversación |
|---|:---:|:---:|
| `Restore code and conversation` | Vuelven | Vuelve |
| `Restore conversation` | Se quedan | Vuelve |
| `Restore code` | Vuelven | Se queda |

- **Las dos cosas**: Claude ha ido por mal camino y quieres repetir la petición de otra forma. El mensaje vuelve al cuadro para que lo edites.
- **Solo la conversación**: el código está bien, pero la charla se ha enredado.
- **Solo el código**: quieres deshacer los cambios y hablar de por qué no valían.

Las opciones `Summarize…` no deshacen nada: resumen una parte de la conversación para liberar contexto.

## Lo que no se puede deshacer

Los puntos de control siguen los archivos que Claude cambia con su **herramienta de edición**. Quedan fuera:

- **Lo que hacen las órdenes de terminal** (`rm`, `mv`, `sed`, un generador de código), salvo en archivos que Claude ya hubiera editado antes con su herramienta.
- **Lo que está fuera de tu carpeta**: una base de datos, un despliegue, un `git push`.
- **Casi todo lo que editan los subagentes**, que se estudian en el capítulo 10.

Y hay un riesgo en sentido contrario: un archivo se recupera entero. Si después de ese punto lo cambiaste **tú**, pierdes también tu cambio.

<div class="aviso consejo">
<p class="aviso-titulo">Git es la red de verdad</p>

Los puntos de control son para deshacer los últimos minutos. Haz un commit antes de un cambio grande: con eso recuperas cualquier archivo que ya estuviera en Git, lo haya tocado quien lo haya tocado.

</div>

## Práctica

```bash
cd ~/practicas-claude
git clone cap02 cap04 && cd cap04
claude -n iva --permission-mode acceptEdits
```

- [ ] Pide: «Arregla precio.sh para que el IVA sea del 21 %. Usa tu herramienta de edición y no ejecutes nada».
- [ ] Pide: «Añade a README.md una línea con un ejemplo de uso, con tu herramienta de edición».
- [ ] Pide: «Con una orden de terminal, sin tu herramienta de edición, crea notas.txt con la palabra pendiente». Acéptala.
- [ ] Escribe `/rewind`, sube hasta el mensaje del `README.md` y elige `Restore code and conversation`.
- [ ] Borra el mensaje que ha vuelto al cuadro y escribe `! git status --short`. Fíjate en qué se ha deshecho y qué no.
- [ ] Pide: «Resume en una frase qué hace precio.sh». Al enviar un mensaje, la vuelta atrás queda guardada.
- [ ] Escribe `/branch iva-decimales` y mira cómo cambia el nombre de encima del cuadro.
- [ ] Pregunta: «¿Qué cambiarías para admitir céntimos? No edites nada».
- [ ] Escribe `/resume iva` para volver a la original: esa pregunta no está.
- [ ] Sal con `/exit` y reábrela desde la terminal con `claude -r iva`.

<details class="aviso ejemplo">
<summary>Solución</summary>

Tras `/rewind`, `git status` enseña esto:

```text
 M precio.sh
?? notas.txt
```

- `precio.sh` sigue arreglado, porque ese cambio es anterior al punto elegido.
- `README.md` ya no sale: ha vuelto a como estaba.
- `notas.txt` sigue ahí, aunque es posterior. Lo creó una orden de terminal y `/rewind` no lo deshace. El propio menú lo avisa: `Bash changes to other files are not undone`.

Si `README.md` no se hubiera deshecho, mira con `Ctrl+O` si Claude lo cambió con `Update` o con `Bash`.

</details>

<div class="aviso ojo">
<p class="aviso-titulo">Si vuelven mensajes que habías deshecho</p>

Si cierras justo después de `/rewind`, sin enviar antes otro mensaje a Claude, al reabrir la sesión reaparecen los mensajes deshechos. Los archivos siguen como los dejaste. Repite `/rewind` con `Restore conversation` y envía un mensaje antes de salir.

</div>

## Repaso

<details class="aviso pregunta">
<summary>¿En qué se diferencian <code>/branch</code> y una rama de Git?</summary>

`/branch` copia la conversación. Una rama de Git separa los archivos. No hacen lo mismo y se pueden combinar.

</details>

<details class="aviso pregunta">
<summary>Claude ha borrado un archivo con <code>rm</code>. ¿Lo recupera <code>/rewind</code>?</summary>

Normalmente no, porque lo hizo una orden de terminal. Si estaba en un commit, lo recuperas con Git.

</details>

<details class="aviso pregunta">
<summary>El código ha quedado bien, pero la conversación se ha llenado de intentos. ¿Qué eliges en <code>/rewind</code>?</summary>

`Restore conversation`: los archivos se quedan como están.

</details>

<details class="aviso pregunta">
<summary>Has editado a mano un archivo que Claude también había tocado. ¿Qué pasa si restauras un punto anterior?</summary>

El archivo vuelve entero a aquel momento y pierdes tu cambio. Haz antes un commit.

</details>

<details class="aviso pregunta">
<summary>¿Cómo vuelves a una sesión llamada <code>iva</code>?</summary>

Con `claude -r iva` desde la terminal, o con `/resume iva` dentro de otra sesión.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `claude -n nombre` | Abre con nombre |
| `/rename nombre` | Cambia el nombre |
| `claude -r nombre` | Vuelve a esa sesión |
| `/branch nombre` | Copia la conversación |
| `/rewind` | Vuelve a un punto |
| `Esc Esc` | Lo mismo que /rewind |
| `/export archivo` | Guarda la charla |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [sesiones](https://code.claude.com/docs/en/sessions) y [puntos de control](https://code.claude.com/docs/en/checkpointing).
- Comprobado con Claude Code 2.1.358 en Linux, en una sesión real: `-n`, `/rename`, `/rewind` y lo que deja sin deshacer, `/branch`, la lista de `/resume`, `claude -r` con nombre, `/export` y los mensajes que reaparecen al cerrar justo después de `/rewind`. Lo demás sale de la documentación.

</details>
