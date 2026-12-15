---
title: "Relaciones"
description: "Cómo se declaran las relaciones entre elementos en LikeC4: sentido, título, tipo, descripción, tecnología, tags y metadatos, cómo se anidan y qué dibujan las vistas cuando los extremos están dentro de otros elementos."
sidebar: {"order": 4, "label": "04 · Relaciones", "badge": {"text": "Borrador", "variant": "caution"}}
lastUpdated: 2026-12-13
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Declarar relaciones con título y elegir entre `->` y `<->`.
- Usar los tipos de relación con el punto y con los corchetes.
- Añadir descripción, tecnología, tags y metadatos a una relación, en su orden.
- Anidar relaciones dentro de un elemento, con `it`, con `this` o sin origen.
- Declarar cada relación en el elemento más concreto y entender lo que deduce la vista, incluido el título `[...]`.

</div>

## Declarar una relación

Las relaciones describen las conexiones, los flujos de datos y las interacciones del modelo. Se declaran con `->`, del **origen** al **destino**:

```likec4
model {
  customer = actor 'Customer'
  cloud = service 'Cloud'

  customer -> cloud
}
```

Los ejemplos con nombres en inglés siguen los de la guía: `service`, `component` o `system` son los tipos de su especificación, no los de tu modelo (`servicio`, `sistema`…).

### Título

El título es opcional, pero es mejor ponerlo: sin él, la flecha dice que hay una conexión, pero no cuál. Se escribe en la misma línea o dentro de las llaves, como en los elementos. Estas dos declaraciones dicen lo mismo:

```likec4
model {
  customer -> frontend 'opens in browser'
}
```

```likec4
model {
  customer -> frontend {
    title 'opens in browser'
  }
}
```

## En un sentido o en los dos

Con `<->` declaras **una sola relación** marcada como bidireccional, que por defecto se dibuja con flechas en los dos extremos:

```likec4
model {
  frontend = component 'Frontend'
  backend = component 'Backend'

  frontend <-> backend 'Sync'
}
```

Que una llamada tenga respuesta no la hace bidireccional. Lo que cuenta es quién inicia la comunicación:

| Caso | `->` | `<->` |
|---|:-:|:-:|
| Petición y respuesta | ✅ | — |
| Replicación sincronizada | — | ✅ |
| Los dos lados inician | — | ✅ |

Si en cada sentido pasa algo distinto, puedes declarar dos relaciones `->`, cada una con su título.

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

Entre `servicio-reservas` y `camunda` hay flechas en los dos sentidos, pero no son una `<->`. Son relaciones distintas: `servicio-reservas` **arranca el proceso** en Camunda, y Camunda le **encarga trabajos** a `servicio-reservas`. Con una sola `<->` habría un único título para las dos cosas.

</div>

## Relaciones con tipo

En el capítulo 02 declaraste los tipos `llamada` y `tarea`. Para usar un tipo hay dos formas equivalentes, y una tercera para las bidireccionales. En este ejemplo, el tipo es el `async` de la guía:

```likec4
model {
  system1 = system 'System 1'
  system2 = system 'System 2'
  system3 = system 'System 3'

  // con un punto delante del tipo
  system1 .async system2 'publishes events'

  // con el tipo entre corchetes
  system2 -[async]-> system3 'forwards events'

  // bidireccional y con tipo
  system1 -[async]<-> system3 'syncs state'
}
```

La forma del punto no lleva flecha: se escribe `a .async b`. Como ya viste, la relación hereda las propiedades, el estilo y los tags que defina su tipo; puede sobrescribir las propiedades, y los tags se combinan. En la práctica, la relación de tipo `llamada` saldrá con «REST» sin que lo escribas, porque su tipo lleva `technology 'REST'`. Las de tipo `tarea` saldrán punteadas por su `line dotted`, pero sin tecnología, porque su tipo no define ninguna.

El tipo no es obligatorio. Sirve para dar más significado a la relación, desde la tecnología (REST, asíncrona…) o desde el negocio (delegación, información…). Si lo usas, tiene que estar declarado en `specification`.

## Descripción y tecnología

Dentro de las llaves, una relación admite `description` para la explicación larga y `technology` para decir con qué se hace:

```likec4
model {
  customer -> frontend 'opens in browser' {
    description 'Customer opens the dashboard'
    technology 'HTTPS'
  }
}
```

Lo mismo, en una línea, donde cada texto se lee por su posición:

