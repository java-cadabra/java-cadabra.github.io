---
title: "Gateways"
description: "Cómo elegir un camino, hacer varias cosas a la vez o seguir varios caminos según el caso, y cómo volver a unirlos sin duplicar ni bloquear el proceso."
sidebar: {"order": 3, "label": "03 · Gateways", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Elegir un camino con el gateway exclusivo.
- Hacer varias cosas a la vez con el paralelo.
- Cuándo hace falta el inclusivo.
- Unir los caminos sin repetir trabajo ni dejar el proceso parado.

</div>

## Qué es un gateway

Un **gateway** es un rombo por el que pasa el token. No hace ningún trabajo: solo decide por dónde se sigue. Hay tres que usarás casi siempre:

| Gateway | Símbolo | Al separar | Al unir |
|---|---|---|---|
| Exclusivo | X | Un solo camino | Pasa cada token que llega |
| Paralelo | + | Todos los caminos | Espera a todos |
| Inclusivo | Círculo | Los que cumplan | Espera a los que están en marcha |

El mismo símbolo sirve para separar y para unir. Lo que cambia es si le salen varias flechas o le llegan varias.

## Exclusivo: uno u otro

<img src="/img/cursos/bpmn/03-gateways/exclusivo.svg" alt="¿Es internacional? Si la respuesta es sí, se pide el pasaporte antes de reservar el vuelo; si es no, se reserva directamente" width="690" height="217" loading="lazy" />

*El token sale por una sola flecha: o pasa por «Pedir pasaporte» o se lo salta. El segundo rombo vuelve a juntar los dos caminos.*

- **El gateway lleva una pregunta**, y cada flecha de salida, su respuesta.
- **La decisión ya está tomada** cuando el token llega. Si alguien tiene que mirar algo para decidir, eso es una tarea que va antes, como «Comprobar plazas».
- **Las respuestas no se pisan.** Si dos valen a la vez, no se sabe a simple vista por dónde irá.

Es el `if` de los procesos.

<div class="aviso info">
<p class="aviso-titulo">En Camunda 8.10</p>

Para ejecutarlo, cada salida necesita una condición, salvo la de **por defecto**, que no lleva ninguna: es la que se toma si no se cumple ninguna de las otras. Si no se cumple ninguna y no hay salida por defecto, el proceso se para con un **incidente**: un aviso de que alguien tiene que arreglarlo. Las condiciones se escriben en **FEEL**, un lenguaje pequeño para expresiones como `precio > 100`, y llegan en el capítulo 06. Aquí basta con los nombres.

</div>

## Paralelo: todo a la vez

<img src="/img/cursos/bpmn/03-gateways/paralelo.svg" alt="Un gateway paralelo separa vuelo y coche y otro los une: un token espera en la unión mientras se reserva el coche" width="690" height="269" loading="lazy" />

*El vuelo ya está reservado y su token espera en la unión. Cuando termine el coche, los dos se juntan en uno y se envía la confirmación.*

Al separar, el gateway paralelo crea **un token por cada flecha** de salida. Al unir, espera a que haya llegado uno por cada flecha de entrada y deja pasar uno solo.

- No pregunta nada, así que **no lleva nombre**, y sus flechas tampoco.
- Úsalo cuando ninguna de las tareas necesita el resultado de la otra.

<div class="aviso info">
<p class="aviso-titulo">A la vez no quiere decir en hilos distintos</p>

En Camunda, los caminos avanzan sin esperarse unos a otros, pero no son hilos de Java. Lo que se gana es que la reserva del coche no tiene que esperar a que acabe la del vuelo.

</div>

## Inclusivo: los que hagan falta

<img src="/img/cursos/bpmn/03-gateways/inclusivo.svg" alt="Un gateway inclusivo ofrece seguro y traslado, y otro inclusivo los une" width="690" height="281" loading="lazy" />

*El cliente puede querer el seguro, el traslado o los dos.*

Cada salida tiene su condición y se siguen **todas las que se cumplan**. La unión espera solo a los caminos que se han tomado, no a todos los dibujados.

Es el más difícil de leer de los tres. Si las opciones son «una u otra», usa el exclusivo, y si se hacen siempre todas, el paralelo.

<div class="aviso info">
<p class="aviso-titulo">En Camunda 8.10</p>

También puede tener una salida por defecto, para cuando no se cumple ninguna. Sin ella, el proceso se para con un incidente, como en el exclusivo. Al ejemplo le falta: hay quien no quiere ningún extra.

</div>

## Unir mal: los dos errores clásicos

La unión tiene que ser **del mismo tipo que la separación**. Si no, el diagrama parece correcto y hace otra cosa.

### Separar en paralelo y unir con X

<img src="/img/cursos/bpmn/03-gateways/doble.svg" alt="Dos tokens separados en paralelo y unidos con un gateway exclusivo: los dos pasan a Enviar confirmación" width="690" height="269" loading="lazy" />

*El exclusivo no espera a nadie: deja pasar cada token según llega. La confirmación se envía dos veces.*

Con una confirmación es feo. Con un cobro, es un cliente al que se le ha cobrado dos veces.

### Elegir con X y unir en paralelo

<img src="/img/cursos/bpmn/03-gateways/atasco.svg" alt="Un camino elegido con un gateway exclusivo y unido con uno paralelo: el único token espera para siempre" width="690" height="273" loading="lazy" />

*Solo hay un token y el paralelo espera dos. El segundo no llegará nunca y el proceso se queda ahí.*

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

En ninguno de los dos casos salta un error. bpmnlint tampoco los detecta. La forma de encontrarlos es la del capítulo 01: seguir los tokens con el dedo y contar cuántos llegan a la unión.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

Dos flechas que llegan **directamente a una tarea** se comportan como una unión con X: la tarea se hace una vez por cada token. Detrás de un paralelo, pon siempre su unión.

</div>

## Dibujarlos bien

- **Por parejas.** Uno abre y otro cierra, a la misma altura. Se ve de un vistazo qué hay dentro.
- **Un gateway, una función.** No uses el mismo rombo para unir y para separar: pon dos seguidos.
- **La X, siempre dibujada.** BPMN permite dejar el rombo del exclusivo vacío, pero se confunde con los demás.
- **Sin nombre en las uniones** ni en los paralelos.
- **Nada de condiciones sin rombo.** BPMN permite sacar varias flechas directamente de una tarea. Se entiende peor.

Si un camino acaba de otra manera, no hace falta unirlo: que termine en su propio evento de fin, como un viaje rechazado.

<div class="aviso info">
<p class="aviso-titulo">Los otros gateways</p>

El **basado en eventos** elige según lo que ocurra primero: que llegue una respuesta o que pase el plazo. Necesita los eventos del capítulo 10. El **complejo** existe en BPMN, pero Camunda 8.10 no lo ejecuta.

</div>

## En Camunda Modeler

- Al hacer clic en un elemento, el rombo de los iconos añade un gateway **exclusivo**. Para cambiarlo, haz clic en él, elige *Change element* (la llave inglesa) y escoge *Parallel gateway* o *Inclusive gateway*.
- Para poner nombre a una flecha, haz doble clic en ella.
- Para meter un elemento en medio de una flecha, arrástralo y suéltalo encima.

## Práctica

Una reserva tiene los gateways a medio hacer. Lo que tiene que pasar es esto: se comprueba si hay plazas. Si no las hay, se avisa al cliente y el viaje queda rechazado. Si las hay, se reservan el vuelo y el hotel a la vez, y cuando están **los dos** se cobra el viaje. Después, si el cliente quiere seguro, se contrata. En cualquier caso, el viaje queda reservado.

- [ ] Descarga [`viaje.bpmn`](/practicas/bpmn/cap03/viaje.bpmn) y ábrelo en Camunda Modeler. Si el navegador lo enseña como texto, usa «Guardar enlace como…».
- [ ] Sigue los tokens. ¿Cuántas veces se cobra?
- [ ] Ponle al primer gateway la pregunta `¿Hay plazas?`, y a cada salida su respuesta: `Sí` o `No`.
- [ ] Arregla la unión del vuelo y el hotel.
- [ ] Entre `Cobrar viaje` y el fin, añade la pregunta `¿Quiere seguro?`, la tarea que lo contrata y el gateway que vuelve a unir los caminos. Acuérdate de las respuestas.
- [ ] Guarda. Compara tu diagrama con la solución.
<div class="aviso info">
<p class="aviso-titulo">Los avisos de Modeler</p>

Camunda Modeler puede marcar un error en las salidas de las preguntas porque no tienen condición. Aquí es normal: se arregla en el capítulo 06.

</div>

<details class="aviso ejemplo">
<summary>Solución</summary>

<img src="/img/cursos/bpmn/03-gateways/solucion.svg" alt="La reserva con las dos preguntas, el vuelo y el hotel en paralelo y el seguro opcional" width="760" height="266" loading="lazy" />

Al principio se cobraba dos veces: el vuelo y el hotel se separaban en paralelo y se unían con un exclusivo.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Un gateway paralelo tiene tres salidas. ¿Cuántos tokens hay después?</summary>

Tres, uno por cada flecha.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se le pone nombre a un gateway paralelo?</summary>

Porque no pregunta nada: siempre se siguen todos los caminos.

</details>

<details class="aviso pregunta">
<summary>Un proceso se queda parado en una unión con +. ¿Qué miras primero?</summary>

Cómo se separaron los caminos. Si fue con un exclusivo, solo llega un token y la unión espera más.

</details>

<details class="aviso pregunta">
<summary>El cliente puede pedir cama supletoria, desayuno, las dos cosas o ninguna. ¿Qué gateway usas?</summary>

El inclusivo, con una salida por defecto para cuando no quiere nada.

</details>

<details class="aviso pregunta">
<summary>¿Decide el gateway si hay plazas?</summary>

No. Lo comprueba una tarea anterior. El gateway solo mira el resultado.

</details>

## Para la chuleta

<img src="/img/cursos/bpmn/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| Exclusivo | Un solo camino |
| Paralelo | Todos a la vez |
| Inclusivo | Los que cumplan |
| Unión paralela | Espera a que lleguen todos |
| Unión exclusiva | Deja pasar a cada uno |
| Se repite | Paralelo con unión exclusiva |
| Se atasca | Exclusivo con unión paralela |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Camunda 8, en inglés: [exclusivo](https://docs.camunda.io/docs/components/modeler/bpmn/exclusive-gateways/), [paralelo](https://docs.camunda.io/docs/components/modeler/bpmn/parallel-gateways/), [inclusivo](https://docs.camunda.io/docs/components/modeler/bpmn/inclusive-gateways/), [basado en eventos](https://docs.camunda.io/docs/components/modeler/bpmn/event-based-gateways/) y [cobertura de BPMN](https://docs.camunda.io/docs/components/modeler/bpmn/bpmn-coverage/).
- Buenas prácticas de Camunda, en inglés: [nombrar los elementos](https://docs.camunda.io/docs/components/best-practices/modeling/naming-bpmn-elements/) y [modelos legibles](https://docs.camunda.io/docs/components/best-practices/modeling/creating-readable-process-models/).
- Los diagramas son propios, dibujados con [bpmn-js](https://github.com/bpmn-io/bpmn-js), de bpmn.io.

</details>
