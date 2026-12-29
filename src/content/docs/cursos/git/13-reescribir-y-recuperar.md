---
title: "Reescribir y recuperar"
description: "Mover una rama con git reset, limpiar los commits antes de compartirlos con rebase interactivo o git history, y recuperar con reflog lo que parecía perdido."
sidebar: {"order": 13, "label": "13 · Reescribir y recuperar", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué hacen las tres formas de `git reset`.
- Sacar un commit de la rama equivocada.
- Juntar, ordenar y renombrar commits antes de compartirlos.
- Encontrar con `git reflog` un commit que ya no sale en ningún sitio.

</div>

Este capítulo tiene dos mitades. En la primera cambias el historial; en la segunda recuperas lo que se haya quedado por el camino. Saber la segunda quita el miedo a la primera.

<div class="aviso peligro">
<p class="aviso-titulo">La regla de siempre</p>

Reescribe solo commits que **no hayas compartido**, o de una rama en la que trabajas tú solo. Para lo demás está `git revert` (capítulo 04).

</div>

## `git reset`: mover la rama

`git reset` lleva la rama en la que estás a otro commit. Los que quedan por delante salen de la rama. Tiene tres formas, según lo que haga con tus archivos:

<img src="/img/cursos/git/13-reescribir-y-recuperar/reset.svg" alt="Qué toca cada forma de reset: la rama, lo preparado y tus archivos" width="560" height="333" loading="lazy" />

*`--mixed` es la de por defecto: `git reset HEAD~1` y `git reset --mixed HEAD~1` son lo mismo.*

| Quieres… | Orden |
|---|---|
| deshacer el último commit y volver a hacerlo | `git reset --soft HEAD~1` |
| deshacerlo y elegir otra vez qué entra | `git reset HEAD~1` |
| que desaparezca, con sus cambios | `git reset --hard HEAD~1` |

Con las dos primeras no pierdes nada: los cambios siguen en tu carpeta.

<div class="aviso ojo">
<p class="aviso-titulo"><code>--hard</code> borra también lo que no has guardado</p>

`--hard` borra también **lo que no has guardado**, y eso no se recupera. Mira `git status` antes. Si solo quieres descartar los cambios de un archivo, usa `git restore` (capítulo 04).

</div>

### Un commit en la rama equivocada

Has hecho un commit en `main` y tenía que ir en una rama nueva. Ponle nombre donde está y después echa `main` atrás:

```bash
git branch caja
git reset --hard HEAD~1
git switch caja
```

```text
HEAD está ahora en f4c30df Primera versión de la tienda
```

El commit no se ha movido. Lo que ha cambiado es quién lo señala: antes `main` y ahora `caja`.

## Limpiar antes de compartir

Mientras trabajas salen commits como «arreglo» o «wip» (*work in progress*, a medias). Antes de abrir el pull request puedes dejar un historial que se entienda. Se hace con el **rebase interactivo**:

```bash
git switch ofertas
git rebase -i main
```

Se abre el editor con los commits de tu rama que no están en `main`, **el más antiguo arriba**, al revés que en `git log`:

```text
pick 17e615c # Añade las ofertas
pick c42153a # arreglo
pick 68e3e1d # Añade el cartel
pick 04a39bf # wip
```

Cambia la palabra de delante, guarda y cierra. Debajo, el propio archivo trae la explicación de todas. Las que más se usan:

| Palabra | Qué hace con ese commit |
|---|---|
| `pick` | Lo deja como está |
| `reword` | Te deja cambiar el mensaje |
| `fixup` | Lo junta con el de encima y tira su mensaje |
| `squash` | Lo junta con el de encima y te deja unir los mensajes |
| `edit` | Se para ahí, para que lo cambies |
| `drop` | Lo quita, con sus cambios |

Para cambiar el orden, mueve las líneas. Aquí, el arreglo va con el commit que arregla, y «wip» necesita un mensaje:

```text
pick 17e615c # Añade las ofertas
fixup c42153a # arreglo
pick 68e3e1d # Añade el cartel
reword 04a39bf # wip
```

El nuevo mensaje no se escribe en esta lista: Git abre el editor otra vez cuando llega a ese commit.

<img src="/img/cursos/git/13-reescribir-y-recuperar/interactivo.svg" alt="Antes, cuatro commits; después, tres nuevos, con el arreglo dentro del primero" width="590" height="351" loading="lazy" />

*Como en cualquier rebase, los commits que cambian son copias, con otro identificador.*

Puede haber conflictos, sobre todo si cambias el orden, y se resuelven como en el capítulo 08. `git rebase --abort` lo deja todo como estaba. Si ya habías subido la rama, después toca `git push --force-with-lease`.

<div class="aviso ojo">
<p class="aviso-titulo">Borrar una línea de la lista borra ese commit</p>

Borrar una línea de la lista **borra ese commit**, igual que `drop`. Si lo borras todo, Git cancela el rebase y no toca nada.

</div>

### La forma nueva: `git history`

Para un solo cambio, las versiones recientes de Git traen algo más directo, sin lista que editar:

| Quieres… | Orden |
|---|---|
| cambiar el mensaje de un commit | `git history reword c42153a` |
| meter en un commit lo que has preparado | `git history fixup c42153a` |
| quitar un commit | `git history drop c42153a` |
| juntar los tres últimos en uno | `git history squash HEAD~3..HEAD` |

Si el cambio fuera a dar un conflicto, no empieza: avisa con un error y lo deja todo igual. Tampoco puede rehacer los commits siguientes si entre ellos hay una fusión, por ejemplo porque trajiste `main` a la rama. Además, si otras ramas tuyas salen de ese commit, las actualiza también.

El manual avisa de que es **experimental** y puede cambiar. `squash` es de la 2.98: si tu Git es anterior, puede que te falte esa u otra. Con `git rebase -i` haces lo mismo en cualquier versión.

## `git reflog`: dónde has estado

Cada vez que `HEAD` se mueve, Git lo apunta: commits, cambios de rama, `reset`, rebases. Ese diario es el **reflog**:

```bash
git reflog
```

```text
750d4fc HEAD@{0}: checkout: moving from cupones to main
fb76d8a HEAD@{1}: commit: Añade los cupones
f4c30df HEAD@{2}: checkout: moving from main to cupones
750d4fc HEAD@{3}: commit: Empieza la caja nueva
```

Lo último está arriba. Cada línea dice dónde quedaste y qué hiciste; `HEAD@{1}` es «donde estaba hace un movimiento».

Aquí se ve que hubo un commit, `fb76d8a`, en una rama `cupones` que ya no existe. Para recuperarla basta con ponerle nombre otra vez:

```bash
git branch cupones fb76d8a
```

<img src="/img/cursos/git/13-reescribir-y-recuperar/reflog.svg" alt="Un commit sin ninguna rama, y el mismo commit con su rama recuperada" width="250" height="625" loading="lazy" />

*Borrar una rama borra el nombre. El commit sigue ahí hasta que Git hace limpieza.*

<div class="aviso consejo">
<p class="aviso-titulo">Mira antes de recuperar</p>

`git show fb76d8a` enseña qué hay en ese commit, y `git log --oneline fb76d8a`, todos los que tiene detrás. Al recuperar el último, vuelven todos.

</div>

### Deshacer un `reset` o un rebase

Las órdenes que mueven la rama de golpe, como `reset`, `merge` o `rebase`, apuntan antes dónde estaba, con el nombre `ORIG_HEAD`. Si te arrepientes nada más hacerlo:

```bash
git reset --hard ORIG_HEAD
```

Hazlo en la misma rama y sin nada a medias. `ORIG_HEAD` solo recuerda lo último. Si has hecho más cosas después, o un `reset` en mitad del rebase, busca el commit en el reflog de la rama, con `git reflog show ofertas`, y usa su identificador.

### Hasta dónde llega

- **Solo en tu ordenador.** El reflog no se sube ni se clona. En un clon recién hecho solo sale la propia copia, nada de lo que pasó antes.
- **Solo un tiempo.** Lo que ya no está en ninguna rama se conserva unos 30 días; lo demás, 90.
- **Solo commits.** Lo que no llegó a un commit no está en el reflog.

## Práctica

La tienda tiene tres líos: un commit en `main` que no era de ahí, una rama con commits de borrador y otra que alguien borró sin querer.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap13.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap13.sh
  mkdir cap13 && cd cap13 && bash ../cap13.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap13`, para no guardarlo en un commit sin querer.

- [ ] Mira el dibujo con `git log --oneline --graph --all`.
- [ ] El último commit de `main`, `Empieza la caja nueva`, tenía que estar en una rama `caja`. Arréglalo: que `main` vuelva a tener solo el primero.
- [ ] En `ofertas` hay cuatro commits y tienen que quedar tres. Junta «arreglo» con `Añade las ofertas`, y cambia el mensaje de «wip» por `Traduce el cartel`.
- [ ] La rama `cupones` se borró con su commit, `Añade los cupones`. Encuéntralo y recupera la rama.
- [ ] Vuelve a `main`.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap13`:

```bash
# La caja, a su rama
git branch caja
git reset --hard HEAD~1

# Las ofertas
git switch ofertas
git rebase -i main
# En la lista: fixup delante de «arreglo» y reword delante de «wip»
# Al llegar a «wip», cambia el mensaje por: Traduce el cartel

# Los cupones
git switch main
git reflog                    # busca «commit: Añade los cupones»
git branch cupones fb76d8a    # con el identificador que te salga a ti
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>git reset --soft HEAD~1</code> y <code>--hard HEAD~1</code>?</summary>

Las dos sacan el último commit de la rama. `--soft` deja sus cambios preparados; `--hard` los quita también de tu carpeta, junto con lo que no hayas guardado.

</details>

<details class="aviso pregunta">
<summary>Has hecho un commit en <code>main</code> y era para otra rama. ¿Qué haces?</summary>

`git branch nueva` para ponerle nombre y `git reset --hard HEAD~1` para echar `main` atrás.

</details>

<details class="aviso pregunta">
<summary>En la lista de <code>git rebase -i</code>, ¿con qué commit se junta un <code>fixup</code>?</summary>

Con el de encima, que es el anterior: la lista va del más antiguo al más nuevo.

</details>

<details class="aviso pregunta">
<summary>Has borrado una rama con commits sin fusionar. ¿Están perdidos?</summary>

No. Búscalos en `git reflog` y ponles nombre con `git branch nombre identificador`. Tienes unos 30 días.

</details>

<details class="aviso pregunta">
<summary>¿Puede un compañero recuperar tu commit desde su reflog?</summary>

No. Cada repositorio tiene el suyo y no se comparte.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/13-chuleta.svg" alt="Lo que añade el capítulo 13 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git reset --soft HEAD~1` | Lo deshace, sin perderlo |
| `git reset --hard c` | Vuelve ahí, sin cambios |
| `git rebase -i main` | Junta y renombra |
| `git reflog` | Dónde has estado |
| `git branch r c` | Le devuelve un nombre |
| `ORIG_HEAD` | Antes del último salto |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-reset](https://git-scm.com/docs/git-reset), [git-rebase](https://git-scm.com/docs/git-rebase) (sobre todo «Interactive mode»), [git-history](https://git-scm.com/docs/git-history) y [git-reflog](https://git-scm.com/docs/git-reflog).
- *Pro Git*, en inglés: [reescribir el historial](https://git-scm.com/book/en/v2/Git-Tools-Rewriting-History) y [reset, explicado](https://git-scm.com/book/en/v2/Git-Tools-Reset-Demystified).
- Comprobado con Git 2.98.0: las órdenes y sus salidas.

</details>
