---
title: "Pull requests"
description: "Qué es un pull request, cómo se abre y se revisa, qué hace cada una de las tres formas de fusionarlo en GitHub y cómo limpiar después."
sidebar: {"order": 10, "label": "10 · Pull requests", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es un pull request y de qué sirve.
- Abrirlo, responder a la revisión y ponerlo al día.
- Qué hace cada uno de los tres botones de fusionar de GitHub.
- Limpiar las ramas al terminar.

</div>

Con lo del capítulo 09 ya podríais subir todos a `main`. El problema es que nadie mira el cambio antes de que llegue a los demás. Un **pull request** (PR) es una petición: «esta rama está lista, ¿la juntamos con `main`?». GitHub enseña los cambios, los demás los comentan, se pasan los tests y, cuando está bien, se fusiona.

No es una orden de Git, sino una función de GitHub. En GitLab se llama *merge request* y funciona igual.

<img src="/img/cursos/git/10-pull-requests/pasos.svg" alt="De la rama a la fusión, en seis pasos" width="900" height="79" loading="lazy" />

*Los dos primeros pasos son Git en tu ordenador. El pull request, la revisión y la fusión pasan en GitHub.*

## Ramas cortas

Un pull request sale de una rama, y las mejores son **cortas**: un solo cambio, y de uno o dos días. Un cambio pequeño se revisa de verdad y casi no tiene conflictos. Uno de cuarenta archivos se aprueba sin leer.

```bash
git switch main
git pull
git switch -c envios
# Trabaja y haz tus commits
git push -u origin envios
```

Empieza siempre desde `main` recién traída. Si no, la rama nace ya atrasada.

## Abrirlo

Al subir una rama nueva, GitHub responde en la terminal con la dirección para abrir su pull request. También se puede desde la web o con GitHub CLI:

- **En la web**: entra en la página del repositorio. Si acabas de subir la rama, sale un aviso amarillo con el botón *Compare & pull request*. Si no, ve a *Pull requests* → *New pull request* y elige las ramas: en *base*, a dónde va (`main`); en *compare*, la tuya. Escribe el título y la descripción, y pulsa *Create pull request*.
- **En la terminal**: `gh pr create`, que pregunta lo mismo.

En la descripción, di **qué cambia y por qué**, y cómo probarlo: qué líneas has tocado ya se ve. Si resuelve una tarea apuntada en GitHub (una *issue*), escribe `Closes #12`, con su número: al fusionar en la rama principal, la tarea se cierra sola.

<div class="aviso consejo">
<p class="aviso-titulo">Si todavía no está listo</p>

Ábrelo como borrador, con *Create draft pull request* en el desplegable del botón, y pulsa *Draft pull request*. Los demás ven por dónde vas y nadie puede fusionarlo hasta que lo marques como listo.

</div>

## La revisión

Quien revisa abre la pestaña de los archivos cambiados, comenta en las líneas que quiere y termina con una de estas tres respuestas:

| Respuesta | Qué significa |
|---|---|
| *Comment* | Comenta, sin decidir |
| *Approve* | Por su parte, se puede fusionar |
| *Request changes* | Hay algo que cambiar antes |

Para responder no se abre otro pull request. Corrige en la misma rama, haz un commit y súbelo: el pull request se actualiza solo.

```bash
git add Resena.java
git commit -m "Cambia puntos por estrellas"
git push
```

Mientras te revisan, mejor commits nuevos que `--amend`: quien ya lo había mirado ve solo lo que ha cambiado. Si después molestan en el historial, se juntan al fusionar.

## Ponerlo al día

Si `main` ha avanzado, puede que GitHub avise de que tu rama está atrasada, o de que hay conflictos. Tráete lo nuevo a tu rama, de una de estas dos formas:

| | Órdenes, desde tu rama |
|---|---|
| Con rebase | `git fetch`, `git rebase origin/main` y `git push --force-with-lease` |
| Con fusión | `git fetch`, `git merge origin/main` y `git push` |

Con rebase, la rama queda en línea recta, pero hay que forzar la subida, porque sus commits son otros. Si más gente trabaja en esa rama, usa la fusión. Los conflictos se resuelven como en los capítulos 07 y 08.

Si no hay conflictos, puede que el pull request tenga el botón *Update branch*, que lo hace sin salir de GitHub; no sale en todos los repositorios. Usa la fusión, salvo que elijas *Update with rebase* en su desplegable. Después, trae el cambio a tu ordenador: `git pull`, o `git pull --rebase` si elegiste rebase.

## Las tres formas de fusionar

El botón verde del pull request tiene un desplegable con tres opciones. Las tres llevan los mismos cambios a `main`; lo distinto es el historial que dejan.

<img src="/img/cursos/git/10-pull-requests/botones.svg" alt="Cómo queda main con cada una de las tres formas de fusionar" width="480" height="908" loading="lazy" />

*La rama tiene dos commits, C y D. En naranja, los commits que crea GitHub.*

| | *Merge pull request* | *Squash and merge* | *Rebase and merge* |
|---|---|---|---|
| Commits que llegan a `main` | Los tuyos y uno de fusión | Uno solo, con todo | Los tuyos, copiados |
| Historial | Con ramas | En línea recta | En línea recta |
| Se ve qué era un PR | ✅ | ✅, por el número en el mensaje | — |
| Va bien si | Cada commit cuenta algo | Hay commits de «arreglo» | Los commits están muy cuidados |

En tu ordenador, desde `main`, sería más o menos esto:

```bash
# Merge pull request: siempre con commit de fusión
git merge --no-ff envios

# Squash and merge: junta los cambios, sin commit, y lo haces tú
git merge --squash envios
git commit -m "Añade los envíos (#1)"

# Rebase and merge: copia los commits encima de main y avanza
git rebase main envios
git switch main
git merge --ff-only envios
```

Si el equipo no tiene ya una costumbre, **`Squash and merge` es un buen punto de partida**: un pull request, un commit en `main`, y da igual cuántos arreglos hubiera por el camino. Si la rama tiene dos commits o más, GitHub propone como mensaje el título del pull request, así que escríbelo con cuidado; si solo tiene uno, propone el de ese commit. Puedes cambiarlo al fusionar.

Lo normal es que el equipo elija una y deje las otras apagadas. Quien administra el repositorio lo hace en su página, en la pestaña *Settings* → *General*, en el apartado *Pull Requests*.

## Después de fusionar

Borra la rama en GitHub, con el botón *Delete branch* que sale en el pull request, y después limpia tu ordenador:

```bash
git switch main
git pull
git fetch --prune
git branch -d ofertas
```

<div class="aviso ojo">
<p class="aviso-titulo">Tras un <em>squash</em>, <code>git branch -d</code> se niega a borrar</p>

Tras un *Squash and merge* o un *Rebase and merge*, `git branch -d` se niega, aunque el trabajo ya esté en `main`:

```text
error: the branch 'ofertas' is not fully merged
```

Git busca **tus** commits en `main`, y allí hay otros. Comprueba en GitHub que el pull request pone *Merged* y bórrala con `git branch -D ofertas`.

Por lo mismo, no sigas trabajando en una rama ya fusionada: el siguiente pull request traería otra vez los commits viejos. Para lo siguiente, rama nueva desde `main`.

</div>

<div class="aviso info">
<p class="aviso-titulo">Proteger <code>main</code></p>

En los equipos, `main` suele estar protegida: nadie puede subir a ella directamente, y un pull request no se fusiona sin una aprobación y sin los tests en verde. Se configura en la página del repositorio, en la pestaña *Settings* → *Rules* → *Rulesets*; en los privados hace falta un plan de pago. Si tu `push` a `main` se rechaza por eso, no es un fallo: súbelo en una rama y abre un pull request.

</div>

## En un proyecto que no es tuyo

En un repositorio en el que no tienes permiso para subir, primero se hace un **fork**: una copia en tu cuenta, con el botón *Fork* de su página. Clonas tu copia, subes la rama a ella y abres el pull request desde ahí hacia el proyecto original.

Para traer lo nuevo del original, se añade como segundo servidor. Por costumbre se llama `upstream`:

```bash
git remote add upstream https://github.com/proyecto/tienda.git
git fetch upstream
git switch main
git merge --ff-only upstream/main
```

No tiene que ver con la rama *upstream* del capítulo 09, aunque se llame igual: aquí es solo el nombre de un servidor.

## Práctica

Los botones de GitHub se entienden mejor haciendo a mano lo que hacen. En la tienda hay cuatro pull requests: el tuyo, `resenas`, tiene una corrección pendiente; los otros tres están aprobados y los fusionas tú, haciendo de GitHub.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap10.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap10.sh
  mkdir cap10 && cd cap10 && bash ../cap10.sh
  cd tienda
  ```

  La tienda ya está clonada, en `tienda`; el servidor es la carpeta de al lado, `servidor.git`.

  En Windows, usa Git Bash. Deja el script fuera de `cap10`, para no guardarlo en un commit sin querer.

- [ ] Mira el dibujo con `git log --oneline --graph --all`.
- [ ] **Tu pull request.** En la revisión te piden que el campo `puntos` de `Resena.java` se llame `estrellas`. En la rama `resenas`, corrígelo en un commit nuevo, `Cambia puntos por estrellas`. Después, pon la rama encima de `main` y súbela.
- [ ] **PR 1, `envios`**: desde `main`, como *Merge pull request*, con el mensaje que pone GitHub: `Merge pull request #1 from tienda/envios`. La rama está en el servidor, así que se fusiona `origin/envios`.
- [ ] **PR 2, `ofertas`**: como *Squash and merge*, con el mensaje `Añade las ofertas (#2)`. También desde el servidor: `origin/ofertas`.
- [ ] **PR 3, `iva`**: como *Rebase and merge*. Aquí sí te hace falta la rama en tu ordenador: `git switch iva`.
- [ ] Sube `main`. Borra las tres ramas del servidor y las que tengas en tu ordenador, menos `resenas`, que sigue abierta.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap10/tienda`:

```bash
git switch resenas
# Edita Resena.java: puntos pasa a estrellas
git add Resena.java
git commit -m "Cambia puntos por estrellas"
git rebase main
git push --force-with-lease

git switch main
git merge --no-ff -m "Merge pull request #1 from tienda/envios" origin/envios

git merge --squash origin/ofertas
git commit -m "Añade las ofertas (#2)"

git switch iva
git rebase main
git switch main
git merge --ff-only iva

git push
git push origin --delete envios ofertas iva
git branch -d iva
```

</details>

<div class="aviso consejo">
<p class="aviso-titulo">Y ahora, uno de verdad</p>

Si tienes cuenta en GitHub, haz también este recorrido. Crea un repositorio privado de prueba y sube algo a `main` (capítulo 09). Crea una rama con dos commits, súbela y abre su pull request. Mira la pestaña de los archivos cambiados, comenta una línea, sube una corrección y fusiónalo con *Squash and merge*. Al final, borra la rama en los dos sitios.

</div>

## Repaso

<details class="aviso pregunta">
<summary>¿Es <code>pull request</code> una orden de Git?</summary>

No. Es una función de GitHub (y de otros, con otro nombre) para pedir que una rama se fusione, revisarla y hablar de ella.

</details>

<details class="aviso pregunta">
<summary>Te piden un cambio en la revisión. ¿Abres otro pull request?</summary>

No. Haces un commit en la misma rama y lo subes: el pull request se actualiza.

</details>

<details class="aviso pregunta">
<summary>¿Qué deja en <code>main</code> cada forma de fusionar?</summary>

*Merge*, tus commits y uno de fusión. *Squash*, un solo commit con todo. *Rebase*, una copia de tus commits, en línea recta.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>git branch -d</code> se niega después de un <em>squash</em>?</summary>

Porque en `main` hay un commit nuevo, no los tuyos, y Git no los encuentra. Si el pull request está fusionado, `git branch -D`.

</details>

<details class="aviso pregunta">
<summary>Has hecho rebase de una rama que ya estaba subida. ¿Cómo la subes?</summary>

Con `git push --force-with-lease`, si solo trabajas tú en ella.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `gh pr create` | Abre el pull request |
| `Closes #12` | Cierra la tarea al fusionar |
| `git merge --squash r` | Todo, en un commit |
| `git rebase origin/main` | Pone la rama al día |
| `git fetch --prune` | Olvida las ya borradas |
| `git branch -D rama` | La borra tras un squash |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-merge](https://git-scm.com/docs/git-merge) y [gitworkflows](https://git-scm.com/docs/gitworkflows).
- Documentación de GitHub: [qué es un pull request](https://docs.github.com/es/pull-requests/get-started/about-pull-requests), [crearlo](https://docs.github.com/es/pull-requests/how-tos/create-pull-requests/creating-a-pull-request), [las revisiones](https://docs.github.com/es/pull-requests/reference/pull-request-reviews), [las formas de fusionar](https://docs.github.com/es/pull-requests/reference/pull-request-merges) y [los forks](https://docs.github.com/es/pull-requests/get-started/about-forks).
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error, con un servidor en local.

</details>
