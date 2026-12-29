---
title: "Primeros pasos con LikeC4"
description: "Qué es LikeC4, con qué editor se trabaja, las tres instrucciones de primer nivel de un archivo .c4 y cómo ver el primer modelo con likec4 start o en el playground."
sidebar: {"order": 1, "label": "01 · Primeros pasos con LikeC4"}
lastUpdated: 2026-12-13
---

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es LikeC4 y por qué un solo modelo da muchas vistas.
- Qué editor usar: la extensión de VS Code, el plugin de IntelliJ o el playground.
- Escribir un archivo `.c4` con `specification`, `model` y `views`.
- Ver los diagramas en el navegador con `npx likec4 start`.

</div>

## Qué es LikeC4

LikeC4 es un **DSL para describir arquitecturas de software**. La arquitectura se escribe en archivos de texto, como el código, y los diagramas se generan a partir de ellos.

<div class="aviso info">
<p class="aviso-titulo">Qué es un DSL</p>

Un DSL (*domain-specific language*, lenguaje específico de dominio) es un lenguaje pequeño hecho para una sola tarea, al contrario que Java, que sirve para cualquier cosa. SQL es un DSL para consultar bases de datos; el `build.gradle.kts` de Gradle (su *Kotlin DSL*), para describir un build; el de LikeC4, para describir arquitecturas.

</div>

<a class="ampliar" href="/img/cursos/likec4/01-primeros-pasos/oficial-bigbank-index.png"><img src="/img/cursos/likec4/01-primeros-pasos/oficial-bigbank-index.png" alt="Vista index del ejemplo Big Bank: un cliente, el sistema de banca por internet y los sistemas con los que se relaciona" width="3866" height="1954" loading="lazy" /></a>

*La vista `index` del ejemplo Big Bank de la documentación oficial de LikeC4: así se ve un modelo más completo, a dónde llegarás a lo largo del tutorial.*

La idea central es separar el **modelo** de las **vistas**:

| Pieza | Qué es |
|---|---|
| Modelo | Los elementos de la arquitectura y sus relaciones. Hay uno solo: todos los archivos fuente se fusionan en un único modelo. |
| Vista | Una proyección del modelo, definida con predicados (qué incluir o excluir). De cada vista sale un diagrama. |

<pre class="mermaid">flowchart LR
  A[&quot;Archivos .c4&quot;] --&gt; M[&quot;Un único modelo&quot;]
  M --&gt; V1[&quot;Vista index&quot;]
  M --&gt; V2[&quot;Otra vista&quot;]
  V1 --&gt; D1[&quot;Diagrama&quot;]
  V2 --&gt; D2[&quot;Diagrama&quot;]</pre>

*Todos los archivos se fusionan en un solo modelo; cada vista lo proyecta y de cada vista sale un diagrama.*

Como todas las vistas leen del mismo modelo, un cambio en un elemento se ve en todos los diagramas donde aparece. No hay que redibujar nada a mano.

Los archivos fuente llevan la extensión `.c4` o `.likec4`. Da igual cuántos haya ni cómo los repartas en carpetas: LikeC4 los junta todos en el mismo modelo.

## El editor

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

