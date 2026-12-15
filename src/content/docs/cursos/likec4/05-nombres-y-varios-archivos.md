---
title: "Nombres y varios archivos"
description: "Cómo encuentra LikeC4 un elemento por su nombre (ámbito, hoisting, nombres completos y partes omitidas) y cómo se reparte un modelo en varios archivos con extend, para elementos y para relaciones."
sidebar: {"order": 5, "label": "05 · Nombres y varios archivos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Cuándo basta el nombre corto de un elemento y cuándo hace falta el completo.
- Repartir un modelo en varios archivos y carpetas.
- Qué nombres se ven desde otro archivo.
- Ampliar un elemento desde otro archivo con `extend`.
- Añadir datos a una relación con `extend` y saber cómo se unen los metadatos.

</div>

## Qué nombre puedes escribir

Los ejemplos de este capítulo usan una versión reducida de tu proyecto: un sistema con dos servicios, y cada servicio con su `datos`. Solo uno tiene un worker, `cancelar-coche`.

```likec4
model {
  reservas = sistema 'Reservas de viaje' {
    servicio-clientes = servicio 'Clientes' {
      datos = bd 'cliente_db'
    }
    servicio-reservas = servicio 'Reservas' {
      datos = bd 'reservas_db'
      cancelar-coche = worker 'Cancelar coche'
    }
  }
  camunda = motor 'Camunda 8'

  camunda -> cancelar-coche 'Deshace la reserva'
}
```

La última línea está fuera de `reservas` y aun así basta con escribir `cancelar-coche`, porque en todo el modelo solo hay uno.

### El ámbito

Las llaves de cada elemento crean un **ámbito**: la zona del modelo en la que un nombre se puede usar tal cual. Un nombre se ve en el ámbito donde se declara y también sube a los de fuera, **mientras siga siendo único**:

| Nombre | Dentro de `servicio-reservas` | Dentro de `reservas` | En `model` |
|---|:-:|:-:|:-:|
| `cancelar-coche` | ✅ | ✅ | ✅ |
| `datos` | ✅ | — | — |

`cancelar-coche` sube hasta `model`. `datos` no pasa de su servicio, porque en `reservas` hay dos y el nombre sería ambiguo. Por eso `camunda -> datos`, escrito al final de `model`, da el error del capítulo 04:

```text
Could not resolve reference to Referenceable named 'datos'.
```

El mensaje no dice que haya dos: un nombre ambiguo no se ve desde fuera, y para LikeC4 es como si no existiera.

Desde dentro de un elemento también se ven los nombres de los ámbitos que lo contienen: en `servicio-reservas` puedes escribir `camunda`, que está en `model`.

Dentro de cada servicio tampoco hay duda con `datos`: gana el suyo. En este modelo se escribe dos veces `-> datos`, y cada una llega a una base de datos distinta:

```likec4
model {
  reservas = sistema 'Reservas de viaje' {
    servicio-clientes = servicio 'Clientes' {
      datos = bd 'cliente_db'
      validar-tarjeta = worker 'Validar tarjeta'

      validar-tarjeta -> datos 'Lee el cliente'      // servicio-clientes.datos
    }
    servicio-reservas = servicio 'Reservas' {
      datos = bd 'reservas_db'
      cancelar-coche = worker 'Cancelar coche'

      cancelar-coche -> datos 'Guarda el cambio'     // servicio-reservas.datos
    }
  }
}
```

### El orden no importa

Puedes usar un nombre antes de declararlo. Aquí la relación está en la primera línea, y los dos elementos, debajo:

```likec4
model {
  camunda -> pasarela 'Ejemplo'

  camunda = motor 'Camunda 8'
  pasarela = externo 'Pasarela de pagos'
}
```

Este mecanismo se llama **hoisting** (elevación): LikeC4 trata cada nombre como si estuviera declarado al principio de su ámbito.

<div class="aviso info">
<p class="aviso-titulo">Como los métodos de una clase Java</p>

En una clase Java, un método puede llamar a otro que está escrito más abajo. Aquí pasa lo mismo con los elementos. La comparación acaba ahí: que un nombre único suba a los ámbitos de fuera no tiene equivalente en Java.

</div>

## Nombres completos y partes omitidas

Cuando el nombre corto no basta, escribe el **nombre completamente cualificado** (FQN) del capítulo 03, el que empieza en el nivel superior: `reservas.servicio-reservas.datos`.

También puedes omitir partes si lo que queda sigue señalando un solo elemento. Son destinos para una relación escrita al final del `model` del primer ejemplo:

| Escribes | Omites | Vale |
|---|---|:-:|
| `reservas.servicio-reservas.datos` | nada | ✅ |
| `servicio-reservas.datos` | `reservas` | ✅ |
| `reservas.cancelar-coche` | `servicio-reservas` | ✅ |
| `reservas.datos` | `servicio-reservas` | — |

La última falla porque en `reservas` hay dos `datos`. `reservas.cancelar-coche` vale porque solo hay un `cancelar-coche` ahí dentro.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: un nombre acortado puede dejar de valer</p>

Escribes `camunda -> cancelar-coche` y funciona. Meses después, alguien añade otro `cancelar-coche` dentro de `servicio-clientes`, y falla tu línea, que nadie ha tocado:

```text
Could not resolve reference to Referenceable named 'cancelar-coche'.
```

Se arregla con el nombre completo. La guía avisa de este riesgo al refactorizar. Un consejo: dentro de un elemento, nombres cortos; desde fuera, completos.

</div>

## Un modelo en varios archivos

Hasta ahora todo está en `reservas.c4`. LikeC4 busca los archivos `*.c4` y `*.likec4` de la carpeta y de sus subcarpetas, y los **fusiona en un único modelo**. No hay que importarlos ni declararlos en ningún sitio.

Así quedará tu proyecto al acabar la práctica:

```text
arquitectura/
├── especificacion.c4          specification: tipos, colores y tags
├── reservas.c4                model: el sistema, los servicios y sus relaciones
├── vistas.c4                  views: las tres vistas
└── servicios/
    ├── servicio-clientes.c4   model: lo de dentro de servicio-clientes
    └── servicio-reservas.c4   model: lo de dentro de servicio-reservas
```

El reparto es libre: los nombres de los archivos y de las carpetas los eliges tú. Tres archivos llevan un bloque `model`, y los tres describen el mismo modelo. Los tipos de `especificacion.c4` se usan en los demás sin hacer nada.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: mueve los bloques, no los copies</p>

Si copias un bloque en otro archivo y no lo quitas del primero, todo lo que contiene queda declarado dos veces. `likec4 validate` da el error en los dos archivos. Según lo que hayas copiado, verás uno de estos mensajes:

```text
Duplicate element kind 'bd'
Duplicate element name camunda
Duplicate view 'index'
```

Se arregla borrando una de las dos copias.

</div>

## Qué nombres se ven desde otro archivo

La guía dice que los elementos de nivel superior están disponibles en todas partes. Lo que pasa con los que están dentro de otros no lo explica; esta tabla es lo observado con la 1.61.1. Son destinos para una relación escrita en el `model` de **otro archivo**:

| Escribes | Vale |
|---|:-:|
| `camunda` | ✅ |
| `cancelar-coche` | — |
| `servicio-reservas.cancelar-coche` | — |
| `reservas.cancelar-coche` | ✅ |
| `reservas.servicio-reservas.cancelar-coche` | ✅ |

La regla práctica: desde otro archivo, **el nombre empieza siempre por un elemento de nivel superior**. Que sea único ya no basta. Solo hay una excepción, las llaves de un `extend`, que verás más abajo. Por ejemplo, este archivo es válido:

```likec4
// otro-archivo.c4
model {
  camunda -> reservas.servicio-reservas.cancelar-coche 'Deshace la reserva'
}
```

En las vistas pasa lo mismo. Con las vistas en su propio archivo, `of servicio-reservas` falla y `of reservas.servicio-reservas` vale:

```likec4
// vistas.c4
views {
  view interior of reservas.servicio-reservas {
    include *
  }
}
```

## Ampliar un elemento con `extend`

Quieres llevar la base de datos de `servicio-clientes` a su propio archivo. No puedes declarar otra vez el servicio, porque estaría duplicado. Para eso está `extend`: abre un elemento que ya existe y le añade cosas.

El servicio se declara en un archivo:

```likec4
// reservas.c4
model {
  reservas = sistema 'Reservas de viaje' {
    servicio-clientes = servicio 'Clientes'
  }
}
```

Y se amplía en otro:

```likec4
// servicios/servicio-clientes.c4
model {
  extend reservas.servicio-clientes {
    datos = bd 'cliente_db'
  }
}
```

El resultado es el mismo que si `datos` estuviera escrito dentro del servicio: su nombre completo es `reservas.servicio-clientes.datos`.

<div class="aviso info">
<p class="aviso-titulo">No es el <code>extends</code> de Java</p>

En Java, `extends` crea una clase nueva a partir de otra. Aquí `extend`, sin ese final, no crea nada nuevo: sigue habiendo un solo `servicio-clientes`, escrito en dos sitios.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: <code>extend</code> pide el nombre completo</p>

Con `extend servicio-clientes`, `likec4 validate` falla:

```text
Could not resolve reference to Element named 'servicio-clientes'.
```

Aquí no puedes omitir ninguna parte. Con la 1.61.1 falla aunque el nombre sea único y aunque estés en el mismo archivo. Se arregla con `extend reservas.servicio-clientes`. Si ya lo habías escrito completo, busca una errata: el mensaje es el mismo.

</div>

### Qué puedes añadir

Además de elementos y relaciones, `extend` admite tags, enlaces y metadatos. El orden es el de cualquier elemento: primero los tags, después `link` y `metadata` (entre ellos da igual el orden) y al final los elementos hijos y las relaciones. La guía no explica este orden: es lo que exige `likec4 validate` en la 1.61.1.

```likec4
// servicios/servicio-clientes.c4
model {
  extend reservas.servicio-clientes {
    #critico
    link ../../servicio-clientes/pom.xml 'POM'
    metadata {
      equipo 'Clientes'
    }

    datos = bd 'cliente_db'
  }
}
```

Como cualquier tag, `#critico` tiene que estar declarado en `specification` (`tag critico`). Los metadatos y los tags de este ejemplo y de los siguientes son inventados: no los añadas a tu modelo.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: <code>technology</code>, <code>summary</code> y <code>description</code> no caben</p>

Esas propiedades, y también `title` y `style`, se quedan donde se declara el elemento. Si pones `technology` dentro de un `extend`, `likec4 validate` falla:

```text
Expecting token of type '}' but found `technology`.
```

La guía solo enumera tags, enlaces y metadatos; que las demás fallan es lo observado con la 1.61.1.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: la ruta de un <code>link</code> cuenta desde su archivo</p>

Una ruta relativa parte de la carpeta del archivo donde está escrita (observado con la 1.61.1). Si mueves el enlace de `arquitectura/` a `arquitectura/servicios/`, está una carpeta más adentro y necesita otro `../`:

| Archivo | Ruta al mismo README |
|---|---|
| `reservas.c4` | `../servicio-reservas/README.md` |
| `servicios/servicio-reservas.c4` | `../../servicio-reservas/README.md` |

</div>

### Qué nombres se ven dentro de un `extend`

Dentro de las llaves ves lo que contiene el elemento ampliado, aunque esté declarado en otro archivo, y los elementos de nivel superior. Para comprobarlo, este archivo amplía el modelo del primer ejemplo:

```likec4
// servicios/servicio-reservas.c4
model {
  extend reservas.servicio-reservas {
    cancelar-coche -> datos 'Guarda el cambio'            // los dos están dentro
    -> camunda 'Arranca el proceso'                       // nivel superior
    -> reservas.servicio-clientes 'Consulta el cliente'   // otro servicio
  }
}
```

El otro servicio necesita su nombre completo. Con `-> servicio-clientes` falla, aunque los dos estén dentro de `reservas`: es la regla de los nombres desde otro archivo. Tenlo en cuenta al mover una relación, porque dentro del `reservas` original el nombre corto sí valía.

## Metadatos que se unen

En el capítulo 03 viste que una clave repetida en un mismo `metadata` reúne sus valores en un array. Entre un elemento y su `extend` pasa lo mismo. El servicio se declara así:

```likec4
// reservas.c4
model {
  reservas = sistema 'Reservas de viaje' {
    servicio-clientes = servicio 'Clientes' {
      metadata {
        puerto '9080'
        perfil 'dev'
      }
    }
  }
}
```

Y se amplía así:

```likec4
// servicios/servicio-clientes.c4
model {
  extend reservas.servicio-clientes {
    metadata {
      puerto '9080'
      perfil 'prod'
      equipo 'Clientes'
    }
  }
}
```

El servicio acaba con estos metadatos:

| Clave | Resultado | Por qué |
|---|---|---|
| `perfil` | `['dev', 'prod']` | dos valores distintos |
| `puerto` | `'9080'` | el mismo valor: queda uno |
| `equipo` | `'Clientes'` | clave nueva |

Puedes ampliar el mismo elemento desde varios archivos, y se unen todos los metadatos.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: <code>extend</code> no sustituye un valor</p>

Si el servicio tiene `puerto '9080'` y en el `extend` escribes `puerto '9085'`, no cambias el puerto: el resultado es `['9080', '9085']`, sin ningún error. Para cambiar un valor, edítalo donde está escrito. La excepción son los bloques `diff` del capítulo 14, en los que `extend` sí sustituye.

</div>

## Ampliar una relación

Con `extend` también puedes añadir tags, enlaces y metadatos a una relación que ya existe. Esta está en `reservas.c4`:

```likec4
// reservas.c4
model {
  reservas = sistema 'Reservas de viaje' {
    servicio-pagos = servicio 'Pagos'
  }
  camunda = motor 'Camunda 8'

  camunda .tarea reservas.servicio-pagos 'Procesa el pago'
}
```

Y esta es su ampliación, en otro archivo:

```likec4
// servicios/servicio-pagos.c4
model {
  extend camunda .tarea reservas.servicio-pagos 'Procesa el pago' {
    #critico
    metadata {
      reintentos '3'
    }
  }
}
```

Una relación no tiene nombre. LikeC4 la reconoce por cinco datos, y el `extend` tiene que **repetirlos igual**:

| Dato | En el ejemplo |
|---|---|
| Origen | `camunda` |
| Destino | `reservas.servicio-pagos` |
| Dirección | de ida, no `<->` |
| Tipo | `tarea` |
| Título | `'Procesa el pago'` |

El tipo se puede escribir con el punto o con los corchetes (`-[tarea]->`): es el mismo tipo (comprobado con la 1.61.1). Si la relación no tiene título, el `extend` tampoco lo lleva. Los metadatos se unen con las mismas reglas que en los elementos.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: si no coincide, solo hay un aviso</p>

Si en el `extend` olvidas el título o el tipo, o cambias una letra del título, el modelo sigue siendo válido, pero lo que querías añadir **se pierde** (observado con la 1.61.1). `likec4 validate` lo dice en un aviso, no en un error:

```text
This extend does not match any relation (by source, kind, target, title, and directionality)
```

Delante del mensaje salen el archivo, la línea y la columna. En los avisos la línea cuenta desde 1, como en tu editor; en los errores, desde 0. Se arregla copiando la relación original y poniéndole `extend` delante. Si más adelante cambias el título de una relación, cámbialo también en sus `extend`.

</div>

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

Cada microservicio tiene su carpeta. Con un archivo `.c4` por servicio, quien cambia `servicio-clientes` edita `servicios/servicio-clientes.c4` y no toca los demás. En `reservas.c4` queda la visión general: qué servicios hay y quién habla con quién.

</div>

## Práctica

Parte del modelo del capítulo 04, en `arquitectura/reservas.c4` de `sistema-reservas-viaje`. Es un refactor: repartes el archivo en cinco y los diagramas no cambian. Solo al final añades un dato nuevo.

Mientras mueves bloques, el editor puede marcar errores: es normal hasta llegar a la primera comprobación. «Mover» es siempre **cortar** de un archivo y **pegar** en el otro.

**La especificación y las vistas**

- [ ] En `arquitectura/`, junto a `reservas.c4`, crea el archivo vacío `especificacion.c4`.
- [ ] Mueve a `especificacion.c4` el bloque `specification` entero de `reservas.c4`, desde `specification {` hasta la llave que lo cierra.
- [ ] En `arquitectura/`, crea el archivo vacío `vistas.c4`.
- [ ] Mueve a `vistas.c4` el bloque `views` entero de `reservas.c4`, desde `views {` hasta la llave que lo cierra. En `reservas.c4` queda solo el bloque `model`.

**El interior de `servicio-reservas`**

- [ ] En `arquitectura/`, crea la carpeta `servicios`.
- [ ] Dentro de `servicios/`, crea el archivo `servicio-reservas.c4` con este contenido:

  ```likec4
  model {
    extend reservas.servicio-reservas {
    }
  }
  ```

- [ ] Mueve la línea `link ../servicio-reservas/README.md 'README'` desde el `servicio-reservas` de `reservas.c4` hasta dentro de las llaves del `extend`.
- [ ] En el `link` que acabas de pegar, añade otro `../` al principio de la ruta: `link ../../servicio-reservas/README.md 'README'`.
- [ ] Mueve al `extend`, debajo del `link`, todo lo que hay en `servicio-reservas` detrás de su `metadata`. Es este trozo:

  ```likec4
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
  ```

  El comentario es el de la solución del capítulo 04; si no lo tienes, no hace falta. En `reservas.c4`, el servicio se queda así:

  ```likec4
  servicio-reservas = servicio 'Reservas' {
    metadata {
      puerto '9090'
    }
  }
  ```

**El interior de `servicio-clientes`**

- [ ] Dentro de `servicios/`, crea el archivo `servicio-clientes.c4` con este contenido:

  ```likec4
  model {
    extend reservas.servicio-clientes {
    }
  }
  ```

- [ ] Mueve al `extend` el elemento `datos` del `servicio-clientes` de `reservas.c4`, con sus llaves. Es este trozo:

  ```likec4
  datos = bd 'cliente_db' {
    technology 'H2'
  }
  ```

  El `summary`, la `description` y el `metadata` del servicio se quedan en `reservas.c4`.

**Comprobar que nada ha cambiado**

Es como un refactor en Java: los tests de antes tienen que seguir en verde. Aquí, la prueba es que el modelo siga siendo válido y las vistas salgan iguales. Los títulos de las relaciones, repásalos tú.

- [ ] Guarda todos los archivos y, desde `arquitectura/`, ejecuta `npx likec4 validate`. Si sale `Duplicate…`, has copiado un bloque en vez de cortarlo.

**Los dos trabajos de `servicio-clientes`**

En el proyecto, `servicio-clientes` tiene, entre otros, un worker para validar los datos de entrada y otro para validar la tarjeta. Vas a apuntar los dos tipos de trabajo en la misma relación, cada uno desde un archivo.

- [ ] En `reservas.c4`, abre unas llaves detrás de `camunda .tarea reservas.servicio-clientes 'Valida al cliente y su tarjeta'`.
- [ ] Dentro de esas llaves, pon un bloque `metadata` con la clave `tipo` y el valor `'validar-datos-entrada'`.
- [ ] En `servicios/servicio-clientes.c4`, debajo de la llave que cierra `extend reservas.servicio-clientes` y antes de la que cierra `model`, amplía esa misma relación: `extend camunda .tarea reservas.servicio-clientes 'Valida al cliente y su tarjeta'`, con unas llaves detrás.
- [ ] Dentro de esas llaves, pon un bloque `metadata` con la clave `tipo` y el valor `'validar-tarjeta-credito'`.
- [ ] Encima de ese `extend`, escribe el comentario `` // se une a la clave `tipo` que la relación tiene en reservas.c4 ``.

**Comprobar y mirar**

- [ ] Guarda. Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
- [ ] Desde `arquitectura/`, ejecuta `npx likec4 validate`. No debe salir ningún aviso.
- [ ] Desde `arquitectura/`, ejecuta `npx likec4 start` y abre las tres vistas. Son iguales que en el capítulo 04.

<details class="aviso ejemplo">
<summary>Solución</summary>

`arquitectura/especificacion.c4`:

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
```

`arquitectura/reservas.c4`:

```likec4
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
      metadata {
        puerto '9090'
      }
    }
  }
  camunda = motor 'Camunda 8'
  pasarela = externo 'Pasarela de pagos'

  cliente .llamada reservas.servicio-reservas 'Reserva un viaje'
  reservas.servicio-clientes -> pasarela 'Valida la tarjeta' {
    description 'En el código, la pasarela está simulada'
  }

  camunda .tarea reservas.servicio-clientes 'Valida al cliente y su tarjeta' {
    metadata {
      tipo 'validar-datos-entrada'
    }
  }
  camunda .tarea reservas.servicio-pagos 'Procesa el pago'
  camunda .tarea reservas.servicio-reservas 'Reserva vuelo, hotel y coche'
  camunda -[tarea]-> reservas.servicio-reservas.cancelar-coche 'Deshace la reserva de coche' #compensacion {
    metadata {
      tipo 'cancelar-coche'
    }
  }
}
```

`arquitectura/vistas.c4`:

```likec4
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

