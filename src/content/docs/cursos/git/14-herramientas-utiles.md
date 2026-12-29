---
title: "Herramientas útiles"
description: "Apartar un cambio a medias con stash, copiar un commit con cherry-pick, tener dos ramas abiertas a la vez con worktree y encontrar el commit que rompió algo con bisect."
sidebar: {"order": 14, "label": "14 · Herramientas útiles", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Apartar un cambio a medias y recuperarlo después (`stash`).
- Copiar un solo commit de otra rama (`cherry-pick`).
- Tener dos ramas abiertas a la vez (`worktree`).
- Encontrar el commit que rompió algo (`bisect`).

</div>

Cuatro órdenes que no usarás a diario, pero que resuelven en un minuto situaciones que sin ellas cuestan una mañana.

| Te pasa esto | Usa |
|---|---|
| Tengo algo a medias y debo cambiar de rama un momento | `git stash` |
| Necesito aquí un commit que está en otra rama | `git cherry-pick` |
| Quiero trabajar en dos ramas sin ir y volver | `git worktree` |
| Antes funcionaba y no sé qué lo rompió | `git bisect` |

## `stash`: apartar lo que está a medias

Estás en `carrito`, con un cambio sin terminar, y te piden algo en `main`. Al cambiar de rama, Git se niega (capítulo 05):

```text
error: Los cambios locales de los siguientes archivos serán sobrescritos por checkout:
	Carrito.java
```

`git stash` guarda aparte lo que no está en un commit y deja la carpeta limpia:

```bash
git stash push -m "Vaciar el carrito, a medias"
git switch main
# Haz lo que te han pedido y guárdalo
git switch carrito
git stash pop
```

`pop` devuelve los cambios a tu carpeta y los quita de la lista. Con `git stash` a secas también funciona, pero el mensaje te ayudará cuando haya más de uno:

| Quieres… | Orden |
|---|---|
| ver lo que tienes apartado | `git stash list` |
| ver qué cambios hay en el último | `git stash show -p` |
| recuperar el último y quitarlo de la lista | `git stash pop` |
| recuperarlo y dejarlo también en la lista | `git stash apply` |
| recuperar otro | `git stash pop stash@{1}` |
| tirar el último | `git stash drop` |

<div class="aviso ojo">
<p class="aviso-titulo"><code>git stash</code> deja fuera los archivos nuevos</p>

Los **archivos nuevos**, sin seguimiento, no entran: se quedan en la carpeta. Para llevártelos también, `git stash push -u`.

</div>

Al recuperarlo puede haber un conflicto, si ese archivo ha cambiado mientras tanto. Se resuelve como en el capítulo 07, pero sin commit al final. En ese caso, Git no lo quita de la lista, por si acaso: cuando lo tengas bien, `git stash drop`.

<div class="aviso consejo">
<p class="aviso-titulo">No lo uses de almacén</p>

Lo apartado no se ve en `git status` ni se sube al servidor, y es fácil olvidarlo. Para más de un rato, mejor una rama y un commit, aunque el mensaje sea «a medias»: ya lo limpiarás (capítulo 13).

</div>

## `cherry-pick`: copiar un commit

La rama `arreglos` tiene dos commits. Necesitas en `main` el primero, y el otro no está listo. Una fusión traería los dos; `cherry-pick` copia solo el que le digas:

```bash
git switch main
git cherry-pick 1d19f81
```

```text
[main f026e5c] Multiplica antes de dividir
 Date: Tue Dec 1 20:00:00 2026 +0100
 1 file changed, 1 insertion(+), 1 deletion(-)
```

<img src="/img/cursos/git/14-herramientas-utiles/cherry-pick.svg" alt="Antes y después de cherry-pick: C se copia en main como C2" width="450" height="553" loading="lazy" />

*C2 hace los mismos cambios que C, pero es otro commit. `arreglos` no cambia.*

Sirve sobre todo para llevar un arreglo a una versión que se mantiene aparte, como las ramas `release/…` del capítulo 12. Con `-x`, Git añade al mensaje de qué commit viene. Si hay un conflicto, se resuelve igual que siempre, con `git cherry-pick --continue` o `--abort`.

<div class="aviso ojo">
<p class="aviso-titulo"><code>cherry-pick</code> no es para juntar ramas enteras</p>

No lo uses para juntar ramas enteras. El mismo cambio queda en dos commits distintos, y cuesta más saber qué está ya en cada sitio. Para eso están `merge` y `rebase`.

</div>

## `worktree`: dos ramas a la vez

Con una sola carpeta solo puedes tener abierta una rama. `git worktree` abre otra rama **en otra carpeta**, sobre el mismo repositorio:

```bash
git worktree add ../ofertas ofertas
```

Crea la carpeta `ofertas`, al lado de la tuya, con esa rama. Entras en ella y trabajas con normalidad; los commits están en el mismo repositorio, así que los ves desde las dos.

Va bien para revisar el pull request de alguien sin parar lo tuyo, o para dejar los tests corriendo en una rama mientras sigues en otra. También si trabajas con varios agentes de IA a la vez, cada uno en su carpeta.

```bash
git worktree list
git worktree remove ../ofertas
```

`remove` borra la carpeta, no la rama. Si hay cambios sin guardar, o archivos nuevos, se niega. Los **ignorados** sí los borra, sin avisar.

<div class="aviso ojo">
<p class="aviso-titulo">Una rama no puede estar abierta en dos carpetas</p>

Git no deja abrirla otra vez:

```text
fatal: 'ofertas' is already used by worktree at '/Users/ana/ofertas'
```

Y en la carpeta nueva solo está lo que guarda Git. Lo ignorado, como las dependencias descargadas o un archivo de claves, no viene.

</div>

Si la rama todavía no existe, `git worktree add -b ofertas ../ofertas` la crea.

## `bisect`: qué commit lo rompió

En la `v1.0.0` el total salía bien y hoy sale mal. Entre medias hay ocho commits. Podrías probarlos uno a uno, pero `git bisect` va **por mitades**: prueba el del medio y, según salga, descarta de golpe la mitad que sobra. Con mil commits, bastan unas diez pruebas.

<img src="/img/cursos/git/14-herramientas-utiles/bisect.svg" alt="Con ocho commits sospechosos, tres pruebas" width="690" height="135" loading="lazy" />

*Cada respuesta deja la mitad de sospechosos.*

```bash
git bisect start HEAD v1.0.0
```

Primero va uno que falla y después uno que iba bien. Git te lleva al del medio:

```text
Biseccionando: faltan 3 revisiones por probar después de esta (aproximadamente 2 pasos)
[f7b65f881035ae3dabe85bb2336ed78e7df3819d] Añade el carrito
```

Prueba el programa y dile cómo ha ido: `git bisect good` si va bien o `git bisect bad` si falla. Te llevará a otro, hasta dar con él:

```text
7f1c7b7ae87508483e607398c56970a337ab2e5c is the first 'bad' commit
```

Al acabar, vuelve a donde estabas:

```bash
git bisect reset
```

Si uno no se puede probar, porque ni compila, `git bisect skip`.

### Que lo haga solo

Si tienes una orden que comprueba el fallo, Git la lanza en cada paso y te da el resultado sin que hagas nada más:

```bash
git bisect start HEAD v1.0.0
git bisect run bash comprobar.sh
```

La orden tiene que terminar bien si el programa funciona (código de salida 0) y mal si no. Es lo que hacen los tests: en un proyecto con Maven valdría `git bisect run ./mvnw -q test`. Ten en cuenta que un commit que ni compila también termina mal, y contaría como culpable. Para que se lo salte, la orden tiene que terminar con el código 125.

<div class="aviso ojo">
<p class="aviso-titulo">Una respuesta equivocada hace que bisect acuse a otro</p>

Bisect encuentra **un** commit si el fallo entró una vez y se quedó. Asegúrate de que el commit bueno lo era de verdad: si te equivocas en una respuesta, acusará a otro. Y empieza con la carpeta limpia, porque va cambiando de commit.

</div>

Aquí se agradecen los commits pequeños: si el culpable cambia tres líneas, ya casi sabes qué pasa.

## Práctica

Tienes un cambio a medias en `carrito` cuando avisan de que el total sale mal: un producto de 150 tiene que costar 181 con IVA. Lo comprueba `comprobar.sh`. En la `v1.0.0` funcionaba.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap14.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap14.sh
  mkdir cap14 && cd cap14 && bash ../cap14.sh
  cd tienda
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap14`, para no guardarlo en un commit sin querer.

- [ ] Estás en `carrito`, con `Carrito.java` a medias. Apártalo y ve a `main`.
- [ ] Ejecuta `bash comprobar.sh`: dice «mal». Encuentra con `bisect` el commit que lo rompió y ponle una etiqueta ligera, `culpable`. Termina el *bisect*.
- [ ] El arreglo ya está hecho, en la rama `arreglos`: es el commit `Multiplica antes de dividir`. Cópialo en `main`, sin el otro commit de esa rama. Comprueba que ahora dice «bien».
- [ ] Sin salir de `main`, abre la rama `ofertas` en una carpeta aparte, `../ofertas`. Allí, cambia lo que quieras en `Oferta.java` y guárdalo como `Termina las ofertas`. Vuelve a `tienda` y quita esa carpeta.
- [ ] Vuelve a `carrito` y recupera lo que tenías a medias. No hagas commit.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap14/tienda`:

```bash
git stash push -m "Vaciar el carrito, a medias"
git switch main

bash comprobar.sh
git bisect start HEAD v1.0.0
git bisect run bash comprobar.sh
git tag culpable 7f1c7b7      # el identificador que te dé a ti
git bisect reset

git log --oneline arreglos -2
git cherry-pick 1d19f81       # el de «Multiplica antes de dividir»
bash comprobar.sh

git worktree add ../ofertas ofertas
cd ../ofertas
# Edita Oferta.java
git add Oferta.java
git commit -m "Termina las ofertas"
cd ../tienda
git worktree remove ../ofertas

git switch carrito
git stash pop
```

El fallo estaba en `total.sh`: dividía entre 100 antes de multiplicar y, sin decimales, 150 entre 100 da 1.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>git stash pop</code> y <code>git stash apply</code>?</summary>

Los dos devuelven los cambios a tu carpeta. `pop` además los quita de la lista.

</details>

<details class="aviso pregunta">
<summary>Has hecho <code>git stash</code> y un archivo nuevo sigue en la carpeta. ¿Por qué?</summary>

Porque Git no lo sigue. Para apartarlo también, `git stash push -u`.

</details>

<details class="aviso pregunta">
<summary>¿El commit que deja <code>cherry-pick</code> es el mismo que el original?</summary>

No. Hace los mismos cambios, pero es otro, con otro identificador.

</details>

<details class="aviso pregunta">
<summary>¿Qué borra <code>git worktree remove ../ofertas</code>?</summary>

La carpeta. La rama y sus commits siguen en el repositorio.

</details>

<details class="aviso pregunta">
<summary>¿Cuántas pruebas necesita <code>bisect</code>, más o menos, con mil commits?</summary>

Unas diez: cada una descarta la mitad.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/14-chuleta.svg" alt="Lo que añade el capítulo 14 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git stash push -m "…"` | Aparta lo que está a medias |
| `git stash pop` | Lo recupera |
| `git cherry-pick c` | Copia ese commit |
| `git worktree add d r` | Otra rama, otra carpeta |
| `git bisect start m b` | Busca qué lo rompió |
| `git bisect run orden` | Lo busca solo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-stash](https://git-scm.com/docs/git-stash), [git-cherry-pick](https://git-scm.com/docs/git-cherry-pick), [git-worktree](https://git-scm.com/docs/git-worktree) y [git-bisect](https://git-scm.com/docs/git-bisect).
- *Pro Git*, en inglés: [apartar cambios](https://git-scm.com/book/en/v2/Git-Tools-Stashing-and-Cleaning) y [buscar errores con Git](https://git-scm.com/book/en/v2/Git-Tools-Debugging-with-Git).
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error.

</details>