Si trabajas con IntelliJ IDEA, instala el plugin **LikeC4** del [JetBrains Marketplace](https://plugins.jetbrains.com/plugin/30490-likec4). Usa la versión **1.2.0** (IntelliJ 2025.2 o posterior), instalada desde disco: la 1.3.0 falla al instalarse (mira el aviso de abajo). En este tutorial los diagramas se ven en el navegador con la CLI (más abajo), así que la vista previa del editor no te hace falta.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">El plugin 1.3.0 no se instala en IntelliJ 2026.3</p>

A fecha de 2026-12-13, la versión 1.3.0 del plugin no se instala en IntelliJ 2026.3:

```text
Plugin "LikeC4" was not installed: Failed to load the
plugin descriptor from the downloaded archive. The
archive is probably not an IntelliJ plugin.
```

Lo provoca un error de empaquetado del plugin: el nombre de uno de sus módulos no coincide con el de su archivo ([corrección propuesta](https://github.com/likec4/jetbrains-plugin/pull/123), sin integrar). Se evita con la 1.2.0: descarga el [ZIP](https://plugins.jetbrains.com/plugin/download?pluginId=30490&version=1.2.0) sin descomprimirlo, ve a *Settings → Plugins → ⚙ → Install Plugin from Disk…*, selecciónalo y reinicia. No actualices a la 1.3.0; espera a una versión posterior.

<img src="/img/cursos/likec4/01-primeros-pasos/plugin-intellij.png" alt="Ventana Settings → Plugins de IntelliJ con LikeC4 1.2.0 instalado y activado, y el botón Update que ofrece la 1.3.0" width="600" height="467" loading="lazy" />

*LikeC4 1.2.0 instalado y activado. No pulses «Update» ni «Update All»: ofrecen pasar a la 1.3.0 (1.2.0 → 1.3.0).*

</div>

<div class="aviso ojo">
<p class="aviso-titulo">«Node.js not found», aunque lo tengas instalado</p>

Con Node.js instalado con nvm, la 1.2.0 puede avisar de «Node.js not found» y proponer `npm install -g @likec4/lsp`, aunque ya lo tengas instalado. Pulsa «No»: repetir la instalación no lo arregla.

Lo provoca que el plugin busca `npx` en el PATH con el que se abrió IntelliJ. nvm se carga en `~/.zshrc`, así que si lo abres desde el escritorio su carpeta no está en ese PATH. Se arregla con un enlace en `~/.local/bin` (si esa carpeta está en el PATH del escritorio), ejecutado desde una terminal, y volviendo a abrir el archivo `.c4`:

```bash
ln -s "$(which npx)" ~/.local/bin/npx
```

El enlace apunta a la versión actual de Node.js: si la desinstalas, hay que rehacerlo. La alternativa es abrir IntelliJ desde una terminal. La 1.3.0 ya corrige este fallo, así que con una versión posterior que se instale bien podrás borrar el enlace.

</div>

LikeC4 tiene extensión o plugin para varios editores. Esto es lo que la página de editores dice que ofrece cada uno:

| | VS Code | IntelliJ | Neovim | Emacs |
|---|:-:|:-:|:-:|:-:|
| Resaltado | ✅ | ✅ | ✅ | ✅ |
| Autocompletado | ✅ | ✅ | ✅ | ✅ |
| Navegación | ✅ | ✅ | ✅ | ✅ |
| Validación | ✅ | — | ✅ | ✅ |
| Cambios de nombre seguros | ✅ | — | — | ✅ |
| Vista previa en directo | ✅ | — | ✅ | — |
| Servidor MCP | ✅ | — | — | — |

*«—»: la página no lo menciona. Zed tiene una extensión de la comunidad (`zed-likec4`) sin detalles.*

Dónde se consigue cada uno: VS Code, extensión oficial (Marketplace u Open VSX); IntelliJ y demás IDE de JetBrains, plugin del JetBrains Marketplace; Neovim, plugin `likec4.nvim`; Emacs, sin paquete: se conecta a mano el servidor de lenguaje (con Eglot o lsp-mode). El servidor MCP sirve para que un asistente de IA, como Claude Code, consulte el modelo.

El **servidor de lenguaje** es el programa que valida, autocompleta y navega por los archivos `.c4`; el editor habla con él por **LSP** (*Language Server Protocol*, el protocolo estándar entre editores y servidores de lenguaje, el mismo que usan VS Code o IntelliJ con muchos lenguajes). La extensión de VS Code ya lo trae; para los demás editores se instala aparte:

```bash
npm install -g @likec4/lsp
```

En IntelliJ no es obligatorio, pero sí recomendable: el plugin no trae el servidor, lo arranca con `npx @likec4/lsp`. Si el paquete está instalado de forma global, `npx` usa ese; si no, tiene que descargarlo al abrir el primer archivo `.c4`. Si usas nvm, los paquetes globales van por versión de Node.js: al cambiar de versión hay que reinstalarlo.

### El playground, sin instalar nada

Si solo quieres probar, abre un [playground (editor en línea) vacío](https://playground.likec4.dev/w/blank/) en una pestaña nueva: es una de las dos formas de empezar que propone el tutorial oficial (la otra es la extensión de VS Code). El [tutorial en el playground](https://playground.likec4.dev/w/tutorial/) trae el ejemplo del tutorial oficial para jugar con él.

## Las instrucciones de primer nivel

Un archivo fuente debe tener **al menos una** de estas instrucciones de primer nivel:

| Instrucción | Para qué sirve |
|---|---|
| `specification` | Define los tipos de elemento que se usarán en el modelo: sistema, aplicación, microservicio… |
| `model` | Los elementos de la arquitectura, sus jerarquías y sus relaciones |
| `views` | Las visualizaciones |
| `global` | Estilos y grupos de predicados compartidos por todas las vistas (se ve más adelante) |
| `diff` | Cambios previstos del modelo (se ve en el capítulo 14) |

En este capítulo bastan las tres primeras. Puede haber varias instrucciones del mismo tipo (dos bloques `views`, por ejemplo).

```likec4
// example.c4
specification {
  //...
}

model {
  //...
}

views {
  //...
}
```

Cada cosa va en su bloque: los elementos y las relaciones, en `model`; las vistas, en `views`.

<div class="aviso ojo">
<p class="aviso-titulo">Las vistas no van dentro de <code>model</code></p>

Si escribes una vista dentro de `model`, el analizador espera la llave que cierra el modelo y se encuentra `view`:

```text
Line 5: Expecting token of type '}' but found `view`.
```

Lo provoca un `view index { … }` dentro de `model { … }`. Se arregla cerrando `model` y poniendo la vista en su propio bloque `views { … }`.

</div>

## El primer modelo

Es el del tutorial oficial, en tres pasos.

**1. La especificación.** Primero se declaran los tipos de elemento. El tutorial oficial usa dos, `actor` y `system`. LikeC4 no trae tipos fijos: los nombres de los tipos los eliges tú (la propia documentación lo resume con «Define whatever you want»); en la práctica usarás `sistema`.

```likec4
// tutorial.c4
specification {
  element actor
  element system
}
```

**2. El modelo.** Después se crean los elementos de nivel superior. Cada uno tiene un nombre (`customer`), un tipo de la especificación (`actor`) y un título entre comillas (`'Customer'`); si no se pone título, se usa el nombre. El nombre es el identificador con el que te refieres al elemento en el resto del código; el título es lo que se lee en el diagrama. Una relación es una flecha `->` del elemento de origen al de destino, con su título opcional entre comillas.

```likec4
model {
  customer = actor 'Customer'
  saas = system 'Our SaaS'

  customer -> saas 'enjoys our product'
}
```

Una relación representa **cualquier enlace** entre elementos: interacciones, llamadas, delegaciones, dependencias, flujos. Tú decides qué significa.

<div class="aviso ojo">
<p class="aviso-titulo">Cada tipo se declara antes en <code>specification</code></p>

Todo tipo que uses en `model` tiene que estar declarado en `specification`. Si escribes `reservas = sistema '…'` sin `element sistema`, `likec4 validate` dice:

```text
Line 5: Could not resolve reference to ElementKind named 'sistema'.
```

Lo provoca un tipo sin declarar (o mal escrito). Se arregla añadiendo `element sistema` dentro de `specification { }`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Los dos extremos de una relación tienen que existir</p>

Con `cliente -> pagos` y sin ningún elemento `pagos`:

```text
Line 6: Could not resolve reference to Referenceable named 'pagos'.
Line 6: Target not resolved
```

Lo provoca un destino que no existe o con el nombre mal escrito. Se arregla usando el nombre de un elemento declarado o declarando el elemento.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Dos elementos no pueden llamarse igual</p>

El nombre de cada elemento tiene que ser único dentro de su mismo padre (aquí, el nivel superior de `model`). Con dos elementos `cliente = …`:

```text
Line 5: Duplicate element name cliente
Line 6: Duplicate element name cliente
```

El error sale en las dos líneas porque las dos declaran el mismo nombre. Se arregla dando otro nombre a uno de los dos.

</div>

**3. La vista.** Los diagramas se generan a partir de las vistas. La vista general se llama `index`, y `include *` mete en ella los elementos de nivel superior:

```likec4
views {
  view index {
    include *
  }
}
```

`index` es una vista especial: es la que se muestra por defecto si no se indica el nombre de ninguna vista, y si no la defines se genera sola con los elementos de nivel superior. En la práctica de este capítulo, la vista `index` dibuja el cliente, el sistema de reservas y la flecha entre ellos:

<a class="ampliar" href="/img/cursos/likec4/01-primeros-pasos/index.png"><img src="/img/cursos/likec4/01-primeros-pasos/index.png" alt="Vista index de la práctica: la caja Cliente unida a la caja Sistema de reservas de viaje por una flecha «Reserva un viaje»" width="240" height="358" loading="lazy" /></a>

*La vista `index` del modelo de la práctica: «Cliente» → «Sistema de reservas de viaje», con la relación «Reserva un viaje».*

El tutorial oficial sigue con una jerarquía (`component ui` y `component backend` dentro de `saas`) y una segunda vista, `view of saas`. Eso se estudia en los capítulos 03 y 06.

<div class="aviso ojo">
<p class="aviso-titulo"><code>include *</code> solo muestra el nivel superior</p>

`include *` no muestra todo el modelo: incluye solo los elementos de **nivel superior** y deduce las relaciones entre ellos a partir de los elementos anidados. Si `customer` se relaciona con `saas.ui`, en la vista `index` se dibuja una relación entre `customer` y `saas`, aunque no la hayas escrito.

</div>

## Verlo con la CLI

La CLI `likec4` arranca un servidor de desarrollo con la vista previa de los diagramas. Se instala con npm, así que necesitas Node.js: la guía oficial para publicar los diagramas pide **Node.js 22.23.3 o posterior** (la página de la CLI no indica versión).

Sin instalar nada, en la carpeta de los archivos `.c4`:

```bash
npx likec4 start
```

Si la vas a usar a menudo, instálala de forma global y llámala directamente:

```bash
npm install --global likec4
likec4 start
```

`likec4 start` busca de forma recursiva los archivos `*.c4` y `*.likec4` de la carpeta actual, los analiza y sirve los diagramas en `http://localhost:5173`. Al **guardar** un archivo fuente, el diagrama se actualiza en el navegador (recarga en caliente). Tiene dos alias, `likec4 serve` y `likec4 dev`, y el puerto se cambia con `--port`.

Al abrir esa dirección sale la portada, con una tarjeta por vista:

<a class="ampliar" href="/img/cursos/likec4/01-primeros-pasos/portada-navegador.png"><img src="/img/cursos/likec4/01-primeros-pasos/portada-navegador.png" alt="Portada de LikeC4 en el navegador: 2 elementos, 1 relación, 1 vista y la tarjeta «Landscape view»" width="600" height="363" loading="lazy" /></a>

*La portada con el modelo de la práctica terminado. Arriba a la derecha, los contadores de elementos, relaciones y vistas. La vista `index` aparece como «Landscape view» porque no tiene título.*

Al pulsar la tarjeta se abre el diagrama, en `http://localhost:5173/view/index/`:

<a class="ampliar" href="/img/cursos/likec4/01-primeros-pasos/vista-navegador.png"><img src="/img/cursos/likec4/01-primeros-pasos/vista-navegador.png" alt="Vista index abierta en el navegador: las cajas Cliente y Sistema de reservas de viaje, unidas por la flecha «Reserva un viaje»" width="600" height="442" loading="lazy" /></a>

*La vista `index` abierta: los dos elementos y la relación «Reserva un viaje».*

Lo cómodo es dejarlo en marcha en otra ventana del terminal mientras editas el modelo en IntelliJ. Para pararlo, pulsa `Ctrl+C` en esa ventana: el modelo sigue en tus archivos `.c4` y lo vuelves a ver con `likec4 start`. No uses `Ctrl+Z`, que solo lo deja en pausa con el puerto ocupado.

<div class="aviso consejo">
<p class="aviso-titulo">El diagrama no cambia mientras escribes</p>

El servidor lee los archivos del disco, así que no ve lo que todavía no has guardado. IntelliJ guarda solo, pero no en cada pulsación: pulsa `Ctrl+S` para ver el cambio enseguida. Si aun así el diagrama no cambia, refresca el navegador.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">El servidor solo se ve desde tu ordenador</p>

Por defecto el servidor escucha en `localhost` (dentro de un contenedor, en `0.0.0.0`). Para que escuche en todas las interfaces de red hay que añadir `--listen 0.0.0.0` a la orden.

</div>

## Práctica

Es el hilo de todo el tutorial: en cada capítulo ampliarás el modelo de `sistema-reservas-viaje` partiendo del que dejaste en el capítulo anterior. Como este es el primero, empiezas desde cero. Trabaja en una rama propia.

- [ ] Comprueba que tienes Node.js 22.23.3 o posterior con `node --version`.
- [ ] Instala el servidor de lenguaje con `npm install -g @likec4/lsp`.
- [ ] Instala el plugin LikeC4 1.2.0 en IntelliJ IDEA desde disco (la 1.3.0 falla; mira el aviso de «El editor»).
- [ ] En la raíz de `sistema-reservas-viaje`, crea la carpeta `arquitectura/` y dentro un archivo `reservas.c4`.
- [ ] Escribe la especificación con dos tipos de elemento: `actor` y `sistema`.
- [ ] Escribe el modelo con dos elementos: el cliente (`cliente`, un `actor`, título «Cliente») y el sistema de reservas de viaje (`reservas`, un `sistema`, título «Sistema de reservas de viaje»).
- [ ] Añade también en `model` la relación de `cliente` a `reservas`, con el título «Reserva un viaje».
- [ ] Añade la vista `index` con `include *`.
- [ ] Desde `arquitectura/`, ejecuta `npx likec4 start` y abre `http://localhost:5173`.
- [ ] Con el servidor en marcha, cambia el título del sistema, guarda con `Ctrl+S` y mira cómo se actualiza el diagrama (después déjalo como estaba).
- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
- [ ] Bonus: pega el mismo archivo en el [playground](https://playground.likec4.dev/w/blank/) y compara.

<details class="aviso ejemplo">
<summary>Solución</summary>

`arquitectura/reservas.c4`:

```likec4
specification {
  element actor
  element sistema
}

model {
  cliente = actor 'Cliente'
  reservas = sistema 'Sistema de reservas de viaje'

  cliente -> reservas 'Reserva un viaje'
}

views {
  view index {
    include *
  }
}
```

Y en la terminal:

```bash
cd arquitectura
npx likec4 start
```

<a class="ampliar" href="/img/cursos/likec4/01-primeros-pasos/index.png"><img src="/img/cursos/likec4/01-primeros-pasos/index.png" alt="Resultado de la práctica: Cliente unido a Sistema de reservas de viaje por la flecha «Reserva un viaje»" width="240" height="358" loading="lazy" /></a>

*El resultado en la vista `index`: dos cajas, «Cliente» y «Sistema de reservas de viaje», unidas por una flecha con el título «Reserva un viaje».*

Los nombres (`cliente`, `reservas`) son los que usarás para referirte a los elementos en el resto del tutorial; los títulos entre comillas son lo que se lee en el diagrama.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué un cambio en el modelo se ve en todos los diagramas?</summary>

Porque hay un solo modelo y cada vista es una proyección de él. Los diagramas se generan desde las vistas, no se dibujan a mano.

</details>

<details class="aviso pregunta">
<summary>¿Qué extensiones puede tener un archivo fuente de LikeC4?</summary>

`.c4` o `.likec4`.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace cada una de las instrucciones <code>specification</code>, <code>model</code> y <code>views</code>?</summary>

`specification` define los tipos de elemento; `model`, los elementos y sus relaciones; `views`, las visualizaciones.

</details>

<details class="aviso pregunta">
<summary>¿Qué significa «Could not resolve reference to ElementKind named 'sistema'»?</summary>

Que en `model` usas el tipo `sistema` sin haberlo declarado. Se arregla con `element sistema` en `specification`.

</details>

<details class="aviso pregunta">
<summary>¿Muestra <code>include *</code> todos los elementos del modelo?</summary>

No. Solo los de nivel superior, y deduce las relaciones entre ellos a partir de los elementos anidados.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace <code>npx likec4 start</code> y dónde se ven los diagramas?</summary>

Busca los archivos `*.c4` y `*.likec4` de la carpeta actual y sus subcarpetas, y arranca un servidor de desarrollo en `http://localhost:5173`, que actualiza los diagramas al guardar los archivos (recarga en caliente).

</details>

## Para la chuleta

<img src="/img/cursos/likec4/01-primeros-pasos/chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="374" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `npx likec4 start` | Abre la vista previa |
| `.c4` · `.likec4` | Archivos del modelo |
| `specification { … }` | Tipos del proyecto |
| `model { … }` | Elementos y relaciones |
| `cliente = actor 'Cliente'` | Crea un elemento |
| `a -> b 'título'` | Relación con título |
| `views { … }` | Bloque de vistas |
| `view index { include * }` | Vista de nivel superior |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Primeros pasos](https://likec4.dev/tutorial/)
- [Editores](https://likec4.dev/tooling/editors/)
- [Introducción](https://likec4.dev/dsl/intro/)
- [CLI de LikeC4](https://likec4.dev/tooling/cli/)
- [Publicar tus diagramas](https://likec4.dev/guides/publish/) (requisito de Node.js)
- [Especificación](https://likec4.dev/dsl/specification/)
- [Modelo](https://likec4.dev/dsl/model/)
- [Relaciones](https://likec4.dev/dsl/relationships/)
- [Vistas](https://likec4.dev/dsl/views/) (la vista `index`)
- [Plugin de LikeC4 para JetBrains](https://github.com/likec4/jetbrains-plugin) (arranque del servidor de lenguaje y error de la versión 1.3.0)

</details>
