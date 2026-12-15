---
title: "El modelo"
description: "Cómo se describen los elementos en el bloque model de LikeC4: nombre, título, resumen, descripción, tecnología, tags, enlaces, metadatos y Markdown, y cómo se anidan para formar la jerarquía."
sidebar: {"order": 3, "label": "03 · El modelo", "badge": {"text": "Borrador", "variant": "caution"}}
lastUpdated: 2026-12-13
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Declarar elementos de las dos formas posibles y ponerles un nombre válido.
- Elegir entre `summary` y `description`, y saber dónde se ve cada uno.
- Añadir tecnología, tags, enlaces y metadatos a un elemento.
- Escribir descripciones en Markdown, dentro del modelo o en su propio archivo.
- Meter unos elementos dentro de otros y leer su nombre completamente cualificado.

</div>

## Declarar un elemento

El bloque `model` describe la arquitectura como un conjunto de elementos jerárquicos y de relaciones entre ellos. Un **elemento** es la pieza básica: representa una parte lógica de la arquitectura. Todo elemento tiene un tipo, de los que declaraste en `specification`, y un nombre, que es su identificador.

Se puede declarar de dos formas:

```likec4
model {
  // primero el tipo, después el nombre
  actor customer

  // primero el nombre, con '='
  cloud = service
}
```

En este tutorial se usa la segunda, la misma de los capítulos anteriores.

### Nombres válidos

El nombre puede contener letras, dígitos, guiones y guiones bajos. No puede empezar por un dígito ni contener un punto:

| Nombre | Válido |
|---|:-:|
| `api` | ✅ |
| `Api2` | ✅ |
| `_api` | ✅ |
| `__Api-1` | ✅ |
| `1api` | — |
| `a.pi` | — |

El punto tiene otro papel: separa los nombres de la jerarquía, como verás al final del capítulo.

## Título

El título se escribe en la misma línea o dentro de las llaves, con `title`. Estas dos declaraciones dicen lo mismo:

```likec4
model {
  saas = softwareSystem 'SaaS'
}
```

```likec4
model {
  saas = softwareSystem {
    title 'SaaS'
  }
}
```

Si no escribes título, se usa el nombre del elemento.

Puedes usar comillas simples o dobles. Si necesitas esa misma comilla dentro del texto, escápala con la barra invertida: `'Cloud\'s Service'`.

## Resumen y descripción

Un elemento puede llevar dos textos: `summary`, un resumen breve y opcional, y `description`, la explicación detallada.

```likec4
model {
  saas = softwareSystem {
    title 'SaaS'
    summary 'Provides services to customers'
    description '
      Detailed description
      ...
    '
  }
}
```

Cada uno se ve en un sitio, y si falta uno se usa el otro:

| Qué escribes | En el diagrama | En los detalles |
|---|---|---|
| `summary` y `description` | `summary` | `description` |
| solo `description` | `description` | `description` |
| solo `summary` | `summary` | `summary` |

Los **detalles** son el diálogo con la información completa de un elemento. Lo práctico es poner en `summary` una frase que quepa en la caja y dejar lo largo para `description`.

## Tecnología

Con `technology` dices con qué está hecho el elemento:

```likec4
model {
  api = service {
    technology 'REST'
  }
}
```

Si el tipo ya declara una tecnología, el elemento la hereda y solo hace falta escribirla cuando es distinta. Es lo que pasa en tu modelo con el tipo `servicio` del capítulo 02 (no el `service` de este ejemplo): declara `technology 'Spring Boot'`, así que tus microservicios no tienen que repetirla.

### Todo en una línea

Los textos que siguen al tipo se leen por su posición: **título, resumen y tecnología**, en ese orden.

```likec4
model {
  // <nombre> = <tipo> [título] [resumen] [tecnología]
  saas = softwareSystem 'SaaS' 'Provides services to customers' 'SaaS'
}
```

También puedes combinar las dos formas: los textos cortos en la línea y la `description` dentro de las llaves.

<div class="aviso consejo">
<p class="aviso-titulo">Tecnología a partir del icono</p>

Si un elemento tiene un icono de tecnología y no declara `technology`, LikeC4 la deduce del nombre del icono. Los iconos se ven en el capítulo 07.

</div>

## Tags del elemento

En el capítulo 02 asignaste tags a un tipo, y los llevan todos sus elementos. También puedes marcar **un solo elemento**: el tag va dentro de sus llaves, antes que cualquier otra propiedad.