`arquitectura/servicios/servicio-reservas.c4`:

```likec4
model {
  extend reservas.servicio-reservas {
    link ../../servicio-reservas/README.md 'README'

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
```

`arquitectura/servicios/servicio-clientes.c4`:

```likec4
model {
  extend reservas.servicio-clientes {
    datos = bd 'cliente_db' {
      technology 'H2'
    }
  }

  // se une a la clave `tipo` que la relación tiene en reservas.c4
  extend camunda .tarea reservas.servicio-clientes 'Valida al cliente y su tarjeta' {
    metadata {
      tipo 'validar-tarjeta-credito'
    }
  }
}
```

<a class="ampliar" href="/img/cursos/likec4/comunes/04-servicios.png"><img src="/img/cursos/likec4/comunes/04-servicios.png" alt="Vista servicios: Camunda 8 apunta con flechas punteadas a Clientes, Pagos y Reservas; Reservas apunta a Camunda 8, Cliente a Reservas y Clientes a Pasarela de pagos; Vuelos, Hoteles y Alquiler de coches no tienen flechas" width="640" height="241" loading="lazy" /></a>

*La vista `servicios` es la misma del capítulo 04: el modelo está en cinco archivos, pero sigue siendo uno.*

La relación de `camunda` con `servicio-clientes` acaba con `tipo` igual a `['validar-datos-entrada', 'validar-tarjeta-credito']`, un valor de cada archivo.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Al final de <code>model</code>, ¿por qué vale <code>camunda -&gt; cancelar-coche</code> y no <code>camunda -&gt; datos</code>?</summary>

