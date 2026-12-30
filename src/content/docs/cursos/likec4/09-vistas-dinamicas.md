---
title: "Vistas dinámicas"
description: "Cómo se cuenta un recorrido paso a paso en LikeC4: pasos, cadenas y respuestas, pasos a la vez y caminos alternativos, notas, saltos a otro recorrido y la variante de secuencia con el orden de sus actores."
sidebar: {"order": 9, "label": "09 · Vistas dinámicas", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Contar un caso concreto paso a paso, con sus respuestas.
- Decir qué pasos van a la vez y qué caminos se excluyen.
- Añadir notas a un paso y saltar de un recorrido a otro.
- Ver el mismo recorrido como diagrama o como secuencia.
- Decidir en qué orden salen las columnas de una secuencia.

</div>

## Qué cuenta una vista dinámica

Las vistas que tienes dicen **qué hay** y **quién habla con quién**. Ninguna dice en qué orden pasan las cosas. En `conectados` ves que Camunda 8 encarga tareas a Clientes y a Pagos, pero no que primero se valida al cliente y después se cobra.

Una **vista dinámica** cuenta un caso concreto, paso a paso: «un cliente reserva un viaje», «el pago falla y se cancela el coche». Se escribe con `dynamic view` y, en vez de `include`, lleva **pasos**:

```likec4
dynamic view empezar {
  title 'Empezar una reserva'
  cliente -> reservas.servicio-reservas 'Rellena el formulario'
  reservas.servicio-reservas -> camunda 'Arranca el proceso'
}
```

Cada paso es una flecha con su número: el 1, el 2… El orden es el del código. Las cajas no hay que incluirlas: salen las que aparecen en algún paso.

<div class="aviso info">
<p class="aviso-titulo">Las relaciones del modelo y los pasos son cosas distintas</p>

Una relación del modelo dice que dos piezas se hablan, siempre y en todas las vistas. Un paso solo existe en su vista. Por eso puedes escribir un paso entre dos piezas que no tienen ninguna relación en el modelo: no da error, y el modelo no cambia. Es la diferencia entre la firma de un método en Java y una traza de ejecución concreta.

</div>

Los ejemplos del capítulo funcionan con tu modelo del capítulo 08. Son vistas para añadir en `vistas.c4`, dentro de un bloque `views`; si las pruebas, bórralas antes de la práctica.

<div class="aviso ojo">
<p class="aviso-titulo">Una vista dinámica no admite <code>exclude</code></p>

Si lo escribes, `likec4 validate` falla. El primer error es este:

```text
Expecting token of type '}' but found `exclude`.
```

Se arregla quitándolo. Aquí no hace falta: para que una caja no salga, no la pongas en ningún paso.

</div>

## Escribir los pasos

### El título puede salir del modelo

Si no pones título, el paso toma el de la relación del modelo:

```likec4
dynamic view titulos {
  camunda -> reservas.servicio-pagos
  camunda -> reservas.servicio-pagos 'Confirma la reserva'
}
```

El primero se llama «Procesa el pago», como la relación que escribiste en el capítulo 04. El segundo lleva su propio título. Los dos salen con el color y el trazo de esa relación (observado con la 1.61.1).

Un paso también puede ir de una pieza a sí misma, para algo que hace por dentro: `camunda -> camunda 'Espera al cliente'`.

### Varios seguidos: la cadena

Cuando el destino de un paso es el origen del siguiente, puedes encadenarlos:

```likec4
dynamic view cadena {
  cliente
    -> reservas.servicio-reservas
    -> camunda
}
```

Son dos pasos: el cliente reserva y, después, Reservas arranca el proceso.

### Las respuestas: `<-`

Para una respuesta, da la vuelta a la flecha y deja las piezas en el mismo orden:

```likec4
dynamic view respuesta {
  camunda -> reservas.servicio-pagos 'Procesa el pago'
  camunda <- reservas.servicio-pagos 'Número de transacción'
}
```

El segundo paso va de Pagos a Camunda 8. En una cadena no hace falta `<-`: si vuelve a la pieza de la que venía, LikeC4 entiende que es una respuesta. `a -> b -> a` es lo mismo que `a -> b` y `a <- b`.

<div class="aviso ojo">
<p class="aviso-titulo">Las cadenas solo se escriben con <code>-&gt;</code></p>

Con `cliente <- reservas.servicio-reservas <- camunda`, `likec4 validate` falla. El primer error es este:

```text
Expecting token of type '}' but found `<-`.
```

La guía no lo dice. Se arregla con un paso por línea.

</div>

## Pasos a la vez: `parallel`

En tu proceso, el vuelo, el hotel y el coche no se reservan uno detrás de otro, sino a la vez. Es lo que en BPMN haces con una compuerta paralela. Aquí se escribe con un bloque `parallel`, o `par`, que es lo mismo:

```likec4
dynamic view tres-reservas {
  parallel 'A la vez' {
    camunda -> reservas.servicio-reservas 'Reserva el vuelo'
    camunda -> reservas.servicio-reservas 'Reserva el hotel'
    camunda -> reservas.servicio-reservas 'Reserva el coche'
  }
}
```

El título del bloque es opcional.

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>parallel</code> no puede ir directamente dentro de otro</p>

`likec4 validate` falla:

```text
Nested parallel blocks are not allowed
```

Se arregla juntando los pasos en un solo bloque. Con otro bloque en medio sí se puede: `parallel`, dentro `opt` y dentro `parallel`.

</div>

## Caminos y repeticiones

Hay más bloques como `parallel`. Se llaman de **control de flujo**, y casi todos los conoces de Java:

| Bloque | Cuándo se hacen sus pasos | Se parece a |
|---|---|---|
| `opt` | a veces | `if` sin `else` |
| `alt` | solo los de una rama | `if … else` o `switch` |
| `loop` | varias veces | `while` |
| `break` | al salir del bucle | `break` |
| `try` | siempre; los de `catch`, si algo falla | `try … catch … finally` |

<div class="aviso info">
<p class="aviso-titulo">Son experimentales</p>

La guía avisa de que la sintaxis y el dibujo de estos bloques, incluido `parallel`, aún pueden cambiar. Si actualizas LikeC4, vuelve a validar tus vistas dinámicas.

</div>

### Un camino u otro: `alt`

`alt` lleva dentro una rama por camino. Cada rama es un `when` o un `else`, con un título que dice cuándo se toma:

```likec4
dynamic view cobrar {
  camunda -> reservas.servicio-pagos 'Procesa el pago'
  alt {
    when 'pago correcto' {
      camunda -> reservas.servicio-pagos 'Confirma la reserva'
    }
    else 'pago rechazado' {
      camunda <- reservas.servicio-pagos 'Error en el pago'
    }
  }
}
```

El título es un texto para quien lee: LikeC4 no evalúa ninguna condición. Puedes poner más ramas `when`, y `if` es otra forma de escribir `when`.

<div class="aviso ojo">
<p class="aviso-titulo">En <code>alt</code> solo caben ramas, y las ramas solo caben en <code>alt</code></p>

Un paso suelto dentro de `alt` da el primer mensaje, junto a otro error. Un `when` fuera de `alt` da el segundo:

```text
Expecting token of type '}' but found `cliente`.
"when" alternative branch must be inside "alt"
```

Se arregla metiendo el paso en un `when`, o el `when` en un `alt`. Si solo hay un camino, lo que buscas es `opt`.

</div>

### Repetir y salir: `loop` y `break`

```likec4
dynamic view esperar-respuesta {
  loop 'hasta que termine' {
    cliente -> reservas.servicio-reservas 'Pregunta el estado'
    break 'reserva terminada' {
      cliente <- reservas.servicio-reservas 'Devuelve el resultado'
    }
  }
}
```

El cliente pregunta una y otra vez, y `break` marca cuándo se sale.

### Si algo falla: `try`

```likec4
dynamic view cobrar-con-errores {
  try {
    camunda -> reservas.servicio-pagos 'Procesa el pago'
  } catch 'si el pago falla' {
    camunda -> reservas.servicio-reservas.cancelar-coche
  } finally {
    camunda -> reservas.servicio-clientes 'Actualiza su estado'
  }
}
```

`catch` y `finally` son opcionales, y van justo después de la llave de cierre, sin ningún paso en medio, como en Java.

Todos los bloques se pueden meter unos dentro de otros, salvo el caso de `parallel` que ya has visto.

## Diagrama o secuencia: `variant`

Una vista dinámica se puede dibujar de dos formas. La predeterminada es `diagram`, la de siempre: cajas y flechas numeradas.

<a class="ampliar" href="/img/cursos/likec4/09-vistas-dinamicas/reservar.png"><img src="/img/cursos/likec4/09-vistas-dinamicas/reservar.png" alt="Vista reservar como diagrama: Cliente, Reservas y Camunda 8 en fila, con Clientes y Pagos a la derecha y siete flechas numeradas" width="640" height="146" loading="lazy" /></a>

*La vista `reservar` de la práctica, como diagrama. Los pasos 4, 5 y 6 van en un `parallel`, pero aquí no se nota.*

La otra es `sequence`, el diagrama de secuencia.

<div class="aviso info">
<p class="aviso-titulo">Qué es un diagrama de secuencia</p>

Es el de UML: una columna por participante y el tiempo de arriba abajo. Cada paso es una flecha de una columna a otra. Los participantes se llaman **actores**, aunque sean servicios o bases de datos.

</div>

<a class="ampliar" href="/img/cursos/likec4/09-vistas-dinamicas/reservar-secuencia.png"><img src="/img/cursos/likec4/09-vistas-dinamicas/reservar-secuencia.png" alt="La misma vista como secuencia: cinco columnas y, dentro de un recuadro morado titulado «A la vez», los pasos 4, 5 y 6" width="640" height="287" loading="lazy" /></a>

*La misma vista, sin tocar el código, como secuencia. El recuadro `par` rodea los tres pasos que van a la vez.*

En el navegador se cambia de una a otra con el conmutador «Diagram» y «Sequence» de la barra de arriba. Con la propiedad `variant` eliges con cuál se abre:

```likec4
dynamic view cobro-en-secuencia {
  title 'El cobro'
  variant sequence
  camunda -> reservas.servicio-pagos
}
```

<div class="aviso ojo">
<p class="aviso-titulo">En la variante de diagrama no se ven los bloques</p>

Los recuadros de `parallel`, `alt` y los demás solo se dibujan en la secuencia (observado con la 1.61.1). En el diagrama, los pasos de las dos ramas de un `alt` salen numerados seguidos, como si se hicieran todos. Si tu vista tiene caminos que se excluyen, ponle `variant sequence`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>variant</code> va arriba, antes del primer paso</p>

Es una propiedad, como `title` y `order`. Debajo de un paso, el primer error es este:

```text
Expecting token of type '}' but found `variant`.
```

Se arregla subiéndola. Solo hay dos valores, `diagram` y `sequence`.

</div>

### La secuencia y las cajas con hijos

La guía dice que la secuencia solo admite pasos entre elementos **hoja**, los que no tienen otros dentro. En tu modelo, Pagos es una hoja; Reservas no, porque contiene `datos` y `cancelar-coche`.

Con la 1.61.1 el límite es menor: Reservas puede ser un actor, como en la imagen de arriba. Lo que no funciona es que una caja y uno de sus hijos estén en la misma secuencia.

<div class="aviso ojo">
<p class="aviso-titulo">Un paso puede desaparecer de la secuencia sin dar error</p>

Aquí, Reservas y su hijo `cancelar-coche` salen en la misma vista:

```likec4
dynamic view paso-perdido {
  variant sequence
  camunda -> reservas.servicio-reservas 'Reserva el coche'
  camunda -> reservas.servicio-reservas.cancelar-coche
}
```

El navegador dibuja solo el segundo paso, y con el número 1. `likec4 validate` da el modelo por válido, aunque escribe esta línea:

```text
Sequence view does not support nested actors
```

Se arregla con los pasos al mismo nivel: o todos a Reservas, o todos a las piezas de dentro.

</div>

### El orden de las columnas

Las columnas salen en el orden en que aparecen en los pasos. Para cambiarlo, nómbralas con `include` en el orden que quieras:

```likec4
dynamic view orden {
  variant sequence
  camunda -> reservas.servicio-pagos
  camunda -> reservas.servicio-reservas.cancelar-coche
  include reservas.servicio-pagos, camunda
}
```

Sin `include`, el orden sería Camunda 8, Pagos y Cancelar coche, y el segundo paso cruzaría la columna de Pagos. Ahora Camunda 8 queda en medio. No hace falta nombrar todas las columnas: las que falten se ordenan según los pasos.

`include` tiene otro uso: añadir una caja que no sale en ningún paso. Si pones `include reservas`, el sistema aparece como un recuadro alrededor de sus servicios. Una caja suelta, como `pasarela`, solo sale en el diagrama: en la secuencia no aparece, y no hay aviso (observado con la 1.61.1). También puedes usar `style`, como en el capítulo 07.

## Notas en un paso

Un paso puede llevar unas llaves con más información. Con `notes` le añades una nota, en Markdown:

```likec4
dynamic view con-nota {
  camunda -> reservas.servicio-clientes {
    notes '''
      Son **dos tareas**:
      - validar los datos de entrada
      - validar la tarjeta, con [[pasarela]]
    '''
  }
}
```

Con tres comillas puedes enlazar elementos y vistas, como en las descripciones del capítulo 07.

La nota no sale en el dibujo. Se lee en el **recorrido**: el navegador va paso a paso y apaga lo demás. Así funciona con la 1.61.1, en modo «Diagram»:

1. Pulsa «Start», en la barra de arriba.
2. Avanza con «Next» y retrocede con «Previous», o usa las flechas del teclado.
3. Pulsa «Stop» para salir.

<a class="ampliar" href="/img/cursos/likec4/09-vistas-dinamicas/recorrido.png"><img src="/img/cursos/likec4/09-vistas-dinamicas/recorrido.png" alt="Recorrido por el paso 3 de 7: los botones Stop, Previous y Next, la nota con las dos tareas y, resaltado, el paso de Camunda 8 a Clientes" width="600" height="288" loading="lazy" /></a>

*El paso 3 de `reservar`, con su nota. Lo que no participa en el paso sale apagado.*

Al llegar a un paso de un `parallel`, el contador lo dice: «4 / 7 PARALLEL».

En modo «Sequence», «Start» abre un panel a la izquierda con la lista de pasos y sus bloques, y la nota sale debajo de su paso. Se avanza con «Next», se retrocede con «Back» y se sale con el aspa del panel.

## De un recorrido a otro

Un recorrido con treinta pasos no se lee. Cuenta lo general en una vista y deja el detalle para otra, enlazada desde un paso con `navigateTo`:

```likec4
dynamic view general {
  camunda -> reservas.servicio-pagos {
    navigateTo detalle-del-pago
  }
}

dynamic view detalle-del-pago {
  camunda -> reservas.servicio-pagos 'Procesa el pago'
  camunda <- reservas.servicio-pagos 'Número de transacción'
}
```

El paso sale con una lupa debajo del título; al pulsarla, se abre la otra vista.

<div class="aviso ojo">
<p class="aviso-titulo">Un paso solo puede llevar a otra vista dinámica</p>

En el capítulo 06 pusiste `navigateTo tareas` en la caja de Camunda 8. En un paso no vale, porque `tareas` es una vista normal:

```text
Could not resolve reference to DynamicView named 'tareas'.
```

El mensaje es el mismo si la vista no existe. Se arregla con el nombre de una `dynamic view`.

</div>

<div class="aviso info">
<p class="aviso-titulo">En sistema-reservas-viaje</p>

La práctica cuenta dos recorridos reales. `reservar` es el proceso principal, sin los formularios que rellenan las personas ni algunas tareas menores. `pago` es lo que pasa al cobrar: el worker de Pagos rechaza los importes de más de 10.000 € y entonces hay que deshacer las reservas. Para no alargarla, solo cancelas el coche, que es el worker que ya tienes en el modelo; en el proceso se cancelan también el vuelo y el hotel.

</div>

## Práctica

Parte de tu modelo del capítulo 08. Solo tocas `arquitectura/vistas.c4`. Si has probado los ejemplos del capítulo, bórralos antes.

- [ ] Al final del archivo, debajo del bloque de Camunda, crea otro bloque `views` con la carpeta `'Recorridos'`.

### El recorrido general: `reservar`

- [ ] Dentro del bloque, crea la vista dinámica `reservar`, con el título `'Reservar un viaje'` y `order 1`.
- [ ] Escribe los dos primeros pasos en una cadena, sin títulos: de `cliente` a `reservas.servicio-reservas`, y de ahí a `camunda`.
- [ ] Debajo, añade el paso de `camunda` a `reservas.servicio-clientes`, sin título.
- [ ] Pon a ese paso una nota con tres comillas que diga qué dos tareas son: validar los datos de entrada y validar la tarjeta. En la segunda, enlaza a `pasarela`.
- [ ] Debajo, crea un bloque `parallel` titulado `'A la vez'`.
- [ ] Dentro, escribe tres pasos de `camunda` a `reservas.servicio-reservas`, en este orden: `'Reserva el vuelo'`, `'Reserva el hotel'` y `'Reserva el coche'`.
- [ ] Debajo del bloque, ya fuera de sus llaves, añade el paso de `camunda` a `reservas.servicio-pagos`, sin título.

### El detalle: `pago`

- [ ] Debajo de `reservar`, crea la vista dinámica `pago`, con el título `'Pagar o deshacer'` y `order 2`.
- [ ] Haz que se abra como diagrama de secuencia.
- [ ] Escribe el primer paso, de `camunda` a `reservas.servicio-pagos`, con el título `'Procesa el pago'`.
- [ ] Debajo, crea un bloque `alt` con dos ramas: `when 'pago correcto'` y `else 'pago rechazado'`.
- [ ] En «pago correcto», Pagos responde a Camunda `'Número de transacción'`. Escríbelo con `<-`, empezando por `camunda`.
- [ ] Debajo, en la misma rama, Camunda encarga a Pagos `'Confirma la reserva'`.
- [ ] En «pago rechazado», Pagos responde a Camunda `'Error en el pago'`, también con `<-`.
- [ ] Debajo, en la misma rama, añade el paso de `camunda` al worker `cancelar-coche`, sin título.
- [ ] Debajo, el paso del worker a la base de datos de Reservas, `datos`, sin título.
- [ ] Al final de la vista, fuera del `alt`, ordena las columnas: primero Pagos y después Camunda 8.

### Enlazarlos

- [ ] Vuelve a `reservar` y haz que su último paso, el del pago, lleve a la vista `pago`.
- [ ] Guarda el archivo.

### Mirar el resultado

- [ ] Desde `arquitectura/`, arranca el navegador de diagramas y abre `http://localhost:5173`:

  ```bash
  npx likec4 start
  ```

- [ ] Abre «Reservar un viaje», en la carpeta «Recorridos». Tiene siete pasos.
- [ ] Pulsa «Sequence», en la barra de arriba: aparece el recuadro que rodea los pasos 4, 5 y 6.
- [ ] Pulsa «Start» y avanza con «Next» hasta el paso 3: tu nota sale en el panel de la izquierda.
- [ ] Cierra el panel con el aspa y pulsa la lupa del paso 7: se abre «Pagar o deshacer», ya como secuencia y con sus dos caminos.

### Corregir

- [ ] Desde `arquitectura/`, valida el modelo con `npx likec4 validate` y compáralo con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Solo cambia `arquitectura/vistas.c4`. Al final, debajo del bloque de Camunda:

```likec4
views 'Recorridos' {
  dynamic view reservar {
    title 'Reservar un viaje'
    order 1
    cliente -> reservas.servicio-reservas -> camunda
    camunda -> reservas.servicio-clientes {
      notes '''
        Son **dos tareas**:
        - validar los datos de entrada
        - validar la tarjeta, con [[pasarela]]
      '''
    }
    parallel 'A la vez' {
      camunda -> reservas.servicio-reservas 'Reserva el vuelo'
      camunda -> reservas.servicio-reservas 'Reserva el hotel'
      camunda -> reservas.servicio-reservas 'Reserva el coche'
    }
    camunda -> reservas.servicio-pagos {
      navigateTo pago
    }
  }

  dynamic view pago {
    title 'Pagar o deshacer'
    order 2
    variant sequence
    camunda -> reservas.servicio-pagos 'Procesa el pago'
    alt {
      when 'pago correcto' {
        camunda <- reservas.servicio-pagos 'Número de transacción'
        camunda -> reservas.servicio-pagos 'Confirma la reserva'
      }
      else 'pago rechazado' {
        camunda <- reservas.servicio-pagos 'Error en el pago'
        camunda -> reservas.servicio-reservas.cancelar-coche
        reservas.servicio-reservas.cancelar-coche -> reservas.servicio-reservas.datos
      }
    }
    include reservas.servicio-pagos, camunda
  }
}
```

`reservar` queda como en las dos imágenes de «Diagrama o secuencia». Y así queda `pago`:

<a class="ampliar" href="/img/cursos/likec4/09-vistas-dinamicas/pago.png"><img src="/img/cursos/likec4/09-vistas-dinamicas/pago.png" alt="Vista pago como secuencia: columnas Pagos, Camunda 8, Cancelar coche y reservas_db; un paso inicial y un recuadro alt con las ramas «pago correcto» y «pago rechazado»" width="640" height="346" loading="lazy" /></a>

</details>

## Repaso

<details class="aviso pregunta">
<summary>Escribes un paso de <code>camunda</code> a <code>pasarela</code>, que no tienen relación en el modelo. ¿Falla?</summary>

No. Los pasos solo existen en su vista: no necesitan una relación en el modelo ni la crean.

</details>

<details class="aviso pregunta">
<summary>¿Cuántos pasos hay en <code>cliente -&gt; reservas -&gt; cliente</code>, y qué es el último?</summary>

Dos. El segundo vuelve a la pieza de la que venía, así que es una respuesta, lo mismo que `cliente <- reservas`.

</details>

<details class="aviso pregunta">
<summary>Tu vista tiene un <code>alt</code> con dos ramas y, al abrirla, parece que se hacen los pasos de las dos. ¿Por qué?</summary>

Porque se abre como diagrama, donde los bloques no se dibujan. Pulsa «Sequence» o ponle `variant sequence`.

</details>

<details class="aviso pregunta">
<summary>En una secuencia falta un paso y <code>likec4 validate</code> dice que el modelo es válido. ¿Qué miras?</summary>

Si hay un paso a una caja y otro a uno de sus hijos. No pueden ser actores de la misma secuencia: el paso a la caja de fuera desaparece. La pista es la línea `Sequence view does not support nested actors`.

</details>

<details class="aviso pregunta">
<summary>¿Dónde se lee la nota de un paso?</summary>

En el recorrido: pulsa «Start» y avanza hasta ese paso. En el dibujo no sale.

</details>

<details class="aviso pregunta">
<summary>Quieres que Pagos sea la primera columna, aunque el primer paso salga de Camunda 8. ¿Cómo?</summary>

Con `include reservas.servicio-pagos, camunda`: en una secuencia, `include` decide el orden de las columnas.

</details>

## Para la chuleta

<img src="/img/cursos/likec4/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `dynamic view v { … }` | Un caso, paso a paso |
| `a -> b -> c` | Pasos seguidos |
| `a <- b 'Título'` | Respuesta de b |
| `parallel 'T' { … }` | Pasos a la vez |
| `alt { when 'x' { … } }` | Un camino u otro |
| `opt` · `loop` · `break` | A veces · repetir · salir |
| `notes '''…'''` | Nota del paso |
| `variant sequence` | Diagrama de secuencia |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Vistas dinámicas](https://likec4.dev/dsl/views/dynamic/)
- [Enlaces a elementos y vistas](https://likec4.dev/dsl/markdown-links/)

</details>
