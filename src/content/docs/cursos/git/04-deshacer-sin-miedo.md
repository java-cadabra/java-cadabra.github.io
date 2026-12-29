---
title: "Deshacer sin miedo"
description: "Descartar un cambio, sacarlo de lo preparado, arreglar el último commit y deshacer uno antiguo, sabiendo qué se puede recuperar y qué no."
sidebar: {"order": 4, "label": "04 · Deshacer sin miedo", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Descartar un cambio que no quieres.
- Sacar algo de lo preparado sin perderlo.
- Arreglar el último commit.
- Deshacer un commit antiguo sin borrar el historial.
- Qué se puede recuperar y qué no.

</div>

Lo primero es saber **dónde está** lo que quieres deshacer. `git status` te lo dice:

| Está en… | Usa |
|---|---|
| la carpeta, sin preparar | `git restore archivo` |
| lo preparado | `git restore --staged archivo` |
| el último commit, sin compartir | `git commit --amend` |
| un commit cualquiera | `git revert commit` |

## `git restore`: copiar hacia atrás

`git add` y `git commit` llevan los cambios hacia el historial. `git restore` hace el camino contrario:

<img src="/img/cursos/git/04-deshacer-sin-miedo/zonas.svg" alt="Las tres formas de git restore, de derecha a izquierda" width="690" height="270" loading="lazy" />

*Cada forma copia un archivo de una zona a otra, encima de lo que hubiera.*

### Descartar un cambio

```bash
git restore tienda.properties
```

El archivo vuelve a como estaba en lo preparado. Si no habías preparado nada, es como estaba en el último commit.

<div class="aviso ojo">
<p class="aviso-titulo">Lo que descartas con <code>git restore</code> no se recupera</p>

Lo que descartas así **no se puede recuperar** con Git: nunca llegó a guardarse. Mira antes `git diff tienda.properties`. Y cuidado con `git restore .`, que descarta los de la carpeta en la que estás y todo lo que hay dentro.

</div>

### Sacar algo de lo preparado

```bash
git restore --staged ideas.txt
```

No pierdes nada: el archivo de tu carpeta no cambia, solo deja de estar en la lista de lo que entrará en el commit.

### Traer un archivo de otro commit

```bash
git restore --source=HEAD~2 Precio.java
```

`Precio.java` queda como estaba hace dos commits. Es un cambio más en tu carpeta: si te convence, lo guardas con un commit. Si el archivo tenía cambios sin guardar, se pierden.

<div class="aviso info">
<p class="aviso-titulo">En tutoriales antiguos</p>

`restore` es de 2019 (Git 2.23). Antes se usaban `git checkout -- archivo` para descartar y `git reset HEAD archivo` para sacar de lo preparado. Hacen lo mismo y siguen funcionando.

</div>

## Arreglar el último commit

Acabas de guardar y ves una errata en el mensaje, o que te falta un archivo. Prepara lo que falte y:

```bash
git add Resumen.java
git commit --amend -m "Añade el ticket"
```

```text
[main cdbedbb] Añade el ticket
 Author: Ana Ruiz <ana@example.com>
 Date: Fri Dec 4 10:00:00 2026 +0100
 2 files changed, 6 insertions(+)
 create mode 100644 Resumen.java
 create mode 100644 Ticket.java
```

Git conserva el autor y la fecha del commit original, y por eso te los enseña si no eran los tuyos.

Para añadir archivos sin tocar el mensaje, `git commit --amend --no-edit`.

Parece que el commit se ha editado, pero no: Git ha hecho **otro** y ha movido `main` hasta él. Por eso cambia el identificador.

<img src="/img/cursos/git/04-deshacer-sin-miedo/amend.svg" alt="Antes y después de amend: main pasa de B a un commit nuevo, B2" width="400" height="535" loading="lazy" />

*B se queda fuera de la rama. Git lo guarda un tiempo, y en el capítulo 13 verás cómo recuperarlo.*

<div class="aviso ojo">
<p class="aviso-titulo"><code>--amend</code> se lleva todo lo que esté preparado</p>

Entra **todo lo que esté preparado**, también lo que no tenga que ver. Mira `git status` antes.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">No uses <code>--amend</code> con un commit compartido</p>

No uses `--amend` con un commit que ya has compartido. Los demás tienen el viejo y tú otro distinto, y los historiales dejan de encajar. Para eso está `git revert`. Compartir es subirlo a GitHub o a otro servidor, y se ve en el capítulo 09: mientras el commit solo esté en tu ordenador, no hay problema.

</div>

## Deshacer un commit antiguo

`git revert` hace un commit nuevo con los cambios **al revés**: lo que se añadió se quita, y lo que se quitó vuelve.

```bash
git log --oneline
git revert --no-edit e5e84ff
```

```text
[main 2808877] Revert "Cambia el IVA"
 Date: Mon Dec 21 11:53:27 2026 +0100
 1 file changed, 1 insertion(+), 1 deletion(-)
```

<img src="/img/cursos/git/04-deshacer-sin-miedo/revert.svg" alt="Antes y después de revert: un commit nuevo deshace lo que hizo B" width="560" height="337" loading="lazy" />

*B sigue en su sitio. No se borra nada, así que vale también para lo que ya has compartido.*

`--no-edit` acepta el mensaje que propone Git. Sin esa opción se abre el editor, para que expliques por qué lo deshaces, que casi siempre es buena idea.

<div class="aviso ojo">
<p class="aviso-titulo">Antes de un <code>revert</code>, no dejes nada a medias</p>

Antes de un `revert`, haz un commit con lo que tengas a medias o descártalo. Git se niega si hay algo preparado, o si has cambiado los mismos archivos. En ese caso, el error empieza así:

```text
error: Los cambios locales de los siguientes archivos serán sobrescritos al fusionar:
	Precio.java
```

*Fusionar* es juntar cambios, y `revert` lo usa por dentro. Se ve en el capítulo 06.

</div>

Si un commit posterior cambió las mismas líneas, Git no sabe con qué quedarse y hay un **conflicto**. Se resuelven en el capítulo 07; mientras tanto, `git revert --abort` lo deja todo como estaba.

## Borrar los archivos nuevos

`git restore` no toca los archivos sin seguimiento, porque Git no tiene ninguna copia. Se borran a mano o con `git clean`, que obliga a ir con cuidado:

```bash
git clean -n    # solo dice qué borraría
git clean -f    # lo borra, sin papelera
```

Las carpetas nuevas las respeta, salvo que añadas `-d`.

## Qué se puede recuperar

| Lo que has perdido | ¿Se puede? |
|---|---|
| Un cambio que nunca preparaste | — |
| Un archivo sin seguimiento | — |
| Algo que preparaste, pero no guardaste | Casi nunca |
| Lo que está en un commit | ✅ |
| Un commit que ya no sale en `git log` | ✅ Unos 30 días, y solo en tu ordenador |

La conclusión es sencilla: **haz commits a menudo**. Lo que está en un commit es muy difícil de perder. Lo demás, no.

## Práctica

Una tienda con cuatro líos. Arréglalos **en este orden**, y mira `git status` después de cada uno.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap04.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap04.sh
  mkdir cap04 && cd cap04 && bash ../cap04.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap04`, para no guardarlo en un commit sin querer.

- [ ] Alguien ha estropeado `tienda.properties` y no se ha guardado. Descarta ese cambio.
- [ ] `ideas.txt` está preparado por error. Sácalo de lo preparado sin borrarlo.
- [ ] El último commit dice «tiket» y le falta `Resumen.java`. Arréglalo: que lleve ese archivo y que el mensaje sea `Añade el ticket`.
- [ ] El commit «Cambia el IVA» puso 0.31, y tiene que ser 0.21. Deshazlo con `git revert`.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap04`:

```bash
git restore tienda.properties
git restore --staged ideas.txt
git add Resumen.java
git commit --amend -m "Añade el ticket"
git revert --no-edit HEAD~1
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>git restore a.txt</code> y <code>git restore --staged a.txt</code>?</summary>

El primero descarta tus cambios del archivo, y se pierden. El segundo solo lo saca de lo preparado; el archivo no cambia.

</details>

<details class="aviso pregunta">
<summary>¿Edita <code>git commit --amend</code> el último commit?</summary>

No. Hace uno nuevo que ocupa su lugar, con otro identificador.

</details>

<details class="aviso pregunta">
<summary>Has compartido un commit que rompe el programa. ¿<code>--amend</code> o <code>revert</code>?</summary>

`revert`. Añade un commit que lo deshace, sin cambiar lo que los demás ya tienen.

</details>

<details class="aviso pregunta">
<summary>¿Borra <code>git revert</code> el commit equivocado?</summary>

No. Sigue en el historial, y detrás hay otro que lo deshace.

</details>

<details class="aviso pregunta">
<summary>¿Qué cambios no puede recuperar Git?</summary>

Los que nunca llegaron a un commit. Si alguna vez los preparaste queda un rastro, pero es difícil de rescatar.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git restore a` | Descarta los cambios |
| `git restore --staged a` | Lo saca de lo preparado |
| `git commit --amend` | Rehace el último commit |
| `git revert commit` | Lo deshace con otro |
| `git clean -n` | Qué borraría |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-restore](https://git-scm.com/docs/git-restore), [git-commit](https://git-scm.com/docs/git-commit), [git-revert](https://git-scm.com/docs/git-revert) y [git-clean](https://git-scm.com/docs/git-clean).
- *Pro Git*, en inglés: [deshacer cosas](https://git-scm.com/book/en/v2/Git-Basics-Undoing-Things).
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error.

</details>
