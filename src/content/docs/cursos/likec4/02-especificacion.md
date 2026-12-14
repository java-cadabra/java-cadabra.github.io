---
title: "La especificación"
description: "Cómo se define la notación propia en el bloque specification de LikeC4: tipos de elemento con sus propiedades y su estilo, tipos de relación, tags y colores propios."
sidebar: {"order": 2, "label": "02 · La especificación"}
lastUpdated: 2026-12-13
---

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Declarar tipos de elemento con propiedades y estilo, y saber qué heredan sus elementos.
- Declarar tipos de relación y saber qué heredan sus relaciones.
- Declarar tags, darles color y asignarlos a un tipo de elemento.
- Distinguir los colores del tema de los colores propios, y definir y usar los tuyos.

</div>

## Para qué sirve la especificación

En el capítulo anterior el archivo tenía tres bloques: `specification`, `model` y `views`. En `specification` defines tu **notación**: las piezas con las que después se escribe el modelo. LikeC4 no trae tipos de elemento fijos; los eliges tú.

Un bloque `specification` puede declarar cuatro cosas:

| Palabra clave | Qué declara | Dónde se usa después |
|---|---|---|
| `element` | un tipo de elemento | al declarar elementos en `model` (capítulo 03) |
| `relationship` | un tipo de relación | en las relaciones del modelo (capítulo 04) |
| `tag` | un tag | para marcar, agrupar o filtrar elementos, relaciones y vistas |
| `color` | un color propio | en los estilos, junto a los colores del tema |

Lo que declares en un tipo lo heredan todos los elementos o relaciones de ese tipo, y los tags y los colores propios se usan dentro de los tipos:

<pre class="mermaid">flowchart LR
  C[&quot;color propio&quot;] --&gt;|&quot;se usa en el bloque style de&quot;| TE[&quot;tipo de elemento&quot;]
  T[&quot;tag&quot;] --&gt;|&quot;se asigna a&quot;| TE
  T --&gt;|&quot;se asigna a&quot;| TR[&quot;tipo de relación&quot;]
  TE --&gt;|&quot;heredan propiedades, estilo y tags&quot;| E[&quot;elementos del modelo&quot;]
  TR --&gt;|&quot;heredan propiedades, estilo y tags&quot;| R[&quot;relaciones del modelo&quot;]</pre>

## Tipos de elemento

Cada tipo se declara con `element` y un nombre. Los nombres los decides tú: la página oficial usa desde `user` y `system` hasta `queue`, `restapi` o `pgTable`.

```likec4
specification {
  element user
  element system
  element microservice
  element database
}
```

Un tipo también puede llevar propiedades (`title`, `description`, `technology`, `notation`) y un bloque `style`:

```likec4
specification {
  element queue {
    title 'Kafka'
    description 'Kafka queue'
    technology 'kafka topic'
    notation 'Kafka Topic'
    style {
      shape queue
    }
  }
}
```

Las propiedades del tipo valen para **todos los elementos de ese tipo**: las defines una sola vez y las reutilizas en todo el modelo. Si un elemento declara la suya (por ejemplo, su propia `technology`), prevalece la del elemento.

Con el `style` pasa lo mismo: todo lo que declares de tipo `queue` se dibuja con forma de cola, sin repetir el estilo en cada elemento. Un elemento puede llevar su propio `style`, que sobrescribe el de su tipo en lo que declare y hereda el resto.

La `notation` es el texto con el que el tipo aparece en la leyenda de las vistas (la clave que explica qué significa cada forma y cada color); las notaciones se definen por tipo en `specification` y valen para todas las vistas. Las formas disponibles, el resto de propiedades de estilo y la leyenda se ven en el capítulo 07.

## Tipos de relación

Igual que los elementos, las relaciones pueden tener tipo. Se declaran con `relationship`, y pueden definir tags, propiedades (`title`, `description`, `technology`, `notation` y uno o varios enlaces con `link`) y estilos visuales:

```likec4
specification {
  relationship async {
    #tcp
    title 'Asynchronous'
    description 'Communication over a message broker'
    technology 'Kafka'
    notation 'Async'
    link https://example.com/async
    multiple true
    line dotted
    color amber
  }
  relationship subscribes
  relationship is-downstream-of

  tag tcp
}
```

A diferencia de los tipos de elemento, aquí el estilo (`line`, `color`) se escribe directamente en el tipo, sin bloque `style`.

