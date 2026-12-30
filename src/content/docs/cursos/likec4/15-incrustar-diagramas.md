---
title: "Incrustar diagramas en una aplicación"
description: "Cómo mostrar una vista de LikeC4 dentro de una página o una aplicación tuya: qué forma elegir, los web components, el plugin de Vite con React, la configuración de la aplicación y la personalización de la interfaz."
sidebar: {"order": 15, "label": "15 · Incrustar diagramas en una aplicación", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Elegir cómo mostrar un diagrama dentro de una página tuya.
- Generar un web component y usarlo en una página HTML.
- Montar una aplicación mínima con Vite y React que enseña una vista de tu modelo.
- Qué se cambia en `likec4.app.config` y qué en el archivo de personalización.

</div>

Este capítulo es opcional. No hace falta que sepas React ni Vite: aquí está lo justo para entender la práctica.

## Qué forma elegir

Hasta ahora has visto los diagramas en la aplicación de LikeC4, la que abre `likec4 start`. **Incrustar** es lo contrario: tú tienes la página, con tus textos, y el diagrama es una pieza más. No es una imagen: al pulsarlo se abre un explorador para recorrer el modelo.

<div class="aviso info">
<p class="aviso-titulo">Qué es un web component</p>

Es una etiqueta HTML nueva, definida con JavaScript, que el navegador trata como una de las suyas. Ya los usas: el `Button` de Vaadin en Java es, en el navegador, la etiqueta `<vaadin-button>`. La de LikeC4 se llama `<likec4-view>`.

</div>

<div class="aviso info">
<p class="aviso-titulo">Qué es React</p>

Una biblioteca de JavaScript para construir la interfaz con **componentes**, piezas que se meten unas dentro de otras, como en Vaadin, pero que se ejecutan en el navegador. LikeC4 está hecho con React, y por eso ofrece sus vistas también como componentes de React.

</div>

<div class="aviso info">
<p class="aviso-titulo">Qué es Vite</p>

Hace para el código del navegador lo que Maven para el de Java: resuelve los `import`, traduce y empaqueta. También trae un servidor de desarrollo que actualiza la página al guardar. Vaadin lo usa por dentro para su parte de navegador.

</div>

| Tu caso | Qué usar | Sin React | Sin repetir la orden |
|---|---|---|---|
| Solo quieres los diagramas en línea | `likec4 build` | ✅ | — |
| Una página HTML cualquiera | Web component | ✅ | — |
| Aplicación React con Vite | Plugin de Vite | — | ✅ |
| Aplicación React sin Vite | `likec4 gen react` | — | — |

La última columna dice si el diagrama sigue al modelo por sí solo. El plugin de Vite lee tus `.c4` directamente. Con los demás, al cambiar el modelo hay que volver a lanzar la orden, a mano o en GitHub Actions. `likec4 build` es el sitio del capítulo 13.

Para una aplicación hecha con Vaadin Flow, la opción natural es el web component: no obliga a meter React en tu código. En este capítulo solo se prueba en una página HTML.

## En cualquier página: el web component

Una orden genera un archivo JavaScript con todo dentro: tus vistas y React. Desde `arquitectura/`:

```bash
npx likec4 gen webcomponent -o ~/prueba-likec4/diagramas.js
```

Al lado, una página que lo usa:

```html
<!doctype html>
<html lang="es">
  <head>
    <meta charset="UTF-8" />
  </head>
  <body>
    <h1>Una página sin React</h1>
    <likec4-view view-id="conectados"></likec4-view>
    <script src="diagramas.js"></script>
  </body>
</html>
```

Guárdala como `~/prueba-likec4/index.html` y ábrela con doble clic: funciona sin servidor (observado con la 1.61.1).

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>&lt;meta charset=&quot;UTF-8&quot; /&gt;</code> la página puede salir en blanco</p>

El ejemplo de la guía no lo lleva. Si el navegador lee el script con otra codificación, no lo ejecuta, y en la consola (F12) sale esto en Chromium:

```text
Invalid or unexpected token
```

Se arregla con esa línea al principio de `<head>`.

</div>

La etiqueta admite cuatro atributos:

| Atributo | Qué decide | Si no lo pones |
|---|---|---|
| `view-id` | La vista | `index` |
| `browser` | Si al pulsar se abre el explorador | `true` |
| `dynamic-variant` | `diagram` o `sequence` | `diagram` |
| `color-scheme` | `light` o `dark` | El del sistema |

<div class="aviso ojo">
<p class="aviso-titulo">Forzar el oscuro en una página clara deja textos que no se leen</p>

Con `color-scheme="dark"` y el sistema en claro cambian las etiquetas y los títulos, pero no el fondo: el título del recuadro del sistema sale azul pálido sobre azul claro (observado con la 1.61.1). Si tu página es clara, pon `light`; si sigue al sistema, no pongas nada.

</div>

Si la vista ya lleva `variant sequence`, como `pago`, sale como secuencia sin poner `dynamic-variant` (observado con la 1.61.1).

El prefijo `likec4` se cambia con `-w`: con `-w viaje`, la etiqueta es `<viaje-view>`.

## En una aplicación React: el plugin de Vite

Aquí no generas nada. El **plugin** se añade a Vite, como un plugin al `pom.xml`, lee tu modelo y te da un componente listo para usar. Un proyecto así tiene cuatro archivos:

| Archivo | Qué es | Se parece a |
|---|---|---|
| `package.json` | Dependencias y órdenes | `pom.xml` |
| `vite.config.js` | Los plugins de Vite | `<build><plugins>` |
| `index.html` | La página, con un hueco | La plantilla |
| `src/main.jsx` | El código que llena el hueco | `main` |

### Decirle dónde está el modelo

```js
// vite.config.js
import react from '@vitejs/plugin-react'
import { LikeC4VitePlugin } from 'likec4/vite-plugin'
import { defineConfig } from 'vite'

export default defineConfig({
  plugins: [
    LikeC4VitePlugin({ workspace: './modelo' }),
    react(),
  ],
})
```

`workspace` es la carpeta de los `.c4`, contada desde la raíz del proyecto de Vite, donde está `vite.config.js`. Puede estar fuera, con `../`.

<div class="aviso ojo">
<p class="aviso-titulo"><code>LikeC4VitePlugin()</code>, con los paréntesis vacíos, no arranca</p>

La guía lo escribe así, pero con la 1.61.1 falla:

```text
TypeError: Cannot destructure property 'environments' of 'undefined' as it is undefined.
```

Se arregla pasándole un objeto con las opciones, aunque sea vacío: `LikeC4VitePlugin({})`.

</div>

### Usar la vista

<div class="aviso info">
<p class="aviso-titulo">Qué es JSX</p>

Es JavaScript que admite etiquetas en medio del código. `<LikeC4View viewId="index" />` crea el componente `LikeC4View` con ese dato, como harías en Java con un constructor. El navegador no lo entiende: Vite lo traduce. Por eso el archivo acaba en `.jsx`.

</div>

```jsx
// src/main.jsx
import { createRoot } from 'react-dom/client'
import { LikeC4View } from 'likec4:react/tienda'

createRoot(document.getElementById('raiz')).render(
  <LikeC4View viewId="index" />
)
```

- `likec4:react/tienda` no es un archivo ni un paquete. Es un **módulo virtual**: lo crea el plugin al vuelo a partir del modelo. `tienda` es el nombre del proyecto, el `name` de `likec4.config.json`.
- `createRoot(…).render(…)` mete el componente en el elemento de la página que tiene ese `id`.

`LikeC4View` admite más propiedades. Las más útiles son `browser={false}`, para que no se abra el explorador, y `pannable` y `zoomable`, para mover y ampliar el diagrama.

<div class="aviso ojo">
<p class="aviso-titulo">El nombre del proyecto y la carpeta dan el mismo error</p>

Si el nombre del `import` no existe, o si `workspace` apunta a una carpeta sin modelo, sale esto:

```text
Error: Project ID reservas is not registered
```

Mira más arriba en la salida. Si pone `no LikeC4 sources found`, lo que está mal es `workspace`. Si no, revisa el nombre.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Una vista que no existe no detiene el build</p>

`npm run build` termina bien y el error solo se ve en la página, en un recuadro rojo:

```text
LikeC4 View conectado not found in LikeC4Model.
Available views: index, mapa, bases-de-datos, …
```

Se arregla con uno de los nombres de la lista.

</div>

El plugin también puede darte un web component, con `likec4:webcomponents/tienda`, si usas Vite pero no React.

## Configurar la aplicación de LikeC4

Lo anterior es para tu aplicación. Para la de LikeC4, la de `start` y `build`, hay un archivo que evita repetir opciones en cada orden. Se llama `likec4.app.config.js` (o `.ts`) y va en `arquitectura/`:

```js
import { defineAppConfig } from 'likec4/config'

export default defineAppConfig({
  theme: 'dark',
  build: {
    outDir: './web',
  },
  server: {
    port: 3300,
  },
})
```

Con él, `npx likec4 start` abre en el puerto 3300 y en oscuro, y `npx likec4 build` escribe en `web/`. Una opción de la línea de órdenes gana a la del archivo.

No lo confundas con el del capítulo 11:

| Archivo | Describe |
|---|---|
| `likec4.config.json` | El proyecto: nombre, título, estilos |
| `likec4.app.config.js` | Cómo se sirve y se construye |

<div class="aviso ojo">
<p class="aviso-titulo">El plugin de Vite no lee <code>likec4.app.config</code></p>

Lo avisa la guía. Ese archivo es de la CLI; con el plugin, las opciones van en `LikeC4VitePlugin({ … })`. Y de las de la interfaz, solo `customization` cambia lo que incrustas.

</div>

Si cambias el archivo con `likec4 start` en marcha, hay que reiniciarlo. Una opción mal escrita detiene la orden:

```text
✖ Unrecognized key: "titulo"
```

## Cambiar piezas de la interfaz

La **personalización** cambia partes de la interfaz, como el logotipo o la forma de las cajas, por componentes tuyos de React. Para colores y tamaños no hace falta: eso son los estilos del modelo. Este archivo pone «Viajes» en lugar del logotipo de LikeC4:

```jsx
// personalizacion.jsx
import { defineCustomComponents } from 'likec4/react'

export default defineCustomComponents({
  LogoSvg: (props) => (
    <svg viewBox="0 0 120 32" {...props}>
      <text x="0" y="24" fontSize="24" fill="currentColor">Viajes</text>
    </svg>
  ),
})
```

LikeC4 no lo busca: se lo indicas con `customization: './personalizacion.jsx'`, en `likec4.app.config.js` para la CLI o en las opciones del plugin para tu aplicación.

<div class="aviso info">
<p class="aviso-titulo">Las dos cosas son experimentales</p>

La guía avisa de que la configuración de la aplicación y la personalización pueden cambiar. Si actualizas LikeC4, compruébalas.

</div>

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

La práctica crea `arquitectura-web/`, una página con un título tuyo y la vista `conectados` debajo. El modelo sigue solo en `arquitectura/`: la aplicación lo lee de allí y no lo copia.

</div>

## Práctica

Parte de tu proyecto con el modelo del capítulo 11, el que se llama `reservas-viaje`. No cambias nada en `arquitectura/`. Necesitas Node.js 22.23.3 o posterior.

### El proyecto

- [ ] En la raíz de `sistema-reservas-viaje`, junto a `arquitectura/`, crea la carpeta `arquitectura-web/`. Todo lo demás va dentro.
- [ ] Crea `.gitignore` para no subir las dependencias ni el resultado:

  ```text
  node_modules/
  dist/
  ```

- [ ] Crea `package.json`. Cópialo tal cual: las versiones van exactas, sin `^`, para que dentro de un año funcione igual.

  ```json
  {
    "name": "arquitectura-web",
    "private": true,
    "type": "module",
    "scripts": {
      "dev": "vite",
      "build": "vite build",
      "preview": "vite preview"
    },
    "dependencies": {
      "react": "19.3.1",
      "react-dom": "19.3.1"
    },
    "devDependencies": {
      "@vitejs/plugin-react": "6.4.0",
      "likec4": "1.61.1",
      "vite": "8.4.6"
    }
  }
  ```

- [ ] Abre una terminal en `arquitectura-web/` e instala las dependencias:

  ```bash
  npm install
  ```

- [ ] Crea `index.html`. Cópialo también. El `<div id="app">` es el hueco del diagrama; `max-width` lo limita, porque ocupa todo el ancho que le dejes.

  ```html
  <!doctype html>
  <html lang="es">
    <head>
      <meta charset="UTF-8" />
      <title>Reservas de viaje: la arquitectura</title>
    </head>
    <body>
      <h1>Así está hecho el sistema de reservas</h1>
      <div id="app" style="max-width: 700px"></div>
      <script type="module" src="/src/main.jsx"></script>
    </body>
  </html>
  ```

### El diagrama

- [ ] Crea `vite.config.js` con los dos plugins, `LikeC4VitePlugin` y `react()`. El modelo está en `../arquitectura`.
- [ ] Crea `src/main.jsx`. Importa `LikeC4View` del módulo virtual del proyecto `reservas-viaje`.
- [ ] En el mismo archivo, muestra la vista `conectados` en el elemento `app` de la página.

### Mirar el resultado

- [ ] Arranca el servidor de desarrollo y abre la dirección que escribe, normalmente `http://localhost:5173`:

  ```bash
  npm run dev
  ```

- [ ] Pulsa el fondo del diagrama: se abre el explorador. Ciérralo con el aspa.
- [ ] Sin parar el servidor, cambia en `arquitectura/reservas.c4` el título `'Pagos'` por otro y guarda: el diagrama cambia sin recargar la página. Después, deshaz el cambio.
- [ ] Para el servidor con Ctrl+C y genera la versión para publicar, en `dist/`. Sale un aviso de tamaño (`Some chunks are larger than 500 kB`): no es un error, LikeC4 pesa casi 3 MB.

  ```bash
  npm run build
  ```

- [ ] Mírala en la dirección que escribe esta orden. Con doble clic en `dist/index.html` no se ve el diagrama: esta versión necesita un servidor.

  ```bash
  npm run preview
  ```

### Corregir

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

`.gitignore`, `package.json` e `index.html` son los de la práctica.

`arquitectura-web/vite.config.js`:

```js
import react from '@vitejs/plugin-react'
import { LikeC4VitePlugin } from 'likec4/vite-plugin'
import { defineConfig } from 'vite'

export default defineConfig({
  plugins: [
    LikeC4VitePlugin({ workspace: '../arquitectura' }),
    react(),
  ],
})
```

`arquitectura-web/src/main.jsx`:

```jsx
import { createRoot } from 'react-dom/client'
import { LikeC4View } from 'likec4:react/reservas-viaje'

createRoot(document.getElementById('app')).render(
  <LikeC4View viewId="conectados" />
)
```

Así queda la página:

<a class="ampliar" href="/img/cursos/likec4/15-incrustar-diagramas/pagina.png"><img src="/img/cursos/likec4/15-incrustar-diagramas/pagina.png" alt="Página con el título «Así está hecho el sistema de reservas» y, debajo, la vista conectados: Cliente, Reservas, Clientes, Pagos, Camunda 8 y la pasarela" width="480" height="587" loading="lazy" /></a>

Y así, al pulsar el diagrama:

<a class="ampliar" href="/img/cursos/likec4/15-incrustar-diagramas/explorador.png"><img src="/img/cursos/likec4/15-incrustar-diagramas/explorador.png" alt="El explorador de LikeC4 abierto encima de la página, con la barra de navegación, el buscador y el aspa para cerrarlo" width="600" height="436" loading="lazy" /></a>

</details>

## Repaso

<details class="aviso pregunta">
<summary>Tienes una página HTML sin React y quieres enseñar una vista. ¿Qué usas?</summary>

El web component: `likec4 gen webcomponent` genera el script, y en la página pones `<likec4-view view-id="…">`.

</details>

<details class="aviso pregunta">
<summary>Cambias el modelo. ¿Se actualiza el diagrama incrustado?</summary>

Con el plugin de Vite, sí, incluso sin recargar mientras `npm run dev` está en marcha. Con un web component generado, no: hay que volver a lanzar la orden.

</details>

<details class="aviso pregunta">
<summary>En <code>likec4:react/reservas-viaje</code>, ¿de dónde sale <code>reservas-viaje</code>?</summary>

Del `name` de `likec4.config.json`. No es una carpeta.

</details>

<details class="aviso pregunta">
<summary>Sale <code>Project ID reservas-viaje is not registered</code>, y el nombre está bien. ¿Qué miras?</summary>

`workspace`, en `vite.config.js`. Si la carpeta no tiene modelo, más arriba pone `no LikeC4 sources found`.

</details>

<details class="aviso pregunta">
<summary>Pones <code>theme: &#x27;dark&#x27;</code> en <code>likec4.app.config.js</code> y tu aplicación con Vite no cambia. ¿Por qué?</summary>

Porque ese archivo solo lo lee la CLI, para `start`, `build` y otras órdenes. El plugin de Vite no lo mira, y el diagrama incrustado sigue los colores del sistema.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/15-chuleta.svg" alt="Lo que añade el capítulo 15 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `gen webcomponent -o f.js` | Web component con todo |
| `<likec4-view view-id="v">` | Vista en HTML |
| `LikeC4VitePlugin({ … })` | Plugin de Vite |
| `workspace: '../ruta'` | Carpeta del modelo |
| `likec4:react/<proyecto>` | Módulo con tus vistas |
| `<LikeC4View viewId="v"/>` | Vista en React |
| `likec4.app.config.js` | Opciones de la CLI |
| `customization: './f.jsx'` | Cambia la interfaz |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Elegir cómo incrustar diagramas](https://likec4.dev/tooling/embed/)
- [Plugin de Vite de LikeC4](https://likec4.dev/tooling/vite-plugin/)
- [Componentes de React](https://likec4.dev/tooling/react/)
- [Web components](https://likec4.dev/tooling/web-components/)
- [Configuración de la aplicación](https://likec4.dev/tooling/app-config/)
- [Personalización de la interfaz](https://likec4.dev/tooling/customization/)

</details>
