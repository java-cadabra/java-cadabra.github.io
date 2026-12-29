---
title: "Git por dentro"
description: "Qué guarda Git en la carpeta .git: objetos y referencias, un commit hecho pieza a pieza, y cómo limpia y comprime el repositorio."
sidebar: {"order": 15, "label": "15 · Git por dentro", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué hay en la carpeta `.git`.
- Los cuatro tipos de objeto con los que Git lo guarda todo.
- Qué es de verdad una rama.
- Por qué un commit no se puede cambiar.
- Cómo limpia y comprime Git el repositorio.

</div>

Se puede usar Git durante años sin saber esto. Pero por dentro es muy sencillo, y al verlo encajan muchas cosas de los capítulos anteriores: por qué crear una rama no cuesta nada, por qué `--amend` cambia el identificador o por qué casi todo se recupera.

<div class="aviso ojo">
<p class="aviso-titulo">Mirar, sí; tocar, no</p>

Lee lo que quieras de `.git`, pero no edites ni borres sus archivos a mano. Hay órdenes para todo.

</div>

## Qué hay en `.git`

```bash
ls .git
```

| Archivo o carpeta | Qué es |
|---|---|
| `HEAD` | En qué rama estás |
| `refs/` | Las ramas y las etiquetas |
| `objects/` | Todo el contenido |
| `index` | Lo que tienes preparado |
| `config` | La configuración de este repositorio |
| `logs/` | El reflog |

Lo importante son las dos ideas de siempre: **objetos**, que guardan el contenido, y **referencias**, que les ponen nombre.

## Los objetos

Todo lo que guarda Git es uno de estos cuatro:

| Tipo | Qué guarda |
|---|---|
| *blob* | El contenido de un archivo, sin su nombre |
| *tree* (árbol) | Una carpeta: la lista de nombres, y qué objeto es cada uno |
| *commit* | Un árbol, sus padres, autor, fechas y mensaje |
| *tag* | Una etiqueta anotada |

<img src="/img/cursos/git/15-git-por-dentro/objetos.svg" alt="De la rama al commit, del commit al árbol y del árbol al contenido" width="640" height="84" loading="lazy" />

*Cada flecha es un identificador escrito dentro del objeto anterior.*

`git cat-file` los enseña: con `-t`, el tipo, y con `-p`, lo que hay dentro. Sigue la cadena desde `main`:

```bash
git cat-file -p main
```

```text
tree 60572ecad5ce7f453dfb6ed805704eb3f769ad0f
parent c35ebc0d4b7c487b3754992703fb014d0d0bf892
parent 492f1859683a3ee3cfa4f58a4f616943a51ceda8
author Ana Ruiz <ana@example.com> 1796124600 +0100
committer Ana Ruiz <ana@example.com> 1796124600 +0100

Merge branch 'envios'
```

Eso es un commit entero. Tiene dos padres porque es una fusión. **No guarda los cambios, sino una foto completa**: el árbol. La diferencia que ves con `git show` la calcula Git al compararlo con el padre.

```bash
git ls-tree -r main
```

```text
100644 blob e3dfaafe2e9b2a883ae0b10b47ee451c4beb2272	Envio.java
100644 blob defa1c01a4bd13540d708fe059b73773a4dc85e6	README.md
100644 blob defa1c01a4bd13540d708fe059b73773a4dc85e6	docs/portada.md
100644 blob 29864502ae4241880a11088f02aa6ac19a82e0f3	tienda.properties
```

`README.md` y `docs/portada.md` tienen el mismo identificador porque su contenido es idéntico: Git lo guarda **una sola vez**. Por eso una foto completa en cada commit no ocupa tanto: lo que no ha cambiado es el mismo objeto que en el commit anterior.

## El identificador sale del contenido

El identificador de un objeto se calcula a partir de lo que lleva dentro. El mismo contenido da siempre el mismo, en cualquier ordenador:

```bash
echo '# Tienda' | git hash-object --stdin
```

```text
defa1c01a4bd13540d708fe059b73773a4dc85e6
```

De aquí sale casi todo lo demás:

- **Un commit no se puede cambiar.** Si cambias el mensaje, cambia el contenido y, con él, el identificador: es otro commit. Es lo que hace `--amend`.
- **Cambiar uno cambia los siguientes.** Cada commit lleva escrito el identificador de su padre. Por eso un rebase hace copias de todos los que van detrás.
- **Si algo se estropea, se nota.** El contenido ya no coincide con su nombre. `git fsck` revisa el repositorio entero.

<div class="aviso info">
<p class="aviso-titulo">SHA-1 y SHA-256</p>

La cuenta que da el identificador se llama SHA-1 y produce 40 caracteres. Git también admite SHA-256, más seguro y con 64, que será el de los repositorios nuevos a partir de Git 3.0. Para tu día a día no cambia nada.

</div>

## Las referencias

Una rama es un nombre para un commit, y nada más. En un repositorio recién hecho puedes verlo:

```bash
cat .git/HEAD
cat .git/refs/heads/main
```

```text
ref: refs/heads/main
a676e5ad52fa68cd7ec4df9db022e0bbc3914086
```

`HEAD` dice «estoy en `main`», y `main` es un archivo con un identificador. Crear una rama es escribir una línea; borrarla, quitarla. Al hacer un commit, Git escribe en ese archivo el identificador del nuevo.

Las etiquetas están en `refs/tags/`, y las ramas del servidor, en `refs/remotes/origin/`. Con `--detach`, `HEAD` lleva directamente un identificador, sin rama.

<div class="aviso info">
<p class="aviso-titulo">A veces el archivo no está</p>

Al hacer limpieza, Git junta las referencias en un solo archivo, `.git/packed-refs`. Hay además un formato nuevo, *reftable*, que no usa un archivo por rama y que será el de los repositorios nuevos en Git 3.0. Para preguntar por una rama, usa siempre `git rev-parse main`, que vale en todos los casos.

</div>

## Un commit, pieza a pieza

Entre `git add` y `git commit` pasan cuatro cosas: `git add` guarda el contenido, y `git commit` hace el árbol, el commit y mueve la rama. Esas tres puedes hacerlas tú, con las órdenes de bajo nivel:

```bash
git add nota.txt
git write-tree
```

```text
d9b345c3799a56da379941fb261d1aeeae80b614
```

`git add` ya guarda el contenido como *blob* y lo apunta en lo preparado. `git write-tree` convierte lo preparado en un árbol y te da su identificador. Con él se hace el commit, diciendo cuál es su padre:

```bash
git commit-tree d9b345c -p main -m "Hecho a mano"
```

```text
1ab210a8a7c11951fafc9242b58acf8537017597
```

El commit existe, pero nadie lo señala. Falta ponerle una rama:

```bash
git update-ref refs/heads/a-mano 1ab210a
```

Es la única vez en el curso que usarás estas órdenes. Sirven para ver que no hay magia: contenido, árbol, commit y nombre.

## Limpieza

Cada objeto nace como un archivo suelto, comprimido, en `.git/objects`. Con el tiempo hay miles, y Git los junta en un **paquete** (*pack*), donde las versiones parecidas de un archivo se guardan como diferencias. Mira cómo está el tuyo:

```bash
git count-objects -vH
```

`count` son los sueltos, `in-pack` los que están en paquetes y `size-pack` lo que ocupan.

**No tienes que hacer nada**: órdenes como `commit`, `fetch` o `merge` lanzan esa limpieza solas, por detrás, cuando hace falta. Si quieres hacerla ahora:

```bash
git gc
```

De paso borra los objetos a los que ya no llega ningún nombre, ni rama, ni etiqueta, ni reflog, si tienen más de dos semanas. Por eso lo del capítulo 13 tiene un plazo: mientras un commit esté en el reflog, no se toca.

<div class="aviso info">
<p class="aviso-titulo">Repositorios muy grandes</p>

`git maintenance start` programa en tu sistema un mantenimiento más ligero, que va por partes y no borra nada, para que las órdenes de todos los días vayan más rápidas. Se hace dentro de cada repositorio que lo necesite, y a cambio apaga ahí la limpieza automática. Para volver atrás: `git maintenance unregister` y `git config --unset maintenance.auto`. En un proyecto normal no te hace falta.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Borrar un archivo enorme no libera el sitio</p>

Un archivo enorme guardado por error sigue ocupando sitio aunque lo borres en el commit siguiente: el commit antiguo lo necesita. Si aún no lo has compartido, quítalo de ese commit (capítulo 13). Si ya lo has subido, hay que reescribir el historial de todos: es otra razón para tener bien el `.gitignore` desde el principio.

</div>

## Práctica

Una tienda pequeña para mirarla por dentro y hacer un commit sin `git commit`. Sigue el orden: algunas respuestas cambian después.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap15.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap15.sh
  mkdir cap15 && cd cap15 && bash ../cap15.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap15`, para no guardarlo en un commit sin querer.

- [ ] Crea `respuestas.txt` con estas cinco líneas, con la respuesta detrás de los dos puntos:

  | Línea | Qué hay que averiguar |
  |---|---|
  | `head:` | qué hay escrito en `.git/HEAD` |
  | `etiqueta:` | de qué tipo es el objeto `v1.0.0` |
  | `padres:` | cuántos padres tiene el último commit de `main` |
  | `igual:` | qué archivo comparte *blob* con `README.md` |
  | `arbol:` | el identificador del árbol del último commit de `main` |

- [ ] Crea una rama `copia` en el mismo commit que `main`, con `git update-ref`.
- [ ] Crea `nota.txt` con lo que quieras y haz con él un commit pieza a pieza, con el mensaje `Hecho a mano` y `main` como padre. Prepara solo `nota.txt`, no `respuestas.txt`. Ponle la rama `a-mano` y ve a ella.
- [ ] Mira `git count-objects -vH`, haz limpieza con `git gc` y vuelve a mirarlo.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Las órdenes para averiguarlo, dentro de `cap15`:

```bash
cat .git/HEAD
git cat-file -t v1.0.0
git cat-file -p main
git ls-tree -r main
```

Y `respuestas.txt`:

```text
head: ref: refs/heads/main
etiqueta: tag
padres: 2
igual: docs/portada.md
arbol: 60572ec
```

Las ramas, el commit y la limpieza:

```bash
git update-ref refs/heads/copia main
echo 'Hecho pieza a pieza' > nota.txt
git add nota.txt
git write-tree
git commit-tree d9b345c -p main -m "Hecho a mano"    # con el árbol que te haya dado
git update-ref refs/heads/a-mano 1ab210a             # con el commit que te haya dado
git switch a-mano
git gc
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué es una rama, por dentro?</summary>

Un nombre que guarda el identificador de un commit.

</details>

<details class="aviso pregunta">
<summary>¿Un commit guarda los cambios?</summary>

No. Guarda una foto completa, el árbol. Los cambios se calculan al compararlo con su padre.

</details>

<details class="aviso pregunta">
<summary>¿Dónde está el nombre de un archivo, en el <em>blob</em> o en el árbol?</summary>

En el árbol. El *blob* solo tiene el contenido, y por eso dos archivos iguales comparten uno.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>git commit --amend</code> cambia el identificador?</summary>

Porque el identificador se calcula con el contenido del commit. Si cambia algo, sale otro.

</details>

<details class="aviso pregunta">
<summary>¿Hay que hacer <code>git gc</code> de vez en cuando?</summary>

No. Git lo hace solo cuando hace falta.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/15-chuleta.svg" alt="Lo que añade el capítulo 15 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git cat-file -p c` | Lo que hay en un objeto |
| `git ls-tree -r main` | Los archivos de un commit |
| `git rev-parse main` | A qué commit apunta |
| `git count-objects -vH` | Cuánto ocupa |
| `git gc` | Limpia y comprime |
| `git fsck` | Busca daños |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [gitcore-tutorial](https://git-scm.com/docs/gitcore-tutorial), [git-cat-file](https://git-scm.com/docs/git-cat-file), [gitrepository-layout](https://git-scm.com/docs/gitrepository-layout), [git-gc](https://git-scm.com/docs/git-gc) y [git-maintenance](https://git-scm.com/docs/git-maintenance).
- *Pro Git*, en inglés: [los objetos de Git](https://git-scm.com/book/en/v2/Git-Internals-Git-Objects) y [las referencias](https://git-scm.com/book/en/v2/Git-Internals-Git-References).
- Comprobado con Git 2.98.0: las órdenes y sus salidas.

</details>