Todas las relaciones de ese tipo **heredan** estas propiedades, salvo que la relación las sobrescriba. Un tipo de relación también acepta `notation`, pero las notaciones de las relaciones todavía no se muestran en los diagramas.

Entre los estilos, `line` fija el trazo de la línea y solo admite tres valores:

| `line` | Trazo |
|---|---|
| `dashed` | discontinuo (el predeterminado) |
| `solid` | continuo |
| `dotted` | punteado |

En el modelo, el tipo se escribe con un punto delante, entre el origen y el destino (también vale entre corchetes en la flecha, `-[async]->`, que se ve en el capítulo 04):

```likec4
model {
  // hereda el título y el estilo del tipo 'async'
  ui .async backend

  // sobrescribe el título y conserva el estilo heredado
  ui .async db 'reads from'
}
```

Las relaciones en sí se estudian en el capítulo 04.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: los tags no se sobrescriben, se combinan</p>

Si la relación declara un `title` propio, gana el suyo. Con los tags es distinto: los del tipo y los de la relación se **combinan**.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: <code>line</code> solo acepta <code>solid</code>, <code>dashed</code> o <code>dotted</code></p>

Si escribes el trazo en español (`line punteada`), `likec4 validate` falla con:

```text
Line 2: Expecting: one of these possible Token sequences:
```

El mensaje sigue con la lista de opciones válidas. Lo provoca un valor que `line` no conoce; se arregla con uno de los tres admitidos (`line dotted` para punteada).

</div>

## Tags

Un tag sirve para marcar, agrupar o filtrar elementos, relaciones o vistas, o para añadir semántica, como `#deprecated`, `#epic-123` o `#team2`. Se declara en la especificación sin almohadilla y se usa con ella:

```likec4
specification {
  tag deprecated
  tag epic-123
  tag team2
}
```

Puedes darle un color:

```likec4
specification {
  tag deprecated {
    color gray
  }

  tag team2 {
    color #AABBCC
  }
}
```

Y puedes asignarlo a un tipo de elemento: todos los elementos de ese tipo quedan marcados con él.

```likec4
specification {
  // todos los kafka-topic llevarán los tags infra y data-lake
  element kafka-topic {
    #infra #data-lake
  }
  tag infra
  tag data-lake
}
```

Lo mismo vale para los tipos de relación: en el ejemplo de `async`, la línea `#tcp` marca todas sus relaciones con el tag `tcp`. Filtrar por tags en las vistas es cosa del capítulo 06.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: un tag se usa con almohadilla, pero hay que declararlo</p>

Si un tipo lleva `#infra` y en `specification` no está `tag infra`, `likec4 validate` falla con:

```text
Line 2: Could not resolve reference to Tag named '#infra'.
```

Lo provoca usar un tag sin declarar (o con el nombre mal escrito); se arregla añadiendo `tag infra` a la especificación.

</div>

## Colores propios

LikeC4 trae unos **colores del tema** que puedes usar por su nombre en cualquier `style`: `primary` (el predeterminado), `secondary`, `muted`, `amber`, `blue`, `gray`, `green`, `indigo`, `red`, `sky` y `slate`.

<a class="ampliar" href="/img/cursos/likec4/02-especificacion/oficial-colores-del-tema.png"><img src="/img/cursos/likec4/02-especificacion/oficial-colores-del-tema.png" alt="Muestras de los colores del tema de LikeC4: amber, blue, gray, slate, green, indigo, muted, primary, red, secondary y sky" width="480" height="452" loading="lazy" /></a>

*Los once colores del tema, cada uno con su nombre (imagen de la documentación oficial).*

Si ninguno te sirve, defines **colores propios**, que amplían los del tema. Se declaran con `color`, un nombre y un valor, y después se usan como cualquier color del tema, por ejemplo en el `style` de un tipo de elemento:

```likec4
specification {
  color custom-color1 #F00
  color custom-color2 #AABBCC
  color custom-color3 rgb(255, 0, 0)
  color custom-color5 rgba(44, 8, 128, 0.9)

  element person {
    style {
      color custom-color1
    }
  }
}
```

| Formato admitido | Ejemplo |
|---|---|
| hexadecimal de 3, 6 u 8 caracteres | `#F00`, `#AABBCC` |
| `rgb()`, con comas o con espacios | `rgb(255, 0, 0)`, `rgb(100 150 200)` |
| `rgba()`, con opacidad en decimal o en porcentaje | `rgba(44, 8, 128, 0.9)`, `rgba(255, 200, 100, 50%)` |

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: un color propio es un color base, no un color suelto</p>

