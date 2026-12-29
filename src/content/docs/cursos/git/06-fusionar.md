---
title: "Fusionar"
description: "Juntar el trabajo de una rama con otra: el avance rápido, el commit de fusión, cómo elegir entre los dos y qué ramas se pueden borrar después."
sidebar: {"order": 6, "label": "06 · Fusionar", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Juntar el trabajo de una rama con la tuya.
- Distinguir el avance rápido del commit de fusión.
- Elegir cuál quieres con `--no-ff` y `--ff-only`.
- Leer una fusión en el historial.
- Saber qué ramas están ya fusionadas y borrarlas.

</div>

**Fusionar** (*merge*) es traer a tu rama los commits de otra. Se hace siempre desde la rama que **recibe**:

```bash
git switch main
git merge cabecera
```

Se lee «trae `cabecera` a donde estoy». La otra rama no cambia.

Hay dos formas de fusionar, y Git elige la que puede.

## Avance rápido

Si `main` no se ha movido desde que salió `cabecera`, no hay nada que juntar: basta con mover `main` hacia delante.

```text
Actualizando 3762643..aad76f3
Fast-forward
 Cabecera.java | 4 ++++
 1 file changed, 4 insertions(+)
 create mode 100644 Cabecera.java
```

<img src="/img/cursos/git/06-fusionar/avance.svg" alt="Avance rápido: main pasa de B a C, donde ya estaba cabecera, sin crear ningún commit" width="500" height="368" loading="lazy" />

*Fast-forward es avance rápido. No hay commit nuevo: el historial queda en línea recta.*

## Commit de fusión

Si las dos ramas han avanzado, Git no puede mover `main` sin perder sus commits. Hace entonces un **commit de fusión**, con dos padres: el último de cada rama.

```bash
git merge pie
```

Se abre el editor con el mensaje `Merge branch 'pie'`. Puedes explicar mejor qué entra, o guardar y cerrar para aceptarlo (en Vim, `Esc`, `:wq` e Intro; capítulo 01). Con `--no-edit` lo acepta sin abrir el editor:

```text
Merge made by the 'ort' strategy.
 Pie.java | 4 ++++
 1 file changed, 4 insertions(+)
 create mode 100644 Pie.java
```

<img src="/img/cursos/git/06-fusionar/fusion.svg" alt="Commit de fusión: M tiene dos padres, C en main y P en pie, y main avanza hasta él" width="630" height="633" loading="lazy" />

*Los commits de cada rama siguen igual. M solo los junta, y `main` avanza hasta él.*

*ort* es la forma que tiene Git de juntar los cambios: aplica a la vez lo que hizo cada rama desde el commit en el que se separaron. Si las dos cambiaron la misma zona de forma distinta, no sabe con qué quedarse y hay un **conflicto**, que se ve en el capítulo 07. Mientras tanto, `git merge --abort` lo deja todo como estaba.

## Leer una fusión

En el dibujo del historial, la fusión es donde se juntan las rayas:

```bash
git log --oneline --graph
```

```text
*   db80645 Merge branch 'pie'
|\
| * 5a58c7b Añade el pie
* | aad76f3 Añade la cabecera
|/
* 3762643 Añade el IVA
* c879552 Añade la configuración
```

`git show` de un commit de fusión lo dice en la línea `Merge:`, con sus dos padres:

```text
commit db80645aa695ba27ee39259d20a6378feb3fe5cb
Merge: aad76f3 5a58c7b
Author: Ana Ruiz <ana@example.com>
```

Para nombrarlos, `^` con un número:

| Nombre | Es |
|---|---|
| `HEAD^1` o `HEAD^` | El primer padre: donde estaba la rama que recibió la fusión |
| `HEAD^2` | El segundo: lo que se trajo de la otra rama |
| `HEAD~1` | El primer padre, como en el capítulo 03 |

Con `git log --first-parent` se sigue siempre el primer padre: sale la historia de `main`, con cada fusión como un solo paso.

## Elegir la forma

| Quieres… | Orden |
|---|---|
| lo que pueda Git | `git merge rama` |
| siempre un commit de fusión | `git merge --no-ff rama` |
| solo avance rápido, o nada | `git merge --ff-only rama` |

`--no-ff` deja ver en el historial qué commits llegaron juntos en una rama, aunque se pudiera avanzar sin más. `--ff-only` sirve para no crear fusiones sin querer; si no se puede, se para sin cambiar nada:

```text
fatal: No es posible hacer fast-forward, abortando.
```

Delante salen unas pistas, en inglés, que proponen `--no-ff` o `git rebase` (capítulo 08).

Si no hay nada que traer, porque esos commits ya están en tu rama, Git solo dice:

```text
Ya está actualizado.
```

<div class="aviso ojo">
<p class="aviso-titulo">Antes de fusionar, guarda todo en un commit</p>

Fusiona con todo guardado en un commit. Git se niega si tienes cambios sin commit en archivos que la fusión tiene que cambiar y, cuando hace falta un commit de fusión, también si tienes cualquier cosa preparada con `git add`. El error dice que los cambios locales «serían sobrescritos al fusionar», como en el capítulo 04. Haz antes un commit o descártalos.

</div>

## Después de fusionar

La rama fusionada ya no hace falta: sus commits están en `main`. Para saber cuáles puedes borrar:

```bash
git branch --merged
```

```text
  cabecera
* main
  pie
```

Son las que están ya en la tuya. Con `--no-merged`, las que tienen commits que aún no están. Las fusionadas se borran con `-d` (capítulo 05), también varias a la vez:

```bash
git branch -d cabecera pie
```

```text
Eliminada la rama cabecera (era aad76f3).
Eliminada la rama pie (era 5a58c7b).
```

## Práctica

Una tienda con tres ramas: dos listas para entrar en `main` y una que todavía no.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap06.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap06.sh
  mkdir cap06 && cd cap06 && bash ../cap06.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap06`, para no guardarlo en un commit sin querer.

- [ ] Mira el dibujo con `git log --oneline --graph --all`: las tres ramas salen de «Añade el IVA».
- [ ] Desde `main`, fusiona `cabecera`. Tiene que ser un avance rápido: no uses `--no-ff`.
- [ ] Fusiona después `pie`, aceptando el mensaje que propone Git. Mira el dibujo otra vez.
- [ ] Mira qué ramas están ya fusionadas con `git branch --merged` y bórralas. `borrador` no lo está: déjala.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap06`:

```bash
git merge cabecera
git merge --no-edit pie
git branch --merged
git branch -d cabecera pie
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>Estás en <code>main</code> y haces <code>git merge pie</code>. ¿Qué rama cambia?</summary>

Solo `main`. `pie` sigue donde estaba.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo puede Git hacer un avance rápido?</summary>

Cuando tu rama no ha avanzado desde que salió la otra: le basta con moverla hacia delante.

</details>

<details class="aviso pregunta">
<summary>¿Qué tiene de especial un commit de fusión?</summary>

Que tiene dos padres, el último commit de cada rama.

</details>

<details class="aviso pregunta">
<summary>En un commit de fusión, ¿qué es <code>HEAD^2</code>?</summary>

El segundo padre: el último commit de la rama que se trajo.

</details>

<details class="aviso pregunta">
<summary>¿Cómo sabes si puedes borrar una rama sin perder nada?</summary>

Si sale en `git branch --merged`. Además, `git branch -d` se niega si no lo está.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git merge rama` | La trae a la tuya |
| `git merge --no-ff rama` | Con commit de fusión |
| `git merge --ff-only rama` | Solo avance rápido |
| `git merge --abort` | Cancela la fusión |
| `HEAD^2` | Padre de la otra rama |
| `git branch --merged` | Las ya fusionadas |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-merge](https://git-scm.com/docs/git-merge), [git-branch](https://git-scm.com/docs/git-branch) y [gitrevisions](https://git-scm.com/docs/gitrevisions).
- *Pro Git*, en inglés: [ramas y fusiones básicas](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging).
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error.

</details>
