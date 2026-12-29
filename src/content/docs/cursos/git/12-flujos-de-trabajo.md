---
title: "Flujos de trabajo en equipo"
description: "GitHub Flow, trunk-based y Gitflow: qué ramas usa cada uno, cuándo conviene, cómo se publica y se arregla una versión con Gitflow, y qué tienen que ver las ramas con los entornos."
sidebar: {"order": 12, "label": "12 · Flujos de trabajo en equipo", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es un flujo de trabajo y para qué se acuerda uno.
- Cómo funcionan GitHub Flow, trunk-based y Gitflow.
- Cuál conviene a cada proyecto.
- Publicar una versión y un arreglo urgente con Gitflow.
- Por qué los entornos no necesitan una rama cada uno.

</div>

Git deja trabajar de muchas maneras, y en un equipo hay que elegir una: qué ramas hay, de dónde salen, a dónde vuelven y cuándo se publica. Ese acuerdo es el **flujo de trabajo**. No es una función de Git ni se instala: son normas sobre las ramas, las fusiones, los pull requests y las etiquetas que ya conoces.

Vas a encontrarte sobre todo tres. En todos hay una idea común: el trabajo nuevo empieza en una rama y se junta con el de los demás. Cambia cuánto tarda en juntarse y por dónde pasa hasta llegar a los usuarios.

## GitHub Flow

Es el del capítulo 10: **una sola rama que dura, `main`**, y ramas cortas que entran en ella con un pull request.

<img src="/img/cursos/git/12-flujos-de-trabajo/github-flow.svg" alt="GitHub Flow: ramas cortas que salen de main y vuelven con un pull request" width="600" height="228" loading="lazy" />

*Los nombres de abajo son ramas que se borran al fusionar. Solo queda `main`.*

- `main` está siempre lista para publicarse. Lo que se fusiona ha pasado la revisión y los tests.
- Se publica a menudo, muchas veces en cada fusión.
- Un fallo en producción se arregla como cualquier cambio: rama, pull request y fusión.

Es sencillo y va bien cuando hay **una sola versión funcionando**: una web, una API, un servicio interno.

## Trunk-based

*Trunk* es «tronco»: la rama principal. En **trunk-based** todo el equipo junta su trabajo en ella **al menos una vez al día**. O bien suben directamente a `main`, en equipos muy pequeños, o usan ramas muy cortas, de horas o de un par de días como mucho, y de una persona o dos.

Se parece mucho a GitHub Flow. La diferencia está en el ritmo: una función grande no espera en su rama a estar terminada, sino que entra a trozos. Para que lo que está a medias no se vea, se esconde detrás de un **interruptor** (*feature flag*), una condición en el código que la enciende o la apaga:

```java
if (config.activa("ofertas")) {
    mostrarOfertas();
}
```

Juntar poco y a menudo casi elimina los conflictos. A cambio, hacen falta buenos tests, que se pasen solos en cada cambio: si `main` se rompe, se para todo el equipo. Los interruptores que ya no se usan hay que quitarlos.

Se publica desde `main`, con una etiqueta, o desde una rama `release/…` que se crea justo antes. En ese caso, los fallos se corrigen en `main` y se copian a la rama de la versión.

## Gitflow

Lo propuso Vincent Driessen en 2010. Tiene **dos ramas que duran**:

- **`main`**: lo publicado. Cada commit que le llega es una versión, con su etiqueta. En textos antiguos la verás como `master`.
- **`develop`**: lo que saldrá en la próxima versión.

Y tres clases de rama que se borran al terminar:

| Rama | Sale de | Vuelve a | Para |
|---|---|---|---|
| `feature/…` | `develop` | `develop` | Algo nuevo |
| `release/…` | `develop` | `main` y `develop` | Preparar una versión |
| `hotfix/…` | `main` | `main` y `develop` | Un arreglo urgente |

La barra del nombre es solo una costumbre para agruparlas; Driessen usaba un guion, `release-1.2`.

<img src="/img/cursos/git/12-flujos-de-trabajo/gitflow.svg" alt="Gitflow: main con tres versiones, develop, y ramas feature, release y hotfix entre las dos" width="900" height="470" loading="lazy" />

*Los números son el orden de los commits. En naranja, cada versión publicada. Fíjate en que 5 y 8 vuelven a los dos sitios.*

### Publicar una versión

Cuando `develop` tiene todo lo de la 1.1.0, se crea su rama. Desde ese momento, en ella solo se corrige y se pone el número; lo nuevo sigue en `develop`, para la siguiente.

```bash
git switch -c release/1.1.0 develop
# Cambia el número de versión y corrige lo que haga falta
git commit -am "Prepara la versión 1.1.0"
```

`-a` prepara los archivos que Git ya sigue y que han cambiado; los nuevos siguen necesitando `git add`.

Cuando está lista, se publica y se devuelve a `develop` lo que se haya corregido:

```bash
git switch main
git merge --no-ff release/1.1.0
git tag -a v1.1.0 -m "Envíos a domicilio"
git switch develop
git merge --no-ff release/1.1.0
git branch -d release/1.1.0
```

Las fusiones llevan siempre `--no-ff` (capítulo 06), para que se vea qué entró junto. Con un servidor, después se suben las dos ramas y la etiqueta.

### Un arreglo urgente

La 1.1.0 tiene un fallo que no puede esperar, y `develop` ya lleva cosas a medio probar. Por eso el *hotfix* sale de `main`, que es lo que tienen los usuarios:

```bash
git switch -c hotfix/1.1.1 main
# Corrige el fallo y pon la versión 1.1.1
git commit -am "Corrige el IVA"
git switch main
git merge --no-ff hotfix/1.1.1
git tag -a v1.1.1 -m "Corrige el IVA"
git switch develop
git merge --no-ff hotfix/1.1.1
git branch -d hotfix/1.1.1
```

<div class="aviso ojo">
<p class="aviso-titulo">El arreglo también tiene que llegar a <code>develop</code></p>

No te olvides de la segunda fusión, la de `develop`. Si falta, el fallo vuelve en la versión siguiente. Y si en ese momento hay una rama `release/…` abierta, el arreglo se fusiona en ella en lugar de en `develop`: llegará a `develop` cuando se cierre.

</div>

<div class="aviso info">
<p class="aviso-titulo">La extensión <code>git flow</code></p>

Hay una herramienta que se instala aparte y añade órdenes como `git flow release start 1.1.0`. Solo encadena las que acabas de ver. No hace falta para trabajar así.

</div>

## Cuál elegir

| | GitHub Flow | Trunk-based | Gitflow |
|---|---|---|---|
| Ramas que duran | `main` | `main` | `main` y `develop` |
| Cuánto vive una rama | Días | Horas, 1 o 2 días | Días o semanas |
| Se publica | Al fusionar | Cuando se quiera | Por versiones |
| Varias versiones a la vez | — | Con ramas `release/…` | ✅ |
| Fácil de aprender | ✅ | ✅ | — |
| Exige muy buenos tests | — | ✅ | — |

- **Una web, una API o un servicio**, que se publica cuando está listo y del que solo hay una versión: **GitHub Flow**. Es un buen punto de partida.
- **Un equipo con muchos tests automáticos**, que quiere publicar varias veces al día: **trunk-based**.
- **Un programa que se instala en casa del cliente**, una biblioteca o una app con versiones numeradas, de las que hay varias en uso: **Gitflow**, o algo más ligero con ramas `release/…`. Un *hotfix* que sale de `main` solo arregla la última versión; para corregir una anterior, la rama sale de su etiqueta: `git switch -c support/1.0 v1.0.0`.

El propio Driessen añadió en 2020 una nota a su artículo: si el equipo publica de forma continua, aconseja algo más sencillo, como GitHub Flow. Muchos equipos usan Gitflow en una web por costumbre, y pagan el precio de mantener dos ramas sin necesitarlo.

<div class="aviso consejo">
<p class="aviso-titulo">Al llegar a un proyecto</p>

Mira qué ramas hay con `git branch -r` y lee el `CONTRIBUTING.md`, si existe. Una `develop` en el servidor suele querer decir Gitflow, y entonces los pull requests van a `develop`, no a `main`. Si dudas, pregunta antes de abrir el primero.

</div>

## Los entornos

Un **entorno** es un sitio donde funciona el programa. Lo habitual es tener al menos tres:

| Entorno | Para qué |
|---|---|
| Desarrollo | Probar lo último, aunque falle |
| Preproducción (*staging*) | Ensayar con todo como en producción |
| Producción | Los usuarios |

Es tentador tener una rama para cada uno, `desarrollo`, `preproduccion` y `produccion`, e ir fusionando de una a otra. Suele acabar mal: cada rama recibe sus retoques, dejan de ser iguales, y lo que probaste en preproducción no es exactamente lo que llega a producción.

Lo que se recomienda es **compilar una sola vez e instalar eso mismo en todos**:

<img src="/img/cursos/git/12-flujos-de-trabajo/entornos.svg" alt="Una compilación que pasa por desarrollo, preproducción y producción" width="860" height="90" loading="lazy" />

*Lo que avanza es el mismo archivo, por ejemplo el `.jar`. No se vuelve a compilar en cada paso.*

Lo que cambia de un entorno a otro (la dirección de la base de datos, las claves) no va en el código, sino en la **configuración** de cada uno: variables de entorno o archivos que se ponen al instalar. En Spring Boot, por ejemplo, la misma aplicación lee `SPRING_DATASOURCE_URL` en cada sitio.

Esos pasos los da un programa, no una persona copiando archivos. Es lo que se llama **integración y despliegue continuos** (CI/CD), y en GitHub se hace con GitHub Actions. Las ramas y las etiquetas son la señal de salida:

| Pasa esto… | …y se instala en |
|---|---|
| se fusiona en `main` (en Gitflow, en `develop`) | Desarrollo |
| se crea `release/1.1.0` o se aprueba el paso | Preproducción |
| se etiqueta `v1.1.0` o se aprueba el paso | Producción |

Es un ejemplo: cada equipo ajusta el suyo.

## Práctica

La tienda trabaja con Gitflow. Tiene publicada la 1.0.0, los envíos ya están en `develop` y las reseñas esperan en `feature/resenas`. Haz los tres pasos en este orden; en las fusiones, acepta el mensaje que propone Git.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap12.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap12.sh
  mkdir cap12 && cd cap12 && bash ../cap12.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap12`, para no guardarlo en un commit sin querer.

- [ ] Mira el dibujo con `git log --oneline --graph --all`.
- [ ] **Publica la 1.1.0.** Crea `release/1.1.0` desde `develop`. En `tienda.properties`, pon `version=1.1.0` y guárdalo. Llévala a `main`, etiquétala como `v1.1.0` (anotada), devuélvela a `develop` y borra la rama.
- [ ] **Sigue con lo nuevo.** Fusiona `feature/resenas` en `develop` y bórrala. Saldrá en la próxima versión.
- [ ] **Arreglo urgente.** En la 1.1.0, el IVA de `Precio.java` está mal: es 0.21. Corrígelo en `hotfix/1.1.1`, con `version=1.1.1`. Publícalo con su etiqueta, sin que se cuelen las reseñas, y llévalo también a `develop`. Borra la rama.
- [ ] Mira `git log --oneline --first-parent main`: solo tienen que salir la primera versión y las dos fusiones.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap12`:

```bash
# La versión 1.1.0
git switch -c release/1.1.0 develop
# Edita tienda.properties: version=1.1.0
git commit -am "Prepara la versión 1.1.0"
git switch main
git merge --no-ff --no-edit release/1.1.0
git tag -a v1.1.0 -m "Envíos a domicilio"
git switch develop
git merge --no-ff --no-edit release/1.1.0
git branch -d release/1.1.0

# Lo nuevo
git merge --no-ff --no-edit feature/resenas
git branch -d feature/resenas

# El arreglo urgente
git switch -c hotfix/1.1.1 main
# Edita Precio.java: IVA = 0.21, y tienda.properties: version=1.1.1
git commit -am "Corrige el IVA"
git switch main
git merge --no-ff --no-edit hotfix/1.1.1
git tag -a v1.1.1 -m "Corrige el IVA"
git switch develop
git merge --no-ff --no-edit hotfix/1.1.1
git branch -d hotfix/1.1.1
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué ramas duran siempre en GitHub Flow? ¿Y en Gitflow?</summary>

En GitHub Flow, solo `main`. En Gitflow, `main`, con lo publicado, y `develop`, con lo de la próxima versión.

</details>

<details class="aviso pregunta">
<summary>¿De dónde sale un <em>hotfix</em> y a dónde vuelve?</summary>

Sale de `main`, que es lo que usa la gente, y vuelve a `main` y a `develop`. Si no vuelve a `develop`, el fallo reaparece en la versión siguiente.

</details>

<details class="aviso pregunta">
<summary>¿Cómo se sube a <code>main</code> una función a medias en trunk-based?</summary>

Escondida detrás de un interruptor (*feature flag*), apagado hasta que esté terminada.

</details>

<details class="aviso pregunta">
<summary>Tu equipo mantiene una web y publica cada semana desde una sola versión. ¿Gitflow?</summary>

No hace falta. GitHub Flow es más sencillo y no hay varias versiones que mantener.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no conviene una rama por entorno?</summary>

Porque acaban siendo distintas y lo que pruebas no es lo que publicas. Se compila una vez, se instala lo mismo en todos y solo cambia la configuración.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/12-chuleta.svg" alt="Lo que añade el capítulo 12 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| GitHub Flow | main y ramas cortas |
| Trunk-based | Todos a main, a diario |
| Gitflow | main y develop |
| `release/1.1.0` | De develop, a las dos |
| `hotfix/1.1.1` | De main, a las dos |
| `git log --first-parent` | Solo las fusiones |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [GitHub Flow](https://docs.github.com/es/get-started/using-github/github-flow), en la documentación de GitHub.
- [Trunk Based Development](https://trunkbaseddevelopment.com/), de Paul Hammant, en inglés.
- [A successful Git branching model](https://nvie.com/posts/a-successful-git-branching-model/), de Vincent Driessen, en inglés: el artículo original de Gitflow, con su nota de 2020.
- [Patterns for Managing Source Code Branches](https://martinfowler.com/articles/branching-patterns.html), de Martin Fowler, en inglés: compara los tres y explica el problema de las ramas de entorno.
- Manual de Git, en inglés: [gitworkflows](https://git-scm.com/docs/gitworkflows), otra forma de trabajar, la del propio proyecto Git.
- Comprobado con Git 2.98.0: las órdenes de Gitflow.

</details>
