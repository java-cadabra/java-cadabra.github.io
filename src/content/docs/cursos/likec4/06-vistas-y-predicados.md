---
title: "Vistas y predicados"
description: "Cómo se define una vista de LikeC4 y cómo se elige lo que muestra: vistas de un elemento con of, include y exclude, selectores, predicados de relaciones, filtros con where, cambios con with y vistas que extienden a otras."
sidebar: {"order": 6, "label": "06 · Vistas y predicados", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Definir vistas con título, y vistas de un elemento concreto con `of`.
- Elegir qué sale en cada vista con `include`, `exclude` y los selectores `.*`, `._` y `.**`.
- Mostrar solo lo que tiene cierta relación y filtrar con `where`.
- Cambiar un título o abrir otra vista desde una caja, con `with`.
- Crear una vista a partir de otra con `extends`.

</div>

## Qué es una vista

Una vista es una proyección del modelo: toma elementos y relaciones que ya existen y los dibuja. No crea nada nuevo. Si cambias el título de `camunda` en el modelo, cambia en todas las vistas que lo muestran.

<div class="aviso info">
<p class="aviso-titulo">Como una vista de SQL</p>

Las tablas son el modelo, y cada `CREATE VIEW` es una consulta con nombre sobre ellas. Puedes tener muchas consultas sobre los mismos datos. Aquí la «consulta» se escribe con `include`, `exclude` y `where`, y el resultado es un diagrama.

</div>

Hay tres tipos de vista:

| Tipo | Se escribe | Capítulo |
|---|---|:-:|
| de elementos | `view` | este |
| dinámica | `dynamic view` | 09 |
| de despliegue | `deployment view` | 10 |

Los ejemplos de este capítulo funcionan con tu modelo del capítulo 05. Son vistas para añadir dentro del bloque `views` de `vistas.c4`. Puedes probarlas, pero bórralas antes de la práctica.

### Nombre y propiedades

El nombre de la vista es único y sale en dos sitios: en la URL (`/view/servicios/`) y en el nombre del archivo al exportar la imagen. Una vista también puede no llevar nombre (`view { … }`), pero entonces no puedes hacer referencia a ella desde otra.

Dentro de las llaves van primero las propiedades y después lo que se muestra:

```likec4
view presentacion {
  #infra
  title 'El sistema, para el equipo'
  description """
    Quién habla con **Camunda 8**.
  """
  link https://docs.camunda.io 'Documentación de Camunda'

  include *
}
```

| Propiedad | Para qué sirve |
|---|---|
| `#infra` | marcar la vista con un tag |
| `title` | ponerle título |
| `description` | explicarla; admite Markdown |
| `link` | enlazar algo de fuera |

Hay otras dos, `routing` (el trazado de las flechas) y `order` (el orden de las vistas), que son del capítulo 08.

Si no escribes `title`, LikeC4 pone uno en dos casos (observado con la 1.61.1): `index` sale como «Landscape view», y una vista con `of`, con el título de su elemento. Por eso `servicios` se llama ahora «Sistema de reservas de viaje».

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: las propiedades, antes que <code>include</code></p>

Si escribes `title` debajo de `include *`, `likec4 validate` falla:

```text
Expecting token of type '}' but found `title`.
```

Se arregla subiendo `title` por encima del primer `include`. Y los tags, encima de `title`, como en los elementos (observado con la 1.61.1).

</div>

## Vistas de un elemento: `of`

En el capítulo 03 copiaste `view servicios of reservas`. Con `of`, la vista es **de ese elemento**, y eso cambia tres cosas.

**1. Los nombres.** La vista toma el ámbito del elemento, como si escribieras dentro de sus llaves. Aquí basta con `servicio-clientes`:

```likec4
view clientes-y-pasarela of reservas {
  include servicio-clientes, pasarela
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: sin <code>of</code>, el nombre completo</p>

Si quitas `of reservas` de ese ejemplo, el nombre corto deja de encontrarse:

```text
Could not resolve reference to Referenceable named 'servicio-clientes'.
```

Se arregla con `reservas.servicio-clientes`.

</div>

**2. El significado de `*`.** El asterisco es el **comodín**. Quiere decir «todo», pero ese «todo» depende de la vista:

| Vista | `include *` muestra |
|---|---|
| `index`, sin `of` | los elementos de nivel superior |
| `servicios of reservas` | `reservas`, sus hijos y lo de fuera que se relaciona con ellos |

Por eso en `servicios` salen `cliente`, `camunda` y `pasarela`, que no están dentro de `reservas`:

<a class="ampliar" href="/img/cursos/likec4/comunes/04-servicios.png"><img src="/img/cursos/likec4/comunes/04-servicios.png" alt="Vista servicios: los seis microservicios dentro de Sistema de reservas de viaje, y fuera, Cliente, Camunda 8 y Pasarela de pagos, unidos a ellos con flechas" width="640" height="241" loading="lazy" /></a>

*La vista `servicios`: el elemento de la vista, sus hijos y los de fuera que se relacionan con ellos.*

**3. Qué vista se abre desde su caja.** La vista pasa a ser la **predeterminada** de su elemento: desde la caja `reservas` de `index` se abre `servicios`. En el navegador, un clic en la caja solo la selecciona; la vista se abre con el **botón de la lupa**, el pequeño que sale abajo en la caja («Navigate to view»). Esa lupa solo sale si hay una vista que abrir. Los otros dos botones son para otra cosa: «Browse … relationships» enseña las relaciones del elemento, y «Open details», sus detalles (observado con la 1.61.1).

Puede haber varias vistas `of` del mismo elemento; la predeterminada depende del orden en que están escritas. Con la 1.61.1, en un mismo archivo gana la primera.

## Elegir elementos: `include` y `exclude`

Cada línea `include` o `exclude` lleva uno o varios **predicados**: expresiones que dicen qué se muestra o qué se quita. El más sencillo es el nombre de un elemento:

```likec4
view dos-cajas {
  include camunda
  include reservas.servicio-pagos
}
```

La primera línea muestra `camunda`. La segunda añade Pagos y, con él, sus relaciones con **lo que ya se ve**: la flecha «Procesa el pago». No hay que incluir las flechas a mano.

Con la 1.61.1, en esta vista sale también la caja `reservas` alrededor de Pagos, aunque no la hayas incluido. La guía no lo explica.

Varios predicados caben en un solo `include`, separados por comas. Esta vista muestra lo mismo que la anterior:

```likec4
view dos-cajas-juntas {
  include camunda, reservas.servicio-pagos
}
```

### El orden importa

Los predicados se aplican de arriba abajo, y `exclude` solo quita lo que se incluyó **antes**:

```likec4
view sin-pasarela {
  include *
  exclude pasarela
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: un <code>exclude</code> demasiado pronto no hace nada</p>

Si pones `exclude pasarela` encima de `include *`, la pasarela sigue saliendo: cuando se aplica el `exclude` todavía no hay nada que quitar. No da ningún error. Se arregla poniéndolo debajo.

</div>

### Hijos, hijos con relación y descendientes

Para no nombrar los elementos uno a uno hay tres **selectores**, que se escriben detrás del nombre:

| Selector | Incluye |
|---|---|
| `reservas.*` | los hijos |
| `reservas._` | la caja y los hijos relacionados con algo visible |
| `reservas.**` | los descendientes: hijos, nietos… |

Un ejemplo con el del guion bajo:

```likec4
view con-camunda {
  include camunda
  include reservas._
}
```

Si cambias la segunda línea, esto es lo que sale en tu modelo, además de `camunda` (observado con la 1.61.1):

| Sale | `reservas` | `reservas.*` | `reservas._` | `reservas.**` |
|---|:-:|:-:|:-:|:-:|
| La caja `reservas` | ✅ | ✅ | ✅ | ✅ |
| Clientes, Pagos y Reservas | — | ✅ | ✅ | ✅ |
| Vuelos, Hoteles y Alquiler de coches | — | ✅ | — | ✅ |
| Los dos `datos` y `cancelar-coche` | — | — | — | ✅ |

Dos detalles de la tabla:

- **`._` depende de lo que ya se ve.** Vuelos, Hoteles y Alquiler de coches no salen porque no se relacionan con `camunda`. Si quitas `include camunda`, solo queda la caja `reservas`.
- **`.**` saca aquí todos los descendientes.** La guía dice que se incluyen si tienen relación con elementos visibles. Con la 1.61.1, en tu modelo sale también el `datos` de Clientes, que no tiene ninguna relación.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: <code>reservas.*</code> no pide la caja <code>reservas</code></p>

Si la vista solo tiene `include reservas.*`, salen los seis servicios sueltos, sin la caja que los rodea. Si la quieres siempre, pídela: `include reservas, reservas.*`.

</div>

## Elegir por relaciones

Hasta ahora has elegido cajas. Un **predicado de relaciones** elige flechas, y las cajas vienen con ellas: un elemento solo entra si tiene una relación que cumple lo que pides.

```likec4
view lo-que-llama-el-cliente {
  include cliente -> reservas.*
}
```

Se lee «las relaciones que van de `cliente` a algún hijo de `reservas`». Salen `cliente`, `servicio-reservas` y la flecha «Reserva un viaje». Los otros cinco servicios no salen, porque el cliente no los llama. Tampoco sale la caja `reservas`: con la 1.61.1, un predicado de relaciones solo trae los dos extremos de cada flecha.

### En qué dirección

| Predicado | Qué relaciones elige |
|---|---|
| `camunda -> reservas.*` | de `camunda` a los hijos |
| `camunda <-> reservas.*` | entre ellos, en cualquier dirección |
| `-> reservas.*` | de algo visible a los hijos |
| `reservas.* ->` | de los hijos a algo visible |
| `-> reservas.* ->` | las que llegan y las que salen |

Las tres últimas dependen de lo que ya se ve, así que antes va otro `include`:

```likec4
view quien-llama-a-camunda {
  include camunda
  include reservas.* ->
}
```

Aquí solo salen `camunda` y `servicio-reservas`, con la flecha «Arranca el proceso de reserva»: es el único servicio que llama a Camunda. Esto es lo que da cada forma en tu modelo, con `camunda` visible:

| Predicado | Clientes y Pagos | Reservas | Flecha hacia Camunda |
|---|:-:|:-:|:-:|
| `camunda -> reservas.*` | ✅ | ✅ | — |
| `camunda <-> reservas.*` | ✅ | ✅ | ✅ |
| `-> reservas.*` | ✅ | ✅ | — |
| `reservas.* ->` | — | ✅ | ✅ |
| `-> reservas.* ->` | ✅ | ✅ | ✅ |

### Solo un tipo de relación

El tipo se escribe en la flecha, con los corchetes del capítulo 04 (`-[tipo]->`) o con el punto. Aquí, solo las relaciones de tipo `llamada`:

```likec4
view llamadas-rest {
  include cliente -[llamada]-> reservas.*
}
```

Con el punto sería `include cliente .llamada reservas.*`.

## Filtrar con `where`

`where` se escribe detrás de un predicado y deja solo lo que cumple la condición. Con un predicado de elementos, filtra elementos:

```likec4
view workers {
  include reservas.** where kind is worker
}
```

De todos los descendientes de `reservas`, sale solo `cancelar-coche`. Puedes filtrar por tres datos:

| Dato | Ejemplo |
|---|---|
| tipo | `where kind is worker` |
| tag | `where tag is #infra` |
| metadatos | `where metadata.puerto is "9090"` |

El tag lleva su almohadilla. En los metadatos, el valor va entre comillas, salvo `true` y `false`.

Cada `where` afecta **solo al predicado que tiene justo antes**, no a los demás del mismo `include`:

```likec4
view camunda-y-workers {
  include
    camunda,
    reservas.** where kind is worker
}
```

`camunda` sale aunque no sea un `worker`, porque el filtro es del otro predicado, `reservas.**`. Como en `dos-cajas`, sale también la caja `reservas` alrededor del worker.

### Combinar condiciones

| Operador | También | Ejemplo |
|---|:-:|---|
| `is` | `==` | `kind is servicio` |
| `is not` | `!=` | `tag is not #infra` |
| `and` | — | `kind is bd and tag is #infra` |
| `or` | — | `kind is bd or kind is worker` |
| `not` | — | `not (kind is bd or kind is worker)` |

Por ejemplo, los servicios que no escuchan en el puerto 9090:

```likec4
view otros-puertos {
  include reservas.*
    where kind is servicio and metadata.puerto is not "9090"
}
```

Salen todos menos Reservas.

### Filtrar relaciones

Detrás de un predicado de relaciones, `where` mira la **relación**, no las cajas:

```likec4
view un-trabajo {
  include camunda -> reservas.**
    where metadata.tipo is "cancelar-coche"
}
```

Salen `camunda`, `cancelar-coche` y su flecha, porque esa relación lleva `tipo 'cancelar-coche'` en sus metadatos. Hace falta `.**`: el worker está dos niveles por debajo de `reservas`, y `reservas.*` solo llega a los servicios.

Si el metadato es un array, `is` comprueba si **contiene** el valor. La relación de `camunda` con Clientes tiene dos valores en `tipo` desde el capítulo 05, y esta vista la encuentra por uno de ellos:

```likec4
view validar-tarjeta {
  include camunda -> reservas.*
    where metadata.tipo is "validar-tarjeta-credito"
}
```

Para mirar las cajas de los extremos, escribe `source.` (origen) o `target.` (destino) delante del dato:

```likec4
view tareas-de-workers {
  include camunda -> reservas.**
    where target.kind is worker
}
```

Solo sale la relación cuyo destino es un `worker`: otra vez, la de `cancelar-coche`.

### Filtrar con `exclude`

`where` también vale para quitar. La guía lo aconseja: incluyes todo y quitas lo que sobra.

```likec4
view sin-externos {
  include *
  exclude * where kind is externo
}
```

Queda lo mismo que en `index`, sin la pasarela. Con relaciones, `* -> *` significa «todas»:

```likec4
view solo-tareas of reservas {
  include *
  exclude * -> * where kind is not tarea
}
```

Quedan solo las flechas de tipo `tarea`. Con la 1.61.1, `cliente` y `pasarela` desaparecen al perder las suyas, pero Vuelos, Hoteles y Alquiler de coches siguen ahí, sin flechas.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: con un filtro, <code>include *</code> busca más abajo</p>

En una vista sin `of`, `include *` solo muestra el nivel superior. Al añadirle un filtro, con la 1.61.1 busca en **todo el modelo**: `include * where kind is not externo` saca también los servicios, las bases de datos y el worker. La guía no lo avisa. Para quitar algo del nivel superior, usa `exclude`, como en `sin-externos`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: el tipo y el tag tienen que existir</p>

Con `where kind is basedatos`, `likec4 validate` da el primer error; con `where tag is #compensar`, el segundo:

```text
Could not resolve reference to DeploymentNodeOrElementKind named 'basedatos'.
Could not resolve reference to Tag named '#compensar'.
```

Se arregla con el nombre que está en `especificacion.c4`: `bd` y `#compensacion`.

</div>

## Cambiar algo solo en una vista: `with`

Con `with` cambias las propiedades de un elemento en una vista, sin tocar el modelo:

```likec4
view para-negocio {
  include *
  include camunda with {
    title 'Motor de reservas'
  }
}
```

En esta vista, la caja se titula «Motor de reservas»; en las demás sigue siendo «Camunda 8». Además del título puedes cambiar `description`, `technology` y el aspecto (`color`, `shape`, `icon`…), que se estudia en el capítulo 07.

### Abrir otra vista desde una caja

Ya sabes que una vista con `of` se abre con la lupa de su elemento. Para abrir otra, o para un elemento sin vista propia, está `navigateTo`:

```likec4
view con-enlace {
  include *
  include pasarela with {
    navigateTo servicios
  }
}
```

Ahora la pasarela tiene lupa, y al pulsarla se abre `servicios`. La vista de destino tiene que existir. Con `navigateTo pagos`, `likec4 validate` falla:

```text
Could not resolve reference to LikeC4View named 'pagos'.
```

### Las flechas `[...]`

En `index`, la flecha de Camunda al sistema lleva el título `[...]` porque reúne cuatro relaciones con títulos distintos (capítulo 04). Con `with` le pones uno:

```likec4
view flecha-con-titulo {
  include *
  include camunda -> reservas with {
    title 'Encarga los trabajos'
  }
}
```

O dibujas las cuatro por separado, cada una con su título:

```likec4
view cuatro-flechas {
  include *
  include camunda -> reservas with {
    multiple true
  }
}
```

Según la guía, `with` solo vale en relaciones con los dos extremos escritos, como `camunda -> reservas`, y no en las salientes, como `reservas.* ->`. Con la 1.61.1 esta última no da error y cambia el título, pero no cuentes con ello: la guía dice que no se puede.

En una flecha, `navigateTo` solo puede abrir una vista dinámica, las del capítulo 09 (observado con la 1.61.1).

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: <code>where</code> va antes que <code>with</code></p>

Con `include reservas.* with { title 'Servicio' } where kind is servicio`, `likec4 validate` falla:

```text
Expecting token of type '}' but found `where`.
```

Se arregla cambiando el orden: primero `where` y después `with { … }`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: <code>with</code> solo vale con <code>include</code></p>

Con `exclude pasarela with { title 'Pagos' }`, el mensaje es este:

```text
Invalid usage inside "exclude"
```

Se arregla quitando el `with`.

</div>

## Una vista a partir de otra: `extends`

Con `extends`, una vista empieza con todo lo de otra y después aplica lo suyo:

```likec4
view solo-camunda extends servicios {
  title 'Camunda y los servicios'
  exclude cliente, pasarela
}
```

`solo-camunda` hereda el `include *` de `servicios` y quita dos cajas. Si mañana cambias lo que muestra `servicios`, cambia también esta.

También hereda el ámbito: `servicios` es `of reservas`, así que aquí podrías escribir `servicio-pagos` sin el nombre completo. Lo que no hereda es el puesto de predeterminada: la lupa de `reservas` en `index` sigue abriendo `servicios` (observado con la 1.61.1).

<div class="aviso info">
<p class="aviso-titulo">Este sí se parece al <code>extends</code> de Java</p>

La vista nueva hereda de la otra y añade lo suyo, y se puede encadenar: otra vista podría extender `solo-camunda`. No lo confundas con el `extend` del capítulo 05, sin la «s» final, que amplía un elemento del modelo y no crea nada nuevo.

</div>

## Predicados que se repiten: `global`

Si repites los mismos predicados en varias vistas, dales un nombre en un bloque `global`, fuera de `views`, y úsalos con `global predicate`:

```likec4
global {
  predicateGroup sin-negocio {
    exclude cliente, pasarela
  }
}

views {
  view resumen {
    include *
    global predicate sin-negocio
  }
}
```

Es como escribir esas líneas en la vista, así que el orden también cuenta: con `global predicate` encima de `include *`, no quitaría nada. En la práctica no lo usas.

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

En la práctica, cada vista nueva responde a una pregunta: qué servicios hablan con alguien, qué encarga Camunda, qué pasa al compensar y qué servicio guarda datos. El modelo no cambia.

</div>

## Práctica

Parte del modelo del capítulo 05. Solo tocas `arquitectura/vistas.c4`: pones título a las tres vistas que tienes y añades cuatro. Si has probado los ejemplos del capítulo, bórralos antes.

**Los títulos**

- [ ] En la vista `index`, encima de `include *`, pon el título `'Panorama del sistema'`.
- [ ] En la vista `servicios`, encima de `include *`, pon el título `'Los microservicios'`.
- [ ] En la vista `interior`, encima de `include *`, pon el título `'Dentro de Reservas'`.

**Los servicios que hablan con alguien**

Tiene que mostrar lo mismo que `servicios`, pero sin los tres servicios que no tienen flechas.

- [ ] Debajo de la vista `interior`, dentro de `views`, crea la vista `conectados`, que extiende `servicios`.
- [ ] Dentro de `conectados`, pon el título `'Los servicios con relaciones'`.
- [ ] Debajo del título, quita con un solo `exclude` los servicios de vuelos, hoteles y alquiler de coches, separados por comas. Vale el nombre corto, porque la vista hereda el ámbito de `reservas`.

**Lo que encarga Camunda**

Tiene que mostrar `camunda` y los tres servicios que reciben tareas. Desde aquí, las vistas nuevas no llevan `of`, así que los nombres van completos.

- [ ] Debajo de `conectados`, crea la vista `tareas`.
- [ ] Dentro de `tareas`, pon el título `'Qué encarga Camunda'`.
- [ ] Debajo del título, incluye las relaciones que van de `camunda` a los **hijos** de `reservas`, solo las de tipo `tarea`. Usa la flecha con el tipo entre corchetes.

**La compensación**

Tiene que mostrar solo `camunda`, el worker `cancelar-coche` y la flecha que los une. Esa relación lleva el tag `#compensacion` desde el capítulo 04.

- [ ] Debajo de `tareas`, crea la vista `compensacion`.
- [ ] Dentro de `compensacion`, pon el título `'La compensación'`.
- [ ] Debajo del título, incluye las relaciones que van de `camunda` a los **descendientes** de `reservas`, con un `where` que deje solo las del tag `#compensacion`.

**Las bases de datos**

Tiene que mostrar los dos servicios que tienen base de datos en el modelo, cada uno con la suya dentro. Si incluyes solo las bases de datos, salen dos cajas sueltas y no se ve de quién es cada una.

- [ ] Debajo de `compensacion`, crea la vista `bases-de-datos`.
- [ ] Dentro de `bases-de-datos`, pon el título `'Las bases de datos'`.
- [ ] Debajo del título, escribe un `include` con el servicio `reservas.servicio-clientes`.
- [ ] Pon una coma detrás y, en la línea siguiente, añade `reservas.servicio-reservas`.
- [ ] Pon otra coma detrás y, en la línea siguiente, añade los descendientes de `reservas` con un `where` que deje solo los de tipo `bd`.

**De `index` a `tareas`**

- [ ] En la vista `index`, debajo de `include *`, añade otro `include` con `camunda` y un `with` con sus llaves.
- [ ] Dentro de esas llaves, haz que la lupa de Camunda abra la vista `tareas`.

**Comprobar y mirar**

- [ ] Guarda. Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
- [ ] Desde `arquitectura/`, ejecuta `npx likec4 start` y abre `http://localhost:5173`. En la portada hay siete vistas, con sus títulos.
- [ ] Abre «Panorama del sistema»: siguen saliendo las cuatro cajas. Si solo sale Camunda 8, has borrado `include *`.
- [ ] Pulsa la lupa de la caja Camunda 8 («Navigate to view», el primero de los dos botones de abajo): se abre «Qué encarga Camunda».
- [ ] Cuenta sus flechas: son tres, todas salen de Camunda 8 y ninguna vuelve.
- [ ] Vuelve a «Panorama del sistema» y pulsa la lupa de Sistema de reservas de viaje: se abre «Los microservicios», sin haber escrito ningún `navigateTo` para esa caja.

<details class="aviso ejemplo">
<summary>Solución</summary>

Solo cambia `arquitectura/vistas.c4`. Los otros cuatro archivos se quedan como en el capítulo 05.

```likec4
views {
  view index {
    title 'Panorama del sistema'
    include *
    include camunda with {
      navigateTo tareas
    }
  }

  view servicios of reservas {
    title 'Los microservicios'
    include *
  }

  view interior of reservas.servicio-reservas {
    title 'Dentro de Reservas'
    include *
  }

  view conectados extends servicios {
    title 'Los servicios con relaciones'
    exclude servicio-vuelos, servicio-hoteles, servicio-alquiler-coches
  }

  view tareas {
    title 'Qué encarga Camunda'
    include camunda -[tarea]-> reservas.*
  }

  view compensacion {
    title 'La compensación'
    include camunda -> reservas.** where tag is #compensacion
  }

  view bases-de-datos {
    title 'Las bases de datos'
    include
      reservas.servicio-clientes,
      reservas.servicio-reservas,
      reservas.** where kind is bd
  }
}
```

<a class="ampliar" href="/img/cursos/likec4/06-vistas-y-predicados/conectados.png"><img src="/img/cursos/likec4/06-vistas-y-predicados/conectados.png" alt="Vista conectados: dentro de Sistema de reservas de viaje quedan Clientes, Pagos y Reservas, unidos con flechas a Cliente, Camunda 8 y Pasarela de pagos" width="600" height="341" loading="lazy" /></a>

*La vista `conectados`: es `servicios` sin Vuelos, Hoteles ni Alquiler de coches.*

<a class="ampliar" href="/img/cursos/likec4/06-vistas-y-predicados/tareas.png"><img src="/img/cursos/likec4/06-vistas-y-predicados/tareas.png" alt="Vista tareas: Camunda 8 apunta con flechas punteadas a Clientes, Pagos y Reservas" width="560" height="254" loading="lazy" /></a>

*La vista `tareas`: solo las relaciones de tipo `tarea`. No sale la flecha de vuelta, «Arranca el proceso de reserva».*

<a class="ampliar" href="/img/cursos/likec4/06-vistas-y-predicados/compensacion.png"><img src="/img/cursos/likec4/06-vistas-y-predicados/compensacion.png" alt="Vista compensacion: Camunda 8 apunta a Cancelar coche con la flecha «Deshace la reserva de coche»" width="200" height="276" loading="lazy" /></a>

*La vista `compensacion`: la única relación con el tag `#compensacion` y sus dos extremos.*

<a class="ampliar" href="/img/cursos/likec4/06-vistas-y-predicados/bases-de-datos.png"><img src="/img/cursos/likec4/06-vistas-y-predicados/bases-de-datos.png" alt="Vista bases-de-datos: la caja Clientes con cliente_db dentro y la caja Reservas con reservas_db dentro" width="220" height="307" loading="lazy" /></a>

*La vista `bases-de-datos`: cada base de datos, dentro de su servicio.*

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué <code>include *</code> no muestra lo mismo en <code>index</code> que en <code>servicios</code>?</summary>

Porque `servicios` lleva `of reservas`. Sin `of`, `*` son los elementos de nivel superior; con `of`, el elemento, sus hijos y lo de fuera que se relaciona con ellos.

</details>

<details class="aviso pregunta">
<summary>Escribes <code>exclude pasarela</code> y la pasarela sigue saliendo. ¿Qué miras?</summary>

El orden. `exclude` solo quita lo incluido antes: tiene que ir debajo del `include` que la trae.

</details>

<details class="aviso pregunta">
<summary>Con <code>camunda</code> visible, ¿en qué se diferencian <code>reservas.*</code> y <code>reservas._</code>?</summary>

`reservas.*` trae los seis servicios. `reservas._`, solo los que se relacionan con algo visible: Clientes, Pagos y Reservas.

</details>

<details class="aviso pregunta">
<summary>En <code>include camunda, reservas.** where kind is bd</code>, ¿el filtro quita a <code>camunda</code>?</summary>

No. `where` solo afecta al predicado que tiene justo antes, `reservas.**`.

</details>

<details class="aviso pregunta">
<summary>¿Qué filtra <code>where tag is #compensacion</code> detrás de <code>camunda -&gt; reservas.**</code>?</summary>

Las relaciones que llevan ese tag. Para mirar el tag del elemento de destino se escribe `where target.tag is #compensacion`.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo necesitas <code>navigateTo</code> y cuándo no?</summary>

No lo necesitas si el elemento tiene una vista con `of`: su lupa ya la abre. Sí para abrir otra distinta, o una vista sin `of`, como `tareas`.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `view <v> { … }` | Vista de elementos |
| `view <v> of a.b { … }` | Vista de un elemento |
| `view <v> extends <w>` | Hereda otra vista |
| `title 'Título'` | Antes de include |
| `with { navigateTo <v> }` | Abre otra vista |
| `global predicate <g>` | Reutiliza predicados |
| `include a, b` · `exclude a` | Muestra · quita |
| `a.*` · `a.**` | Hijos · descendientes |
| `a._` | Hijos con relación |
| `include a -> b.*` | Elige por relación |
| `where kind is <tipo>` | Filtra por tipo |
| `where tag is #tag` | Filtra por tag |
| `with { title '…' }` | Cambia solo aquí |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Vistas](https://likec4.dev/dsl/views/)
- [Predicados de las vistas](https://likec4.dev/dsl/views/predicates/)

</details>
