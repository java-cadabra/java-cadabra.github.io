---
title: "Primeros pasos con Git"
description: "Qué guarda Git, cómo decirle quién eres, crear un repositorio y hacer los dos primeros commits."
sidebar: {"order": 1, "label": "01 · Primeros pasos con Git"}
---

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué guarda Git y dónde.
- Decirle quién eres, una sola vez.
- Crear un repositorio.
- Hacer un commit y verlo en el historial.

</div>

## Qué es Git

Git guarda las **versiones** de los archivos de un proyecto. Cada vez que se lo pides, hace una foto de cómo están en ese momento los archivos que le has dicho que siga. Puedes ver qué cambió, recuperar un archivo o el proyecto entero como estaba antes y probar ideas sin miedo a perder nada.

- **Repositorio**: una carpeta de la que Git lleva el historial.
- **Commit**: una de esas fotos, con su autor, su fecha y un mensaje que explica el cambio.

Todo está en tu ordenador. No hace falta internet ni una cuenta en ningún sitio: GitHub sirve para compartir repositorios, y llega en el capítulo 09.

## Comprobar que está instalado

```bash
git --version
```

Si no lo tienes: en Linux, con el gestor de paquetes de tu distribución; en Windows, con el instalador de [git-scm.com](https://git-scm.com/downloads); en macOS, con Homebrew (`brew install git`).

## Decirle quién eres

Cada commit lleva el nombre y el correo de su autor. Se ponen una vez y valen para todos tus repositorios. Pon los tuyos en lugar de los de Ana; si ya usas Git, mira antes lo que tienes con `git config list`:

```bash
git config --global user.name "Ana Ruiz"
git config --global user.email "ana@example.com"
```

Falta un ajuste más, que también se pone una sola vez: cómo se llamará la primera rama de cada repositorio que crees. Qué es una rama se ve en el capítulo 05; de momento, basta con el nombre:

```bash
git config --global init.defaultBranch main
```

Si no lo pones, Git la llama `master`. En Git 3.0 pasará a llamarse `main`, el nombre que ya usa GitHub, y es el que usa este curso. El ajuste solo afecta a los repositorios que crees a partir de ahora: los que ya tienes se quedan como están.

Para ver lo que tienes configurado:

```bash
git config list --show-origin
```

<div class="aviso info">
<p class="aviso-titulo">Si te quedas en una pantalla con <code>END</code> o <code>:</code> al final</p>

Pulsa `q` para salir. Cuando la salida es larga, Git la abre en un visor: te mueves con las flechas. También pasa con `git log` y `git diff`.

Para buscar un texto, escribe `/` y lo que buscas, y pulsa Intro: con `/user`, por ejemplo, salta a la primera línea que lleva `user`. Pulsa `n` para ir al siguiente sitio donde aparece ese mismo texto y `N` (mayúscula) para volver al anterior. Busca desde donde estás hacia abajo; si estás al final, pulsa antes `g` para volver al principio.

</div>

Aunque escribas `init.defaultBranch`, en la lista sale `init.defaultbranch`: Git no distingue mayúsculas en estos nombres y los enseña en minúsculas. Si lo buscas en el visor, escríbelo en minúsculas. En versiones antiguas de Git, la orden es `git config --list`; todavía funciona.

Git guarda la configuración en archivos de texto, y hay uno para todos tus repositorios y otro dentro de cada repositorio. Al poner un valor con `git config`, la opción que escribes decide en cuál se guarda:

| Opción | A qué repositorios afecta | Archivo donde se guarda |
|---|---|---|
| `--global` | A todos los tuyos | Normalmente, `~/.gitconfig` |
| `--local`, o ninguna opción | Solo a aquel en el que estás | `.git/config` |

Si el mismo dato está en los dos archivos, gana el del repositorio. Así puedes usar un correo distinto en un proyecto del trabajo: dentro de él, `git config user.email "ana@empresa.example"`, sin `--global`.

<div class="aviso ojo">
<p class="aviso-titulo">Tu correo queda a la vista en cada commit</p>

El nombre y el correo quedan escritos en cada commit. Si publicas el repositorio, los puede leer cualquiera. Si no quieres que se vea tu correo personal y tienes cuenta en GitHub, puedes usar el que GitHub crea para cada usuario, que acaba en `@users.noreply.github.com`. Para encontrarlo, entra en GitHub, pulsa tu foto de perfil y ve a *Settings* → *Emails* (o abre [github.com/settings/emails](https://github.com/settings/emails)). Se pone en `user.email` como cualquier otro. Si no tienes cuenta, déjalo para el capítulo 09.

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

La primera rama se llama `main` si antes has ejecutado `git config --global init.defaultBranch main`, del apartado «Decirle quién eres». Si te lo has saltado, Git enseña un aviso en inglés, con varias líneas que empiezan por `hint:`. No es un error: el repositorio se ha creado, pero su rama se llama `master`. Se arregla con dos órdenes, dentro de `recetario`:

```bash
git branch -m main
git config --global init.defaultBranch main
```

La primera le cambia el nombre a la rama de este repositorio. La segunda hace que los próximos nazcan ya con `main`, sin el aviso.

Lo único que `git init` ha añadido es una carpeta, `.git`. Está oculta (`ls -a` la enseña), y ahí dentro va todo lo de Git:

<img src="/img/cursos/git/01-primeros-pasos/dentro.svg" alt="Tus archivos y la carpeta .git, dentro de recetario" width="600" height="224" loading="lazy" />

*Tus archivos siguen siendo archivos normales. El historial entero vive en `.git`.*

<div class="aviso ojo">
<p class="aviso-titulo">No borres la carpeta <code>.git</code></p>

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

Guardarlo son dos pasos. El primero es `git add`, que elige qué va a entrar en el commit. Hazlo y vuelve a preguntar:

```bash
git add tortilla.md
git status
```

```text
En la rama main

No hay commits todavía

Cambios a ser confirmados:
  (usa "git rm --cached <archivo>..." para sacar del área de stage)
	nuevos archivos: tortilla.md
```

`tortilla.md` ha pasado de «Archivos sin seguimiento» a **«Cambios a ser confirmados»**: la lista de lo que entrará en el próximo commit. Aún no está en el historial, y por eso sigue diciendo «No hay commits todavía». Lo que va entre paréntesis es la orden para sacarlo de la lista si te has equivocado. No olvides `--cached`: es lo que hace que el archivo se quede en tu carpeta. Sin esa opción, `git rm` sirve para borrar archivos, aunque aquí se negaría, porque `tortilla.md` todavía no está en ningún commit.

El segundo paso es `git commit`, que guarda lo que hay en esa lista, con el mensaje que va detrás de `-m`:

```bash
git commit -m "Añade la receta de tortilla"
```

```text
[main (commit-raíz) 0d42c75] Añade la receta de tortilla
 1 file changed, 1 insertion(+)
 create mode 100644 tortilla.md
```

La primera línea dice en qué rama está el commit, los primeros caracteres de su identificador y el mensaje. «Commit-raíz» es el primero de un repositorio. Pregunta una vez más:

```bash
git status
```

```text
En la rama main
nada para hacer commit, el árbol de trabajo está limpio
```

El ciclo entero de un archivo nuevo es este:

| Qué haces | Cómo ve Git el archivo |
|---|---|
| Crearlo | Sin seguimiento |
| `git add` | Preparado para el próximo commit |
| `git commit` | Guardado en el historial |

Si más adelante cambias `tortilla.md`, se repiten los dos pasos: `git add` y `git commit`. Solo cambia el principio: como Git ya sigue el archivo, sale como «modificado», no como «sin seguimiento».

Por qué son dos pasos y no uno es el capítulo siguiente.

<div class="aviso info">
<p class="aviso-titulo">Los mensajes, en tu idioma</p>

Git habla casi siempre el idioma de tu sistema. Si te sale en inglés, «nada para hacer commit, el árbol de trabajo está limpio» es `nothing to commit, working tree clean`, y quiere decir que no queda nada por guardar. «Árbol de trabajo», «directorio de trabajo» y «carpeta de trabajo» son lo mismo: la carpeta con tus archivos.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Si olvidas <code>-m</code>, se abre un editor o sale un error</p>

Si olvidas `-m`, Git abre un editor para que escribas el mensaje. En muchos sistemas es Vim, un editor de terminal que se maneja con el teclado: para salir sin guardar, pulsa `Esc`, escribe `:q!` y pulsa Intro. Sin mensaje no hay commit.

Si escribes el mensaje pero te falta `-m`, como en `git commit "Añade la receta"`, no se abre el editor: Git cree que el mensaje es el nombre de un archivo y da este error:

```text
error: ruta especificada 'Añade la receta' no concordó con ningún archivo conocido por git
```

Repite la orden con `-m`; lo que habías preparado con `git add` sigue ahí.

</div>

<div class="aviso info">
<p class="aviso-titulo">Elegir el editor de los mensajes</p>

Si no te apañas con Vim, dile a Git qué editor quieres que abra. Se pone una vez y vale para todos tus repositorios. Por ejemplo, Visual Studio Code, si lo tienes instalado:

```bash
git config --global core.editor "code --wait"
```

Con `--wait`, Git espera a que escribas el mensaje, guardes y cierres la pestaña; entonces hace el commit. Si prefieres no salir de la terminal, `nano` es más sencillo que Vim: `git config --global core.editor nano`.

</div>

## Ver el historial

```bash
git log
```

```text
commit 0d42c75a619654057c70d5abe21818405f11c4a0 (HEAD -> main)
Author: Ana Ruiz <ana@example.com>
Date:   Mon Dec 21 11:37:05 2026 +0100

    Añade la receta de tortilla
```

Esa cadena larga es el **identificador** del commit. Git lo calcula a partir de todo lo que lleva el commit, así que en la práctica no hay dos iguales. Casi siempre bastan los primeros caracteres:

```bash
git log --oneline
```

```text
0d42c75 (HEAD -> main) Añade la receta de tortilla
```

Añade otra receta, con los mismos pasos que antes, y vuelve a mirar el historial:

```bash
echo '# Gazpacho' > gazpacho.md
git add gazpacho.md
git commit -m "Añade la receta de gazpacho"
git log --oneline
```

Las últimas líneas son el historial, con el commit más reciente arriba:

```text
062efc3 (HEAD -> main) Añade la receta de gazpacho
0d42c75 Añade la receta de tortilla
```

`(HEAD -> main)` no es parte del mensaje; lo añade Git para situarte:

- **`main`** es la rama, y señala siempre su último commit. Antes señalaba el de la tortilla; al hacer el del gazpacho, Git la ha movido a ese.
- **`HEAD`** eres tú: dice en qué rama estás trabajando. La flecha se lee «estás en `main`».

El mismo historial, dibujado:

<img src="/img/cursos/git/01-primeros-pasos/historial.svg" alt="Dos commits: el segundo apunta al primero y main apunta al segundo" width="350" height="136" loading="lazy" />

*A es la tortilla (`0d42c75`) y B, el gazpacho (`062efc3`). Cada commit recuerda cuál va antes, y por eso la flecha va hacia atrás. `HEAD` y `main` están en B, como en la primera línea de `git log --oneline`.*

<div class="aviso ojo">
<p class="aviso-titulo">«No es un repositorio git»: mira en qué carpeta estás</p>

Fuera de un repositorio, casi cualquier orden da este error:

```text
fatal: no es un repositorio git (ni ninguno de los directorios superiores): .git
```

Lo que va entre paréntesis puede cambiar un poco. Suele ser que estás en otra carpeta. No lo arregles con `git init` sin mirar antes dónde estás (`pwd` te lo dice): crearías un repositorio donde no toca.

Si ya lo has creado donde no era, por ejemplo en tu carpeta de usuario, mira la ruta que enseñó `git init`: acaba en `.git`, y esa es la única carpeta que hay que borrar. Si dijo `/Users/ana/.git/`, sería `rm -rf /Users/ana/.git`. Tus archivos no se tocan. Hazlo solo si lo acabas de crear: en un repositorio con commits, perderías el historial.

</div>

<div class="aviso info">
<p class="aviso-titulo">Borrar un repositorio de prueba</p>

Un repositorio es una carpeta: si la borras, desaparece con todo su historial. En Linux y macOS, `rm -r recetario` pregunta por muchos archivos de `.git`, uno a uno, porque Git los guarda como de solo lectura. Para borrarlo de una vez, sal de la carpeta y usa `rm -rf recetario`. No pregunta nada ni pasa por la papelera, así que revisa bien el nombre antes de pulsar Intro.

</div>

## Práctica

Un recetario con dos recetas, cada una en su commit. Este capítulo no necesita preparación: el repositorio lo creas tú.

<div class="aviso info">
<p class="aviso-titulo">El símbolo <code>~</code></p>

Se llama **virgulilla** (en inglés, *tilde*) y es una abreviatura de tu carpeta de usuario: la que lleva tu nombre dentro de `/home`, en Linux, o de `/Users`, en macOS. En un teclado español se escribe con `AltGr` + `4` en Linux y en Windows, y con `Option` + `ñ` en macOS. Si no aparece al momento, pulsa después la barra espaciadora.

</div>

- [ ] Configura tu nombre, tu correo y `init.defaultBranch`, si no lo has hecho ya. Compruébalo con `git config list`.
- [ ] Crea la carpeta, entra en ella y conviértela en un repositorio:

  ```bash
  mkdir -p ~/practicas-git/cap01
  cd ~/practicas-git/cap01
  pwd
  git init
  ```

  `mkdir -p` crea las carpetas que faltan y no toca las que ya tienes. No te saltes el `cd`: `git init` crea el repositorio en la carpeta donde estás. `pwd` te dice cuál es, y tiene que acabar en `practicas-git/cap01`. Después, mira con `git status` que la rama es `main`.
- [ ] Crea `tortilla.md` con lo que quieras dentro y guárdalo en un commit con el mensaje `Añade la receta de tortilla`.
- [ ] Crea `gazpacho.md` y guárdalo en otro commit: `Añade la receta de gazpacho`.
- [ ] Mira el historial con `git log --oneline` y comprueba con `git status` que no queda nada por guardar.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Ejecuta estas órdenes dentro de `cap01`. La primera lleva `-b main` para que la rama se llame `main` aunque no hayas configurado `init.defaultBranch`; si ya lo has hecho, basta con `git init`.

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

<img src="/img/cursos/git/01-primeros-pasos/chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="299" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git init` | Crea el repositorio |
| `git config --global …` | Configura para todos |
| `git config list` | Lo que tienes configurado |
| `git status` | En qué situación estás |
| `git add archivo` | Prepara el cambio |
| `git commit -m "…"` | Guarda lo preparado |
| `git log --oneline` | Un commit por línea |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-init](https://git-scm.com/docs/git-init), [git-config](https://git-scm.com/docs/git-config), [git-commit](https://git-scm.com/docs/git-commit) y [git-log](https://git-scm.com/docs/git-log).
- *Pro Git*, en inglés: [qué es Git](https://git-scm.com/book/en/v2/Getting-Started-What-is-Git%3F) y [la primera configuración](https://git-scm.com/book/en/v2/Getting-Started-First-Time-Git-Setup).
- Documentación de GitHub: [el correo de tus commits](https://docs.github.com/es/account-and-profile/setting-up-and-managing-your-personal-account-on-github/managing-email-preferences/setting-your-commit-email-address).
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error.

</details>