```likec4
model {
  // <origen> -> <destino> [título] [descripción] [tecnología]
  customer -> frontend 'opens in browser' 'Customer opens the dashboard' 'HTTPS'
}
```

El orden se parece al de los elementos, pero el segundo texto es otro:

| En una línea | 1.º | 2.º | 3.º |
|---|---|---|---|
| Elemento | título | resumen | tecnología |
| Relación | título | **descripción** | tecnología |

En el diagrama, la etiqueta de la flecha muestra el título y, debajo y entre corchetes, la tecnología; lo verás en la práctica.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: las relaciones no tienen <code>summary</code></p>

Si escribes `summary` entre las llaves de una relación, `likec4 validate` falla con este mensaje (aquí y en los demás avisos, el número depende de tu archivo; y recuerda que `validate` cuenta desde 0: mira la línea siguiente a la que dice):

```text
Line 9: Expecting token of type '}' but found `summary`.
```

Se arregla cambiándolo por `description`, que es el texto que admiten las relaciones.

</div>

## Tags

El tag de una relación va en la misma línea, detrás del título, o dentro de las llaves, en primer lugar. Puede haber varios:

```likec4
model {
  // en la misma línea
  frontend -> backend 'requests data' #graphql #team1

  // dentro de las llaves
  customer -> frontend 'opens in browser' {
    #graphql #team1
    technology 'HTTPS'
  }
}
```

También puedes combinar las dos partes: el tag en la línea y, detrás, unas llaves con el resto de propiedades. Así lo harás en la práctica.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: en la línea, el tag va detrás de los textos</p>

Si lo pones delante del título, como en `a -> b #t 'x'`, `likec4 validate` falla en el título:

```text
Line 8: Expecting token of type '}' but found `'x'`.
```

Se arregla moviendo el tag al final: `a -> b 'x' #t`. Dentro de las llaves es al revés: el tag va antes que las propiedades, igual que en los elementos.

</div>

## Enlaces, metadatos y Markdown

Funcionan como en los elementos: uno o varios enlaces, cada uno con la palabra clave `link` y una etiqueta opcional, un bloque `metadata` con pares clave-valor y Markdown en la `description` con comillas triples.

```likec4
model {
  customer -> frontend 'opens in browser' {
    description '''
      **Customer** opens the frontend in the browser
    '''
    link https://github.com/likec4/likec4 'Repository'
    metadata {
      port '443'
    }
  }
}
```

Una relación puede tener además `navigateTo`, que enlaza con una vista dinámica para ver esa relación con más detalle; se estudia en el capítulo 09.

## Relaciones anidadas

Una relación no tiene que ir suelta en `model`: también se puede escribir dentro de un elemento. Ahí, `it` y `this` son ese elemento, el que abre las llaves, y puedes usarlos como origen o como destino:

```likec4
model {
  frontend = component 'Frontend'

  customer = actor 'Customer' {
    // customer -> frontend
    it -> frontend 'opens in browser'

    // frontend -> customer
    frontend -> this 'sends notifications'
  }
}
```

<div class="aviso info">
<p class="aviso-titulo">Como el <code>this</code> de Java</p>

En una clase Java, `this` es el objeto en el que estás. Aquí es el elemento en el que estás, y `it` significa lo mismo.

</div>

### Sin origen

Si el origen es el propio elemento, puedes omitirlo y empezar por la flecha. Es una relación **sin origen**:

```likec4
model {
  frontend = component 'Frontend'

  customer = actor 'Customer' {
    // lo mismo que customer -> frontend
    -> frontend 'opens in browser'
  }
}
```

Solo vale dentro de un elemento. Suelta en `model` es un error, porque el modelo no puede ser el origen de una relación.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: las propiedades, antes que las relaciones</p>

Dentro de un elemento, las relaciones anidadas van debajo de sus propiedades, igual que los hijos. Con `-> c 'x'` y un `metadata` debajo, `likec4 validate` falla en `metadata`:

```text
Line 9: Expecting token of type '}' but found `metadata`.
```

Detrás salen más errores en cascada. Se arregla subiendo `metadata` por encima de la relación. La guía no explica este orden: lo exige el validador.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: un padre no se relaciona con su hijo</p>

En el proyecto, si escribes `-> datos` dentro de `servicio-reservas`, la relación une al servicio con algo que él mismo contiene, y `likec4 validate` falla:

```text
Line 112: Invalid parent-child relationship
```