Solo se admiten esos formatos. Un nodo necesita color de relleno, de borde y de texto, y una arista, color de línea, de fondo de la etiqueta y de texto. Por eso LikeC4 genera, a partir del color base, una paleta con la que construye un esquema de colores completo.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: dos usos de <code>color</code></p>

Directamente en `specification`, `color nombre valor` **define** un color propio. Dentro de un `style`, `color nombre` **aplica** un color del tema o uno propio. En un `tag`, `color` le da color al tag: la guía lo muestra con un color del tema (`color gray`) y con un valor hexadecimal directo (`color #AABBCC`). En un `relationship`, la guía solo lo muestra con colores del tema (`color amber`).

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: el nombre en el <code>style</code> tiene que coincidir con el declarado</p>

Si declaras `color spring #6DB33F` y en un `style` escribes `color sprin`, `likec4 validate` falla con:

```text
Line 3: Could not resolve reference to CustomColor named 'sprin'.
```

Lo provoca un nombre que no es un color del tema ni un color propio declarado (una errata o un color sin declarar); se arregla escribiendo el nombre exacto o declarando el color con `color nombre valor`.

</div>

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

El documento de arquitectura distingue cuatro clases de piezas: los microservicios Spring Boot, el motor Camunda 8 (Zeebe), lo que queda fuera (el gateway de pagos externo, simulado) y las bases de datos (H2 en memoria en desarrollo, según su ADR-004). Y dos formas de comunicarse: la asíncrona vía Camunda, la preferida, en la que cada servicio atiende jobs como worker de Zeebe, y la síncrona vía REST, solo para consultas. Cada una de esas clases es un tipo de la especificación.

</div>

## Práctica

Parte del modelo del capítulo 01: `arquitectura/reservas.c4` en `sistema-reservas-viaje`, con los tipos `actor` y `sistema`, los elementos `cliente` y `reservas` y la vista `index`. Ahora amplías la especificación y añades dos elementos que usan los tipos nuevos, para ver en el diagrama lo que heredan.

