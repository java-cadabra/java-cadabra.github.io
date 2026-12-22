---
title: "Ramas"
description: "Qué es de verdad una rama, cómo crearlas, cambiar de una a otra, renombrarlas y borrarlas, y qué pasa con lo que no has guardado al cambiar."
sidebar: {"order": 5, "label": "05 · Ramas", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es una rama y qué es `HEAD`.
- Crear una rama, cambiar a ella y volver.
- Ver todas las ramas y cómo se separan.
- Cambiar el nombre de una rama y borrarla sin perder nada.
- Qué pasa con lo que no has guardado al cambiar de rama.

</div>

Una rama sirve para trabajar en algo sin tocar lo que ya funciona: pruebas una idea en su rama y `main` sigue igual. Si la idea sale bien, la juntas con `main` (capítulo 06); si no, la borras.

## Qué es una rama

Una rama es solo un **nombre que señala un commit**. Crearla no copia ningún archivo: Git apunta un nombre más, y por eso es instantáneo.

`HEAD` dice en qué rama estás. Al hacer un commit, la rama en la que estás avanza hasta él; las demás se quedan donde estaban.

<img src="/img/cursos/git/05-ramas/crear.svg" alt="Crear una rama y cambiar a ella: los dos nombres señalan el mismo commit y solo cambia a cuál señala HEAD" width="560" height="411" loading="lazy" />

*`git branch` crea el nombre; `git switch` mueve `HEAD`. Tus archivos no cambian, porque las dos ramas están en el mismo commit.*

## Crear una rama y cambiar a ella

```bash
git switch -c descuentos
```

```text
Cambiado a nueva rama 'descuentos'
```

`-c` (de *create*) la crea en el commit en el que estás y te cambia a ella. Para cambiar a una rama que ya existe, sin `-c`:

```bash
git switch main
git switch -       # vuelve a la rama de antes
```

Si solo quieres crearla, sin cambiar, `git branch descuentos`.

Al hacer commits en `descuentos`, solo avanza ella. Si después vuelves a `main` y haces otro commit, cada rama sigue su camino:

<img src="/img/cursos/git/05-ramas/avanzar.svg" alt="Un commit en descuentos y otro en main: las dos ramas salen de C y se separan" width="750" height="489" loading="lazy" />

*Al cambiar de rama, Git deja tus archivos como están en el último commit de esa rama, salvo lo que no hayas guardado en un commit.*

## Ver las ramas

En el repositorio de la práctica, recién preparado:

```bash
git branch -v
```

```text
  experimento 3762643 Añade el IVA
  fatcura     01baf3e Empieza la factura
* main        dc87d37 Añade el README
```

El asterisco marca en la que estás. Sin `-v` sale solo el nombre, y con `git branch --show-current`, solo el de la tuya.

Para ver cómo se separan, el dibujo del historial con todas las ramas. Este es el de la práctica ya hecha, con `descuentos`:

```bash
git log --oneline --graph --all
```

```text
* 223c671 Añade los descuentos
| * 01baf3e Empieza la factura
|/
* dc87d37 Añade el README
* 3762643 Añade el IVA
* c879552 Añade la configuración
```

Cada `*` es un commit y las rayas son las ramas. Sin `--all` sale solo el historial de la rama en la que estás.

## Cambiar el nombre y borrar

| Quieres… | Orden |
|---|---|
| cambiar el nombre de otra rama | `git branch -m viejo nuevo` |
| cambiar el nombre de la tuya | `git branch -m nuevo` |
| borrar una rama ya juntada con la tuya | `git branch -d nombre` |
| borrar una rama aunque se pierdan sus commits | `git branch -D nombre` |

`-d` es la segura: si la rama tiene commits que no están en la tuya, se niega. Este mensaje sale en inglés aunque tengas Git en español:

```text
error: the branch 'factura' is not fully merged
hint: If you are sure you want to delete it, run 'git branch -D factura'
hint: Disable this message with "git config set --global advice.forceDeleteBranch false"
```

*Merged* es fusionada, juntada con otra (capítulo 06). Borrar una rama solo borra el nombre; pero los commits que no estén en ninguna otra rama dejan de salir en `git log --all`.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

No puedes borrar la rama en la que estás. Cambia antes a otra.

</div>

## Lo que no has guardado viaja contigo

Los cambios que no has guardado en un commit no son de ninguna rama: están en tu carpeta. Si cambias de rama, vienen contigo, y Git te lo recuerda:

```text
Cambiado a rama 'descuentos'
M	tienda.properties
```

Si el cambio de rama tuviera que pisarlos, porque ese archivo es distinto en la otra rama, Git se niega:

```text
error: Los cambios locales de los siguientes archivos serán sobrescritos por checkout:
	Factura.java
Por favor realiza un commit con los cambios o un stash antes de cambiar de rama.
Abortando
```

Haz un commit o descarta el cambio con `git restore` (capítulo 04). El *stash*, guardar los cambios aparte un momento, se ve en el capítulo 14.

## HEAD desacoplada

Puedes ir a un commit cualquiera para ver cómo estaba todo:

```bash
git switch --detach HEAD~1
```

```text
HEAD está ahora en 3762643 Añade el IVA
```

<img src="/img/cursos/git/05-ramas/suelta.svg" alt="HEAD desacoplada: HEAD señala un commit directamente, sin rama" width="370" height="143" loading="lazy" />

*`HEAD` ya no señala una rama, sino un commit: `git status` dice «HEAD desacoplada en 3762643».*

Sirve para mirar. Si haces commits ahí, no los sigue ninguna rama, y al irte se quedan sueltos. Para conservarlos, crea una rama antes de irte: `git switch -c nombre`. Para volver, `git switch main` o `git switch -`.

## En otros sitios: `git checkout`

`switch` y `restore` son de 2019 (Git 2.23) y se repartieron el trabajo de `checkout`, que hacía las dos cosas. Lo verás en muchos tutoriales y sigue funcionando:

| `checkout` | Hoy |
|---|---|
| `git checkout rama` | `git switch rama` |
| `git checkout -b rama` | `git switch -c rama` |
| `git checkout a1b2c3d` | `git switch --detach a1b2c3d` |
| `git checkout -- archivo` | `git restore archivo` |

<div class="aviso info">
<p class="aviso-titulo">Por qué <code>switch</code></p>

`git checkout nombre` cambia de rama si `nombre` es una rama y descarta cambios si es un archivo. `switch` solo cambia de rama, y no descarta nada salvo que se lo pidas con `-f`.

</div>

## Práctica

Una tienda con las ramas desordenadas: una con el nombre mal escrito, otra que ya no hace falta, y falta la de los descuentos.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap05.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap05.sh
  mkdir cap05 && cd cap05 && bash ../cap05.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap05`, para no guardarlo en un commit sin querer.

- [ ] Mira las ramas con `git branch -v` y el dibujo con `git log --oneline --graph --all`.
- [ ] La rama `fatcura` debería llamarse `factura`. Cámbiale el nombre.
- [ ] `experimento` ya está en `main`. Bórrala con `-d`. Prueba también a borrar `factura` con `-d` y lee por qué se niega; no la borres.
- [ ] Desde `main`, crea la rama `descuentos` y cambia a ella. Crea `Descuento.java` con este contenido y guárdalo en un commit con el mensaje `Añade los descuentos`:

  ```java
  public class Descuento {

      static final double NAVIDAD = 0.10;
  }
  ```

- [ ] Vuelve a `main` y fíjate en que `Descuento.java` ya no está en la carpeta.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap05`:

```bash
git branch -m fatcura factura
git branch -d experimento
git switch -c descuentos
# crea Descuento.java
git add Descuento.java
git commit -m "Añade los descuentos"
git switch main
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué copia Git al crear una rama?</summary>

Nada. Apunta un nombre nuevo que señala el commit en el que estás.

</details>

<details class="aviso pregunta">
<summary>¿Qué rama avanza al hacer un commit?</summary>

Solo aquella en la que estás, la que señala `HEAD`.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>git branch descuentos</code> y <code>git switch -c descuentos</code>?</summary>

Las dos la crean; la segunda, además, te cambia a ella.

</details>

<details class="aviso pregunta">
<summary>¿Por qué se niega <code>git branch -d</code> a borrar una rama?</summary>

Porque tiene commits que no están en la tuya y se dejarían de ver. Con `-D` la borra igual.

</details>

<details class="aviso pregunta">
<summary>Cambias de rama con un archivo modificado sin guardar. ¿Qué pasa?</summary>

Viene contigo, porque está en la carpeta y no en una rama. Si la otra rama tiene ese archivo distinto, Git no te deja cambiar.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git switch -c rama` | Crea una rama y va a ella |
| `git switch -` | Vuelve a la de antes |
| `git branch -v` | Las ramas y su último commit |
| `git log --graph --all` | El dibujo de todas |
| `git branch -m nuevo` | Cambia el nombre |
| `git branch -d rama` | Borra una ya juntada |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-switch](https://git-scm.com/docs/git-switch), [git-branch](https://git-scm.com/docs/git-branch) y [git-checkout](https://git-scm.com/docs/git-checkout).
- *Pro Git*, en inglés: [las ramas en pocas palabras](https://git-scm.com/book/en/v2/Git-Branching-Branches-in-a-Nutshell) y [gestionar ramas](https://git-scm.com/book/en/v2/Git-Branching-Branch-Management).
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error.

</details>