El mismo error sale con un nieto, en el sentido contrario (del hijo al padre) y si un elemento se relaciona consigo mismo. La guía no lo dice, lo da el validador. Se arregla eligiendo como origen el elemento de dentro que hace el trabajo: `cancelar-coche -> datos` sí vale, porque los dos son hermanos.

</div>

## Relaciones en la jerarquía

### Qué nombre escribir

El nombre que escribes depende de dónde estés:

- **Dentro de `servicio-reservas`** basta `datos`, que es el suyo. También llegas a `camunda`, que está en el nivel superior.
- **Desde fuera**, lo seguro es el nombre completo: `reservas.servicio-reservas.datos`. Siempre vale, aunque haya otro `datos` en otro servicio.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: un nombre repetido no se resuelve desde fuera</p>

Hay un `datos` en `servicio-clientes` y otro en `servicio-reservas`. Si al final de `model` escribes `camunda -> datos`, LikeC4 no sabe cuál es:

```text
Line 133: Could not resolve reference to Referenceable named 'datos'.
Line 133: Target not resolved
```

Es el mismo mensaje que cuando el destino no existe. Se arregla con el nombre completo.

</div>

Las reglas completas de los nombres son el tema del capítulo 05.

### En el elemento más concreto

Declara cada relación entre los elementos que de verdad se comunican, aunque estén muy dentro. No hace falta repetirla para el padre, porque **la vista la deduce**: si `cliente` se relaciona con `reservas.servicio-reservas`, también tiene alguna relación con `reservas`.

<pre class="mermaid">flowchart LR
  subgraph M[&quot;Lo que escribes&quot;]
    C1[&quot;cliente&quot;] --&gt;|&quot;Reserva un viaje&quot;| S1[&quot;reservas.servicio-reservas&quot;]
  end
  subgraph V[&quot;Lo que dibuja la vista index&quot;]
    C2[&quot;cliente&quot;] --&gt;|&quot;Reserva un viaje&quot;| R2[&quot;reservas&quot;]
  end
  M --&gt; V</pre>

*Una sola relación en el modelo sirve para las dos vistas: la que muestra los servicios y la que solo muestra el sistema.*

Por eso en la práctica borrarás las tres relaciones que salían de `reservas` o llegaban a él: ahora que el sistema está abierto, las sustituyen otras más concretas.

### Por qué aparece `[...]`

Por defecto, varias relaciones entre los mismos dos elementos de una vista se fusionan en una sola **arista**, que es la línea del diagrama. Si sus títulos son distintos, LikeC4 no puede elegir uno y la etiqueta pasa a ser `[...]`.

En la práctica pasa en la vista `index`: Camunda tiene cuatro relaciones con piezas de dentro de `reservas`, y como la vista solo dibuja la caja del sistema, las cuatro quedan en una flecha `[...]`. No es un error ni se ha perdido nada: la vista `servicios` dibuja una flecha con su título hacia Clientes, otra hacia Pagos y otra hacia Reservas, y la de `cancelar-coche` se lee en `interior`.

<div class="aviso info">
<p class="aviso-titulo">La flecha de Camunda a Reservas no es <code>[...]</code></p>

En `servicios`, esa flecha muestra «Reserva vuelo, hotel y coche», aunque Camunda también se relaciona con `cancelar-coche`, que está dentro de Reservas. Es lo que se ve con la 1.61.1: se lee el título de la relación declarada directamente con `servicio-reservas`. La guía no explica este caso.

</div>

Si quieres otro resultado, en la vista puedes poner un título propio a la flecha o dibujar cada relación por separado con `multiple true`. Las vistas se estudian en el capítulo 06, y los estilos, en el 07.

## Práctica

Parte del modelo del capítulo 03, en `arquitectura/reservas.c4` de `sistema-reservas-viaje`. La especificación y las vistas no cambian: solo tocas `model`.

<div class="aviso info">
<p class="aviso-titulo">Quién habla con quién en sistema-reservas-viaje</p>

- El cliente llama por REST a `servicio-reservas` (`POST /api/reservas/iniciar`), que arranca el proceso en Camunda.
- Camunda encarga trabajos a los tres servicios que tienen workers: clientes, pagos y reservas. La flecha `camunda .tarea X` significa «Camunda encarga el trabajo»; técnicamente es el worker quien pide los trabajos a Zeebe.
- La tarjeta la valida `servicio-clientes`, con una pasarela que en el código está simulada. `servicio-pagos` no llama a ninguna pasarela, así que la relación antigua «Cobra la reserva» no era correcta.
- El worker `cancelar-coche` cancela la reserva de coche y la guarda en la base de datos con JPA (la API de persistencia de Java, aquí con los repositorios de Spring Data).