Porque solo hay un `cancelar-coche`, y un nombre único sube a los ámbitos de fuera. De `datos` hay dos, y un nombre ambiguo no se ve desde fuera.

</details>

<details class="aviso pregunta">
<summary>¿Por qué vale <code>reservas.cancelar-coche</code> si falta <code>servicio-reservas</code>?</summary>

Porque puedes omitir partes mientras el nombre siga siendo único: dentro de `reservas` solo hay un `cancelar-coche`.

</details>

<details class="aviso pregunta">
<summary>¿Cómo sabe <code>reservas.c4</code> que los tipos están en <code>especificacion.c4</code>?</summary>

No hace falta decírselo: LikeC4 lee todos los archivos de la carpeta y sus subcarpetas y los fusiona en un único modelo.

</details>

<details class="aviso pregunta">
<summary>Mueves una relación a otro archivo y <code>cancelar-coche</code> deja de encontrarse. ¿Qué ha pasado?</summary>

Que desde otro archivo el nombre tiene que empezar por un elemento de nivel superior: `reservas.servicio-reservas.cancelar-coche`. La excepción es estar dentro de `extend reservas.servicio-reservas`, donde el nombre corto vale.

</details>

<details class="aviso pregunta">
<summary>Un servicio tiene <code>perfil &#x27;dev&#x27;</code> y su <code>extend</code> dice <code>perfil &#x27;prod&#x27;</code>. ¿Cuál queda?</summary>

Los dos: `['dev', 'prod']`. En `model`, `extend` une los valores, no los sustituye.

</details>

<details class="aviso pregunta">
<summary>Amplías una relación, el modelo es válido y los metadatos no aparecen. ¿Dónde miras?</summary>

En los avisos de `likec4 validate`. Seguramente el `extend` no repite igual el origen, el destino, la dirección, el tipo o el título de la relación.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="179" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `a.c` | Abrevia a.b.c, si es único |
| `extend a.b { … }` | Amplía un elemento |
| `extend a -> b 'título'` | Amplía una relación |
| `extend a .<tipo> b '…'` | Amplía relación con tipo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Referencias](https://likec4.dev/dsl/references/)
- [Extensión del modelo](https://likec4.dev/dsl/extend/)
- [CLI de LikeC4](https://likec4.dev/tooling/cli/) (qué archivos busca)

</details>
