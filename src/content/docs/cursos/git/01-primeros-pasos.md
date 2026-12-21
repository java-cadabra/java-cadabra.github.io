---
title: "Primeros pasos con Git"
description: "Qué guarda Git, cómo decirle quién eres, crear un repositorio y hacer los dos primeros commits."
sidebar: {"order": 1, "label": "01 · Primeros pasos con Git", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué guarda Git y dónde.
- Decirle quién eres, una sola vez.
- Crear un repositorio.
- Hacer un commit y verlo en el historial.

</div>

## Qué es Git

Git guarda **versiones** de una carpeta. Cada vez que se lo pides, hace una foto de cómo están los archivos en ese momento. Puedes ver qué cambió, volver atrás y probar ideas sin miedo a perder nada.

- **Repositorio**: una carpeta de la que Git lleva el historial.
- **Commit**: una de esas fotos, con su autor, su fecha y un mensaje que explica el cambio.

Todo está en tu ordenador. No hace falta internet ni una cuenta en ningún sitio: GitHub sirve para compartir repositorios, y llega en el capítulo 09.

## Comprobar que está instalado

```bash
git --version
```

Si no lo tienes: en Linux, con el gestor de paquetes de tu distribución; en Windows, con el instalador de [git-scm.com](https://git-scm.com/downloads); en macOS, con Homebrew (`brew install git`).

## Decirle quién eres

Cada commit lleva el nombre y el correo de su autor. Se ponen una vez y valen para todos tus repositorios:

```bash
git config --global user.name "Ana Ruiz"
git config --global user.email "ana@example.com"
git config --global init.defaultBranch main
```

La tercera línea es el nombre de la primera rama de cada repositorio nuevo. Hoy Git la llama `master` y avisa, en inglés, de que Git 3.0 pasará a `main`, el nombre que ya usa GitHub. Qué es una rama se ve en el capítulo 05.

Para ver lo que tienes puesto:

```bash
git config list --show-origin
```

Las claves salen en minúsculas (`init.defaultbranch`), y es normal. En versiones antiguas de Git, la orden es `git config --list`; todavía funciona.

| Dónde | Para qué | Archivo |
|---|---|---|
| `--global` | Todos tus repositorios | Normalmente, `~/.gitconfig` |
| `--local` (por defecto) | Solo este | `.git/config` |

Si los dos dicen algo, gana el del repositorio. Así puedes usar un correo distinto en los proyectos del trabajo.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

El nombre y el correo quedan escritos en cada commit. Si publicas el repositorio, los puede leer cualquiera. GitHub te da un correo que no es el tuyo para evitarlo: está en los ajustes de tu cuenta, en *Emails*.

</div>

## Crear un repositorio

```bash
mkdir recetario
cd recetario
git init
```

```text
Inicializado repositorio Git vacío en /Users/ana/recetario/.git/
```

Si has puesto `init.defaultBranch`, la rama ya se llama `main`. Si no, tienes dos salidas: crear el repositorio con `git init -b main` o cambiarle el nombre después con `git branch -m main`.

Lo único que ha cambiado es que hay una carpeta nueva, `.git`. Está oculta (`ls -a` la enseña), y ahí dentro va todo lo de Git:

<img src="/img/cursos/git/01-primeros-pasos/dentro.svg" alt="Tus archivos y la carpeta .git, dentro de recetario" width="600" height="224" loading="lazy" />

*Tus archivos siguen siendo archivos normales. El historial entero vive en `.git`.*

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

Si borras `.git`, pierdes el historial y te quedas solo con los archivos como están ahora.

</div>

## Tu primer commit

Crea un archivo y pregunta a Git cómo lo ve:

```bash
echo '# Tortilla' > tortilla.md
git status
```

```text
En la rama main

No hay commits todavía

Archivos sin seguimiento:
  (usa "git add <archivo>..." para incluirlo a lo que será confirmado)
	tortilla.md

no hay nada agregado al commit pero hay archivos sin seguimiento presentes (usa "git add" para hacerles seguimiento)
```

`git status` es la orden que más vas a usar: dice en qué situación estás y qué puedes hacer. **Sin seguimiento** significa que Git ve el archivo, pero todavía no lo guarda.

Guardarlo son dos pasos:

```bash
git add tortilla.md
git commit -m "Añade la receta de tortilla"
```

```text
[main (commit-raíz) 0d42c75] Añade la receta de tortilla
 1 file changed, 1 insertion(+)
 create mode 100644 tortilla.md
```

1. `git add` elige qué va a entrar en el commit.
2. `git commit` lo guarda, con el mensaje que va detrás de `-m`.

Por qué son dos pasos y no uno es el capítulo siguiente.

<div class="aviso info">
<p class="aviso-titulo">Los mensajes, en tu idioma</p>

Git habla casi siempre el idioma de tu sistema. Cuando no queda nada por guardar, dice «nada para hacer commit, el árbol de trabajo está limpio» (en inglés, `nothing to commit, working tree clean`). «Árbol de trabajo», «directorio de trabajo» y «carpeta de trabajo» son lo mismo: la carpeta con tus archivos.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

Si olvidas `-m`, Git abre un editor para que escribas el mensaje. En muchos sistemas es Vim, un editor de terminal que se maneja con el teclado: para salir sin guardar, pulsa `Esc`, escribe `:q!` y pulsa Intro. Sin mensaje no hay commit. Puedes elegir otro editor con `git config --global core.editor "code --wait"` (este es Visual Studio Code).

</div>

## Ver el historial

```bash
git log
```

```text
commit 0d42c75a619654057c70d5abe21818405f11c4a0
Author: Ana Ruiz <ana@example.com>
Date:   Mon Dec 21 11:37:05 2026 +0100

    Añade la receta de tortilla
```

Esa cadena larga es el **identificador** del commit. Git lo calcula a partir de todo lo que lleva el commit, así que en la práctica no hay dos iguales. Casi siempre bastan los primeros caracteres:

```bash
git log --oneline
```

```text
0d42c75 Añade la receta de tortilla
```

Con un segundo commit, el historial es una cadena:

<img src="/img/cursos/git/01-primeros-pasos/historial.svg" alt="Dos commits: el segundo apunta al primero y main apunta al segundo" width="350" height="136" loading="lazy" />

*A y B son los dos commits. Cada uno recuerda cuál va antes, y por eso la flecha va hacia atrás. `main` está puesta en el último, y `HEAD` dice dónde estás tú.*

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

Fuera de un repositorio, casi cualquier orden da este error:

```text
fatal: no es un repositorio git (ni ninguno de los directorios superiores): .git
```

Lo que va entre paréntesis puede cambiar un poco. Suele ser que estás en otra carpeta. No lo arregles con `git init` sin mirar antes dónde estás: crearías un repositorio donde no toca.

</div>

## Práctica

Un recetario con dos recetas, cada una en su commit. Este capítulo no necesita preparación: el repositorio lo creas tú.

- [ ] Configura tu nombre, tu correo y `init.defaultBranch`, si no lo has hecho ya. Compruébalo con `git config list`.
- [ ] Crea una carpeta con `mkdir cap01`, entra en ella y conviértela en un repositorio, con la rama `main` (mira cuál tienes en la primera línea de `git status`).
- [ ] Crea `tortilla.md` con lo que quieras dentro y guárdalo en un commit con el mensaje `Añade la receta de tortilla`.
- [ ] Crea `gazpacho.md` y guárdalo en otro commit: `Añade la receta de gazpacho`.
- [ ] Mira el historial con `git log --oneline` y comprueba con `git status` que no queda nada por guardar.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap01`:

```bash
git init -b main
echo '# Tortilla' > tortilla.md
git add tortilla.md
git commit -m "Añade la receta de tortilla"
echo '# Gazpacho' > gazpacho.md
git add gazpacho.md
git commit -m "Añade la receta de gazpacho"
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué es un commit?</summary>

Una foto de los archivos en un momento, con su autor, su fecha, un mensaje y cuál es el commit anterior.

</details>

<details class="aviso pregunta">
<summary>¿Hace falta GitHub para usar Git?</summary>

No. El historial está en tu ordenador, en la carpeta `.git`. GitHub sirve para compartirlo.

</details>

<details class="aviso pregunta">
<summary>¿Qué pasa si borras la carpeta <code>.git</code>?</summary>

Pierdes todo el historial. Los archivos se quedan como estaban en ese momento.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>git config --global</code> y sin <code>--global</code>?</summary>

Con `--global` vale para todos tus repositorios; sin él, solo para el repositorio en el que estás, y ahí gana al global.

</details>

<details class="aviso pregunta">
<summary>¿Qué significa «archivos sin seguimiento»?</summary>

Que Git ve esos archivos, pero todavía no los guarda. Empiezan a guardarse con `git add` y un commit.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="299" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git init` | Crea el repositorio |
| `git config --global …` | Configura para todos |
| `git config list` | Lo que tienes puesto |
| `git status` | En qué situación estás |
| `git log --oneline` | Un commit por línea |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-init](https://git-scm.com/docs/git-init), [git-config](https://git-scm.com/docs/git-config), [git-commit](https://git-scm.com/docs/git-commit) y [git-log](https://git-scm.com/docs/git-log).
- *Pro Git*, en inglés: [qué es Git](https://git-scm.com/book/en/v2/Getting-Started-What-is-Git%3F) y [la primera configuración](https://git-scm.com/book/en/v2/Getting-Started-First-Time-Git-Setup).
- Documentación de GitHub: [el correo de tus commits](https://docs.github.com/es/account-and-profile/setting-up-and-managing-your-personal-account-on-github/managing-email-preferences/setting-your-commit-email-address).
- Comprobado con Git 2.56.1: las órdenes, sus salidas y los mensajes de error.

</details>
