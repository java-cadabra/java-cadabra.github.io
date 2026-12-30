---
title: "Configuración y proyectos"
description: "El archivo de configuración de un proyecto LikeC4: nombre, título, archivos que entran y que no, alias de imágenes y estilos; y cómo repartir un modelo en varios proyectos que comparten la especificación y se importan elementos."
sidebar: {"order": 11, "label": "11 · Configuración y proyectos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Dar nombre y título a tu proyecto con `likec4.config.json`.
- Descubrir por qué LikeC4 no hace caso a tu configuración.
- Decidir qué archivos entran en el modelo y cuáles no.
- Cambiar colores y estilos para todo el proyecto.
- Repartir un modelo en varios proyectos y usar en uno lo que define otro.

</div>

## El archivo de configuración

Un **proyecto** de LikeC4 es una carpeta de archivos `.c4` con su propio modelo y sus propias vistas. El tuyo es `arquitectura/`, y hasta ahora no lo has configurado: por eso LikeC4 lo llama `default`. Es el nombre que sale en grande en la página de inicio del navegador.

Para configurarlo, se pone un `likec4.config.json` en esa carpeta. Vale para ella y para todas sus subcarpetas:

```json
{
  "$schema": "https://likec4.dev/schemas/config.json",
  "name": "agencia",
  "title": "Agencia de viajes"
}
```

- **`name`** identifica el proyecto. Es para LikeC4 y para los demás proyectos, como el `artifactId` de un `pom.xml`.
- **`title`** es para las personas: sustituye a `default` en la página de inicio. Es opcional.
- **`$schema`** no cambia nada en LikeC4. Le dice al editor qué propiedades existen.

<a class="ampliar" href="/img/cursos/likec4/11-configuracion-y-proyectos/titulo.png"><img src="/img/cursos/likec4/11-configuracion-y-proyectos/titulo.png" alt="Página de inicio con el título «Sistema de reservas de viaje» donde antes ponía «default»" width="480" height="79" loading="lazy" /></a>

*La página de inicio después de la práctica.*

El nombre tiene tres reglas: no puede repetirse, no puede ser `default` y no puede llevar `.`, `@` ni `#`. Usa letras, números, `_` y `-`. Si no lo pones, LikeC4 usa el de la carpeta.

<div class="aviso info">
<p class="aviso-titulo">Qué es JSON5</p>

Es JSON con más manga ancha: admite comentarios con `//` y una coma detrás del último elemento. LikeC4 lee así su configuración, aunque el archivo termine en `.json`. Tu editor puede marcar esos comentarios como error.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Con un error en la configuración, el modelo sigue saliendo válido</p>

LikeC4 no se para: ignora el archivo entero y sigue como si no existiera. Esto escribe `likec4 validate` si el nombre lleva un punto (sin la ruta completa ni el detalle interno):

```text
WARN  likec4.server.workspace Failed to register config file '…/likec4.config.json'
  Config validation failed:
  ✖ Project name cannot contain ".", "@" or "#", try to use A-z, 0-9, _ and -
    → at name
WARN  likec4.server.workspace loaded 0 projects out of 1
INFO  likec4.c4:validate ✓ Valid (6 files)
```

Pasa lo mismo si falta una coma. La pista rápida está en el navegador: si el título vuelve a ser `default`, busca `Failed to register config file` en la terminal.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Una propiedad mal escrita no da ni un aviso</p>

Con `"titulo"` en vez de `"title"`, LikeC4 carga el proyecto y no dice nada (observado con la 1.61.1). El título será el nombre del proyecto. Las propiedades van siempre en inglés.

</div>

El archivo también puede ser `.likec4.config.json`, `.likec4rc` o `likec4.config.ts`, pero solo uno por carpeta. TypeScript hace falta cuando necesitas código, por ejemplo para calcular un valor. Para datos, JSON es más sencillo.

## Un ajuste que se nota: el explorador de relaciones

Cada caja tiene abajo un icono con dos cuadraditos y dos flechas. Al pulsarlo se abre el **explorador de relaciones**: a la izquierda, quién llama a esa pieza; a la derecha, a quién llama ella.

De entrada solo enseña las relaciones de la vista en la que estás (`view`). Desde «La compensación», Camunda 8 tendría una sola. Con `global` se abre con las de todo el modelo:

```json
{
  "name": "agencia",
  "webapp": {
    "relationshipsBrowser": {
      "defaultScope": "global"
    }
  }
}
```

<a class="ampliar" href="/img/cursos/likec4/11-configuracion-y-proyectos/relaciones.png"><img src="/img/cursos/likec4/11-configuracion-y-proyectos/relaciones.png" alt="Explorador de relaciones de Camunda 8 en modo Global: Reservas a la izquierda y, a la derecha, Clientes, Pagos, Reservas y Cancelar coche" width="640" height="349" loading="lazy" /></a>

*Las relaciones de Camunda 8, abiertas desde «La compensación» con `global`.*

Es solo el valor inicial: arriba puedes cambiar entre «Global» y «Current view». Si ya habías elegido uno, el navegador lo recuerda, y tu elección gana a la configuración.

Estas son otras opciones que conviene conocer:

| Opción | Qué consigue |
|---|---|
| `implicitViews` | una vista para cada elemento que no tenga |
| `landingPage` | elegir qué vistas salen en la página de inicio |
| `webapp.exportFormats` | elegir los formatos del botón «Export» |
| `manualLayouts.outDir` | otra carpeta para los layouts del capítulo 08 |

## Qué archivos entran en el modelo

LikeC4 lee todos los archivos fuente de la carpeta y de sus subcarpetas. Con `exclude` dejas algunos fuera, por ejemplo unos borradores que aún no son válidos:

```json
{
  "name": "agencia",
  "exclude": ["**/node_modules/**", "borradores/**"]
}
```

`**` significa «cualquier carpeta, a cualquier profundidad», como en `.gitignore`. Si no pones `exclude`, el valor es `["**/node_modules/**"]`. Al ponerlo, lo sustituyes; por eso el ejemplo lo repite, aunque la 1.61.1 se salta `node_modules` de todas formas (observado).

Con `include` haces lo contrario: añades carpetas que están **fuera** del proyecto.

```json
{
  "name": "agencia",
  "include": { "paths": ["../comun"] }
}
```

Las rutas son relativas a la carpeta del archivo de configuración. Si pones una absoluta, como `/home/…`, LikeC4 ignora toda la configuración. Dentro de cada carpeta baja hasta tres niveles; se cambia con `maxDepth`, al lado de `paths`.

<div class="aviso ojo">
<p class="aviso-titulo">Excluir un archivo puede romper los demás</p>

Si dejas fuera `servicios/`, desaparece todo lo que se define allí, y lo que lo usaba falla:

```text
Could not resolve reference to Referenceable named 'cancelar-coche'.
```

Excluye solo archivos de los que no dependa nadie.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Una carpeta de <code>include</code> que no existe no da error</p>

Con `../comum` en vez de `../comun`, LikeC4 no avisa de la ruta (observado con la 1.61.1). Lo notarás después, porque faltarán los tipos o los elementos que esperabas de allí.

</div>

## Imágenes propias: los alias

En el capítulo 07 usaste iconos incluidos en LikeC4, como `tech:java`. También puedes usar imágenes tuyas. Un **alias** es un nombre corto para la carpeta donde están:

```json
{
  "name": "agencia",
  "imageAliases": { "@iconos": "./iconos" }
}
```

En el modelo escribes el alias en lugar de la ruta:

```likec4
model {
  pagos = servicio 'Pagos' {
    style {
      icon @iconos/pagos.png
    }
  }
}
```

La carpeta se cuenta desde el archivo de configuración, no desde el `.c4`. Así, el icono funciona igual en `reservas.c4` que en `servicios/servicio-clientes.c4`. El alias empieza por `@`, y `@` a secas ya existe: apunta a `./images`.

## Colores y estilos de todo el proyecto

En el capítulo 07 diste estilo a cada tipo. `styles` cambia el punto de partida de todos:

```json
{
  "name": "agencia",
  "styles": {
    "theme": {
      "colors": { "primary": "#7C3AED" }
    },
    "defaults": {
      "relationship": { "line": "solid" }
    }
  }
}
```

- **`theme`** redefine los colores y tamaños de LikeC4. Aquí, `primary` pasa de azul a morado.
- **`defaults`** dice qué estilo se usa cuando no eliges ninguno. Aquí, flechas con línea continua.

Lo que está en la especificación gana. En tu modelo, Cliente saldría morado, pero los servicios seguirían en verde y las tareas de Camunda, con puntos.

<div class="aviso ojo">
<p class="aviso-titulo">Un color que no existe deja el proyecto sin diagramas</p>

Con `"defaults": { "color": "rojo" }`, `likec4 validate` dice que el modelo es válido, pero antes escribe esto:

```text
WARN  likec4.server.views.reservas-viaje 0 of 11 views were layouted
```

En `defaults` va el nombre de un color de LikeC4, como `primary` o `amber`. Los códigos como `#7C3AED` van en `theme`.

</div>

## Qué archivo configura qué

LikeC4 tiene más archivos de configuración. De momento solo necesitas el primero:

| Archivo | Qué configura | Quién lo lee |
|---|---|---|
| `likec4.config.json` | el proyecto y su modelo | editor, CLI y Vite |
| `likec4.app.config.ts` | la web que genera la CLI | CLI |
| `likec4.customization.tsx` | piezas de la interfaz | CLI y Vite |
| `vite.config.ts` | LikeC4 dentro de tu web | Vite |

<div class="aviso info">
<p class="aviso-titulo">Qué son la CLI y Vite</p>

La **CLI** (*command-line interface*) es el programa que lanzas en la terminal con `npx likec4 …`. **Vite** es la herramienta que arranca y empaqueta una web en JavaScript; hace el papel de Maven en un proyecto de Java.

</div>

El segundo y el tercero son experimentales. Hay un `title` en el primero y otro en el segundo: el del proyecto y el de la aplicación, que es `LikeC4` si no lo cambias.

<div class="aviso info">
<p class="aviso-titulo">Por qué a veces la pestaña dice «LikeC4»</p>

La guía dice que el título del proyecto sale en la pestaña del navegador. Con `likec4 start` es así si entras por la página de inicio. Si abres directamente la dirección de una vista, la pestaña dice «LikeC4» (observado con la 1.61.1).

</div>

## Varios proyectos

Tu modelo cabe en un proyecto, y se va a quedar así. Pero si Pagos lo llevara otro equipo, querría su propio modelo, con sus vistas, sin mezclarlo con el tuyo. Para eso se crean varios proyectos: **un archivo de configuración en cada carpeta**.

<div class="aviso info">
<p class="aviso-titulo">Qué es el espacio de trabajo</p>

La carpeta que abres en el editor o desde la que lanzas `npx likec4`. LikeC4 busca en ella todos los archivos de configuración, y cada uno es un proyecto. Se parece a un proyecto Maven con varios módulos: el espacio de trabajo es la carpeta raíz, y cada módulo tiene su `pom.xml`.

</div>

Este ejemplo, que montarás en la práctica, tiene dos proyectos y una carpeta compartida:

```text
pruebas-likec4/
├── comun/
│   └── especificacion.c4
├── pagos/
│   ├── likec4.config.json
│   └── pagos.c4
└── reservas/
    ├── likec4.config.json
    └── reservas.c4
```

Cada `.c4` pertenece al proyecto de la carpeta de configuración más cercana. Los que no son de ninguno, ni los incluye nadie, van a un proyecto llamado `default`.

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>likec4.config.json</code> en una subcarpeta parte tu modelo en dos</p>

Si lo creas por error en `arquitectura/servicios/`, esa carpeta pasa a ser otro proyecto y deja de ver los tipos y los elementos del tuyo. `likec4 validate` falla con muchos errores, entre ellos este:

```text
Could not resolve reference to ElementKind named 'bd'.
```

Se arregla moviéndolo a `arquitectura/`. Si allí ya tienes el tuyo, borra el de `servicios/`: con los dos, `validate` dice que el modelo es válido y solo deja avisos como `No kind ''bd'' found` (observado con la 1.61.1).

</div>

### Compartir la especificación

Los proyectos no comparten nada por sí solos, ni siquiera los tipos. Los comunes se ponen en `comun/especificacion.c4`:

```likec4
specification {
  element sistema
  element servicio
}
```

Cada proyecto los trae con `include`. Este es `pagos/likec4.config.json`:

```json
{
  "name": "pagos",
  "title": "Pagos",
  "include": { "paths": ["../comun"] }
}
```

Y este, `pagos/pagos.c4`, que ya puede usar `sistema` y `servicio`:

```likec4
model {
  pagos = sistema 'Pagos' {
    api = servicio 'API de pagos'
  }
}

views {
  view index {
    title 'Pagos'
    include *, pagos.*
  }
}
```

### Usar un elemento de otro proyecto: `import`

El segundo proyecto se configura igual, en `reservas/likec4.config.json`:

```json
{
  "name": "reservas",
  "title": "Reservas",
  "include": { "paths": ["../comun"] }
}
```

Reservas cobra a través de Pagos. En `reservas/reservas.c4`, `import` trae ese elemento, como el `import` de una clase en Java:

```likec4
import { pagos } from 'pagos'

model {
  reservas = sistema 'Reservas' {
    -> pagos.api 'Cobra el viaje'
  }
}

views {
  view index {
    title 'Reservas'
    include *
  }
}
```

Detrás de `from` va el `name` del otro proyecto, no una ruta. Solo se importan elementos del nivel superior del modelo, pero desde ellos llegas a los de dentro: importas `pagos` y escribes `pagos.api`.

El `import` vale solo para el archivo en el que está (observado con la 1.61.1): si otro `.c4` de Reservas usa `pagos`, lleva el suyo.

<a class="ampliar" href="/img/cursos/likec4/11-configuracion-y-proyectos/proyectos.png"><img src="/img/cursos/likec4/11-configuracion-y-proyectos/proyectos.png" alt="Página de inicio con dos tarjetas, Pagos y Reservas; en la de Reservas, «Depends on» señala a Pagos" width="560" height="161" loading="lazy" /></a>

*Con más de un proyecto, la página de inicio enseña los proyectos y quién depende de quién.*

<div class="aviso ojo">
<p class="aviso-titulo">Importar algo de dentro no funciona</p>

Con `import { api } from 'pagos'`, el primer error es este:

```text
Could not resolve reference to Element named 'api'.
```

Se arregla importando su elemento superior, `pagos`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Lanzado desde la carpeta de un proyecto, LikeC4 no ve los demás</p>

Desde `pruebas-likec4/reservas/`, `npx likec4 validate` falla, aunque todo esté bien escrito:

```text
An error occurred while resolving reference to 'pagos': Project pagos not found
```

Lánzalo desde `pruebas-likec4/`. El mensaje es el mismo si el nombre que va detrás de `from` no existe.

</div>

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

Los seis microservicios están en el mismo repositorio y los lleva la misma persona: un proyecto es lo adecuado. Dividirlo tendría sentido con equipos distintos, o para que otro sistema importara `reservas` sin copiar su modelo.

</div>

## Práctica

Tiene dos partes. La primera es en tu modelo, tal como quedó en el capítulo 10, y no cambia ningún `.c4`. La segunda es una prueba en una carpeta aparte, que después puedes borrar.

### Configurar tu proyecto

- [ ] En `arquitectura/`, junto a `reservas.c4`, crea el archivo `likec4.config.json`.
- [ ] Escribe las llaves y, dentro, la línea `$schema` del principio del capítulo.
- [ ] Pon el nombre `reservas-viaje`.
- [ ] Pon el título `Sistema de reservas de viaje`.
- [ ] Haz que el explorador de relaciones se abra con las relaciones de todo el modelo.
- [ ] Guarda y, desde `arquitectura/`, valida el modelo:

  ```bash
  npx likec4 validate
  ```

- [ ] Comprueba que sale `add 'reservas-viaje'` y que no sale `Failed to register config file`.
- [ ] Arranca el navegador de diagramas y abre `http://localhost:5173`:

  ```bash
  npx likec4 start
  ```

- [ ] En la página de inicio ya no pone `default`, sino tu título.
- [ ] Abre «La compensación» y pulsa el icono de relaciones de Camunda 8, el de abajo. Está marcado «Global» y salen cinco relaciones: una que llega y cuatro que salen. Si está marcado «Current view», es que lo elegiste antes: pulsa «Global».

### Corregir

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
### Probar varios proyectos

- [ ] Para el navegador de antes con Ctrl + C.
- [ ] Crea las carpetas de la prueba:

  ```bash
  mkdir -p ~/pruebas-likec4/{comun,pagos,reservas}
  ```

- [ ] Crea los cinco archivos de «Varios proyectos» y copia en cada uno su bloque.
- [ ] Entra en la carpeta de la prueba:

  ```bash
  cd ~/pruebas-likec4
  ```

- [ ] Valida los dos proyectos a la vez. Tiene que salir `loaded 2 projects` y `Valid (3 files)`:

  ```bash
  npx likec4 validate
  ```

- [ ] Arranca el navegador de diagramas y abre `http://localhost:5173`. Salen las tarjetas Pagos y Reservas:

  ```bash
  npx likec4 start
  ```

- [ ] Pulsa «Map», arriba a la derecha: Reservas depende de Pagos, con el título de tu relación.
- [ ] Para el navegador con Ctrl + C, borra la línea del `import` y vuelve a validar. Falla: Reservas ya no conoce `pagos`.
- [ ] Vuelve a ponerla o, si has terminado, borra la carpeta `~/pruebas-likec4`.

<details class="aviso ejemplo">
<summary>Solución</summary>

El archivo nuevo es `arquitectura/likec4.config.json`:

```json
{
  "$schema": "https://likec4.dev/schemas/config.json",
  "name": "reservas-viaje",
  "title": "Sistema de reservas de viaje",
  "webapp": {
    "relationshipsBrowser": {
      "defaultScope": "global"
    }
  }
}
```

La imagen del título está en «El archivo de configuración», y la de las relaciones, en «Un ajuste que se nota». La segunda parte es el ejemplo de «Varios proyectos», tal cual.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿En qué se diferencian <code>name</code> y <code>title</code>?</summary>

`name` identifica el proyecto: es el que usan los demás en `import … from`, y tiene reglas. `title` es el texto que leen las personas en el navegador.

</details>

<details class="aviso pregunta">
<summary>Has cambiado el título, <code>likec4 validate</code> dice que el modelo es válido y en el navegador pone <code>default</code>. ¿Qué miras?</summary>

Los avisos de la terminal. Con un error en la configuración, LikeC4 ignora el archivo entero y sigue. Busca `Failed to register config file`: debajo está el motivo.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace cada una: <code>exclude</code> e <code>include</code>?</summary>

`exclude` deja fuera archivos que están dentro de la carpeta del proyecto. `include` añade carpetas que están fuera de ella, con rutas relativas.

</details>

<details class="aviso pregunta">
<summary>Pones <code>&quot;primary&quot;: &quot;#7C3AED&quot;</code> en el tema. ¿Por qué los servicios siguen en verde?</summary>

Porque su tipo tiene un color propio, `spring`, en la especificación. El tema solo cambia `primary`, el color de quien no ha elegido otro.

</details>

<details class="aviso pregunta">
<summary>Dos proyectos necesitan el tipo <code>servicio</code>. ¿Lo importas?</summary>

No. Con `import` solo se traen elementos del nivel superior del modelo. Los tipos se comparten poniéndolos en una carpeta común e incluyéndola en los dos proyectos.

</details>

<details class="aviso pregunta">
<summary><code>import { pagos } from &#x27;pagos&#x27;</code> falla con «Project pagos not found». ¿Qué dos causas puede tener?</summary>

Que ningún proyecto tenga ese `name`, o que hayas lanzado LikeC4 desde una carpeta que no contiene los dos proyectos.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/11-chuleta.svg" alt="Lo que añade el capítulo 11 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `likec4.config.json` | Configura el proyecto |
| `"name": "mi-proyecto"` | Nombre para LikeC4 |
| `"title": "Mi título"` | Título para las personas |
| `"exclude": ["x/**"]` | Archivos que no entran |
| `"include": { … }` | Carpetas de fuera |
| `"imageAliases": { … }` | Carpetas de imágenes |
| `"styles": { … }` | Colores y estilos |
| `import { a } from 'p'` | Elemento de otro proyecto |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Configuración del proyecto](https://likec4.dev/config/)
- [Archivos de configuración](https://likec4.dev/config/files/)
- [Varios proyectos](https://likec4.dev/config/multi-projects/)

</details>