- [ ] Declara el color propio `spring` (`#6DB33F`, el verde de Spring) para los servicios y el color propio `camunda` (`#FC5D0D`) para el motor.
- [ ] Añade el tipo `servicio` para los microservicios Spring Boot, con `technology 'Spring Boot'` y un `style` con `color spring`.
- [ ] Añade el tipo `motor` para Camunda 8, con `technology 'Camunda 8 (Zeebe)'` y un `style` con `color camunda`.
- [ ] Añade el tipo `externo` para los sistemas de fuera, como la pasarela de pagos, con `color gray` en su `style`.
- [ ] Añade el tipo `bd` para las bases de datos.
- [ ] Declara el tag `infra`, sin color, y asígnalo a los tipos `motor` y `bd`.
- [ ] Declara el tag `compensacion`, con el color `#D32F2F` escrito directamente en el tag. Servirá para marcar los workers de compensación, como `cancelar-coche`; por ahora solo se declara.
- [ ] Declara dos tipos de relación: `llamada` (REST síncrona, con `technology 'REST'`) y `tarea` (un job de Camunda que ejecuta un worker), esta con línea punteada.
- [ ] Ponle una `notation` a cada tipo nuevo, el texto que saldrá en la leyenda: `servicio`, 'Microservicio'; `motor`, 'Motor de procesos BPMN'; `externo`, 'Sistema externo'; `bd`, 'Base de datos'; y, en las relaciones (donde todavía no se muestra), `llamada`, 'Llamada síncrona', y `tarea`, 'Tarea de Camunda'.
- [ ] En `model`, declara dos elementos con la misma sintaxis del capítulo 01 (`nombre = tipo 'Título'`; el modelo se trata a fondo en el capítulo 03): `camunda = motor 'Camunda 8'` y `pasarela = externo 'Pasarela de pagos'`.
- [ ] Añade las relaciones `reservas -> camunda 'Arranca el proceso de reserva'` y `reservas -> pasarela 'Cobra la reserva'`.
- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
- [ ] Abre la vista previa (`npx likec4 start`, como en el capítulo 01) y mira el diagrama: Camunda 8 sale naranja y con su tecnología sin haberlas escrito en el elemento, y la pasarela, gris.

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

  // tipos nuevos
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
  reservas = sistema 'Sistema de reservas de viaje'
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
}
```

<a class="ampliar" href="/img/cursos/likec4/02-especificacion/index.png"><img src="/img/cursos/likec4/02-especificacion/index.png" alt="Diagrama index: Cliente apunta a Sistema de reservas de viaje, que apunta a Camunda 8 (naranja, con la tecnología Camunda 8 (Zeebe)) y a Pasarela de pagos (gris)" width="420" height="462" loading="lazy" /></a>

*La vista `index` tras la práctica: el cliente reserva en el sistema, que arranca el proceso en Camunda 8 (naranja y con «Camunda 8 (Zeebe)» como tecnología, heredados del tipo `motor`) y cobra en la pasarela de pagos (gris, heredado del tipo `externo`).*

Ni `camunda` ni `pasarela` declaran su color: lo toman de su tipo. `camunda` hereda además la tecnología de `motor`; `pasarela` no muestra ninguna, porque su tipo `externo` no la define. Los tipos `servicio` y `bd` y los tipos de relación `llamada` y `tarea` todavía no los usa nadie, así que no se ven; las dos relaciones nuevas no tienen tipo (los tipos de relación se usan en el capítulo 04). El estilo de `bd` se queda sin forma por ahora: la forma adecuada para una base de datos se elige en el capítulo 07. La `notation` de `llamada` y `tarea` es válida, pero las notaciones de las relaciones todavía no se muestran en los diagramas.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué cuatro cosas se declaran en <code>specification</code>?</summary>

Tipos de elemento (`element`), tipos de relación (`relationship`), tags (`tag`) y colores propios (`color`).

</details>

<details class="aviso pregunta">
<summary>¿Qué ventaja tiene poner propiedades y <code>style</code> en el tipo de elemento?</summary>

Que todos los elementos de ese tipo los comparten sin repetirlos en cada uno: en la práctica, `camunda` sale naranja y con su tecnología sin declararlas. Un elemento puede sobrescribirlos con los suyos, que prevalecen.

</details>

<details class="aviso pregunta">
<summary>Una relación de tipo <code>async</code> declara su propio título. ¿Qué pasa con el título, el estilo y los tags del tipo?</summary>

El título de la relación sobrescribe el del tipo, el estilo se hereda y los tags del tipo y de la relación se combinan.

</details>

<details class="aviso pregunta">
<summary>¿Cómo se indica el tipo de una relación en el modelo?</summary>

Con un punto delante del tipo, entre origen y destino (`ui .async backend`), o entre corchetes en la flecha (`ui -[async]-> backend`).

</details>

<details class="aviso pregunta">
<summary>¿Cómo marcas con un tag todos los elementos de un tipo, y qué pasa si olvidas declararlo?</summary>

Escribiendo el tag con almohadilla dentro del tipo (`element kafka-topic { #infra }`) y declarándolo con `tag infra`. Sin la declaración, `likec4 validate` avisa de que no puede resolver la referencia al tag `#infra`.

</details>

<details class="aviso pregunta">
<summary>¿Vale <code>color marca red</code> para definir un color propio?</summary>

No: para un color propio solo se admiten hexadecimales de 3, 6 u 8 caracteres y `rgb()`/`rgba()`, porque LikeC4 genera una paleta a partir de ese color base. `red` ya es un color del tema y se usa tal cual (`color red` dentro de un `style`).

</details>

## Para la chuleta

<img src="/img/cursos/likec4/02-especificacion/chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="343" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `element <tipo>` | Tipo de elemento |
| `relationship <tipo>` | Tipo de relación |
| `tag <nombre>` | Declara un tag |
| `color <nombre> #AABBCC` | Color propio |
| `style { color gray }` | Estilo común del tipo |
| `a .<tipo> b` | Relación de un tipo |
| `a -[<tipo>]-> b` | Lo mismo, con corchetes |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Especificación](https://likec4.dev/dsl/specification/)
- [Estilos](https://likec4.dev/dsl/styling/) (estilo por tipo, colores del tema, colores propios y `line`)
- [Relaciones](https://likec4.dev/dsl/relationships/) (tipos de relación)
- [Modelo](https://likec4.dev/dsl/model/) (propiedades heredadas del tipo)
- [Notaciones de las vistas](https://likec4.dev/dsl/views/notations/) (qué es la `notation`)

</details>