</div>

**Quitar las relaciones antiguas**

- [ ] Borra `cliente -> reservas 'Reserva un viaje'`.
- [ ] Borra `reservas -> camunda 'Arranca el proceso de reserva'`.
- [ ] Borra `reservas -> pasarela 'Cobra la reserva'`.

**Dentro de `servicio-reservas`, debajo de `cancelar-coche` (fuera de sus llaves)**

- [ ] Añade una relación sin origen hacia `camunda`, con el título `'Arranca el proceso de reserva'`.
- [ ] Añade la relación de `cancelar-coche` a `datos`, con el título `'Cancela la reserva de coche'`.
- [ ] Ábrele unas llaves a esa última relación y pon dentro `technology 'JPA'`.

**El cliente, al final de `model`**

Desde aquí, las relaciones van al final de `model`, fuera de `reservas`, y los servicios se escriben con su nombre completo.

- [ ] Añade la relación de `cliente` a `reservas.servicio-reservas`, de tipo `llamada` con la forma del punto y el título `'Reserva un viaje'`.

**La pasarela**

- [ ] Añade la relación de `reservas.servicio-clientes` a `pasarela`, sin tipo y con el título `'Valida la tarjeta'`.
- [ ] Ábrele unas llaves a esa relación y pon dentro la `description` `'En el código, la pasarela está simulada'`.

**Los trabajos que encarga Camunda**

- [ ] Añade la relación de `camunda` a `reservas.servicio-clientes`, de tipo `tarea` con la forma del punto y el título `'Valida al cliente y su tarjeta'`.
- [ ] Añade la relación de `camunda` a `reservas.servicio-pagos`, también `.tarea`, con el título `'Procesa el pago'`.
- [ ] Añade la relación de `camunda` a `reservas.servicio-reservas`, también `.tarea`, con el título `'Reserva vuelo, hotel y coche'`.

**La compensación**

- [ ] Añade la relación de `camunda` a `reservas.servicio-reservas.cancelar-coche`, de tipo `tarea` pero con la forma de los corchetes, y el título `'Deshace la reserva de coche'`.
- [ ] En esa misma línea, detrás del título, pon el tag `#compensacion`.
- [ ] Detrás del tag, abre unas llaves con un bloque `metadata` que tenga la clave `tipo` y el valor `'cancelar-coche'`, que es el tipo de trabajo del worker.

**Comprobar y mirar**

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
- [ ] Desde `arquitectura/`, ejecuta `npx likec4 start` y abre las vistas `index`, `servicios` e `interior`. Busca la flecha `[...]` y los tres servicios sin flechas.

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

      // relaciones del capítulo 04
      -> camunda 'Arranca el proceso de reserva'
      cancelar-coche -> datos 'Cancela la reserva de coche' {
        technology 'JPA'
      }
    }
  }
  camunda = motor 'Camunda 8'
  pasarela = externo 'Pasarela de pagos'

  cliente .llamada reservas.servicio-reservas 'Reserva un viaje'
  reservas.servicio-clientes -> pasarela 'Valida la tarjeta' {
    description 'En el código, la pasarela está simulada'
  }

  camunda .tarea reservas.servicio-clientes 'Valida al cliente y su tarjeta'
  camunda .tarea reservas.servicio-pagos 'Procesa el pago'
  camunda .tarea reservas.servicio-reservas 'Reserva vuelo, hotel y coche'
  camunda -[tarea]-> reservas.servicio-reservas.cancelar-coche 'Deshace la reserva de coche' #compensacion {
    metadata {
      tipo 'cancelar-coche'
    }
  }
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

<a class="ampliar" href="/img/cursos/likec4/04-relaciones/index.png"><img src="/img/cursos/likec4/04-relaciones/index.png" alt="Vista index: Cliente apunta a Sistema de reservas de viaje con «Reserva un viaje» y REST; el sistema apunta a Camunda 8 y a Pasarela de pagos, y de Camunda 8 vuelve una flecha punteada con puntos suspensivos por título" width="360" height="394" loading="lazy" /></a>

