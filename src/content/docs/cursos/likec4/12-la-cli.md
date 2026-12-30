---
title: "La CLI"
description: "Cómo se fija LikeC4 en el proyecto con npm y qué hace su línea de órdenes: validar, formatear, exportar los diagramas a PNG, JSON, Markdown y Draw.io, generar Mermaid y PlantUML, y usarla con Docker sin instalar nada."
sidebar: {"order": 12, "label": "12 · La CLI", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Fijar la versión de LikeC4 en el proyecto y dar un nombre corto a tus órdenes.
- Validar el modelo de forma que también fallen los avisos.
- Formatear los archivos `.c4`.
- Exportar los diagramas a imágenes, JSON, Markdown y Draw.io, y generar Mermaid y PlantUML.
- Usar LikeC4 con Docker, sin instalar nada más.

</div>

Ya usas la CLI, la herramienta de línea de órdenes de LikeC4: `npx likec4 start` abre los diagramas y `npx likec4 validate` comprueba el modelo. Aquí la dejas instalada en el proyecto y aprendes las demás órdenes del día a día.

Todas las órdenes del capítulo se ejecutan desde `arquitectura/`.

## Instalarla en el proyecto

Si LikeC4 no está instalado, `npx likec4` lo descarga de npm y lo ejecuta. Es cómodo para probar, pero no dice en ninguna parte qué versión usa tu proyecto. Para que todos usen la misma, se instala como dependencia:

```bash
npm install --save-dev --save-exact likec4@1.61.1
```

<div class="aviso info">
<p class="aviso-titulo">npm visto desde Maven</p>

**npm** es el gestor de paquetes de Node.js. Trabaja con tres cosas:

- `package.json` es como el `pom.xml`: las dependencias y los scripts del proyecto.
- `package-lock.json` apunta la versión exacta de cada paquete, también de los que trae LikeC4. Lo escribe npm y se guarda en Git.
- `node_modules/` es la carpeta donde se descargan. Está dentro del proyecto, no en una común como `~/.m2`, y no se guarda en Git.

</div>

`--save-dev` la apunta en `devDependencies`, las dependencias que solo hacen falta para desarrollar. `--save-exact` escribe `1.61.1`. Sin esa opción, npm escribe `^1.61.1`, que admite también versiones posteriores, como una 1.62.

A partir de ahí, `npx likec4` usa la versión instalada. Quien se descargue el proyecto la instala con una orden, que respeta lo apuntado en `package-lock.json`:

```bash
npm ci
```

<div class="aviso info">
<p class="aviso-titulo"><code>node_modules</code> no estorba al modelo</p>

LikeC4 busca archivos `.c4` en todas las subcarpetas, pero se salta `node_modules`. Con un `.c4` roto puesto ahí dentro, `likec4 validate` ni lo mira, tampoco si pones tu propio `exclude` en la configuración (observado con la 1.61.1).

</div>

### Órdenes con nombre: los scripts

En `package.json` puedes poner nombre a las órdenes que repites:

```json
{
  "scripts": {
    "ver": "likec4 start"
  }
}
```

Se ejecutan con `npm run`:

```bash
npm run ver
```

Dentro de un script no hace falta `npx`: npm ya busca en `node_modules`. Si quieres añadir una opción solo esta vez, ponla detrás de `--`, como en `npm run ver -- --port 3000`.

## Validar

`likec4 validate` busca errores de sintaxis, nombres que no existen y layouts manuales que ya no encajan con su vista. Al acabar devuelve un **código de salida**.

<div class="aviso info">
<p class="aviso-titulo">Qué es un código de salida</p>

Es el número con el que termina un programa: 0 si ha ido bien y otro si ha fallado. Es lo que mira un servidor de integración continua para poner un paso en rojo cuando `mvn verify` acaba en `BUILD FAILURE`. En la terminal se ve con `echo $?`, justo después de la orden.

</div>

| Resultado | `validate` | `validate --max-warnings 0` |
|---|---|---|
| Sin errores ni avisos | 0 | 0 |
| Solo avisos | 0 | 1 |
| Algún error | 1 | 1 |

Un aviso suele señalar un fallo de verdad, como un enlace roto en una descripción. Con `--max-warnings 0` no se te pasa:

```text
WARN  likec4.c4:validate Warning …/arquitectura/reservas.c4:10:50 Element 'pasarela-de-pagos' not found
ERROR likec4.c4:validate ✗ Invalid (6 files, 0 errors, 1 warnings (max 0))
```

El número es el máximo de avisos que admites. Con `--max-warnings 5`, falla a partir del sexto.

<div class="aviso info">
<p class="aviso-titulo">En los avisos, la línea es la de tu editor</p>

`reservas.c4:10:50` es la línea 10, columna 50. Los errores, en cambio, se cuentan desde 0: `Line 42` es la línea 43 (observado con la 1.61.1).

</div>

Con `--no-layout` se salta la comprobación de los layouts manuales, la del capítulo 08.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>--file</code>, un modelo roto puede salir como válido</p>

`--file vistas.c4` no valida solo ese archivo: valida todo, pero solo cuenta los problemas de ese. Con un error en `reservas.c4`, termina así y con código 0 (observado con la 1.61.1):

```text
INFO  likec4.c4:validate ✓ Valid (6 files)
```

Pasa lo mismo si te equivocas al escribir el nombre del archivo. Úsalo para centrarte en un archivo, nunca para decidir si el modelo está bien.

</div>

## Formatear

`likec4 format` ordena los espacios, la sangría y los saltos de línea, como el formateador de IntelliJ. No cambia lo que dice el modelo. Para ver qué archivos cambiaría, sin tocarlos:

```bash
npx likec4 format --check
```

Si alguno no sigue el formato, los lista y termina con código 1:

```text
ERROR likec4.c4:format 2 of 6 file(s) need formatting:
  servicios/servicio-clientes.c4
  vistas.c4
```

Sin `--check`, los reescribe:

```bash
npx likec4 format
```

Para uno solo, la opción es `--files vistas.c4`, en plural: en `validate` es `--file`.

## Sacar los diagramas

Hay dos familias de órdenes. `export` exporta las vistas o el modelo entero; `gen` genera código a partir de ellos:

| Orden | Qué sale | Para qué |
|---|---|---|
| `export png` | Una imagen por vista | Documentos, correos |
| `export json` | Un `likec4.json` | Tus propios scripts |
| `export markdown` | Un `README.md` | Verlo en GitHub |
| `export drawio` | Un `.drawio` por vista | Retocar en Draw.io |
| `gen mermaid` | Un `.mmd` por vista | Notas en Markdown |
| `gen plantuml` | Un `.puml` por vista | Herramientas de UML |

<div class="aviso info">
<p class="aviso-titulo">Mermaid, PlantUML y Draw.io</p>

**Mermaid** y **PlantUML** son, como LikeC4, lenguajes para escribir diagramas con texto; GitHub y Obsidian dibujan los de Mermaid. **Draw.io** es un editor de diagramas en el que se dibuja con el ratón.

</div>

Todo lo que sale es una copia: si cambias el modelo, hay que volver a exportar. Tampoco hay camino de vuelta: lo que retoques en Draw.io no se puede importar en LikeC4.

### Decir dónde

Si no dices nada, las imágenes, los `.drawio` y los diagramas de `gen` se guardan junto a tus archivos `.c4`. Mejor en una carpeta aparte, con `--outdir`:

```bash
npx likec4 gen mermaid --outdir exportado
```

El JSON es un solo archivo, así que su opción es `--outfile`:

```bash
npx likec4 export json --outfile exportado/modelo.json
```

<div class="aviso ojo">
<p class="aviso-titulo"><code>export drawio</code> no hace caso de <code>--output</code></p>

En `export png`, `--output` vale igual que `--outdir`. En `export drawio` no, y tampoco da error: escribe los archivos junto a tus `.c4` (observado con la 1.61.1). Usa siempre `--outdir`.

</div>

`export markdown` no tiene ninguna de las dos: escribe `README.md` en la carpeta del proyecto, con todas las vistas en Mermaid. Si ya tenías uno escrito por ti, no lo toca y avisa; con `--force` lo sobrescribe.

Con `--all-in-one`, `export drawio` escribe un solo archivo, `diagrams.drawio`, con una pestaña por vista. Si Draw.io no consigue abrir lo exportado, la guía recomienda añadir `--uncompressed`.

### Las imágenes

`export png` abre las vistas en un navegador sin ventana y les hace una captura. Con `--filter` eliges cuáles, por su nombre, y puedes repetirlo:

```bash
npx likec4 export png --outdir exportado --filter index --filter 'serv*'
```

Con `--dark` salen en tema oscuro.

<div class="aviso ojo">
<p class="aviso-titulo">«Executable doesn't exist»: falta el navegador</p>

El navegador lo maneja **Playwright**, una biblioteca para controlar navegadores desde código, como Selenium. Se instala con LikeC4, pero su navegador se descarga aparte. Si falta, el error es este:

```text
browserType.launch: Executable doesn't exist at …
```

Se arregla una vez, desde `arquitectura/`:

```bash
npx playwright install chromium
```

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Exportar un modelo roto puede no fallar</p>

Con el tipo de `pasarela` mal escrito, `export png` sacó diez de las once vistas y terminó con código 0 (observado con la 1.61.1). El error sale entre los mensajes, pero es fácil no verlo. Con otros errores sí se para. Valida siempre antes de exportar.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">A veces falta algún icono en las imágenes</p>

La captura se hace a veces antes de que el icono cargue, y queda su hueco (observado con la 1.61.1). No hay ningún mensaje, y cambia de una vez a otra: con el mismo modelo, unas exportaciones salen bien y otras no.

<a class="ampliar" href="/img/cursos/likec4/12-la-cli/iconos.png"><img src="/img/cursos/likec4/12-la-cli/iconos.png" alt="La caja Reservas dos veces: a la izquierda, con el icono de Java; a la derecha, con el hueco vacío" width="520" height="160" loading="lazy" /></a>

*La misma caja en dos exportaciones del mismo modelo.*

Mira las imágenes antes de usarlas. Si falta un icono, vuelve a exportar esa vista con `--filter`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Las vistas dinámicas salen como diagrama, aunque lleven <code>variant sequence</code></p>

`pago` se abre como secuencia en el navegador, pero `export png` la dibuja como diagrama, sin el recuadro del `alt` (observado con la 1.61.1). Para la secuencia, añade `--seq`:

```bash
npx likec4 export png --outdir exportado --filter pago --seq
```

</div>

## Con Docker, sin Node.js

La imagen `likec4/likec4` trae la CLI, Node.js y el navegador de las capturas. Sirve donde no quieras instalar Node.js. Se monta la carpeta del modelo en `/data` y detrás va la orden de siempre, sin la palabra `likec4`:

```bash
docker run --rm -v "$PWD:/data" likec4/likec4:1.61.1 validate
```

Sin la etiqueta `:1.61.1`, Docker usa `latest` y pierdes la versión fija. La imagen ocupa 1,5 GB.

Para ver los diagramas, publica el puerto y abre `http://localhost:5173`:

```bash
docker run --rm --init -t -v "$PWD:/data" -p 5173:5173 likec4/likec4:1.61.1 start
```

<div class="aviso ojo">
<p class="aviso-titulo">En Linux, lo que exporta Docker es de <code>root</code></p>

El contenedor trabaja como `root`, así que la carpeta `exportado` queda a su nombre y no puedes borrar lo que hay dentro (observado con la 1.61.1). Se arregla cambiando el dueño:

```bash
sudo chown -R "$USER" exportado
```

Con `--user "$(id -u):$(id -g)"` en `docker run` los archivos no cambian de dueño, y `format` funciona. `export png`, en cambio, no encuentra entonces el navegador y falla.

</div>

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

El proyecto es de Maven y no tiene ningún `package.json`. El de la práctica va dentro de `arquitectura/`, no en la raíz: así todo lo de Node.js queda junto al modelo, y tus servicios no se enteran.

</div>

## Práctica

Parte de tu modelo del capítulo 11. Todo va en `arquitectura/`, y las órdenes se ejecutan desde ahí.

### Instalar LikeC4

- [ ] Crea `arquitectura/package.json` con un objeto JSON y dos propiedades: `"private"`, con el valor `true`, y `"type"`, con el valor `"module"`. La primera evita que el paquete se publique en npm por error; la segunda dice que el JavaScript de la carpeta usa módulos modernos, con `import`.
- [ ] Crea `arquitectura/.gitignore` con dos líneas: `node_modules/` y `exportado/`.
- [ ] Instala LikeC4 1.61.1 como dependencia de desarrollo, con la versión exacta.
- [ ] Comprueba que `package.json` tiene ahora `devDependencies`, sin `^` delante de la versión, y que ha aparecido `package-lock.json`.

### Los scripts

- [ ] En `package.json`, añade `"scripts"` con tres órdenes:
  - `ver`, que abre los diagramas en el navegador;
  - `validar`, que valida el modelo y falla si hay algún aviso;
  - `exportar`, que exporta todas las vistas a PNG en la carpeta `exportado`.

### Usarlos

- [ ] Ejecuta `npm run validar`. Tiene que salir `✓ Valid`. Si hay algún aviso, corrígelo.
- [ ] Mira qué archivos no siguen el formato, sin cambiarlos.
- [ ] Formatéalos.
- [ ] Ejecuta `npm run exportar`. Si falta el navegador, instálalo como dice el aviso y repite.
- [ ] Abre las imágenes de `arquitectura/exportado/`: hay una por vista. Mira si a alguna le falta un icono.
- [ ] Exporta otra vez solo `pago`, ahora como secuencia.
- [ ] Ejecuta `git status --untracked-files=all .`: ni `node_modules` ni `exportado` aparecen. `package-lock.json` sí, porque se guarda en Git.

### Corregir

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

`arquitectura/package.json`, antes de instalar:

```json
{
  "private": true,
  "type": "module"
}
```

`arquitectura/.gitignore`:

```text
node_modules/
exportado/
```

La instalación:

```bash
npm install --save-dev --save-exact likec4@1.61.1
```

`arquitectura/package.json`, ya con los scripts:

```json
{
  "private": true,
  "type": "module",
  "scripts": {
    "ver": "likec4 start",
    "validar": "likec4 validate --max-warnings 0",
    "exportar": "likec4 export png --outdir exportado"
  },
  "devDependencies": {
    "likec4": "1.61.1"
  }
}
```

Ver qué archivos no siguen el formato:

```bash
npx likec4 format --check
```

Formatearlos:

```bash
npx likec4 format
```

Y exportar `pago` como secuencia:

```bash
npx likec4 export png --outdir exportado --filter pago --seq
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué ganas instalando LikeC4 en el proyecto, si <code>npx likec4</code> ya funcionaba?</summary>

La versión queda escrita: todos usan la misma, y también el servidor de integración continua. Con `npx` a secas no lo dice ningún archivo.

</details>

<details class="aviso pregunta">
<summary><code>likec4 validate</code> enseña un aviso y termina con código 0. ¿Cómo haces que falle?</summary>

Con `--max-warnings 0`: ningún aviso permitido.

</details>

<details class="aviso pregunta">
<summary><code>likec4 validate --file vistas.c4</code> dice «Valid». ¿Está bien el modelo?</summary>

No lo sabes. Solo cuenta los problemas de `vistas.c4`: puede haber errores en los demás archivos. Para saberlo, valida sin `--file`.

</details>

<details class="aviso pregunta">
<summary>Has exportado los PNG y faltan vistas, pero la orden no ha fallado. ¿Qué miras?</summary>

Si el modelo es válido, con `npm run validar`. Con un modelo roto, `export png` puede sacar solo algunas vistas y terminar con código 0.

</details>

<details class="aviso pregunta">
<summary>En el PNG de <code>pago</code> no se ve el recuadro con los dos caminos. ¿Por qué?</summary>

Porque `export png` dibuja las vistas dinámicas como diagrama, aunque lleven `variant sequence`. Hay que añadir `--seq`.

</details>

<details class="aviso pregunta">
<summary>¿Qué se guarda en Git: <code>package.json</code>, <code>package-lock.json</code>, <code>node_modules</code>?</summary>

Los dos primeros. `node_modules` se vuelve a crear con `npm ci`, a partir de ellos.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/12-chuleta.svg" alt="Lo que añade el capítulo 12 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `npm i -D -E likec4` | Instala y fija la versión |
| `validate --max-warnings 0` | Falla también con avisos |
| `format --check` | Lista lo no formateado |
| `format` | Formatea los archivos |
| `export png --outdir d` | Una imagen por vista |
| `export png --seq` | Dinámicas como secuencia |
| `export json` · `drawio` | Modelo · vistas en Draw.io |
| `gen mermaid` · `plantuml` | Un diagrama por vista |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [CLI de LikeC4](https://likec4.dev/tooling/cli/)
- [Validar tu modelo en CI](https://likec4.dev/guides/validate-your-model/)
- [LikeC4 Docker](https://likec4.dev/tooling/docker/)
- [Integración con Draw.io](https://likec4.dev/tooling/drawio/)

</details>
