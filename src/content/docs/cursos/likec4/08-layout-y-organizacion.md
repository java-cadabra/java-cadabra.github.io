---
title: "Layout y organización"
description: "Cómo se coloca un diagrama de LikeC4 y cómo se ordenan las vistas: dirección y distancias con autoLayout, flechas en ángulo recto, niveles con rank, grupos, colocación a mano, los modos Diagram y Graph, carpetas y orden."
sidebar: {"order": 8, "label": "08 · Layout y organización", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Elegir hacia dónde se lee un diagrama y cuánto se separan sus cajas, con `autoLayout`.
- Dibujar las flechas en ángulo recto y decidir qué cajas van en el mismo nivel.
- Rodear varias cajas con un grupo, sin tocar el modelo.
- Colocar una caja a mano y saber qué pasa cuando la vista cambia después.
- Ordenar las vistas y repartirlas en carpetas.

</div>

## Quién coloca las cajas

Hasta ahora no has dicho dónde va cada caja, y aun así todas salen en su sitio. Lo hace LikeC4 con el **layout automático**, que calcula las posiciones con un programa llamado Graphviz.

<div class="aviso info">
<p class="aviso-titulo">Qué es el layout</p>

Es la colocación: dónde va cada caja y por dónde pasa cada flecha. Ya lo conoces de Vaadin: en un `HorizontalLayout` añades componentes y él los pone en fila, sin que escribas coordenadas.

</div>

<div class="aviso info">
<p class="aviso-titulo">Qué es Graphviz</p>

Es un programa libre que recibe una lista de cajas y flechas y calcula dónde va cada una. Es el mismo que usa PlantUML para sus diagramas de clases. Para seguir este tutorial no tienes que instalarlo.

</div>

Tú no das posiciones: das **reglas**, y el layout automático las tiene en cuenta. Los ejemplos del capítulo funcionan con tu modelo del capítulo 07. Son vistas para añadir en `vistas.c4`, dentro del bloque `views`; si las pruebas, bórralas antes de la práctica.

## Dirección y distancias: `autoLayout`

Si no dices nada, los diagramas se leen de arriba abajo. Con `autoLayout` cambias la dirección:

```likec4
view tareas-en-horizontal {
  include camunda -[tarea]-> reservas.*
  autoLayout LeftRight
}
```

<a class="ampliar" href="/img/cursos/likec4/08-layout-y-organizacion/tareas.png"><img src="/img/cursos/likec4/08-layout-y-organizacion/tareas.png" alt="Vista tareas de izquierda a derecha: Camunda 8 a la izquierda y, en una columna a la derecha, Clientes, Pagos y Reservas" width="420" height="341" loading="lazy" /></a>

*Camunda 8 queda a la izquierda, y los tres servicios que reciben sus tareas, a la derecha. Es la vista `tareas` después de la práctica, con esa misma regla.*

Hay cuatro direcciones:

| Dirección | Se lee |
|---|---|
| `TopBottom` | de arriba abajo (la predeterminada) |
| `BottomTop` | de abajo arriba |
| `LeftRight` | de izquierda a derecha |
| `RightLeft` | de derecha a izquierda |

Detrás de la dirección puedes poner dos números, los dos opcionales:

```likec4
view tareas-separadas {
  include camunda -[tarea]-> reservas.*
  autoLayout LeftRight 300 40
}
```

- **El primero, `300`**, es la distancia en el sentido de la lectura. Aquí, entre Camunda 8 y la columna de los servicios.
- **El segundo, `40`**, es la distancia en el otro sentido. Aquí, entre Clientes, Pagos y Reservas, que están en la misma columna.

Respecto a la vista anterior, Camunda 8 se aleja de los servicios y los servicios se juntan entre sí.

`autoLayout` es una regla, como `include` o `style`: va debajo de las propiedades. Si escribes dos en la misma vista, manda la última (observado con la 1.61.1).

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: la dirección es una de esas cuatro</p>

Con `autoLayout Horizontal`, `likec4 validate` falla y lista las que valen:

```text
Expecting: one of these possible Token sequences:
  1. [TopBottom]
  2. [LeftRight]
  3. [BottomTop]
  4. [RightLeft]
...
```

Se arregla con `autoLayout LeftRight`. Las distancias van sin unidad: `autoLayout LeftRight 120px` también falla; es `autoLayout LeftRight 120`.

</div>

## Flechas curvas o en ángulo recto: `routing`

Las flechas salen curvas. Con `routing ortho` se dibujan con tramos horizontales y verticales:

```likec4
view tareas-en-angulo {
  title 'Tareas, en ángulo recto'
  routing ortho
  include camunda -[tarea]-> reservas.*
}
```

Solo hay dos valores: `spline`, el predeterminado, para las curvas, y `ortho`, para los ángulos rectos.

También puedes ponerlo al final de `autoLayout`, con los números o sin ellos (sin ellos, observado con la 1.61.1):

```likec4
view tareas-en-una-linea {
  include camunda -[tarea]-> reservas.*
  autoLayout LeftRight ortho
}
```

Si lo pones en los dos sitios, gana la propiedad `routing`. Con `routing ortho` arriba y `autoLayout LeftRight spline` abajo, las flechas van en ángulo recto. El modelo es válido, pero sale un aviso:

```text
The view "routing" property overrides this autoLayout routing value.
```

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: <code>routing</code> va arriba y <code>autoLayout</code>, abajo</p>

`routing` es una propiedad de la vista, como `title`. Si lo escribes debajo de `include *`, `likec4 validate` falla:

```text
Expecting token of type '}' but found `routing`.
```

Se arregla subiéndolo por encima del primer `include`.

</div>

Los ángulos rectos no arreglan un diagrama lleno. La guía avisa de que una flecha puede cruzar el recuadro de un grupo con el que no tiene nada que ver, y de que varias pueden quedar casi pegadas. Su consejo es mostrar menos relaciones: separar más las cajas no garantiza que se separen las flechas.

## Qué cajas van al mismo nivel: `rank`

### Qué es un nivel

Con la dirección de siempre, de arriba abajo, el layout automático reparte las cajas en filas siguiendo las flechas: normalmente, el origen va en una fila y el destino en otra más abajo. Cada fila es un **nivel**. Tu vista `index` tiene tres:

| Nivel | Cajas de `index` |
|:-:|---|
| 1 | Cliente |
| 2 | Sistema de reservas de viaje |
| 3 | Camunda 8 y Pasarela de pagos |

Con `autoLayout LeftRight`, los niveles son columnas en vez de filas. En la imagen de `tareas` hay dos: Camunda 8 en la primera y los tres servicios en la segunda.

Ahora los dos números de `autoLayout` se dicen más fácil: el primero es la distancia entre niveles, y el segundo, la distancia entre las cajas de un mismo nivel.

### Poner dos cajas en el mismo nivel

El nivel sale de las flechas, pero puedes cambiarlo con una regla `rank`. Con el valor `same`, las cajas que nombres comparten nivel:

```likec4
view cliente-junto-a-camunda {
  include *
  rank same { cliente, camunda }
}
```

Camunda 8 sube del nivel 3 al 1, al lado de Cliente. La pasarela se queda sola en el 3.

### Llevar una caja al principio o al final

Hay otros cuatro valores. Según la guía, hacen esto:

| Valor | A qué nivel va | ¿Admite otras cajas en él? |
|---|---|:-:|
| `min` | el primero | ✅ |
| `source` | el primero | — |
| `max` | el último | ✅ |
| `sink` | el último | — |

Sirven cuando las flechas solas no cuentan bien la historia. En `conectados`, tu vista «Los servicios con relaciones», Cliente y Camunda 8 comparten el primer nivel, como si los dos empezaran el proceso:

<a class="ampliar" href="/img/cursos/likec4/comunes/07-conectados.png"><img src="/img/cursos/likec4/comunes/07-conectados.png" alt="Vista conectados antes de la práctica: Camunda 8 y Cliente arriba, en la misma fila; debajo, Clientes, Pagos y Reservas; y abajo, la Pasarela de pagos" width="480" height="273" loading="lazy" /></a>

*La vista `conectados` del capítulo 07: Camunda 8 y Cliente, en la misma fila.*

Quien empieza es el cliente. Con `source` lo dejas solo arriba:

```likec4
view empieza-el-cliente extends conectados {
  rank source { cliente }
}
```

Camunda 8 baja, y el diagrama se lee desde el cliente. En la práctica harás lo mismo en `conectados`, fijarás la pasarela al final con `sink` (ya está ahí, pero así queda escrito) y pondrás las flechas en ángulo recto:

<a class="ampliar" href="/img/cursos/likec4/08-layout-y-organizacion/conectados.png"><img src="/img/cursos/likec4/08-layout-y-organizacion/conectados.png" alt="Vista conectados después de la práctica: Cliente solo arriba, debajo Reservas, a la derecha Camunda 8, más abajo Clientes y Pagos, y la Pasarela de pagos sola al final; las flechas van en ángulo recto" width="420" height="481" loading="lazy" /></a>

*La misma vista después de la práctica: empieza en Cliente y termina en la Pasarela de pagos.*

Aquí hacen falta las dos cosas, `rank` y `routing ortho`: solo con `rank`, las flechas siguen curvas y unas etiquetas tapan a otras (observado con la 1.61.1).

La guía aconseja usar `rank` **con moderación**, para fijar las pocas cajas importantes. Comprueba siempre el resultado: en `index`, con la 1.61.1, `rank sink { pasarela }` no deja sola a la pasarela, porque Camunda 8 sigue a su lado en el último nivel.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: las cajas de <code>rank same</code> tienen que ser hermanas</p>

Con `rank same { cliente, reservas.servicio-pagos }`, `likec4 validate` falla:

```text
All targets must have the same parent rank same
```

Pagos está dentro de `reservas`, y Cliente no está dentro de nada. La guía no avisa de esto. Se arregla nombrando cajas con el mismo padre, como dos servicios de `reservas`, o cajas de nivel superior, como `cliente` y `camunda`. Con los otros cuatro valores no sale este error, pero las cajas pueden no acabar en el nivel que pides (observado con la 1.61.1).

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: las comas y los nombres</p>

Sin la coma, `rank same { cliente camunda }` da el primer mensaje. Con un nombre que no existe, `rank same { clientes, camunda }` da el segundo:

```text
Expecting token of type '}' but found `camunda`.
Could not resolve reference to Referenceable named 'clientes'.
```

Se arregla con la coma y con el nombre correcto, `cliente`. La guía dice que un nombre inexistente se ignora, pero en la 1.61.1 es un error.

</div>

## Rodear varias cajas: `group`

Un **grupo** dibuja un recuadro alrededor de las cajas que tú digas. El título es opcional:

```likec4
view quien-ve-el-cliente {
  group 'Lo que ve el cliente' {
    include cliente, reservas
  }
  include *
}
```

Cliente y Sistema de reservas de viaje salen dentro del recuadro; Camunda 8 y la pasarela, fuera.

El grupo **solo existe en esa vista**. En el modelo no hay nada nuevo: `cliente` sigue en el nivel superior, sin padre. Esa es la diferencia con un contenedor como `reservas`, que sí es un elemento del modelo.

### El aspecto de un grupo

Dentro del grupo, antes de su `include`, puedes poner `color`, `opacity` y `border`, que ya conoces del capítulo 07:

```likec4
view lo-de-fuera {
  group 'Lo de fuera' {
    color red
    opacity 20%
    border solid
    include camunda, pasarela
  }
  include *
}
```

Si no pones nada, el grupo sale con el borde discontinuo y el fondo algo transparente (observado con la 1.61.1).

En la práctica harás uno parecido, en el que solo cambias el color:

<a class="ampliar" href="/img/cursos/likec4/08-layout-y-organizacion/mapa.png"><img src="/img/cursos/likec4/08-layout-y-organizacion/mapa.png" alt="Vista mapa: Cliente encima de Sistema de reservas de viaje y, a la derecha, un recuadro ámbar titulado «No lo programamos nosotros» con Camunda 8 y Pasarela de pagos" width="460" height="330" loading="lazy" /></a>

*La vista `mapa` de la práctica, con `autoLayout LeftRight`. El grupo separa tu sistema de lo que no programas tú. Cliente y el sistema quedan en la misma columna: es lo que decide el layout automático de la 1.61.1.*

### Grupos dentro de grupos

Un grupo puede contener otros:

```likec4
view fuera-por-partes {
  group 'Lo de fuera' {
    group 'Procesos' {
      include camunda
    }
    group 'Cobros' {
      include pasarela
    }
  }
  include *
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: el grupo, antes que <code>include *</code></p>

Cada caja se queda en el primer sitio que la incluye. Si `include *` va encima del grupo, las cajas ya están fuera y el grupo sale **vacío**. No hay error ni aviso (observado con la 1.61.1). Se arregla subiendo el grupo.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: si el padre está en la vista, la caja se va con él</p>

Una caja solo entra en el grupo si ninguno de sus padres está en la vista. Aquí, Vuelos no entra:

```likec4
view grupo-vacio {
  group 'Viaje' {
    include reservas.servicio-vuelos
  }
  include reservas
}
```

Vuelos se dibuja dentro de `reservas`, su padre, y el grupo «Viaje» queda vacío. Tampoco hay aviso. Un consejo: agrupa cajas de nivel superior, como `camunda` y `pasarela`, que no tienen padre.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: dentro de un grupo no cabe <code>style</code></p>

Si dentro del grupo escribes `style camunda { color red }`, `likec4 validate` falla. El primer error es este:

```text
Expecting token of type '}' but found `style`.
```

Se arregla sacando el `style` del grupo y poniéndolo debajo, en la vista.

</div>

## Colocar las cajas a mano

Cuando ninguna regla te da lo que quieres, puedes mover las cajas tú. Es el **layout manual**. La guía dice que se admite en la extensión de VS Code, «con funcionalidad limitada». Con la 1.61.1 también funciona en el navegador, con `likec4 start`, y estos pasos son los observados ahí:

1. Pulsa «Edit», el botón del candado de la barra de arriba.
2. Arrastra una caja. Se guarda solo: no hay botón de guardar.
3. Pulsa el candado abierto, en el mismo sitio, para volver a solo lectura.

Las posiciones no se escriben en tu archivo `.c4`. Van a un archivo aparte con el nombre de la vista, en la carpeta `.likec4` del proyecto. Para la vista `mapa`:

```text
arquitectura/
├── .likec4/
│   └── mapa.likec4.snap       las posiciones que has puesto a mano
├── especificacion.c4
├── reservas.c4
├── servicios/
└── vistas.c4
```

Mientras exista ese archivo, la vista usa tus posiciones. Si lo borras, vuelve el layout automático.

### Cuando la vista cambia después

Tus posiciones valen para las cajas y flechas que había al guardarlas. Si después añades o quitas alguna, ya no encajan con la vista: es la **desviación del layout** (*layout drift*, en los mensajes). Mientras dura, el navegador sigue dibujando lo guardado, con un triángulo naranja en la barra de arriba (observado con la 1.61.1).

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: la desviación hace fallar <code>likec4 validate</code></p>

Colocas `mapa` a mano y, días después, le añades `exclude cliente`. El código está bien, pero la validación falla:

```text
Layout drift detected on view 'mapa' at …/arquitectura/vistas.c4
```

Mover otra vez las cajas no lo arregla. Hay dos formas de hacerlo (observado con la 1.61.1):

- **Conservar lo manual:** en el navegador, pulsa el triángulo naranja y después «Sync with latest». El archivo se actualiza con las cajas de ahora; revisa cómo han quedado.
- **Volver al layout automático:** borra `mapa.likec4.snap`.

Con `likec4 validate --no-layout` te saltas esta comprobación, pero la desviación sigue ahí.

</div>

Cambiar solo las flechas, de `spline` a `ortho` o al revés, no la provoca: conserva tus posiciones.

Un consejo, que no es de la guía: usa primero la dirección, los niveles y los grupos, y deja lo manual para el final. Las reglas siguen valiendo cuando añades una caja; las posiciones a mano, no.

## Dos formas de verla: Diagram y Graph

En la barra de arriba del navegador hay un conmutador con dos modos:

- **Diagram** es el de siempre.
- **Graph** convierte las cajas en círculos pequeños unidos por líneas. Se recolocan solos y puedes arrastrarlos.

Graph solo dibuja las cajas que no tienen otras dentro. Los contenedores, los grupos y las flechas que van directamente a ellos desaparecen. En `mapa` verías cuatro círculos, sin el recuadro del grupo.

El modo cambia lo que ves en el navegador, no el código. Con la 1.61.1, en Graph no se puede pulsar «Edit», y mientras editas no se puede pasar a Graph.

## Ordenar las vistas

Con la práctica tendrás ocho vistas. Salen todas en el menú que se abre al pulsar el título de la vista, en la barra de arriba:

<a class="ampliar" href="/img/cursos/likec4/08-layout-y-organizacion/carpetas.png"><img src="/img/cursos/likec4/08-layout-y-organizacion/carpetas.png" alt="Menú de vistas: las carpetas Camunda y Servicios, y debajo Panorama del sistema, Mapa del sistema y Las bases de datos; la carpeta Servicios está abierta y muestra sus tres vistas" width="480" height="259" loading="lazy" /></a>

*El menú después de la práctica: dos carpetas y tres vistas sueltas. A la derecha, lo que hay en la carpeta Servicios.*

### Una carpeta en el título

Para meter una vista en una carpeta, escribe la carpeta delante del título, con una barra:

```likec4
view pagos-y-camunda {
  title 'Equipo de pagos / Pagos y Camunda'
  include camunda, reservas.servicio-pagos
}
```

La vista se llama «Pagos y Camunda» y está en la carpeta «Equipo de pagos». No hay que crear la carpeta en ningún sitio. Con más barras haces subcarpetas: `'Equipo de pagos / Revisión / Pagos y Camunda'`.

Si el título lleva una barra que no es de carpeta, escápala con una barra invertida:

```likec4
view vuelos-y-hoteles {
  title 'Vuelos \/ Hoteles'
  include reservas.servicio-vuelos, reservas.servicio-hoteles
}
```

Se lee «Vuelos / Hoteles», sin ninguna carpeta.

La carpeta cambia el título, no el nombre de la vista. Si `tareas` pasa a una carpeta, `navigateTo tareas` y `[[view:tareas]]` siguen funcionando.

### El orden dentro de la carpeta: `order`

Con `order` y un número decides el puesto de cada vista:

```likec4
view resumen-de-pagos {
  title 'Equipo de pagos / Resumen'
  order 1
  include reservas.servicio-pagos
}
```

- **El número cuenta dentro de su carpeta.** Puede haber un `order 1` en cada una.
- **Las vistas con `order` van primero**, de menor a mayor. Las demás van detrás, en el orden en que están escritas.
- **Las carpetas van por orden alfabético**, y `order` no las cambia. Por eso Camunda sale antes que Servicios.

`order` se nota en el menú. La portada del navegador, la de las tarjetas, no lo usa: ordena por nombre (observado con la 1.61.1).

<div class="aviso ojo">
<p class="aviso-titulo">Ojo: <code>order</code> es un número entero y va arriba</p>

`order` es otra propiedad, como `title` y `routing`. Debajo de `include *` da el primer mensaje. Con `order 1.5` sale el segundo, junto a otro error:

```text
Expecting token of type '}' but found `order`.
View order must be a non-negative safe integer
```

Se arregla subiéndolo por encima de `include` y con un entero: 0, 1, 2… Los negativos tampoco valen.

</div>

### Una carpeta para todo un bloque

Si varias vistas van a la misma carpeta, pon el nombre en el bloque `views` y no lo repitas en cada título. Este ejemplo es un bloque entero, así que va fuera del que ya tienes:

```likec4
views 'Equipo de pagos' {
  view cobros {
    title 'Los cobros'
    include reservas.servicio-pagos, pasarela
  }
  view quien-encarga-pagos {
    title 'Detalle / Quién encarga los pagos'
    include camunda -> reservas.servicio-pagos
  }
}
```

«Los cobros» queda en «Equipo de pagos». La segunda, en la subcarpeta «Detalle» de esa misma carpeta.

En un archivo puede haber varios bloques `views`, unos con carpeta y otros sin ella. Recuerda lo del capítulo 07: un `style` suelto en un bloque `views` no llega a las vistas de otro.

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

La práctica reparte tus vistas por la pregunta que responden. En «Servicios» va cómo es el sistema por dentro; en «Camunda», lo que hace el motor. Fuera quedan las dos vistas generales, las primeras que abriría alguien nuevo, y la de las bases de datos.

</div>

## Práctica

Parte de tu modelo del capítulo 07. Solo tocas `arquitectura/vistas.c4`. Si has probado los ejemplos del capítulo, bórralos antes.

### Las vistas generales

**La vista `index`**

- [ ] Debajo de su título, pon `order 1`.

**La vista `mapa`**

- [ ] Debajo de la vista `index`, dentro de `views`, crea la vista `mapa`.
- [ ] Dentro de `mapa`, pon el título `'Mapa del sistema'`.
- [ ] Debajo del título, pon `order 2`.
- [ ] Debajo, crea un grupo titulado `'No lo programamos nosotros'`.
- [ ] Dentro del grupo, pon el color `amber`.
- [ ] Debajo del color, todavía dentro del grupo, incluye `camunda` y `pasarela` con un solo `include`.
- [ ] Debajo del grupo, ya fuera de sus llaves, añade `include *`.
- [ ] Debajo de `include *`, haz que la vista se lea de izquierda a derecha.

### La carpeta «Servicios»

Aquí la carpeta va en el título de cada vista.

**La vista `servicios`**

- [ ] Cambia su título por `'Servicios / Los microservicios'`.
- [ ] Debajo del título, pon `order 1`.

**La vista `interior`**

- [ ] Cambia su título por `'Servicios / Dentro de Reservas'`.
- [ ] Debajo del título, pon `order 3`.

**La vista `conectados`**

- [ ] Cambia su título por `'Servicios / Los servicios con relaciones'`.
- [ ] Debajo del título, pon `order 2`.
- [ ] Debajo de `order`, haz que las flechas vayan en ángulo recto con la propiedad `routing`.
- [ ] Debajo del `exclude`, deja a `cliente` solo en el primer nivel.
- [ ] Debajo, deja a `pasarela` sola en el último nivel.

### La carpeta «Camunda»

Aquí la carpeta la pone el bloque, así que los títulos no cambian.

- [ ] Al final del archivo, debajo de la llave que cierra `views`, crea otro bloque `views` con la carpeta `'Camunda'`.
- [ ] Mueve a ese bloque la vista `tareas` entera: córtala del primero y pégala en el nuevo.
- [ ] Mueve también la vista `compensacion` entera, debajo de `tareas`.
- [ ] En `tareas`, debajo del `include`, haz que la vista se lea de izquierda a derecha.
- [ ] Guarda el archivo.

### Mirar el resultado

- [ ] Desde `arquitectura/`, ejecuta `npx likec4 start` y abre `http://localhost:5173`.
- [ ] Abre «Mapa del sistema»: Camunda 8 y la pasarela están dentro del grupo. Si el grupo sale vacío, has puesto `include *` encima.
- [ ] Pulsa el título «Mapa del sistema», en la barra de arriba: se abre el menú, con las carpetas Camunda y Servicios.
- [ ] En el menú, pulsa la carpeta «Servicios»: sus tres vistas salen en el orden que has puesto.
- [ ] Pulsa «Los servicios con relaciones»: Cliente está solo arriba; la pasarela, sola abajo; y las flechas van en ángulo recto.

### Colocar a mano y deshacerlo

- [ ] Vuelve a «Mapa del sistema» desde el menú.
- [ ] Pulsa «Edit», en la barra de arriba.
- [ ] Arrastra la caja Cliente a otro sitio.
- [ ] Pulsa el candado abierto de la barra de arriba para volver a solo lectura.
- [ ] Abre otra terminal en `arquitectura/` y mira el archivo que ha aparecido, `mapa.likec4.snap`:

  ```bash
  ls .likec4
  ```

- [ ] Bórralo. Si lo dejas, tendrás una desviación del layout en cuanto añadas o quites una caja o una flecha de `mapa`:

  ```bash
  rm .likec4/mapa.likec4.snap
  ```

- [ ] Mira otra vez «Mapa del sistema» en el navegador: Cliente ha vuelto a su sitio.

### Corregir

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Solo cambia `arquitectura/vistas.c4`. Los otros cuatro archivos se quedan como en el capítulo 07.

```likec4
global {
  style externos-apagados element.kind = externo {
    color muted
  }
}

views {
  view index {
    title 'Panorama del sistema'
    order 1
    include *
    include camunda with {
      navigateTo tareas
    }
    global style externos-apagados
  }

  view mapa {
    title 'Mapa del sistema'
    order 2
    group 'No lo programamos nosotros' {
      color amber
      include camunda, pasarela
    }
    include *
    autoLayout LeftRight
  }

  view servicios of reservas {
    title 'Servicios / Los microservicios'
    order 1
    include *
    global style externos-apagados
  }

  view interior of reservas.servicio-reservas {
    title 'Servicios / Dentro de Reservas'
    order 3
    include *
  }

  view conectados extends servicios {
    title 'Servicios / Los servicios con relaciones'
    order 2
    routing ortho
    exclude servicio-vuelos, servicio-hoteles, servicio-alquiler-coches
    rank source { cliente }
    rank sink { pasarela }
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

views 'Camunda' {
  view tareas {
    title 'Qué encarga Camunda'
    include camunda -[tarea]-> reservas.*
    autoLayout LeftRight
  }

  view compensacion {
    title 'La compensación'
    include camunda -> reservas.** where tag is #compensacion
    style camunda {
      color muted
    }
  }
}
```

Las imágenes del resultado están en la explicación: `tareas` en «Dirección y distancias», `conectados` en «Qué cajas van al mismo nivel», `mapa` en «Rodear varias cajas» y el menú con las carpetas en «Ordenar las vistas».

</details>

## Repaso

<details class="aviso pregunta">
<summary>En <code>autoLayout LeftRight 200 50</code>, ¿qué separa cada número?</summary>

El 200, los niveles, que aquí son columnas. El 50, las cajas de un mismo nivel.

</details>

<details class="aviso pregunta">
<summary>Una vista tiene <code>routing ortho</code> arriba y <code>autoLayout LeftRight spline</code> abajo. ¿Cómo salen las flechas?</summary>

En ángulo recto: gana la propiedad `routing`. El modelo es válido, pero `likec4 validate` avisa.

</details>

<details class="aviso pregunta">
<summary>¿Por qué falla <code>rank same { camunda, reservas.servicio-pagos }</code>?</summary>

Porque no tienen el mismo padre: `servicio-pagos` está dentro de `reservas`, y `camunda`, en el nivel superior.

</details>

<details class="aviso pregunta">
<summary>Has creado un grupo con <code>camunda</code> y sale vacío, sin ningún error. ¿Dónde miras primero?</summary>

En el orden. Si hay un `include *` encima del grupo, `camunda` ya se ha quedado fuera. El grupo va antes.

</details>

<details class="aviso pregunta">
<summary>Colocaste <code>mapa</code> a mano y hoy le has añadido una caja. <code>likec4 validate</code> falla. ¿Qué ha pasado y cómo lo arreglas?</summary>

Hay una desviación del layout: las posiciones guardadas no cuentan con la caja nueva. En el navegador, pulsa el triángulo naranja y «Sync with latest», o borra `.likec4/mapa.likec4.snap` para volver al layout automático. Mover las cajas otra vez no basta.

</details>

<details class="aviso pregunta">
<summary>Quieres que la carpeta «Servicios» salga antes que «Camunda». ¿Te sirve <code>order</code>?</summary>

No. `order` ordena las vistas dentro de su carpeta; las carpetas van siempre por orden alfabético. Tendrías que cambiarles el nombre.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `autoLayout LeftRight` | De izquierda a derecha |
| `routing ortho` | Flechas en ángulo recto |
| `rank same { a, b }` | Mismo nivel |
| `rank source` · `rank sink` | Primer nivel · último |
| `group 'T' { include a }` | Recuadro con título |
| `title 'Carpeta / Título'` | Vista en una carpeta |
| `views 'Carpeta' { … }` | Carpeta del bloque |
| `order 1` | Puesto en la carpeta |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Layout](https://likec4.dev/dsl/views/layout/)
- [Organización de las vistas](https://likec4.dev/dsl/views/organize/)
- [Predicados de las vistas](https://likec4.dev/dsl/views/predicates/) («Grupos»)
- [Configuración del proyecto](https://likec4.dev/config/) («Layouts manuales»)
- [Validar tu modelo en CI](https://likec4.dev/guides/validate-your-model/) (la desviación del layout)

</details>