```likec4
model {
  appV2 = application {
    #next, #serverless
    #team2
    title 'App v2'
  }
}
```

Puede haber varios, en la misma línea o en líneas distintas. Como siempre, cada tag tiene que estar declarado en `specification`.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: los tags van primero</p>

Si escribes `#infra` debajo de `title 'A'`, `likec4 validate` falla en la línea del tag:

```text
Line 7: Expecting token of type '}' but found `#`.
```

Detrás salen otros cuatro errores en cascada, provocados por el mismo fallo. Se arregla subiendo el tag a la primera línea del elemento, por encima de `title`.

**El número de línea va una por detrás**: en la 1.61.1, `likec4 validate` cuenta desde 0, así que `Line 7` es la línea 8 de tu editor. La guía no lo dice; pasa en todos los errores.

</div>

## Enlaces

Con `link` unes el elemento a algo de fuera del modelo: una página, un repositorio o un archivo del código. Vale cualquier **URI** (la dirección de un recurso; las URL de la web son un caso), también una ruta relativa. Puede haber varios, y cada uno admite una etiqueta entre comillas:

```likec4
model {
  bastion = application 'Bastion' {
    // enlace externo
    link https://any-external-link.com

    // con etiqueta
    link https://github.com/likec4/likec4 'Repository'

    // cualquier URI
    link ssh://bastion.internal 'SSH'

    // ruta relativa, para ir al código fuente
    link ../src/index.ts#L1-L10
  }
}
```

## Metadatos

Los metadatos son pares **clave-valor** con los datos que tú quieras: una versión, un puerto, el equipo responsable. Las claves las eliges tú y van en un bloque `metadata`:

```likec4
model {
  api = service 'API Gateway' {
    metadata {
      version '3.2.1'
      maintainer 'Platform Team'
      regions ['us-east-1', 'eu-west-1']
      critical true
    }
  }
}
```

Un valor puede ser de tres clases:

| Valor | Ejemplo |
|---|---|
| cadena | `version '3.2.1'` |
| booleano | `critical true` |
| array de cadenas | `regions ['us-east-1', 'eu-west-1']` |

Un valor no puede ser un objeto con campos dentro. Si necesitas esa estructura, escríbela **como texto**, en JSON o YAML, entre las comillas de una cadena:

```likec4
model {
  pagos = servicio 'Pagos' {
    metadata {
      despliegue '{
        "puerto": 9084,
        "perfiles": ["dev", "prod"]
      }'
    }
  }
}
```

Para LikeC4, `despliegue` es un solo texto: no lo interpreta ni distingue `puerto` de `perfiles`.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: los números van entre comillas</p>

Un número suelto no es ninguna de las tres clases de valor. Con `puerto 9080`, `likec4 validate` falla con:

```text
Line 6: Expecting: one of these possible Token sequences:
```

El mensaje sigue con la lista de lo que esperaba (`MarkdownString`, `String`, `[`, `BOOLEAN`…). Se arregla escribiendo el número como cadena: `puerto '9080'`.

</div>

### Claves repetidas

Repetir una clave no es un error: todos sus valores se reúnen en un array, en el orden en que los escribiste.

```likec4
model {
  service = component 'Payment Service' {
    metadata {
      owner ['team-a', 'team-b']
      owner 'team-c'
      // resultado: ['team-a', 'team-b', 'team-c']
    }
  }
}
```

### Orden al mostrarse

Las claves se muestran siempre en orden alfabético, las escribas como las escribas. Así todos los elementos presentan sus metadatos igual.

## Markdown en los textos

`description` y `summary` admiten Markdown si el texto va entre **comillas triples**, simples (`'''`) o dobles (`"""`):

```likec4
model {
  mobile = application {
    title 'Mobile Application'
    description '''
      ### Multi-platform application

      [React Native](https://reactnative.dev)
    '''
  }
}
```

Desde ese Markdown también se pueden enlazar otros elementos y vistas del modelo; se ve en el capítulo 07.

### La descripción en su propio archivo

Si el texto es largo, guárdalo en un archivo `.md` y haz referencia a él con `descriptionFile`. La ruta es relativa al archivo `.c4` que la usa:

```likec4
model {
  backend = component {
    descriptionFile ./backend.md
  }
}
```

El archivo debe estar dentro del **espacio de trabajo**, que es la carpeta abierta en el editor o la ruta que se pasa a la CLI. Una ruta que apunte fuera da error.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: <code>description</code> o <code>descriptionFile</code>, no los dos</p>

Si un elemento lleva los dos, `likec4 validate` falla con:

```text
Line 6: Only one of "description" and "descriptionFile" is allowed
```

Se arregla quitando uno: deja el texto en el modelo o en el archivo.

</div>

## Elementos dentro de elementos

Cualquier elemento puede contener otros. Para meter uno dentro, decláralo entre las llaves de su padre:

```likec4
model {
  service2 = service {
    backend = component {
      api = component
    }
    frontend = component
  }
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: las propiedades, antes que los hijos</p>

Si en `clientes` escribes `metadata` debajo de un elemento hijo (`datos = bd`), `likec4 validate` falla en el hijo:

```text
Line 7: Expecting token of type '}' but found `metadata`.
```

Detrás salen más errores en cascada. Se arregla poniendo todas las propiedades (`summary`, `link`, `metadata`…) arriba y los elementos hijos debajo. La guía no explica este orden: es lo que exige `likec4 validate` en la 1.61.1.

</div>

### Nombres completamente cualificados

El nombre del padre se usa como prefijo del nombre del hijo, con un punto en medio. El resultado es el **nombre completamente cualificado** (FQN, de *fully qualified name*):

<pre class="mermaid">flowchart TD
  S[&quot;service2&quot;] --&gt; B[&quot;service2.backend&quot;]
  S --&gt; F[&quot;service2.frontend&quot;]
  B --&gt; A[&quot;service2.backend.api&quot;]</pre>

*La jerarquía del ejemplo: cada nivel añade su nombre al del padre.*

<div class="aviso info">
<p class="aviso-titulo">Como los paquetes de Java</p>

La idea es la de los paquetes: `com.ejemplo.clientes.Datos` y `com.ejemplo.reservas.Datos` son dos clases distintas, aunque las dos se llamen `Datos`, porque su nombre completo es distinto.

</div>

### El mismo nombre en padres distintos

Un nombre no se puede repetir **dentro del mismo padre**, pero sí en padres distintos:

```likec4
model {
  service1 = service {
    backend = component   // service1.backend
  }
  service2 = service {
    backend = component   // service2.backend
  }
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: dos hermanos no pueden llamarse igual</p>

Con dos `datos = bd` dentro de `clientes`, `likec4 validate` falla en las dos líneas:

```text
Line 6: Duplicate element name datos (clientes.datos)
Line 7: Duplicate element name datos (clientes.datos)
```

Entre paréntesis sale el nombre completo, que te dice en qué padre está el choque. Se arregla cambiando el nombre de uno de los dos.

</div>

Cómo se encuentran los nombres entre archivos y cómo se amplía un elemento desde otro sitio (`extend`) se estudia en el capítulo 05.

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

El sistema tiene seis microservicios Spring Boot. `servicio-reservas` es el punto de entrada: arranca el proceso en Camunda y contiene los workers que reservan y cancelan vuelo, hotel y coche. Por eso `cancelar-coche` va dentro de `servicio-reservas` y no de `servicio-alquiler-coches`. Cada servicio tiene su propia base de datos, que en desarrollo es H2 en memoria; en esta práctica solo modelas dos.

</div>

## Práctica

Parte del modelo del capítulo 02, en `arquitectura/reservas.c4` de `sistema-reservas-viaje`. Hasta ahora `reservas` era una caja cerrada; ahora la abres y describes lo que hay dentro.

**El tipo nuevo**

- [ ] En `specification`, añade el tipo `worker` con `notation 'Worker de Zeebe'`.

**Los seis microservicios**

- [ ] En `model`, abre unas llaves detrás de `reservas = sistema 'Sistema de reservas de viaje'`.
- [ ] Dentro de esas llaves, declara los seis microservicios de la tabla, todos de tipo `servicio`, con su nombre y su título.

  | Nombre | Título | Puerto |
  |---|---|---|
  | `servicio-clientes` | Clientes | 9080 |
  | `servicio-vuelos` | Vuelos | 9081 |
  | `servicio-hoteles` | Hoteles | 9082 |
  | `servicio-alquiler-coches` | Alquiler de coches | 9083 |
  | `servicio-pagos` | Pagos | 9084 |
  | `servicio-reservas` | Reservas | 9090 |

- [ ] Dentro de cada microservicio, añade un bloque `metadata` con la clave `puerto` y el puerto de la tabla entre comillas. Por ejemplo, en `servicio-clientes`: `metadata { puerto '9080' }`.

**Los textos de `servicio-clientes`**

- [ ] Encima de su `metadata`, añade el `summary` `'Ciclo de vida del cliente y validación de su tarjeta'`.
- [ ] Debajo del `summary`, añade esta `description` en Markdown:

  ```likec4
  description '''
    ### Servicio de clientes

    - Gestiona el **ciclo de vida** del cliente.
    - Valida su **tarjeta de crédito**.
  '''
  ```

**El enlace de `servicio-reservas`**

- [ ] Encima de su `metadata`, añade un `link` a `../servicio-reservas/README.md` con la etiqueta `'README'`.

**Las dos bases de datos**

- [ ] Dentro de `servicio-clientes`, debajo de `metadata`, declara el elemento `datos`, de tipo `bd` y título `'cliente_db'`.
- [ ] Dentro de ese `datos`, pon `technology 'H2'`.
- [ ] Dentro de `servicio-reservas`, debajo de `metadata`, declara otro elemento `datos`, de tipo `bd` y título `'reservas_db'`. Se llama igual que el anterior, pero su padre es otro.
- [ ] Dentro de este segundo `datos`, pon también `technology 'H2'`.

**El worker de compensación**

- [ ] Dentro de `servicio-reservas`, debajo de `datos`, declara el elemento `cancelar-coche`, de tipo `worker` y título `'Cancelar coche'`.
- [ ] Dentro de `cancelar-coche`, pon el tag `#compensacion`. Lo declaraste en el capítulo 02 y aquí se estrena.

**Las vistas**

- [ ] En `views`, debajo de la vista `index`, copia estas dos vistas tal cual (las vistas se estudian en el capítulo 06):

  ```likec4
  view servicios of reservas {
    include *
  }

  view interior of reservas.servicio-reservas {
    include *
  }
  ```

  Con `of`, la vista se define para un elemento concreto, y aquí su `include *` muestra ese elemento y lo que tiene directamente dentro. La vista `index` muestra los mismos elementos que en el capítulo 02, porque no lleva `of` y su `include *` solo incluye los de nivel superior.

**Comprobar y mirar**

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
- [ ] Desde `arquitectura/`, ejecuta `npx likec4 start` y abre las vistas `servicios` e `interior`. En la caja «Clientes» se lee el `summary`, no la `description`.

<details class="aviso ejemplo">
<summary>Solución</summary>

`arquitectura/reservas.c4`:

```likec4
specification {
  // colores propios
  color spring #6DB33F
  color camunda #FC5D0D

  // tipos del capítulo 01
  element actor
  element sistema

  // tipos del capítulo 02
  element servicio {
    technology 'Spring Boot'
    notation 'Microservicio'
    style {
      color spring
    }
  }
  element motor {
    #infra
    technology 'Camunda 8 (Zeebe)'
    notation 'Motor de procesos BPMN'
    style {
      color camunda
    }
  }
  element externo {
    notation 'Sistema externo'
    style {
      color gray
    }
  }
  element bd {
    #infra
    notation 'Base de datos'
  }

  // tipo del capítulo 03
  element worker {
    notation 'Worker de Zeebe'
  }

  // tipos de relación
  relationship llamada {
    technology 'REST'
    notation 'Llamada síncrona'
  }
  relationship tarea {
    notation 'Tarea de Camunda'
    line dotted
  }

  // tags
  tag infra
  tag compensacion {
    color #D32F2F
  }
}

model {
  cliente = actor 'Cliente'
  reservas = sistema 'Sistema de reservas de viaje' {
    servicio-clientes = servicio 'Clientes' {
      summary 'Ciclo de vida del cliente y validación de su tarjeta'
      description '''
        ### Servicio de clientes

        - Gestiona el **ciclo de vida** del cliente.
        - Valida su **tarjeta de crédito**.
      '''
      metadata {
        puerto '9080'
      }

      datos = bd 'cliente_db' {
        technology 'H2'
      }
    }
    servicio-vuelos = servicio 'Vuelos' {
      metadata {
        puerto '9081'
      }
    }
    servicio-hoteles = servicio 'Hoteles' {
      metadata {
        puerto '9082'
      }
    }
    servicio-alquiler-coches = servicio 'Alquiler de coches' {
      metadata {
        puerto '9083'
      }
    }
    servicio-pagos = servicio 'Pagos' {
      metadata {
        puerto '9084'
      }
    }
    servicio-reservas = servicio 'Reservas' {
      link ../servicio-reservas/README.md 'README'
      metadata {
        puerto '9090'
      }

      datos = bd 'reservas_db' {
        technology 'H2'
      }
      cancelar-coche = worker 'Cancelar coche' {
        #compensacion
      }
    }
  }
  camunda = motor 'Camunda 8'
  pasarela = externo 'Pasarela de pagos'

  cliente -> reservas 'Reserva un viaje'
  reservas -> camunda 'Arranca el proceso de reserva'
  reservas -> pasarela 'Cobra la reserva'
}

views {
  view index {
    include *
  }

  view servicios of reservas {
    include *
  }

  view interior of reservas.servicio-reservas {
    include *
  }
}
```

<a class="ampliar" href="/img/cursos/likec4/03-modelo/servicios.png"><img src="/img/cursos/likec4/03-modelo/servicios.png" alt="Vista servicios: dentro de Sistema de reservas de viaje, seis cajas verdes con la tecnología Spring Boot: Clientes (con su resumen), Vuelos, Hoteles, Alquiler de coches, Pagos y Reservas" width="520" height="255" loading="lazy" /></a>

*La vista `servicios`: los seis microservicios dentro del sistema. El verde y «Spring Boot» los heredan del tipo `servicio`; «Clientes» es el único que muestra un resumen, porque es el único que lo tiene.*

<a class="ampliar" href="/img/cursos/likec4/03-modelo/interior.png"><img src="/img/cursos/likec4/03-modelo/interior.png" alt="Vista interior: dentro de Reservas, la caja reservas_db con la tecnología H2 y la caja Cancelar coche" width="260" height="360" loading="lazy" /></a>

*La vista `interior`: lo que hay dentro de `servicio-reservas`, la base de datos `reservas_db` y el worker «Cancelar coche».*

Las dos bases de datos se llaman `datos` y no chocan, porque sus nombres completos son `reservas.servicio-clientes.datos` y `reservas.servicio-reservas.datos`. Las cajas no están unidas por flechas porque todavía no hay relaciones entre ellas: son el tema del capítulo 04.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuáles de estos nombres son válidos: <code>servicio-pagos</code>, <code>2pagos</code>, <code>pagos.v2</code>, <code>_pagos</code>?</summary>

`servicio-pagos` y `_pagos`. `2pagos` empieza por un dígito y `pagos.v2` contiene un punto.

</details>

<details class="aviso pregunta">
<summary>Un elemento tiene <code>summary</code> y <code>description</code>. ¿Cuál se ve en el diagrama?</summary>

El `summary`. La `description` se ve en el diálogo de detalles. Si solo hay uno de los dos, se usa en ambos sitios.

</details>

<details class="aviso pregunta">
<summary>En <code>saas = softwareSystem &#x27;A&#x27; &#x27;B&#x27; &#x27;C&#x27;</code>, ¿qué es cada texto?</summary>

`'A'` es el título, `'B'` el resumen y `'C'` la tecnología.

</details>

<details class="aviso pregunta">
<summary>¿Dónde se escribe el tag de un elemento?</summary>

Dentro de sus llaves y antes que cualquier otra propiedad.

</details>

<details class="aviso pregunta">
<summary>¿Qué pasa si escribes dos veces la clave <code>owner</code> en el mismo <code>metadata</code>?</summary>

No es un error: los valores se reúnen en un array, en el orden en que los escribiste.

</details>

<details class="aviso pregunta">
<summary>¿Por qué puede haber un <code>datos</code> en <code>servicio-clientes</code> y otro en <code>servicio-reservas</code>?</summary>

Porque tienen padres distintos, y el nombre del padre forma parte del nombre completo. Lo que no puede haber es dos `datos` dentro del mismo padre.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `padre.hijo` | Nombre completo |
| `summary '…'` | Texto del diagrama |
| `description '''…'''` | Detalles en Markdown |
| `descriptionFile ./x.md` | Descripción en un archivo |
| `link <url> 'etiqueta'` | Enlace con etiqueta |
| `metadata { clave '…' }` | Datos clave-valor |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Modelo](https://likec4.dev/dsl/model/)
- [Vistas](https://likec4.dev/dsl/views/) (vistas de un elemento con `of`)
- [Predicados de las vistas](https://likec4.dev/dsl/views/predicates/) (`include *` con `of` y sin él)

</details>
