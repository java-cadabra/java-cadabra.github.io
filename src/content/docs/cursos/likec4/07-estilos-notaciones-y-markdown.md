---
title: "Estilos, notaciones y Markdown"
description: "Cómo se cambia el aspecto de un diagrama de LikeC4: dónde se pone un estilo y cuál gana, formas, iconos, flechas, estilos de una vista y compartidos, la leyenda con notation y los enlaces a elementos y vistas desde el Markdown."
sidebar: {"order": 7, "label": "07 · Estilos, notaciones y Markdown", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Poner un estilo en el tipo, en un elemento o en una vista, y saber cuál gana.
- Dar a cada tipo su forma y su icono, y cambiar el color y el trazo de las flechas.
- Cambiar el aspecto de una sola vista con `style` y reutilizar un estilo en varias.
- Abrir la leyenda de un diagrama y decidir qué texto sale en ella.
- Enlazar elementos y vistas desde una descripción con `[[…]]`.

</div>

## Dónde se pone un estilo y cuál gana

En el capítulo 02 pusiste `color gray` en el tipo `externo`, y por eso la pasarela sale gris. Ese es uno de los cuatro sitios donde puedes poner un estilo:

| Dónde | A qué afecta |
|---|---|
| En el tipo | a todos los elementos del tipo |
| En el elemento | a ese elemento, en todas las vistas |
| En una vista, con `style` | solo a esa vista |
| En una vista, con `with` | solo a esa vista |

**Cada fila gana a las de arriba.** Vas a verlo con la pasarela, que parte del gris de su tipo. Los ejemplos del capítulo funcionan con tu modelo del capítulo 06; si los pruebas, deshazlos antes de la práctica.

En `reservas.c4`, un bloque `style` dentro del elemento la pone ámbar en todas las vistas:

```likec4
pasarela = externo 'Pasarela de pagos' {
  style {
    color amber
  }
}
```

En `vistas.c4`, un `style` dentro de una vista la pone verde, pero solo en esa vista:

```likec4
view pasarela-verde {
  include *
  style pasarela {
    color green
  }
}
```

Y `with`, el del capítulo 06, gana a todo lo demás:

```likec4
view pasarela-roja {
  include *
  include pasarela with {
    color red
  }
  style pasarela {
    color green
  }
}
```

Sale roja, aunque el `style` esté escrito después: lo de `with` se aplica siempre al final.

Solo cambia lo que escribes; lo demás se conserva. Si el tipo tiene forma y color, y el elemento solo cambia el color, la forma sigue siendo la del tipo.

<div class="aviso info">
<p class="aviso-titulo">Como el CSS</p>

Una regla general da el aspecto de base y otra más concreta cambia solo una propiedad. El tipo es la regla general; el elemento y la vista, las concretas.

</div>

## La forma: `shape`

Todas tus cajas son rectángulos porque es la forma predeterminada. Se cambia con `shape`, dentro de `style`. Así queda el tipo `bd` con forma de cilindro, en `especificacion.c4`:

```likec4
element bd {
  #infra
  notation 'Base de datos'
  style {
    shape cylinder
  }
}
```

Estas son las formas que hay:

<a class="ampliar" href="/img/cursos/likec4/07-estilos-notaciones-y-markdown/oficial-formas.png"><img src="/img/cursos/likec4/07-estilos-notaciones-y-markdown/oficial-formas.png" alt="Las formas de LikeC4: rectángulo, cubo, documento, componente, persona, agente, navegador, móvil, almacenamiento y cola" width="480" height="438" loading="lazy" /></a>

*Las formas, cada una con su nombre (imagen de la documentación oficial). Falta `cylinder`, que es el cilindro de `storage`.*

| Valor de `shape` | Dibujo |
|---|---|
| `rectangle` | rectángulo (la predeterminada) |
| `component` | caja con dos pestañas |
| `person` | caja con una silueta |
| `cylinder`, `storage` | cilindro de pie |
| `queue` | cilindro tumbado |
| `browser` | ventana de navegador |
| `mobile` | móvil |
| `bucket` | cubo |
| `document` | hoja de papel |
| `agent` | caja con antena |

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: los valores van en inglés</p>

Con `shape cilindro`, `likec4 validate` falla y empieza a listar las formas válidas:

```text
Expecting: one of these possible Token sequences:
  1. [rectangle]
  2. [component]
  3. [person]
  4. [browser]
  ...
```

Se arregla con `shape cylinder`. Con un color que no existe, como `color rojo`, el mensaje es el que ya viste en el capítulo 02: `Could not resolve reference to CustomColor named 'rojo'.`

</div>

## Los iconos: `icon`

Un icono se elige con `icon`. LikeC4 incluye más de 13 000, y cada uno se escribe con el nombre de su paquete, dos puntos y el nombre del icono. Así queda el tipo `servicio` con el de Java:

```likec4
element servicio {
  technology 'Spring Boot'
  notation 'Microservicio'
  style {
    color spring
    icon tech:java
  }
}
```

| Paquete | Qué iconos trae |
|---|---|
| `tech:` | tecnologías: Java, Docker, PostgreSQL… |
| `aws:`, `azure:`, `gcp:` | servicios de cada nube |
| `bootstrap:`, `md:` | dibujos generales: una casa, un engranaje… |

Para buscar uno, usa el autocompletado del editor o la CLI. Esta orden lista los de `tech:`:

```bash
npx likec4 list-icons --group tech
```

También vale una imagen tuya, con una URL `https://` o con una ruta relativa al archivo `.c4`.

En un elemento concreto, `icon` puede ir sin el bloque `style`:

```likec4
pasarela = externo 'Pasarela de pagos' {
  icon tech:stripe
}
```

Aquí pasa algo más. La pasarela no tenía tecnología, y ahora en su caja se lee «Stripe»: si falta `technology`, LikeC4 la deduce del icono. No lo hace con los de `bootstrap:` y `md:`. Y si la tecnología ya está puesta, no la cambia: tus servicios siguen diciendo «Spring Boot» con el icono de Java.

Para quitarle a un elemento el icono que hereda de su tipo, escribe `icon none`.

Tres propiedades más ajustan el icono. Van dentro de `style`:

| Propiedad | Qué cambia | Valores |
|---|---|---|
| `iconPosition` | su sitio en la caja | `left` (predeterminado), `right`, `top`, `bottom` |
| `iconSize` | su tamaño | de `xs` a `xl`; por defecto, el de la caja |
| `iconColor` | su color | un color del tema o propio |

Por ejemplo, un engranaje ámbar encima del título de Camunda:

```likec4
camunda = motor 'Camunda 8' {
  style {
    icon md:settings
    iconColor amber
    iconPosition top
  }
}
```

`iconColor` solo funciona con los iconos de `bootstrap:` y `md:`. A `tech:java` no le cambia el color.

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

Lo natural sería usar `tech:spring-icon` en tus servicios. Pero el círculo de ese icono es del mismo verde que tu color `spring`: se confunde con la caja y solo se distingue la hoja blanca. Como `iconColor` no le afecta, la práctica usa `tech:java`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: un icono que no existe es un error</p>

Con `icon tech:camundita`, `likec4 validate` falla:

```text
Could not resolve reference to LibIcon named 'tech:camundita'.
```

Se arregla con un nombre de los que lista `likec4 list-icons`.

</div>

## Tamaño, borde y opacidad

Estas propiedades también van dentro de `style`:

| Propiedad | Qué cambia | Valores |
|---|---|---|
| `size` | tamaño de la caja | `xs`, `sm`, `md`, `lg`, `xl` |
| `textSize` | letra del título | los mismos |
| `padding` | espacio alrededor del título | los mismos |
| `opacity` | opacidad del fondo | un porcentaje: `10%` |
| `border` | línea del borde | `dashed`, `dotted`, `solid`, `none` |
| `multiple` | dibujarla como varias copias | `true`, `false` |

Los tres tamaños son `md` si no dices nada, y el borde, `dashed` (discontinuo). Con `size xs`, la caja solo muestra el título. Por ejemplo, para que Camunda destaque en todas las vistas:

```likec4
camunda = motor 'Camunda 8' {
  style {
    size xl
    textSize xl
  }
}
```

**`opacity` y `border` solo se notan en un contenedor**, es decir, en una caja que se dibuja con otras dentro. En esta vista, Clientes contiene su base de datos:

```likec4
view clientes-por-dentro {
  include reservas.servicio-clientes, reservas.servicio-clientes.datos
  style reservas.servicio-clientes {
    opacity 10%
    border solid
  }
}
```

La caja Clientes sale con el fondo casi transparente y el borde continuo. En `servicios`, donde no se ve nada dentro de ella, el mismo estilo no se notaría.

`size` es un tamaño mínimo: una caja con mucho texto crece. Si quieres que todas midan lo mismo, añade `sizing fixed`; a cambio, las descripciones largas se recortan.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: la opacidad lleva <code>%</code></p>

Con `opacity 20`, `likec4 validate` falla:

```text
Expecting token of type 'Percent' but found `20`.
```

Se arregla con `opacity 20%`.

</div>

## Las flechas

Estas cuatro propiedades cambian el aspecto de una flecha:

| Propiedad | Qué cambia | Por defecto |
|---|---|---|
| `color` | el color | gris (observado con la 1.61.1) |
| `line` | el trazo: `dashed`, `solid` o `dotted` | `dashed` |
| `head` | la punta del destino | `normal` |
| `tail` | la punta del origen | `none` |

Las puntas pueden ser `normal`, `diamond` (rombo), `crow` (pata de gallo, como en los diagramas de bases de datos), `vee` (en forma de V), `open` (abierta) y `none` (sin punta). Además, `onormal` y `odiamond` son `normal` y `diamond` sin relleno.

Como en las cajas, puedes cambiarlas en tres niveles. Lo que varía es dónde se escriben.

**En el tipo**, directamente, sin bloque `style`:

```likec4
relationship tarea {
  notation 'Tarea de Camunda'
  line dotted
  color camunda
}
```

Todas las flechas de tipo `tarea` salen punteadas y naranjas. La guía solo enseña aquí colores del tema, pero con la 1.61.1 también valen los propios, como `camunda`.

**En una relación concreta**, dentro de un bloque `style`:

```likec4
reservas.servicio-clientes -> pasarela 'Valida la tarjeta' {
  description 'En el código, la pasarela está simulada'
  style {
    line solid
    head diamond
  }
}
```

**En una vista**, con `include … with`:

```likec4
view tareas-en-rojo {
  include *
  include camunda -> reservas with {
    color red
    line solid
  }
}
```

En esta vista, la flecha de Camunda al sistema es roja y continua. En las demás no cambia.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: en un tipo de relación no hay bloque <code>style</code></p>

Si en `relationship tarea` escribes `style { line dotted }`, `likec4 validate` falla:

```text
Expecting token of type '}' but found `style`.
```

Detrás salen más errores en cascada. Se arregla quitando `style` y sus llaves, y dejando `line dotted` suelto.

</div>

## Estilos de una vista: `style`

Ya has visto `style pasarela { … }` dentro de una vista. Detrás de `style` va **a quién** se aplica:

| Se escribe | A quién |
|---|---|
| `style camunda, pasarela` | a esos dos |
| `style *` | a todos |
| `style reservas.*` | a todo lo que hay dentro de `reservas` |
| `style reservas._` | a `reservas` y a sus hijos |
| `style element.kind = externo` | a los de ese tipo |
| `style element.tag = #infra` | a los que llevan ese tag |
| `style element.tag != #infra` | a los que no lo llevan |

Los filtros no se escriben como en el capítulo 06. Allí, con `include`, era `where kind is externo`; en `style` no hay `where`: se pone `element.kind`, un signo `=` (o `!=` para «que no sea») y el tipo. Con los tags es igual, con `element.tag` y la almohadilla. Por ejemplo, para poner en rojo todo lo que lleva `#infra`:

```likec4
view infra-en-rojo {
  include *
  style element.tag = #infra {
    color red
  }
}
```

Sale roja Camunda 8, porque su tipo, `motor`, lleva ese tag.

También es fácil confundir `reservas.*` con el del capítulo 06. En `include` son solo los hijos; en `style`, también los nietos, igual que `reservas.**`. En una vista con las bases de datos, `style reservas.*` las cambiaría también a ellas.

### El orden importa

Los `style` de una vista se aplican de arriba abajo, y si dos cambian lo mismo, gana el último. Sirve para apagar todo y destacar una sola caja:

```likec4
view destacar-camunda {
  include *
  style * {
    color muted
  }
  style camunda {
    color camunda
  }
}
```

`muted` es un color del tema, un gris azulado que no llama la atención. Aquí todo sale apagado menos Camunda 8. No lo confundas con `gray`, el de tu tipo `externo`: es un gris neutro y los dos se parecen mucho.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: lo general, arriba; lo concreto, debajo</p>

Si pones `style camunda` encima de `style *`, Camunda también sale apagada: el segundo le quita el color que le dio el primero. No da ningún error. Se arregla cambiando el orden.

</div>

Entre `style` e `include`, en cambio, el orden da igual: un `style` escrito antes también cambia lo que se incluye después (observado con la 1.61.1). Aun así, se lee mejor debajo.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: en <code>style</code> no valen ni <code>where</code> ni las flechas</p>

Tanto `style * where kind is externo { … }` como `style camunda -> reservas { … }` fallan con la 1.61.1, y el mensaje no ayuda:

```text
Expecting token of type 'undefined`.
```

Lo primero se arregla con `style element.kind = externo { … }`. Lo segundo, con `include camunda -> reservas with { … }`.

</div>

## Reutilizar un estilo en varias vistas

### En todas las vistas de un bloque

Un `style` suelto dentro de `views`, fuera de cualquier vista, vale para todas las de ese bloque:

```likec4
views {
  style element.kind = externo {
    color muted
  }

  view panorama-apagado {
    include *
  }
  view servicios-apagado of reservas {
    include *
  }
}
```

La pasarela sale apagada en las dos. Las vistas de **otro** bloque `views` no cambian. Estos estilos se aplican antes que los de cada vista, así que una vista puede cambiarlos con los suyos.

### En las vistas que elijas

Dale un nombre al estilo en el bloque `global`, fuera de `views`, y úsalo donde quieras con `global style`. Es la misma idea que el `global predicate` del capítulo 06, pero con estilos:

```likec4
global {
  style externos-apagados element.kind = externo {
    color muted
  }
}

views {
  view panorama-global {
    include *
    global style externos-apagados
  }
}
```

Detrás de `style` van dos cosas: primero el nombre, `externos-apagados`, y después a quién se aplica, `element.kind = externo`. Es como escribir ese `style` en la vista, en el mismo sitio: si otro `style` de la vista cambia lo mismo, gana el que esté más abajo.

Si varios estilos van siempre juntos, agrúpalos con `styleGroup`. Dentro del grupo no llevan nombre; lo lleva el grupo:

```likec4
global {
  styleGroup para-negocio {
    style element.kind = externo {
      color muted
    }
    style cliente {
      color green
    }
  }
}

views {
  view panorama-negocio {
    include *
    global style para-negocio
  }
}
```

El grupo se usa igual, con `global style`. Aquí la pasarela sale apagada, y el cliente, verde.

Una vista con `extends` hereda también los estilos (observado con la 1.61.1). En la práctica, `conectados` tendrá la pasarela apagada sin que la toques, porque extiende `servicios`.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: el nombre tiene que existir</p>

Con `global style nada`, `likec4 validate` falla:

```text
Could not resolve reference to GlobalStyleId named 'nada'.
```

Se arregla con el nombre de un `style` o de un `styleGroup` del bloque `global`.

</div>

## La leyenda: `notation`

Con formas y colores distintos, quien mira el diagrama necesita saber qué significa cada uno. Para eso está la **leyenda**, que sale de los textos de `notation` que pusiste en los tipos. En el navegador se abre con el botón «?», abajo a la derecha:

<a class="ampliar" href="/img/cursos/likec4/07-estilos-notaciones-y-markdown/leyenda.png"><img src="/img/cursos/likec4/07-estilos-notaciones-y-markdown/leyenda.png" alt="Vista interior con su leyenda, que explica las cajas worker, bd, servicio y motor con su forma, su color y su texto" width="600" height="253" loading="lazy" /></a>

*La vista «Dentro de Reservas» con su leyenda, después de la práctica. Solo salen los tipos que hay en la vista. Esta imagen se ha sacado con la CLI, que con la 1.61.1 no ha dibujado el icono de Java; en el navegador sí sale.*

Si en una vista cambias el aspecto de una caja, cambia también su texto en la leyenda con otro `notation`:

```likec4
view motor-en-rojo {
  include *
  style camunda {
    notation 'Lo que vamos a migrar'
    color red
  }
}
```

En esta vista, la leyenda dice «Lo que vamos a migrar»; en las demás, «Motor de procesos BPMN». Gana la misma que con los colores: primero la de `with`, después la de `style` y por último la del tipo. Las notaciones no se suman: si dos `style` ponen la suya a la misma caja, queda la última.

La guía avisa de dos cosas: la leyenda es **experimental** y puede cambiar, y las notaciones de las flechas todavía no están terminadas. Por eso «Tarea de Camunda» no sale en ella: la pestaña «Relationships» de la leyenda está desactivada (observado con la 1.61.1).

## Enlaces en las descripciones: `[[…]]`

En el capítulo 03 escribiste la descripción de Clientes en Markdown. Desde ese texto puedes enlazar a otro elemento o a una vista con dobles corchetes:

```likec4
description '''
  Valida la tarjeta con [[pasarela]].
  Mira [[view:tareas|las tareas que encarga Camunda]].
'''
```

En el navegador se lee «Valida la tarjeta con Pasarela de pagos. Mira las tareas que encarga Camunda.», y los dos enlaces se pueden pulsar. Hay cuatro formas:

| Se escribe | Enlaza a | Se lee |
|---|---|---|
| `[[pasarela]]` | el elemento | su título |
| `[[pasarela\|el banco]]` | el elemento | «el banco» |
| `[[view:tareas]]` | la vista | su título |
| `[[view:tareas\|las tareas]]` | la vista | «las tareas» |

Tres reglas:

- **El nombre completo.** Es `[[reservas.servicio-pagos]]`, no `[[servicio-pagos]]`, aunque lo escribas dentro de `reservas`.
- **Comillas triples.** En un texto entre comillas simples, `'Usa [[pasarela]]'`, se queda tal cual, con sus corchetes.
- **En una sola línea.** No partas un enlace en dos.

Vale en cualquier texto que admita Markdown, también en `summary` o en los metadatos. Para escribir unos corchetes dobles que no sean un enlace, ponlos como código, entre acentos graves.

### Dónde se pulsan

Dentro de la caja del diagrama, un enlace es texto normal y no se puede pulsar; con la 1.61.1, `[[pasarela]]` se lee ahí «pasarela», no «Pasarela de pagos». Se pulsa en la **ficha de detalles**, que se abre con el botón «Open details», arriba a la derecha de la caja:

<a class="ampliar" href="/img/cursos/likec4/07-estilos-notaciones-y-markdown/ficha.png"><img src="/img/cursos/likec4/07-estilos-notaciones-y-markdown/ficha.png" alt="Ficha de detalles de Clientes: la descripción lleva dos enlaces, «Pasarela de pagos» y «las tareas que encarga»" width="420" height="390" loading="lazy" /></a>

*La ficha de Clientes después de la práctica, con sus dos enlaces.*

Un enlace a un elemento abre la ficha de ese elemento; con la 1.61.1 sale encima de la que tenías y, al cerrarla, vuelves a la primera. Uno a una vista abre la vista. Si pasas el ratón por encima, sale una vista previa.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: un enlace roto es un aviso, no un error</p>

Con `[[pasarela-de-pagos]]`, que no existe, `likec4 validate` avisa, pero da el modelo por válido:

```text
Element 'pasarela-de-pagos' not found
✓ Valid (5 files, 1 warnings)
```

En el diagrama, el enlace sale atenuado. Si el roto es `[[view:nada]]`, el aviso es `View 'nada' not found`. Como nada falla, repasa los avisos. Se arregla con el nombre completo del elemento o de la vista.

</div>

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

Con la práctica, el aspecto pasa a decir algo. Los workers y las flechas de las tareas llevan el naranja de Camunda: se ve de un vistazo qué depende del motor. La pasarela, que no es parte del sistema, queda apagada en las vistas generales: pasa del gris al gris azulado de `muted`, un cambio pequeño.

</div>

## Práctica

Parte de tu modelo del capítulo 06. Cambias tres archivos: `especificacion.c4`, `reservas.c4` y `vistas.c4`. Hazlo en este orden.

### En `especificacion.c4`

**El tipo `actor`**

- [ ] Ábrele unas llaves a `element actor`.
- [ ] Dentro, pon `notation 'Persona'`.
- [ ] Debajo de `notation`, añade un bloque `style` con la forma `person`.

**El tipo `sistema`**

- [ ] Ábrele unas llaves a `element sistema`.
- [ ] Dentro, pon `notation 'Sistema propio'`.

**El tipo `servicio`**

- [ ] En su `style`, debajo de `color spring`, añade el icono `tech:java`.

**El tipo `bd`**

- [ ] Debajo de su `notation`, añade un bloque `style` con la forma `cylinder`.

**El tipo `worker`**

- [ ] Debajo de su `notation`, añade un bloque `style` con la forma `component`.
- [ ] En ese `style`, debajo de la forma, pon el color `camunda`.

**El tipo de relación `tarea`**

- [ ] Debajo de `line dotted`, pon el color `camunda`. Recuerda que aquí no hay bloque `style`.

### En `reservas.c4`

Los dos cambios van en la `description` de `servicio-clientes`.

- [ ] Cambia la línea de la tarjeta por esta, que enlaza a la pasarela:

  ```likec4
  - Valida su **tarjeta de crédito** con [[pasarela]].
  ```

- [ ] Debajo, añade esta otra, que enlaza a la vista `tareas`:

  ```likec4
  - Trabaja para Camunda: mira [[view:tareas|las tareas que encarga]].
  ```

### En `vistas.c4`

**El estilo compartido**

- [ ] Al principio del archivo, encima de `views`, crea un bloque `global`.
- [ ] Dentro de `global`, declara el estilo `externos-apagados`, que se aplique a los elementos de tipo `externo` y les ponga el color `muted`.
- [ ] En la vista `index`, debajo de los dos `include`, usa ese estilo con `global style`.
- [ ] En la vista `servicios`, debajo de `include *`, úsalo también.

**La vista `compensacion`**

Aquí lo importante es el worker, así que apagas Camunda.

- [ ] Debajo del `include`, añade un `style` que le ponga a `camunda` el color `muted`.

**La vista `bases-de-datos`**

- [ ] Debajo del `include`, que ocupa varias líneas, añade un solo `style` para `reservas.servicio-clientes` y `reservas.servicio-reservas`, separados por una coma. Nómbralos a los dos: `reservas.*` cambiaría también las bases de datos.
- [ ] Dentro de ese `style`, pon la notación `'Microservicio con base de datos'`.
- [ ] Debajo, pon la opacidad al 10 %.
- [ ] Debajo, pon el borde continuo.

### Comprobar y mirar

- [ ] Guarda los tres archivos. Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
- [ ] Desde `arquitectura/`, ejecuta `npx likec4 start` y abre `http://localhost:5173`.
- [ ] Abre «Dentro de Reservas» y pulsa el botón «?» de abajo a la derecha: la leyenda explica cuatro tipos.
- [ ] Abre «Las bases de datos» y mira su leyenda (si no se ve, pulsa otra vez «?»): los servicios salen como «Microservicio con base de datos».
- [ ] Abre «Los servicios con relaciones»: la pasarela sale en gris azulado, el de `muted`, aunque no has tocado esa vista.
- [ ] En esa vista, pulsa «Open details», el botón de arriba a la derecha de la caja Clientes: se abre su ficha.
- [ ] En la ficha, pulsa «Pasarela de pagos»: se abre encima la ficha de la pasarela.
- [ ] Cierra la ficha de la pasarela con la «X»: vuelves a la de Clientes.
- [ ] Pulsa «las tareas que encarga»: se abre la vista «Qué encarga Camunda».

<details class="aviso ejemplo">
<summary>Solución</summary>

Cambian tres archivos. Los dos de `servicios/` se quedan como estaban.

`arquitectura/especificacion.c4`:

```likec4
specification {
  // colores propios
  color spring #6DB33F
  color camunda #FC5D0D

  // tipos del capítulo 01
  element actor {
    notation 'Persona'
    style {
      shape person
    }
  }
  element sistema {
    notation 'Sistema propio'
  }

  // tipos del capítulo 02
  element servicio {
    technology 'Spring Boot'
    notation 'Microservicio'
    style {
      color spring
      icon tech:java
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
    style {
      shape cylinder
    }
  }

  // tipo del capítulo 03
  element worker {
    notation 'Worker de Zeebe'
    style {
      shape component
      color camunda
    }
  }

  // tipos de relación
  relationship llamada {
    technology 'REST'
    notation 'Llamada síncrona'
  }
  relationship tarea {
    notation 'Tarea de Camunda'
    line dotted
    color camunda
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
        - Valida su **tarjeta de crédito** con [[pasarela]].
        - Trabaja para Camunda: mira [[view:tareas|las tareas que encarga]].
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
global {
  style externos-apagados element.kind = externo {
    color muted
  }
}

views {
  view index {
    title 'Panorama del sistema'
    include *
    include camunda with {
      navigateTo tareas
    }
    global style externos-apagados
  }

  view servicios of reservas {
    title 'Los microservicios'
    include *
    global style externos-apagados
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
    style camunda {
      color muted
    }
  }

  view bases-de-datos {
    title 'Las bases de datos'
    include
      reservas.servicio-clientes,
      reservas.servicio-reservas,
      reservas.** where kind is bd
    style reservas.servicio-clientes, reservas.servicio-reservas {
      notation 'Microservicio con base de datos'
      opacity 10%
      border solid
    }
  }
}
```

<a class="ampliar" href="/img/cursos/likec4/comunes/07-conectados.png"><img src="/img/cursos/likec4/comunes/07-conectados.png" alt="Vista conectados: Cliente con silueta de persona, los servicios verdes con el icono de Java, las flechas de Camunda 8 naranjas y punteadas, y la Pasarela de pagos en gris azulado" width="600" height="341" loading="lazy" /></a>

*La vista `conectados`: la silueta del cliente, el icono de Java y el naranja de las tareas vienen de los tipos; el gris azulado de la pasarela, del estilo que hereda de `servicios`.*

<a class="ampliar" href="/img/cursos/likec4/07-estilos-notaciones-y-markdown/bases-de-datos.png"><img src="/img/cursos/likec4/07-estilos-notaciones-y-markdown/bases-de-datos.png" alt="Vista bases-de-datos: las cajas Clientes y Reservas, con borde continuo y fondo casi transparente, y dentro de cada una su base de datos en forma de cilindro" width="220" height="307" loading="lazy" /></a>

*La vista `bases-de-datos`: los dos servicios, con el borde continuo y la opacidad al 10 %; dentro, cada base de datos con su cilindro.*

</details>

## Repaso

<details class="aviso pregunta">
<summary>El tipo <code>externo</code> es gris, el elemento <code>pasarela</code> tiene <code>color amber</code> y una vista dice <code>style pasarela { color green }</code>. ¿De qué color sale?</summary>

Verde en esa vista y ámbar en las demás. Solo un `with` ganaría al `style` de la vista.

</details>

<details class="aviso pregunta">
<summary>Escribes <code>style camunda { color red }</code> y debajo <code>style * { color muted }</code>. ¿Por qué Camunda sale apagada?</summary>

Porque los `style` se aplican en orden y `*` también la incluye. Lo general va arriba, y lo concreto, debajo.

</details>

<details class="aviso pregunta">
<summary>Pones <code>border solid</code> a Pagos en la vista <code>servicios</code> y no se nota. ¿Por qué?</summary>

Porque `border` y `opacity` solo se notan en las cajas que se dibujan con otras dentro, y en esa vista Pagos no tiene ninguna.

</details>

<details class="aviso pregunta">
<summary>Quieres el mismo estilo en tres vistas de un bloque <code>views</code> que tiene siete. ¿Qué usas?</summary>

Un `style` con nombre en `global`, y `global style` en cada una de las tres. Un `style` suelto en `views` cambiaría las siete.

</details>

<details class="aviso pregunta">
<summary>¿Cómo cambias el color de una flecha en una sola vista?</summary>

Con `include camunda -> reservas with { color red }`. `style` solo sirve para elementos.

</details>

<details class="aviso pregunta">
<summary>En una descripción de <code>servicio-clientes</code> escribes <code>[[servicio-pagos]]</code>. ¿Qué pasa?</summary>

El enlace está roto: falta el nombre completo, `[[reservas.servicio-pagos]]`. `likec4 validate` da un aviso, pero el modelo sigue siendo válido.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="387" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `[[a.b]]` · `[[view:v]]` | Enlaces en Markdown |
| `shape cylinder` | Forma de la caja |
| `icon tech:java` | Icono |
| `npx likec4 list-icons` | Lista los iconos |
| `border solid` · `opacity 10%` | Borde · fondo |
| `notation 'Texto'` | Texto de la leyenda |
| `style a { … }` | Estilo en esta vista |
| `element.kind = <tipo>` | Filtro para style |
| `global style <g>` | Estilo compartido |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Estilos](https://likec4.dev/dsl/styling/)
- [Estilos en las vistas](https://likec4.dev/dsl/views/styles/)
- [Notaciones de las vistas](https://likec4.dev/dsl/views/notations/)
- [Enlaces a elementos y vistas](https://likec4.dev/dsl/markdown-links/)
- [CLI de LikeC4](https://likec4.dev/tooling/cli/) (`list-icons`)

</details>
