---
title: "Primeros pasos con Claude Code"
description: "Instalar Claude Code, abrir una sesión, pedir una explicación y un cambio, revisarlo y salir."
sidebar: {"order": 1, "label": "01 · Primeros pasos con Claude Code", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Instalar Claude Code y comprobar que funciona.
- Abrir, continuar y cerrar una sesión.
- Pedir una explicación y un cambio, y revisar el resultado.
- Usar los tres prefijos: `/`, `@` y `!`.

</div>

## Qué es Claude Code

Claude Code es un **agente**: además de responder con texto, lee archivos, los edita y ejecuta órdenes en tu proyecto. Tú describes el resultado que quieres y Claude decide qué archivos leer y qué pasos dar.

Se puede usar desde la terminal, la aplicación de escritorio, VS Code, los IDE de JetBrains y la web. Este curso usa la **terminal**.

<div class="aviso ojo">
<p class="aviso-titulo">Hace falta una cuenta de pago</p>

Sirve una suscripción a Claude (Pro, Max, Ultra, Team o Enterprise) o una cuenta de Claude Console, que se paga por uso. El plan gratuito de claude.ai no incluye Claude Code.

</div>

## Instalar y comprobar

El instalador nativo es el método recomendado. En Linux, macOS y WSL:

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

En Windows, desde PowerShell:

```powershell
irm https://claude.ai/install.ps1 | iex
```

Mientras descarga no enseña ningún avance: es normal. Cuando termine, abre una terminal nueva y comprueba que responde:

```bash
claude --version   # muestra la versión instalada
claude doctor      # revisa la instalación y la configuración, sin cambiar nada
claude update      # actualiza a la última versión
```

Con el instalador nativo, Claude Code se actualiza solo en segundo plano. Con Homebrew, WinGet o los paquetes de Linux (apt, dnf, apk), no: hay que actualizarlo con el propio gestor.

<div class="aviso info">
<p class="aviso-titulo">Si la terminal no encuentra <code>claude</code></p>

La carpeta donde se ha instalado no está en el `PATH`, la lista de carpetas en las que la terminal busca los programas. Los pasos para arreglarlo están en la [guía de problemas de instalación](https://code.claude.com/docs/en/troubleshoot-install#command-not-found-claude-after-installation), en inglés.

</div>

## Abrir una sesión

Claude Code trabaja sobre la carpeta desde la que se abre, así que entra primero en el proyecto:

```bash
cd ~/ruta/del/proyecto
claude
```

La primera vez que lo usas, abre el navegador para que inicies sesión. Después guarda las credenciales. Para cambiar de cuenta, escribe `/login` dentro de la sesión.

La primera vez que lo abres **en cada carpeta** te pregunta si te fías de ella (`Trust this folder?`), porque sus archivos pueden traer configuración que ejecute código. Viene marcada la opción `No, exit`: si el proyecto es tuyo o lo conoces, baja con `↓` a `Yes, I trust this folder` y pulsa `Enter`.

Hay otras formas de empezar:

| Orden | Para qué |
|---|---|
| `claude "explica este proyecto"` | Abrir la sesión con una primera petición |
| `claude -p "explica este proyecto"` | Recibir la respuesta y salir, sin sesión |
| `claude -c` | Seguir la última conversación de esta carpeta |
| `claude -r` | Elegir una conversación anterior |

## Hacer la primera pregunta

Empieza por preguntas que no cambian nada:

```text
¿Qué hace este proyecto?
¿Dónde está el punto de entrada?
Explícame la estructura de carpetas
```

No hace falta adjuntar los archivos: Claude lee los que necesita. Si ya sabes cuál interesa, menciónalo con `@` para ir directo.

También puedes preguntarle por el propio Claude Code, por ejemplo «¿cómo creo una skill?».

## Pedir el primer cambio

Describe el resultado con detalle. Cuanto más concreta es la petición, menos tiene que suponer Claude:

| Petición vaga | Petición concreta |
|---|---|
| Arregla el error | Arregla el error del login: la pantalla queda en blanco al escribir mal la contraseña |
| Añade validación | Comprueba que el email del registro no esté vacío y tenga formato correcto, y añade un test |

Las tareas grandes salen mejor divididas en pasos numerados, y después de que Claude haya explorado el código afectado.

Al terminar, revisa los cambios con `/diff`. Enseña todo lo que no está en un commit: lo que ha tocado Claude y lo que hayas tocado tú. Según tu terminal, se abre al lado de la conversación o encima del cuadro de escribir.

<div class="aviso ojo">
<p class="aviso-titulo">Claude puede actuar sin preguntar</p>

Las sesiones de terminal empiezan normalmente en modo **Auto**: en vez de pedirte permiso cada vez, otro modelo revisa las acciones y bloquea las arriesgadas. El modo se ve debajo del cuadro de escribir (`auto mode on`). Pulsa `Shift+Tab` para cambiarlo. En **Manual** (`manual mode on`), Claude pregunta antes de editar archivos y de ejecutar casi cualquier orden. Los modos se estudian en el capítulo 3.

</div>

## Corregir el rumbo

Si el primer intento no es lo que querías, explícalo y sigue desde ahí. No hace falta esperar a que termine:

- **`Esc`** detiene a Claude y conserva lo que ya ha hecho.
- **Escribir y pulsar `Enter`** mientras trabaja deja el mensaje en cola. Si Claude está usando herramientas, lo lee en cuanto terminan y puede corregir el rumbo.

Si te arrepientes de un mensaje en cola, `↑` lo devuelve al cuadro para editarlo o borrarlo.

## Los tres prefijos

| Prefijo | Qué hace | Ejemplo |
|---|---|---|
| `/` | Abre el menú de órdenes y skills | `/help` |
| `@` | Menciona un archivo o una carpeta | `Explica @README.md` |
| `!` | Ejecuta una orden de terminal | `! git status` |

La salida de una orden con `!` se añade a la conversación y Claude responde a ella. Por eso `! npm test` o `! mvn test` sirven para lanzar los tests y recibir una explicación de los fallos. Se ejecuta **sin pedir permiso**, porque la has escrito tú, y la respuesta gasta lo mismo que un mensaje normal.

Otras tres ayudas al escribir: `Tab` acepta la sugerencia, `↑` y `↓` recorren las peticiones anteriores, y `?` con el cuadro vacío enseña los atajos.

## Usar Git conversando

```text
¿Qué archivos he cambiado?
Enséñame los últimos 5 commits
Crea una rama llamada feature/validacion-email
Haz un commit de mis cambios con un mensaje descriptivo
```

## Empezar de nuevo y salir

- `/clear` empieza una conversación vacía. La anterior no se pierde: se recupera con `/resume`.
- `/exit` cierra Claude Code. Pulsar `Ctrl+D` dos veces seguidas hace lo mismo.

<div class="aviso consejo">
<p class="aviso-titulo">Una tarea, una conversación</p>

Usa `/clear` al cambiar de tarea. Así la conversación nueva no arrastra lo que ya no hace falta.

</div>

## Práctica

Vas a trabajar en un proyecto de dos archivos. Necesitas Git y una terminal con Bash; en Windows sirven WSL y Git Bash. Si Git te pide tu nombre y tu correo al hacer el commit, configúralos y repite la última línea.

```bash
mkdir -p ~/practicas-claude/cap01 && cd ~/practicas-claude/cap01
git init
printf '#!/bin/bash\necho "Hola, $1"\n' > saludo.sh
echo "# Saludo" > README.md
git add . && git commit -m "Primera versión"
```

- [ ] Comprueba la instalación con `claude --version` y `claude doctor`.
- [ ] Abre `claude` en esa carpeta y acepta que te fías de ella.
- [ ] Pregunta qué hace el proyecto. Después, pide que te explique `@saludo.sh`.
- [ ] Escribe `! git status` y mira cómo responde Claude.
- [ ] Pulsa `Shift+Tab` hasta que ponga `manual mode on`.
- [ ] Pide que `saludo.sh` salude a «mundo» cuando se ejecuta sin escribir un nombre. Lee el cambio que propone antes de aprobarlo.
- [ ] Revísalo con `/diff` y compruébalo tú: `! bash saludo.sh` tiene que responder `Hola, mundo`.
- [ ] Sal con `/exit`, vuelve con `claude -c` y pide que deshaga el cambio.
- [ ] Corrígelo tú: `! git status` tiene que decir que no hay nada pendiente, y `! bash saludo.sh` vuelve a responder `Hola, ` sin nombre.

<details class="aviso ejemplo">
<summary>Solución</summary>

No hay una única petición buena. Esta funciona: «Si ejecuto saludo.sh sin escribir un nombre, saluda a "mundo". No cambies nada más».

Lo normal es que Claude cambie una sola línea:

```bash
echo "Hola, ${1:-mundo}"
```

`${1:-mundo}` es el primer dato que escribes detrás de la orden o, si no hay ninguno, `mundo`. En modo Manual te habrá preguntado al menos una vez: para editar el archivo y, si ha querido probarlo, también para ejecutarlo.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿En qué se diferencian <code>claude &quot;tarea&quot;</code> y <code>claude -p &quot;tarea&quot;</code>?</summary>

El primero abre una sesión con esa petición. El segundo responde y termina.

</details>

<details class="aviso pregunta">
<summary>¿En qué se diferencian <code>claude -c</code> y <code>claude -r</code>?</summary>

`-c` sigue la última conversación de la carpeta. `-r` deja elegir cuál.

</details>

<details class="aviso pregunta">
<summary>¿Se pierde la conversación al usar <code>/clear</code>?</summary>

No. Empieza una nueva y vacía, y la anterior se recupera con `/resume`.

</details>

<details class="aviso pregunta">
<summary>¿Cómo corriges a Claude mientras trabaja sin detenerlo?</summary>

Escribiendo la corrección y pulsando `Enter`. Para detenerlo, `Esc`.

</details>

<details class="aviso pregunta">
<summary>¿Quién aprueba una orden escrita con <code>!</code>?</summary>

Nadie: la has escrito tú, así que se ejecuta directamente.

</details>

<details class="aviso pregunta">
<summary>Acabas de abrir una sesión y Claude edita un archivo sin preguntarte. ¿Por qué?</summary>

Porque la sesión está en modo Auto. Con `Shift+Tab` pasas a Manual, y entonces pregunta.

</details>

## Para la chuleta

<img src="/img/cursos/claude-code/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="432" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `claude` | Abre una sesión aquí |
| `claude -p "tarea"` | Responde y termina |
| `claude -c` | Sigue la última |
| `claude -r` | Elige una anterior |
| `claude doctor` | Revisa la instalación |
| `claude update` | Actualiza |
| `/diff` | Cambios sin commit |
| `/clear` | Conversación vacía |
| `/resume` | Vuelve a una anterior |
| `/exit` | Cierra Claude Code |
| `@archivo` | Menciona un archivo |
| `! orden` | Ejecuta sin preguntar |
| `Esc` | Detiene a Claude |
| `Shift+Tab` | Cambia de modo |
| `?` | Enseña los atajos |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Claude Code, en inglés: [inicio rápido](https://code.claude.com/docs/en/quickstart), [instalación](https://code.claude.com/docs/en/setup), [modo interactivo](https://code.claude.com/docs/en/interactive-mode), [órdenes de terminal](https://code.claude.com/docs/en/cli-reference) y [modos de permisos](https://code.claude.com/docs/en/permission-modes).
- Comprobado con Claude Code 2.1.357 en Linux, en una sesión real: la pregunta de confianza, el cambio de modo, `!`, `/diff`, `/clear`, `/resume`, `claude -c`, `?`, las dos formas de salir y los cambios de la práctica. La instalación, Windows y lo demás salen de la documentación.

</details>
