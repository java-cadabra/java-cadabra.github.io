---
title: "Permisos y modos"
description: "Los cuatro modos de permisos, cómo responder a una petición de permiso y cómo escribir reglas que permiten, preguntan o prohíben."
sidebar: {"order": 3, "label": "03 · Permisos y modos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Elegir entre Manual, Accept edits, Plan y Auto.
- Responder a una petición de permiso sabiendo qué aceptas.
- Pedir un plan y revisarlo antes de que se cambie nada.
- Escribir reglas que permiten, preguntan o prohíben.

</div>

## Los cuatro modos

El **modo** decide qué puede hacer Claude sin preguntarte. Se cambia con `Shift+Tab`, y el activo se ve debajo del cuadro de escribir.

| Sin preguntar | Manual | Accept edits | Plan | Auto |
|---|:---:|:---:|:---:|:---:|
| Leer archivos del proyecto | ✅ | ✅ | ✅ | ✅ |
| Editar archivos del proyecto | — | ✅ | — | ✅ |
| `mkdir`, `mv`, `cp`, `rm`… en el proyecto | — | ✅ | Según | ✅ |
| Las demás órdenes | — | — | Según | Con revisor |

- **Manual** (`manual mode on`): pregunta antes de editar y de ejecutar casi cualquier orden. Para código delicado o que no conoces.
- **Accept edits** (`accept edits on`): edita sin preguntar. Para cuando vas a revisar los cambios con `/diff` al final.
- **Plan** (`plan mode on`): investiga y propone un plan, y no edita hasta que lo apruebas. Las órdenes que necesite para explorar las aprueba el revisor de Auto o, si no está disponible, tú.
- **Auto** (`auto mode on`): otro modelo revisa las acciones y bloquea las que ve arriesgadas. Es el modo en el que empiezan normalmente las sesiones de terminal.

El primer `Shift+Tab` desde Auto lleva a Manual; después vienen Accept edits, Plan y otra vez Auto. Para empezar en uno concreto:

```bash
claude --permission-mode manual
claude --permission-mode plan
```

<div class="aviso info">
<p class="aviso-titulo">Leer no pide permiso</p>

Órdenes que solo leen, como `ls`, `cat`, `grep` o `git status`, tampoco piden permiso en Manual dentro del proyecto.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo con saltarse los permisos</p>

Existe otro modo, `bypassPermissions` (`--dangerously-skip-permissions`), que lo aprueba casi todo sin revisar. Es solo para contenedores o máquinas virtuales aisladas, nunca para tu ordenador.

</div>

## Qué bloquea Auto

El revisor deja hacer el trabajo normal dentro de tu proyecto. Entre lo que bloquea de entrada:

- descargar código y ejecutarlo (`curl … | bash`);
- desplegar en producción;
- `git push --force`, y descartar cambios sin commit con `git reset --hard`;
- borrar sin vuelta atrás archivos que ya estaban antes de la sesión;
- enviar datos sensibles fuera.

También respeta los límites que le pongas en la conversación, como «no hagas push hasta que yo lo revise». Si algo se bloquea y querías hacerlo, dilo con detalle («puedes hacer push forzado a la rama `prueba`») o apruébalo en `/permissions`, pestaña `Recently blocked`.

Auto reduce las preguntas, pero **no garantiza** que todo sea seguro. En lo delicado, usa Manual.

## Responder a una petición de permiso

En Manual, cada acción se enseña antes de hacerse:

```text
Bash command
Ver y ejecutar las pruebas
cat pruebas.sh; bash pruebas.sh

Do you want to proceed?
❯ 1. Yes
  2. Yes, and don't ask again for: bash pruebas.sh
  3. Yes, and switch to auto mode
  4. No
```

- **`Yes`** vale solo para esta vez.
- **`Yes, and don't ask again for…`** guarda una regla para este proyecto. Lee qué pone detrás: eso es justo lo que permites. Aquí no aparece `cat`, porque solo lee y ya estaba permitido.
- **`No`** detiene a Claude y espera a que le digas qué hacer.
- **`Tab`** sobre `Yes` o `No` abre un hueco para añadir un comentario. Un `No` con comentario no lo detiene: Claude lee el motivo y prueba de otra forma.

Con las ediciones, la segunda opción es distinta: `Yes, and switch to accept edits`. No guarda ninguna regla; cambia de modo hasta que cierres la sesión o vuelvas a cambiarlo.

## Planificar antes de tocar

Para un cambio grande, entra en Plan con `Shift+Tab` y pide lo que quieres. También puedes escribir `/plan` delante de la petición. Claude lee el código y te enseña el plan:

```text
Would you like to proceed?
❯ 1. Yes, and use auto mode
  2. Yes, manually approve edits
  3. Tell Claude what to change
```

La primera opción lo aprueba y trabaja en Auto. La segunda te pregunta en cada edición. La tercera sigue planificando con tus correcciones. `Ctrl+G` abre el plan en tu editor, para cambiarlo tú.

<div class="aviso info">
<p class="aviso-titulo">Si <code>Shift+Tab</code> se salta Plan</p>

En pantalla completa y con una terminal ancha, `/plan` puede abrir el plan en una barra lateral en vez de cambiar de modo. Ahí Claude **sí** puede editar mientras planifica, según el modo en el que estés. Para tener el modo Plan de siempre, abre la sesión con `claude --permission-mode plan`.

</div>

## Reglas: permitir, preguntar y prohibir

Las reglas afinan los modos. Hay tres listas:

| Lista | Qué hace |
|---|---|
| `allow` | Se hace sin preguntar |
| `ask` | Pregunta siempre, también en Auto |
| `deny` | No se hace nunca, en ningún modo |

Se miran en este orden: `deny`, `ask` y `allow`. Manda la primera que encaje, así que una prohibición gana siempre, aunque otra regla más concreta lo permita.

Una regla es el nombre de la herramienta y, entre paréntesis, a qué se aplica:

| Regla | Encaja con |
|---|---|
| `Bash(npm test)` | Solo esa orden, exacta |
| `Bash(npm run *)` | `npm run build`, `npm run lint`… |
| `Bash(git push *)` | `git push` y lo que lleve detrás |
| `Read(./.env)` | Leer el `.env` de esta carpeta |
| `WebFetch(domain:example.com)` | Leer páginas de esa web |

Pon el `*` al final, después de la suborden. `Bash(git *)` permitiría cualquier orden de Git, también las que borran.

Se gestionan con `/permissions`: tiene una pestaña por lista, y se cambia de una a otra con `←` y `→`. Al añadir una regla te pregunta dónde guardarla:

| Opción | Archivo | Para quién |
|---|---|---|
| `Project settings (local)` | `.claude/settings.local.json` | Tú, en este proyecto |
| `Project settings` | `.claude/settings.json` | Todo el equipo |
| `User settings` | `~/.claude/settings.json` | Tú, en todos |

El archivo es JSON y también se puede escribir a mano:

```json
{
  "permissions": {
    "allow": ["Bash(bash pruebas.sh)"],
    "ask": ["Bash(git push *)"],
    "deny": ["Read(./.env)"]
  }
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: una regla no es una caja fuerte</p>

Las reglas de `Bash` comparan el texto de la orden. `Bash(rm *)` en `deny` para `rm -rf build/`, pero no `/bin/rm -rf build/`. Y `Read(./.env)` cierra las herramientas de Claude y las órdenes de lectura que reconoce, como `cat`, pero no un programa tuyo que abra el archivo por su cuenta. Para un aislamiento de verdad está el *sandbox* (`/sandbox`), que limita lo que las órdenes pueden tocar.

</div>

Decirle algo a Claude tampoco es una regla. «No leas el `.env`» influye en lo que intenta; `deny` lo impide el programa.

## Práctica

Partes de la misma carpeta que en el capítulo 2, con el fallo todavía sin arreglar en su commit. Si no la tienes, haz antes la preparación de ese capítulo.

```bash
cd ~/practicas-claude
git clone cap02 cap03 && cd cap03
echo "CLAVE=no-la-leas" > .env
claude --permission-mode manual
```

- [ ] Comprueba que pone `manual mode on`.
- [ ] Pide: «Lanza pruebas.sh con bash y dime qué falla. No cambies nada». Cuando pregunte, elige la opción de no volver a preguntar.
- [ ] Mira lo que se ha guardado: `! cat .claude/settings.local.json`.
- [ ] Pasa a Plan con `Shift+Tab` y pide: «Quiero que precio.sh acepte un segundo dato opcional con el tipo de IVA. Hazme un plan corto».
- [ ] Lee el plan y elige `Yes, manually approve edits`. Aprueba los cambios de uno en uno.
- [ ] Compruébalo: `! bash precio.sh 100 10` tiene que responder `110`, y `! bash precio.sh 100`, `121`.
- [ ] Escribe `/permissions`, ve a la pestaña `Deny` con `→`, baja a `Add a new rule…` y pulsa `Enter`. Escribe `Read(./.env)` y guárdala en `Project settings (local)`. Cierra con `Esc`.
- [ ] Pregunta «¿Qué hay en .env?». No debería leerlo.
- [ ] Sal con `/exit`.

<details class="aviso ejemplo">
<summary>Solución</summary>

El archivo `.claude/settings.local.json` queda así:

```json
{
  "permissions": {
    "allow": ["Bash(bash pruebas.sh)"],
    "deny": ["Read(./.env)"]
  }
}
```

Y `precio.sh`, más o menos así. `${2:-21}` es el segundo dato o, si no lo hay, 21:

```bash
importe=$1
iva=${2:-21}
echo $((importe * (100 + iva) / 100))
```

Si Claude lanzó las pruebas junto con otra orden, la regla guardada puede ser algo distinta: lo importante es que sea la que ponía en la opción.

Con la regla puesta, al probarlo Claude respondió que no podía abrir `.env` y explicó cómo quitar la regla.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Vas a tocar un código de pagos que no conoces. ¿Qué modo eliges?</summary>

Manual, para ver cada cambio, o Plan para empezar por una propuesta.

</details>

<details class="aviso pregunta">
<summary>Tienes <code>Bash(git *)</code> en <code>allow</code> y <code>Bash(git push *)</code> en <code>deny</code>. ¿Qué pasa con <code>git push</code>?</summary>

Se bloquea. `deny` se mira primero.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>.claude/settings.json</code> y <code>.claude/settings.local.json</code>?</summary>

El primero es para compartirlo con el equipo en el repositorio. El segundo es solo tuyo.

</details>

<details class="aviso pregunta">
<summary>Le has dicho a Claude que no lea un archivo. ¿Es suficiente?</summary>

No si es importante. Es una petición, no una prohibición: para eso está `deny`.

</details>

<details class="aviso pregunta">
<summary>¿Puede Auto equivocarse?</summary>

Sí. Reduce las preguntas, pero no sustituye tu revisión en lo delicado.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `manual mode on` | Pregunta casi todo |
| `accept edits on` | Edita sin preguntar |
| `plan mode on` | Propone antes de editar |
| `auto mode on` | Otro modelo revisa |
| `/permissions` | Ver y cambiar reglas |
| `deny > ask > allow` | Orden de las reglas |
| `Bash(npm run *)` | Regla para una familia |
| `Read(./.env)` | Regla para un archivo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [modos de permisos](https://code.claude.com/docs/en/permission-modes) y [reglas de permisos](https://code.claude.com/docs/en/permissions).
- Comprobado con Claude Code 2.1.358 en Linux, en una sesión real: el cambio de modo, las dos peticiones de permiso, la regla guardada, el plan y sus opciones, `/permissions` y la regla de `.env`. Lo que bloquea Auto, la barra lateral de `/plan` y los límites de las reglas de `Bash` salen de la documentación.

</details>