*La vista `index`: no has escrito ninguna relación con `reservas`, y aun así la caja tiene sus flechas, deducidas de lo que hay dentro. La de `[...]` reúne las cuatro tareas que encarga Camunda.*

<a class="ampliar" href="/img/cursos/likec4/comunes/04-servicios.png"><img src="/img/cursos/likec4/comunes/04-servicios.png" alt="Vista servicios: Camunda 8 apunta con flechas punteadas a Clientes, Pagos y Reservas; Reservas apunta a Camunda 8, Cliente a Reservas y Clientes a Pasarela de pagos; Vuelos, Hoteles y Alquiler de coches no tienen flechas" width="640" height="241" loading="lazy" /></a>

*La vista `servicios`: cada flecha llega a su servicio, con su título. «REST» lo hereda la relación del tipo `llamada`, y el punteado, las del tipo `tarea`.*

<a class="ampliar" href="/img/cursos/likec4/04-relaciones/interior.png"><img src="/img/cursos/likec4/04-relaciones/interior.png" alt="Vista interior: Camunda 8 apunta a Cancelar coche con «Deshace la reserva de coche», y Cancelar coche a reservas_db con «Cancela la reserva de coche» y JPA" width="440" height="250" loading="lazy" /></a>

*La vista `interior`: Camunda encarga la compensación al worker, y el worker guarda la cancelación en `reservas_db` con JPA. «Arranca el proceso de reserva» no sale aquí, porque su origen es el propio `servicio-reservas`: se ve en `servicios`.*

**Vuelos, Hoteles y Alquiler de coches salen sin flechas, y está bien.** En el código nadie los llama: no tienen workers ni controladores REST, y los workers que reservan vuelo, hotel y coche están en `servicio-reservas`. No te falta nada en la práctica: el modelo hace visible cómo está el proyecto.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Un servicio llama a otro por REST y recibe una respuesta. ¿<code>-&gt;</code> o <code>&lt;-&gt;</code>?</summary>

`->`, del que llama al que responde. `<->` es para cuando los dos lados inician la comunicación o hay una interacción mutua, como una replicación sincronizada.

</details>

<details class="aviso pregunta">
<summary>En <code>a -&gt; b &#x27;X&#x27; &#x27;Y&#x27; &#x27;Z&#x27;</code>, ¿qué es cada texto? ¿En qué cambia respecto a un elemento?</summary>

`'X'` es el título, `'Y'` la descripción y `'Z'` la tecnología. En un elemento, el segundo texto es el resumen; las relaciones no tienen `summary`.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo puedes escribir <code>-&gt; camunda</code> sin origen?</summary>

Solo dentro de un elemento, que pasa a ser el origen. Suelta en `model` es un error.

</details>

<details class="aviso pregunta">
<summary>¿Por qué falla <code>-&gt; datos</code> dentro de <code>servicio-reservas</code> y no <code>cancelar-coche -&gt; datos</code>?</summary>

Porque `datos` está dentro de `servicio-reservas`, y un padre no se puede relacionar con su hijo. `cancelar-coche` y `datos` son hermanos.

</details>

<details class="aviso pregunta">
<summary>Has borrado <code>cliente -&gt; reservas</code>. ¿Por qué la vista <code>index</code> sigue dibujando esa flecha?</summary>

Porque la deduce: `cliente` se relaciona con `reservas.servicio-reservas`, que está dentro de `reservas`.

</details>

<details class="aviso pregunta">
<summary>Una flecha lleva el título <code>[...]</code>. ¿Qué significa?</summary>

Que reúne varias relaciones entre esos dos elementos con títulos distintos, y LikeC4 no ha podido elegir uno.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `a <-> b` | Relación bidireccional |
| `a -[<tipo>]<-> b` | Bidireccional con tipo |
| `a -> b 'tít' 'des' 'tec'` | Título, descripción, tecn. |
| `a -> b 'título' #tag` | Relación con tag |
| `it -> b` · `b -> this` | Anidada, con el padre |
| `-> b` | Sin origen: el padre |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Relaciones](https://likec4.dev/dsl/relationships/)
- [Primeros pasos](https://likec4.dev/tutorial/) (relaciones deducidas de los elementos anidados)
- [Predicados de las vistas](https://likec4.dev/dsl/views/predicates/) (el título `[...]`)
- [Estilos](https://likec4.dev/dsl/styling/) (fusión de aristas y `multiple`)
- [Referencias](https://likec4.dev/dsl/references/) (nombres repetidos y nombres completos)

</details>
