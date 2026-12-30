---
title: "Publicar y CI"
description: "Cómo se convierte el modelo en una web estática, qué es la ruta base y qué pasa si está mal, cómo se prueba en local y cómo GitHub valida el modelo en cada pull request y lo publica en Pages."
sidebar: {"order": 13, "label": "13 · Publicar y CI", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Convertir tu modelo en una web estática y probarla en tu equipo.
- Qué es la ruta base y por qué la web sale en blanco si está mal.
- Mandar todos los diagramas en un solo archivo HTML.
- Hacer que GitHub valide el modelo en cada pull request y lo publique.
- Poner una vista en otra página web.

</div>

## Del modelo a una web: `build`

Hasta ahora ves los diagramas con `likec4 start`, que es para trabajar: lee tus archivos `.c4` y se actualiza al guardar. Para que los vea alguien que no tiene ni el proyecto ni LikeC4, hace falta una web publicada. La crea `build`:

```bash
npx likec4 build -o build
```

La carpeta `build` contiene HTML, JavaScript y CSS, con todas tus vistas dentro. Sin `-o`, la carpeta se llama `dist`. Es una **web estática**: el servidor solo entrega archivos, como hace Spring Boot con lo que pones en `src/main/resources/static`. Donde se publique no hace falta ni Node.js ni LikeC4.

<div class="aviso ojo">
<p class="aviso-titulo"><code>build</code> crea la web aunque el modelo tenga errores</p>

Con un nombre mal escrito en una vista, `build` enseña el error, pero sigue, crea la web y termina como si todo fuera bien (observado con la 1.61.1):

```text
Line 118: Could not resolve reference to Referenceable named 'servicio-pago'.
…
✓ built in 5.09s
```

La guía no lo dice. Lo que sí falla es `likec4 validate`: ejecútalo siempre antes de publicar.

</div>

### Probarla en local: `preview`

```bash
npx likec4 preview -o build
```

`preview` sirve la carpeta ya creada, muestra su dirección y abre el navegador. No mira tus cambios: si tocas un `.c4`, hay que repetir `build`. Se para con `Ctrl+C`.

## La ruta base: `--base`

Una web puede estar en la raíz de un dominio (`https://ejemplo.com/`) o debajo de una ruta (`https://ejemplo.com/arquitectura/`). Esa ruta es la **ruta base**, y hay que decírsela a `build`, porque la escribe dentro del HTML:

```bash
npx likec4 build -o build --base /arquitectura/
```

<div class="aviso info">
<p class="aviso-titulo">Es como el <code>context-path</code> de Spring Boot</p>

Con `server.servlet.context-path=/arquitectura`, tu aplicación deja de responder en `/` y responde en `/arquitectura`. La diferencia es que Spring la lee al arrancar, y aquí queda fijada al hacer el build: si cambia la dirección, se repite.

</div>

Te hará falta en GitHub Pages, porque la web de un repositorio va debajo de su nombre: la de `sistema-reservas-viaje` está en `/sistema-reservas-viaje/`.

<div class="aviso ojo">
<p class="aviso-titulo">Con la ruta base mal, la página sale en blanco</p>

El HTML llega, pero pide su JavaScript a `/assets/…`, en la raíz del dominio, donde no hay nada. En pantalla no sale ningún error. Si abres las herramientas del navegador con `F12`, en «Network» o «Red» esos archivos dan 404.

Se arregla repitiendo `build` con la ruta correcta en `--base`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">A <code>preview</code> hay que pasarle la misma ruta que a <code>build</code></p>

Si haces el build con `--base` y `preview` sin él, la página también sale en blanco (observado con la 1.61.1), aunque el build esté bien:

```bash
npx likec4 preview -o build --base /arquitectura/
```

</div>

## La dirección de cada vista

Cada vista tiene su dirección, como `/view/index/`, y puedes mandársela a un compañero. Pero en la carpeta `build` no hay ningún archivo `view/index`: solo hay un `index.html`, y su JavaScript decide qué vista dibuja.

<div class="aviso info">
<p class="aviso-titulo">Qué es una SPA</p>

*Single-page application*, aplicación de una sola página: un único HTML que cambia de pantalla con JavaScript, sin pedir otra página al servidor. Para que funcionen sus direcciones, el servidor tiene que responder con `index.html` a cualquier ruta que no conozca. A eso se le llama **fallback de SPA**.

</div>

Sin ese fallback, la portada funciona, pero al abrir directamente la dirección de una vista sale un error 404. Hay dos soluciones:

- **Una copia llamada `404.html`**. GitHub Pages no tiene fallback, pero ante una ruta desconocida responde con el archivo `404.html`. La guía te pide copiar `index.html` con ese nombre; con la 1.61.1 no hace falta, porque `build` ya crea la copia (observado).
- **`--use-hash-history`**, para otros servidores. La vista va detrás de una almohadilla, `/#/view/index/`. Esa parte no se manda al servidor, así que siempre pide la portada.

<div class="aviso ojo">
<p class="aviso-titulo"><code>preview</code> no te avisa de que falta el fallback</p>

Siempre responde a las rutas desconocidas con `index.html`. Que una vista se abra con `preview` no demuestra que se abra en tu servidor.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>--base ./</code> no basta para una web que funcione en cualquier ruta</p>

La guía lo propone para eso. Con la 1.61.1, al publicarla debajo de una ruta sale una página de LikeC4 con un 404 enorme:

```text
Nothing to see here
```

Se arregla añadiendo `--use-hash-history` (observado con la 1.61.1).

</div>

## Un solo archivo HTML

Si no quieres publicar nada, `--output-single-file` lo mete todo en un `index.html`:

```bash
npx likec4 build -o build --output-single-file
```

El de tu modelo pesa unos 4 MB. Se manda por correo y se abre con doble clic, sin servidor. Una web normal no se puede abrir así: sale en blanco. Al lado aparece un `404.html` idéntico, que puedes borrar.

## Poner una vista en otra página: `Share`

Con una vista abierta, el botón «Share» de arriba a la derecha te da el código para ponerla en otra web, por ejemplo en la documentación del equipo. Tiene dos pestañas:

- **«Embedded»**: un `<iframe>`, una ventana a tu web dentro de la otra página. El diagrama es estático.
- **«Webcomponent»**: una línea que carga `likec4-views.js`, un archivo que `build` crea junto a la web, y una etiqueta `<likec4-view view-id="reservar">`. Al pulsar el diagrama se abre el explorador de vistas; con `browser="false"` se desactiva.

<a class="ampliar" href="/img/cursos/likec4/13-publicar-y-ci/share.png"><img src="/img/cursos/likec4/13-publicar-y-ci/share.png" alt="Diálogo de Share en la pestaña Embedded: el código de un iframe que apunta a la vista reservar y un botón para copiarlo" width="560" height="253" loading="lazy" /></a>

*El código para incrustar `reservar`. Aquí la dirección es la de `preview`: solo vale en tu equipo.*

<div class="aviso info">
<p class="aviso-titulo">Qué es un web component</p>

Una etiqueta HTML propia, con su comportamiento dentro, que funciona en cualquier página. Si has usado Vaadin, ya los conoces: `<vaadin-button>` es uno.

</div>

Los dos códigos apuntan a la web desde la que los copias, así que cópialos de la publicada. Para usar los diagramas dentro de una aplicación de React está el capítulo 15.

## Que lo haga GitHub

Validar, hacer el build y subirlo a mano funciona hasta el día en que se te olvida. Mejor que lo haga una máquina con cada cambio.

<div class="aviso info">
<p class="aviso-titulo">Qué es CI</p>

*Continuous integration*, integración continua: cada vez que alguien propone o sube un cambio, un servidor descarga el proyecto y ejecuta las comprobaciones. Es como si alguien lanzara `mvn verify` en un equipo limpio con cada cambio, sin fiarse de que tú lo hayas hecho.

</div>

<div class="aviso info">
<p class="aviso-titulo">Qué son GitHub Actions y GitHub Pages</p>

**GitHub Actions** es la CI de GitHub: ejecuta lo que digan los archivos YAML de `.github/workflows/`. **GitHub Pages** es su alojamiento de webs estáticas. Sirve archivos; no ejecuta Java ni ningún otro programa.

</div>

Estas son las piezas de Actions:

| Pieza | Qué es |
|---|---|
| *workflow* | Un archivo YAML |
| *job* | Un grupo de pasos en una máquina |
| *step* | Un paso del job |
| `run` | Un paso que ejecuta una orden |
| `uses` | Un paso ya hecho: una **acción** |

Tu workflow tendrá dos jobs. En una pull request solo se valida; al llegar el cambio a `main`, se valida y se publica:

<pre class="mermaid">flowchart LR
  pr([pull request]) --&gt; v[validar]
  main([push a main]) --&gt; v
  v --&gt;|solo desde main| p[publicar]
  p --&gt; web([GitHub Pages])</pre>

*Si `validar` falla, `publicar` no se ejecuta, y un modelo con errores no llega a la web.*

### Cuándo se lanza y dónde

```yaml
on:
  pull_request:
    paths:
      - 'arquitectura/**'
  push:
    branches: [main]
    paths:
      - 'arquitectura/**'

permissions:
  contents: read

defaults:
  run:
    working-directory: arquitectura
```

- **`on`** dice qué lo lanza. Con `paths`, solo si el cambio toca esas rutas: tocar una clase Java no valida los diagramas. En la práctica añadirás la ruta del propio workflow, para que también se lance al corregirlo.
- **`permissions`** es lo que el workflow puede hacer en el repositorio. Aquí, solo leer.
- **`defaults`** pone la carpeta donde se ejecutan los `run`, como si hicieras `cd arquitectura`.

### Validar

```yaml
jobs:
  validar:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-node@v7
        with:
          node-version: 22
      - run: npm ci
      - run: npx likec4 validate --max-warnings 0
```

Cada job empieza en una máquina vacía: hay que descargar el código, instalar Node.js (LikeC4 pide la 22.23.3 o posterior) e instalar LikeC4. Con `--max-warnings 0` fallan también los avisos. Un paso que falla detiene el job, y la pull request queda marcada en rojo.

`npm ci` instala justo las versiones de `package-lock.json`. Así GitHub usa la misma 1.61.1 que tú, y una versión nueva no cambia la web por sorpresa.

<div class="aviso ojo">
<p class="aviso-titulo"><code>npm ci</code> falla si no has subido <code>package-lock.json</code></p>

Lo creó `npm install` en el capítulo 12, junto a `package.json`. Sin él:

```text
The `npm ci` command can only install with an existing package-lock.json
```

Se arregla subiendo los dos archivos al repositorio. `node_modules` no se sube.

</div>

### Lo que `--max-warnings 0` no ve

Tres fallos que ya conoces no cuentan como error ni como aviso. LikeC4 los escribe en la terminal, pero termina con `✓ Valid` y código 0 (observado con la 1.61.1 y la 1.62.0):

| Mensaje | Qué falta en la web | Capítulo |
|---|---|---|
| `Failed to register config file` | toda la configuración | [11](/cursos/likec4/11-configuracion-y-proyectos/) |
| `Cannot place deployment group` | la vista de despliegue | [10](/cursos/likec4/10-despliegue/) |
| `Sequence view does not support nested actors` | un paso de la secuencia | [09](/cursos/likec4/09-vistas-dinamicas/) |

Para que el workflow los detecte, el paso de validar guarda lo que escribe LikeC4 y busca esos textos:

```yaml
      - name: Validar el modelo
        run: |
          set -o pipefail
          npx likec4 validate --max-warnings 0 2>&1 | tee validar.log
          if grep -E "Failed to register|Cannot place deployment group|does not support nested actors" validar.log; then
            exit 1
          fi
```

- **`run: |`** permite escribir varias órdenes, una por línea.
- **`tee`** enseña la salida y además la guarda en `validar.log`. Con `2>&1` se guardan también los errores.
- **`set -o pipefail`** hace falta por el `|`: sin él, el resultado sería el de `tee`, que siempre va bien, y un modelo con errores pasaría.
- **`grep -E`** busca cualquiera de los tres textos. Si encuentra uno, lo enseña, y `exit 1` pone el paso en rojo.

<div class="aviso ojo">
<p class="aviso-titulo">Los textos pueden cambiar con otra versión</p>

Son mensajes de LikeC4, no algo que la guía prometa mantener. Al subir de versión, comprueba que siguen igual. Y en tu equipo, `npm run validar` no busca nada: lee lo que escribe aunque termine en `✓ Valid`.

</div>

### Publicar

El segundo job lleva tres datos antes de sus pasos:

```yaml
  publicar:
    needs: validar
    if: github.event_name == 'push'
    runs-on: ubuntu-latest
    permissions:
      contents: read
      pages: write
      id-token: write
    environment:
      name: github-pages
      url: ${{ steps.despliegue.outputs.page_url }}
```

- **`needs`** hace que espere a `validar`. Sin él, los dos irían a la vez.
- **`if`** lo salta en las pull request. Lo que publica es el `push`, y `on` ya lo limita a `main`.
- **`permissions`** añade lo que pide Pages: escribir en él (`pages`) y demostrar quién publica (`id-token`). Hay que repetir `contents: read`: al dar permisos en un job, los que no nombras se quitan.
- **`environment`** es el destino. Con `url`, GitHub enseña la dirección de la web al terminar.

Después de descargar el código, instalar Node.js y ejecutar `npm ci`, igual que en `validar`, vienen los pasos propios:

```yaml
      - id: pages
        uses: actions/configure-pages@v6
      - run: npx likec4 build -o build --base "${{ steps.pages.outputs.base_path }}/"
      - uses: actions/upload-pages-artifact@v5
        with:
          path: arquitectura/build
      - id: despliegue
        uses: actions/deploy-pages@v5
```

El primero pregunta a GitHub la ruta base y la deja en `base_path`: `/sistema-reservas-viaje`, o nada si pones un dominio propio. `${{ … }}` lee ese dato por el `id` del paso, como `${…}` en un `application.yml`. Los dos últimos empaquetan la carpeta y la publican.

<div class="aviso ojo">
<p class="aviso-titulo"><code>working-directory</code> no vale para los pasos con <code>uses</code></p>

Solo afecta a los `run`. Por eso el build escribe en `build`, dentro de `arquitectura/`, pero la acción que sube la carpeta necesita la ruta desde la raíz: `arquitectura/build`.

</div>

<div class="aviso info">
<p class="aviso-titulo">También hay una acción de LikeC4</p>

`likec4/actions@v1` hace el build, exporta a PNG o genera código, y sustituye a los pasos de Node.js, `npm ci` y `build`. Trae su propia versión de LikeC4, que puede ir por detrás de la última; se elige con `likec4-version`. Aquí usas `npx` porque ya tienes la versión fijada en `package.json`.

</div>

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

El repositorio es `java-cadabra/sistema-reservas-viaje`, y su rama predeterminada es `develop`: las pull request van a ella y `main` recibe lo terminado. Con este workflow, el modelo se valida en todas las pull request y la web cambia solo cuando algo llega a `main`.

</div>

## Práctica

Parte de lo que dejaste en los capítulos anteriores: el modelo y `package.json` en `arquitectura/`. No cambias ningún `.c4` y no hace falta subir nada a GitHub.

### Probar el build en local

- [ ] Desde `arquitectura/`, crea la web **sin** ruta base. La carpeta `build` no acabará en git: el `.gitignore` del proyecto ya la descarta.

  ```bash
  npx likec4 build -o build
  ```

- [ ] Sírvela como lo haría GitHub Pages, debajo del nombre del repositorio, y abre la dirección que muestra: sale en blanco.

  ```bash
  npx likec4 preview -o build --base /sistema-reservas-viaje/
  ```

- [ ] Párala con `Ctrl+C` y repite el build, ahora con la ruta base:

  ```bash
  npx likec4 build -o build --base /sistema-reservas-viaje/
  ```

- [ ] Vuelve a lanzar el mismo `preview`: ahora salen tus vistas.
- [ ] Abre «Reservar un viaje», pulsa «Share» y mira las dos pestañas. Después, para `preview` con `Ctrl+C`.

### El workflow: cuándo y dónde

- [ ] En la **raíz del proyecto**, no en `arquitectura/`, crea el archivo `.github/workflows/arquitectura.yml`. La carpeta `.github` ya existe; `workflows`, no.
- [ ] Ponle el nombre `Arquitectura`, con `name:`.
- [ ] En `on`, haz que se lance en las pull request que cambien algo de `arquitectura/` o el propio `.github/workflows/arquitectura.yml`.
- [ ] Haz que se lance también con un `push` a `main`, con las mismas dos rutas.
- [ ] Da al workflow solo permiso para leer el contenido.
- [ ] Haz que las órdenes se ejecuten en `arquitectura`.

### El job `validar`

- [ ] Crea el job `validar`, en `ubuntu-latest`.
- [ ] Añade los pasos que descargan el código e instalan Node.js 22, con `actions/checkout@v7` y `actions/setup-node@v7`.
- [ ] Añade un paso con `npm ci`.
- [ ] Añade el que valida el modelo y falla también con los avisos.
- [ ] Haz que ese mismo paso falle con los tres mensajes que `--max-warnings 0` no ve.

### El job `publicar`

- [ ] Crea el job `publicar`, en `ubuntu-latest`, que espere a `validar` y no se ejecute en las pull request.
- [ ] Dale los tres permisos: leer el contenido, escribir en Pages e identificarse.
- [ ] Ponle el entorno `github-pages`, con la `url` del paso `despliegue`.
- [ ] Repite los tres primeros pasos de `validar`: código, Node.js y `npm ci`.
- [ ] Añade un paso con el `id` `pages`, que use `actions/configure-pages@v6`.
- [ ] Añade el build, en la carpeta `build` y con la ruta base que da el paso `pages`.
- [ ] Sube la carpeta con `actions/upload-pages-artifact@v5`.
- [ ] Publica con `actions/deploy-pages@v5`, en un paso con el `id` `despliegue`.

### Corregir

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

El archivo `.github/workflows/arquitectura.yml`, en la raíz del proyecto:

```yaml
name: Arquitectura

on:
  pull_request:
    paths:
      - 'arquitectura/**'
      - '.github/workflows/arquitectura.yml'
  push:
    branches: [main]
    paths:
      - 'arquitectura/**'
      - '.github/workflows/arquitectura.yml'

permissions:
  contents: read

defaults:
  run:
    working-directory: arquitectura

jobs:
  validar:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-node@v7
        with:
          node-version: 22
      - run: npm ci
      - name: Validar el modelo
        run: |
          set -o pipefail
          npx likec4 validate --max-warnings 0 2>&1 | tee validar.log
          if grep -E "Failed to register|Cannot place deployment group|does not support nested actors" validar.log; then
            exit 1
          fi

  publicar:
    needs: validar
    if: github.event_name == 'push'
    runs-on: ubuntu-latest
    permissions:
      contents: read
      pages: write
      id-token: write
    environment:
      name: github-pages
      url: ${{ steps.despliegue.outputs.page_url }}
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-node@v7
        with:
          node-version: 22
      - run: npm ci
      - id: pages
        uses: actions/configure-pages@v6
      - run: npx likec4 build -o build --base "${{ steps.pages.outputs.base_path }}/"
      - uses: actions/upload-pages-artifact@v5
        with:
          path: arquitectura/build
      - id: despliegue
        uses: actions/deploy-pages@v5
```

</details>

### Opcional: publicarlo de verdad

La práctica termina en la corrección. Esto otro deja tus diagramas **en internet, a la vista de cualquiera**, y cambia la configuración del repositorio. Los pasos salen de la documentación de LikeC4 y de GitHub; al escribir el capítulo no se han probado.

1. En GitHub, abre el repositorio y ve a «Settings» → «Pages» ([enlace directo](https://github.com/java-cadabra/sistema-reservas-viaje/settings/pages)). En «Build and deployment», en «Source», elige «GitHub Actions». Necesitas ser administrador del repositorio.
2. Sube a tu rama el workflow, el modelo, `package.json` y `package-lock.json`, y abre una pull request a `develop`. Se ejecuta `validar`, y `publicar` sale como omitido.
3. Cuando esos cambios lleguen a `main`, se ejecutan los dos jobs. La dirección sale en la pestaña «Actions», dentro del job `publicar`.

<div class="aviso ojo">
<p class="aviso-titulo">GitHub puede impedir que <code>main</code> publique</p>

Al activar Pages, GitHub protege el entorno `github-pages`, y tu rama predeterminada no es `main`, sino `develop`. Si el job `publicar` se rechaza, el mensaje es de este tipo:

```text
Branch "main" is not allowed to deploy to github-pages due to environment protection rules.
```

Se arregla en «Settings» → «Environments» → «github-pages» ([enlace directo a los entornos](https://github.com/java-cadabra/sistema-reservas-viaje/settings/environments)): en «Deployment branches and tags», añade una regla para la rama `main`.

</div>

## Repaso

<details class="aviso pregunta">
<summary>Has publicado la web y sale una página en blanco, sin ningún error. ¿Qué miras primero?</summary>

La ruta base. En las herramientas del navegador verás que los archivos de `/assets/…` dan 404. Se repite el `build` con la ruta correcta en `--base`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué el workflow valida antes de publicar, si <code>build</code> ya lee el modelo?</summary>

Porque `build` enseña los errores, pero no falla: crea la web igual. `validate` sí falla, y con `needs: validar` no se llega a publicar.

</details>

<details class="aviso pregunta">
<summary>El workflow sale en verde, pero en la web falta una vista de despliegue. ¿Cómo puede ser?</summary>

Hay un grupo con piezas de nodos distintos. LikeC4 quita la vista, lo escribe en la terminal y termina con `✓ Valid`, también con `--max-warnings 0`. Por eso el workflow busca ese mensaje en la salida.

</details>

<details class="aviso pregunta">
<summary>La portada funciona, pero al abrir la dirección de una vista sale un 404. ¿Qué falta?</summary>

El fallback de SPA: el servidor no responde con `index.html` a las rutas que no conoce. En GitHub Pages lo resuelve `404.html`; en otros servidores, se configura o se usa `--use-hash-history`.

</details>

<details class="aviso pregunta">
<summary>Abres una pull request que solo cambia una clase Java. ¿Se ejecuta el workflow?</summary>

No. Con `paths`, solo se lanza si el cambio toca `arquitectura/` o el propio workflow.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>npm ci</code> y no <code>npx likec4@latest</code>?</summary>

`npm ci` instala la versión de `package-lock.json`, la misma que usas tú. Con `latest`, una versión nueva podría cambiar la web o romper la validación sin que hayas tocado nada.

</details>

<details class="aviso pregunta">
<summary>Un compañero sin acceso al repositorio quiere ver los diagramas, y no quieres publicarlos. ¿Qué le mandas?</summary>

El `index.html` de `build --output-single-file`: se abre con doble clic, sin servidor.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/13-chuleta.svg" alt="Lo que añade el capítulo 13 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `likec4 build -o build` | Crea la web estática |
| `likec4 preview -o build` | La sirve en local |
| `--base /repo/` | Ruta donde se publica |
| `--output-single-file` | Todo en un HTML |
| `--use-hash-history` | Vistas sin fallback |
| `likec4/actions@v1` | La acción de GitHub |
| `<likec4-view view-id="v">` | Vista en otra web |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Publicar tus diagramas](https://likec4.dev/guides/publish/)
- [GitHub Actions](https://likec4.dev/tooling/github/)
- [Incrustar diagramas en tu web](https://likec4.dev/guides/embed-to-website/)
- De GitHub, en inglés: [sintaxis de los workflows](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax), [Pages con un workflow propio](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages) y [entornos](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments)

</details>
