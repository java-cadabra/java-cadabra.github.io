# java-cadabra.github.io

La web de [JavaCadabra](https://github.com/java-cadabra): https://java-cadabra.github.io. Cursos, blog y portada, hechos con [Astro](https://astro.build/) y [Starlight](https://starlight.astro.build/).

Cada cambio en `master` se compila y se publica con GitHub Actions (`.github/workflows/publicar.yml`); en una pull request solo se prueba. Las rutas con el nombre de otro repositorio de la organización, como `/meta-harness-factory/`, son de la web de ese repositorio: aquí no se crean. La web de 2021 está en la etiqueta `v2021` y la portada de una sola página, en `v2026.12`.

## Uso

```bash
npm install
npm run borradores   # exporta artículos (también los borradores) y cursos, para verlos en local
npm run dev          # http://localhost:4321
npm run exportar     # exporta solo lo publicado: siempre antes de publicar la web
npm run build
npm test             # pruebas del exportador
```

Antes de hacer un commit, `npm run exportar`: los borradores no deben entrar en el historial. Lo comprueba `.githooks/pre-commit` (en un clon nuevo se activa con `git config core.hooksPath .githooks`).

## De dónde sale cada cosa

El contenido no se edita aquí: se edita el original y se vuelve a exportar.

| Contenido | Original | Sale si |
|---|---|---|
| Artículos | una bóveda de Obsidian | `estado: publicado` |
| Cursos | la carpeta del tutorial; sus ajustes, en `cursos/<curso>.json` | `estudio: estudiado` en el capítulo; con `"borradores": true` en el JSON, también los demás capítulos escritos, con un aviso de borrador |

Los originales no son públicos. Para exportar hace falta un `origenes.local.json` en la raíz, que no se versiona:

```json
{
  "articulos": "~/ruta/de/los/articulos",
  "academia": "~/ruta/del/plan/academia.json",
  "cursos": { "likec4": "~/ruta/del/tutorial" },
  "vetados": ["texto que nunca debe salir"]
}
```

En los cursos, las pestañas del original (`~~~tabs`, como Maven y Gradle) salen como apartados seguidos, cada uno con su título. En un curso con borradores, la chuleta añade la imagen de cada capítulo en borrador, porque la del original solo recoge lo estudiado.

**Premio del curso**: en un curso con borradores, la chuleta completa sale como premio. El original la dibuja en `_img/premio.svg` (y `premio_2.svg`… si la chuleta tiene varias hojas), con lo escrito abierto y con candado las tarjetas de los capítulos que faltan. El exportador la copia a `public/img/cursos/<curso>/premio/`, añade a la presentación el apartado «Tu premio al terminar» y escribe `src/premios/<curso>/premio.json` (tarjetas, cuántas están abiertas e imágenes). La página de cursos lo anuncia en su entrada, a la mitad del ancho junto al saludo (uno debajo del otro en el móvil), con el conejo del trofeo. Con ese JSON, pone en la tarjeta del curso la miniatura de la primera hoja, la línea «Premio: su chuleta · N de M tarjetas abiertas» y una barra de avance. Sin borradores o sin `premio.svg` no sale, y el exportador lo dice.

**Prácticas para descargar**: con `"practicas": true` en el JSON del curso (hoy, los de Git, Maven y BPMN), el exportador copia el `comprobaciones/NN/preparar.sh` de cada capítulo publicado a `public/practicas/<curso>/capNN.sh`. Monta el repositorio de partida de la práctica en la carpeta en la que se lanza. Si la práctica parte de un diagrama (`comprobaciones/NN/*.bpmn`), copia el diagrama a `capNN/` en vez del guion.

**Corrección de la práctica**: el texto de `correccion`, en el JSON del curso, sustituye en la web al paso «Corrige la práctica» de cada capítulo. Si cada práctica se comprueba de una forma, es un objeto con un texto por capítulo: `{"01": "…"}`. En un curso sin corrector (hoy, el de Claude Code) va a `null`: el capítulo no lleva ese paso y sale como está.

**Orden de los cursos**: `exportar.py rutas` (también lo hace `todo`) escribe `src/rutas.json` desde el plan de la academia (`academia` en `origenes.local.json`): los itinerarios, todos los cursos del plan, publicados (con su enlace) y previstos (sin él), y las relaciones entre ellos (`conviene antes`, `ayuda antes`, `sigue en`…). Del plan solo salen el id, el título, el itinerario y el tipo (curso o artículo): ni fechas ni notas. Las ideas marcadas como propuesta no salen. Un curso de `cursos/` que no esté en el plan para la exportación. Con él se hacen los itinerarios (`src/itinerarios.ts`), el mapa, la barra lateral de cada curso y sus avisos de antes y después.

**Barra lateral dentro de un curso**: `src/routeData.ts` (el `routeMiddleware` de Starlight) la reordena en cada página de `/cursos/<curso>/`: primero ese curso, abierto; luego «Antes, conviene» (los `conviene antes` y, con la insignia «opcional», los `ayuda antes`) y «Después» (cualquier relación que sale del curso), con los publicados primero y como mucho dos previstos, en gris, con «próximamente» y sin poder pulsarse; y al final «Otros cursos», plegado y por itinerario, solo con los publicados. Un artículo publicado (como el de SDKMAN) sale con la insignia «artículo». Fuera de los cursos, la barra es la de `astro.config.mjs`. Los logos de los enlaces y el guion que deja abiertas solo las secciones del curso están en `src/componentes/Barra.astro`.

**Aviso y tarjeta de los cursos** (`src/componentes/Contenido.astro`, que sustituye al `MarkdownContent` de Starlight): en la portada de cada curso, «Antes de empezar» con lo que conviene haber hecho y lo que ayuda haber visto (o «Empieza aquí» si no necesita nada), y al final del último capítulo publicado (el `NN-` más alto), la tarjeta «¿Y ahora?» (`#y-ahora`) con el conejo que señala y los cursos que siguen: los publicados y, como mucho, dos de los que vienen. Los dos enlazan a su tarjeta del mapa. Salen de `src/rutas.json`.

**Mapa de cursos** (`/cursos/mapa/`, `src/pages/cursos/mapa.astro`): un grafo por niveles que calcula `src/mapa.ts` desde `src/rutas.json`. Una franja por itinerario, con su color (`COLORES`) y su avance junto al título («1 de 6 publicados», contando los artículos), y una columna por nivel: cada curso va una columna después del último que conviene hacer antes, y los que no necesitan nada antes van a «Empieza aquí». Las flechas son un SVG detrás de las tarjetas: continuas, *conviene antes*; discontinuas, *ayuda antes*; de puntos moradas, *sigue en*. Encima del grafo va una leyenda con los tres tipos de flecha (con su punta) y los dos de tarjeta. Una flecha que puede bajar (o subir) recta desde su origen sin pasar por otras tarjetas sale por abajo (o por arriba) y entra por la izquierda en horizontal, como Java: fundamentos → Micrometer. Las tarjetas son HTML (`src/componentes/Mapa.astro`): los publicados enlazan a su curso o artículo y los previstos van en gris con «Próximamente». Cada tarjeta tiene su ancla (`/cursos/mapa/#maven`), que la resalta. Los publicados van con relieve, su color y «Curso» en color; los previstos, planos, rayados, con el color apagado y el texto gris. Al pasar el ratón por una tarjeta (o con el foco del teclado; los previstos tienen `tabindex`), se resalta su camino entero, lo que conviene antes y lo que sigue, y lo demás se apaga; con un ancla, el camino de ese curso queda resaltado al cargar (script en `Mapa.astro`). Cada flecha lleva encima una zona invisible de 12 px (`.mapa-zona`): al pasar por ella se resaltan la flecha y sus dos tarjetas y una etiqueta dice qué significa con los nombres de los cursos («Maven ayuda antes de Lombok, pero no hace falta»; `frase` en `Mapa.astro`). Las franjas no siguen el orden de la academia: se parte del que hace más cortas las flechas entre itinerarios (`ordenFranjas`) y, en cada grupo de itinerarios relacionados de hasta 6, se prueban todos los órdenes y gana el que menos cruces deja (`cruces`: flechas que se cortan o van montadas). Se recolocan solas si cambian las relaciones; la página de cursos y la lista del móvil siguen el de la academia. Dentro de cada franja, un curso se pone a la altura del primero que va antes en ella y deja libre la fila por la que pasa una flecha que salta su columna (`filasDe`). Cada flecha puede salir por la derecha, por arriba o por abajo de su origen y entrar por cualquier lado de su destino (`trazarTodas`): se parte de una forma por defecto y se prueban las demás, flecha a flecha, todas las de una misma tarjeta a la vez y por parejas de flechas que se cortan; gana la que no pasa por encima de ninguna tarjeta, deja menos cruces y menos líneas paralelas pegadas y, después, es más corta, tiene menos esquinas y entra por la izquierda. En cada lado de una tarjeta, los puntos se reparten según dónde está la otra punta, para que no se crucen al llegar; si una tarjeta tiene flechas por arriba y por abajo, cada lado se aparta del centro. Las que van a la columna de al lado con mucha diferencia de altura van en ángulo recto por el hueco entre columnas, cada una por su línea; las que saltan columnas con tarjetas en medio las rodean por los huecos y los pasillos entre filas o entre franjas, y las que llegan a la última columna así, por el margen derecho, entrando por la derecha (Docker → Testcontainers). Las que entran por arriba o por abajo acaban en un tramo vertical largo, para que la línea entre en la punta por su mitad. Algunas formas están fijadas a mano en `fijas`, dentro de `trazarTodas` (las pidió Vicente: Maven → Lombok por abajo, Maven → Gradle por la derecha, JUnit → ArchUnit por debajo, Spring Data JPA → Spring Batch por abajo, Spring Boot → Vaadin y SpringDoc por abajo…); al elegir el orden de las franjas, los mejores órdenes se vuelven a medir con las flechas ya colocadas, por eso la página del mapa tarda unos 7 s en compilar. Queda un cruce que no se puede quitar sin rodear OpenTelemetry: Maven → Lombok con Java: fundamentos → Micrometer. Si una flecha llega en vertical a un lado, toma el punto de arriba de ese lado si baja y el de abajo si sube. Unas relaciones en círculo paran la compilación. Entre 50rem y el ancho del grafo (unos 1900 px), el grafo se encoge hasta caber, como mucho al 70 % (`zoom`, script en `Mapa.astro`); más estrecho, barra horizontal. Por debajo de 50rem el grafo no cabe y sale en su lugar una lista por itinerario (`lista()`): desplegables con los cursos en orden, sin números: la línea los une y cada punto es un grupo que se puede hacer a la vez. Arriba, «Antes de empezar» con lo que el itinerario necesita de otros; solo un primer grupo que no necesita nada lleva «Empieza aquí». Debajo de cada curso, lo que conviene antes o sigue después en otros itinerarios. Las anclas (`#maven`) solo funcionan en el grafo. La página de cursos enlaza al mapa con el conejo que señala.

Carpetas generadas, que se borran y se rehacen al exportar: `src/content/blog`, `src/content/docs/cursos/<curso>`, `src/premios/<curso>`, `public/img/blog`, `public/img/cursos/<curso>` y `public/practicas/<curso>`.

## Imágenes

```
bóveda:  _img/<artículo>/            las de un artículo
         _img/_comunes/              las que usan varios
web:     public/img/blog/<artículo>/              public/img/blog/comunes/
         public/img/cursos/<curso>/<capítulo>/    public/img/cursos/<curso>/comunes/
```

En la web, el exportador decide la carpeta según qué páginas usan cada imagen. En la bóveda, Obsidian guarda lo que se pega en `_img`; esta orden lo lleva a su carpeta (sin `--aplicar` solo dice qué haría):

```bash
python3 -I herramientas/exportar.py ordenar-imagenes --aplicar
```

En los artículos, las imágenes se enlazan solo por su nombre, con texto alternativo y ancho: `![[captura.png|Qué se ve|600]]`.

### Cabeceras

La propiedad `cabecera` de un artículo es el nombre de un SVG de 1280 × 640, con un PNG del mismo nombre al lado: `cabecera: cabecera-dos-sobres.svg`. El SVG sale en franja en el artículo y entero en la lista del blog; el PNG es la imagen al compartir el enlace. También sale en la portada. Sin la propiedad, la lista y la portada enseñan el logo de la tecnología, y al compartir sale la imagen general, `compartir-es.png`, como en el resto de páginas. En la franja solo se ve entre el 9 % y el 75 % de la altura: lo importante del dibujo va ahí.

## El conejo

`src/componentes/Personaje.astro` pone el conejo de cuerpo entero en la postura que se le pida, en claro o en oscuro según el tema. Las posturas están en `public/logos/personaje`; son copias de los logos de la marca, y solo están las que se usan. Cuatro posturas se hicieron aquí a partir de `saluda` y todavía no están entre los logos de la marca: `trofeo` (levanta un trofeo lleno de chuletas), para la página de cursos; `mapa` (sostiene un mapa desplegado con una ruta hasta una ✕), para el mapa de cursos; `lee` (con gafas redondas y un libro abierto), para «Sigue leyendo» al final de los artículos; y `senala` (señala con la varita, con destellos en la punta), para «Empieza aquí», el aviso de antes de empezar y la tarjeta del final de cada curso.

`src/componentes/SigueLeyendo.astro` cierra cada artículo con otro que comparta etiquetas, el curso de su tecnología, si lo hay, y el RSS.

## Idiomas y licencias

La portada es la de la chistera, en español (`src/pages/index.astro`) y en inglés (`src/pages/en/index.astro`). Es HTML propio, sin Starlight, con su estilo y su guion en `public/portada.css` y `public/portada.js`. Los cursos y los cuatro últimos artículos salen solos en la española. Las cifras de `forja` se copian a mano: al publicar una skill o volver a medirla, hay que actualizarlas en las dos. El resto de la web va solo en español.

Cada curso dice su `itinerario` en `cursos/<curso>.json` (testing, arquitectura, codigo…, la lista y su orden salen de `src/rutas.json`, los de la academia de forja-skills): la página de cursos los agrupa por él y no muestra los itinerarios sin cursos. Un itinerario que no está en la lista para la compilación.

Cada curso necesita la licencia de la documentación que adapta en `public/licencias/<curso>.txt` y su aviso en el campo `licencia` de `cursos/<curso>.json`. Sin el archivo, el exportador se para.

## Logos de tecnologías

Salen solos. Un artículo lleva el de su primera etiqueta con logo, y un curso, el de su nombre (o el `icono` de `cursos/<curso>.json`), también en la barra lateral (`src/componentes/Barra.astro`). La lista está en `src/tecnologias.ts`: para añadir uno, basta una línea con el icono de [Simple Icons](https://simpleicons.org) o la ruta de un logo propio en `public/logos/tecnologias/`. El color es el oficial, oscurecido o aclarado solo lo necesario para un contraste de 3:1. Una etiqueta sin logo se queda en texto.

## Logo animado

`public/logos/javacadabra-banner-animado-*.svg`: el conejo pestañea y, cada 16 segundos, se esconde, deja fuera las orejas y vuelve a salir. Es CSS dentro del propio SVG: los tiempos están al principio del archivo, iguales en la versión clara y en la oscura. Si el sistema pide menos movimiento, hay que poner el banner fijo con `<picture>`, porque dentro de un `<img>` el SVG no siempre se entera. La portada de la chistera tiene su propio conejo, así que ahora mismo ninguna página usa este.

## Qué no puede salir

El exportador se para sin escribir nada si encuentra una nota incrustada, un bloque Dataview, un enlace a un archivo local, una ruta del equipo, un token o uno de los textos de `vetados`. Los enlaces a notas privadas se quedan en texto y los comentarios `%%` se quitan.

## Terceros

`src/gramaticas/likec4.tmLanguage.json` es de [LikeC4](https://github.com/likec4/likec4) v1.61.1 (MIT). Los iconos de la barra lateral son de [Lucide](https://lucide.dev) (ISC). Los logos salen de [Simple Icons](https://simpleicons.org) (CC0) y de cada proyecto; las marcas son de sus dueños. La letra Chilanka lleva su licencia OFL en `public/fuentes/`.
