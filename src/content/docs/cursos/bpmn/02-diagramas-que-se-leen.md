---
title: "Diagramas que se leen"
description: "Cómo nombrar tareas, eventos y procesos, cómo colocar el dibujo para que se siga de un vistazo y qué dejar fuera."
sidebar: {"order": 2, "label": "02 · Diagramas que se leen", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Poner nombres que se entienden sin preguntar a nadie.
- Colocar el diagrama para seguirlo de un vistazo.
- Decidir qué pasos sobran.
- Reconocer los errores más habituales.

</div>

## El mismo proceso, dos veces

Los dos diagramas cuentan lo mismo, la cancelación de un viaje. Los dos son BPMN correcto:

<img src="/img/cursos/bpmn/02-diagramas-que-se-leen/antes.svg" alt="Una cancelación difícil de leer: nombres vagos o técnicos y flechas que vuelven hacia atrás" width="440" height="299" loading="lazy" />

*Antes: ¿qué se hace con el vuelo? ¿Cómo queda el viaje?*

<img src="/img/cursos/bpmn/02-diagramas-que-se-leen/despues.svg" alt="La misma cancelación en línea recta y con nombres claros" width="690" height="170" loading="lazy" />

*Después: se entiende sin explicaciones.*

Solo han cambiado los nombres y la colocación. El orden es el mismo.

## Los nombres

De todo lo que puedes mejorar en un diagrama, los nombres son lo que más se nota. Cada pieza tiene su forma:

| Pieza | Forma | Ejemplo |
|---|---|---|
| Tarea | Verbo en infinitivo y sobre qué | Reservar vuelo |
| Inicio | Qué ha pasado | Viaje solicitado |
| Fin | Cómo ha quedado | Viaje cancelado |
| Proceso | La acción, como sustantivo | Reserva de viaje |

El truco para los eventos es pensar en una cosa y su estado: el viaje está solicitado, el presupuesto está enviado. Si un proceso puede acabar bien o mal, cada fin lleva su nombre: «Viaje reservado» y «Viaje rechazado».

Escríbelos como una frase normal: mayúscula al principio y en los nombres propios y las siglas, sin poner Cada Palabra En Mayúscula.

### Nombres que no dicen nada

| En lugar de | Mejor | Por qué |
|---|---|---|
| Gestionar hotel | Reservar hotel | «Gestionar» vale para todo |
| Viaje procesado | Viaje reservado | También sería cierto si falla |
| Proceso terminado | Viaje reservado | No dice cómo acabó |
| POST /pagos | Cobrar viaje | Es técnico |
| Env. conf. | Enviar confirmación | Hay que adivinarlo |
| Vuelo | Reservar vuelo | Falta qué se hace |

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

Evita los nombres de clases, de servicios y de sistemas. El diagrama es de los pocos sitios que leen juntos quien programa y quien conoce el negocio. El dato técnico tiene su lugar en las propiedades de la tarea, que no se ven en el dibujo.

</div>

## La colocación

- **De izquierda a derecha**, en el orden en que pasan las cosas. Las flechas entran por la izquierda y salen por la derecha.
- **El camino normal, en línea recta.** Lo que ocurre cuando todo va bien va en el centro y seguido. Lo demás se aparta arriba o abajo.
- **Sin flechas que se crucen** ni flechas muy largas.
- **Las figuras, del mismo tamaño.** Una tarea más grande parece más importante. Si el nombre no cabe, acórtalo.
- **Poco color**, o ninguno. Cada persona entiende una cosa distinta por «rojo».

En Camunda Modeler no hace falta hacerlo a ojo:

1. Selecciona varios elementos: haz clic en cada uno con `Mayús` pulsada.
2. En los iconos que salen al lado, elige **Align elements**.
3. **Align elements middle** los pone a la misma altura, y **Distribute elements horizontally** los separa por igual.

## Qué dejar fuera

Un diagrama no lo cuenta todo. Antes de añadir una tarea, pregúntate si a alguien que conoce el trabajo le importaría que faltara.

| Paso | ¿Va en el diagrama? |
|---|---|
| Reservar el hotel | ✅ |
| Cobrar el viaje | ✅ |
| Abrir la conexión con la base de datos | — |
| Escribir en el registro | — |
| Volver a intentarlo si falla la red | — |

Los tres últimos son cosa del código. El de los reintentos es el que más se dibuja por error: un bucle que vuelve a la tarea si algo falla. **Camunda puede reintentarla solo** cuando la tarea tiene tipo (capítulo 05), así que, en general, ese bucle estorba.

Tampoco hay un tamaño correcto para una tarea. «Reservar viaje» puede ser una sola, o tres: vuelo, hotel y coche. Sepáralas si las hacen personas o sistemas distintos, o si te interesa saber en cuál está el token.

<div class="aviso info">
<p class="aviso-titulo">Si falta contexto</p>

Para una aclaración que no cabe en el nombre, BPMN tiene la **anotación de texto**: una nota unida a un elemento con una línea de puntos. No cambia nada al ejecutar.

</div>

## Quién mira que esté bien

Hay dos cosas distintas que comprobar:

- **Que sea correcto**: eso lo mira un programa. **bpmnlint** avisa de elementos sin nombre, sin unir o sin final.
- **Que se entienda**: eso no lo sabe ningún programa. La mejor prueba es enseñárselo a alguien y pedirle que te lo cuente. Donde dude, hay que cambiar algo.

## Práctica

Te pasan el diagrama de una reserva. Lo que ocurre de verdad es esto: el cliente solicita un viaje; la agencia reserva el vuelo, después reserva el hotel, cobra el viaje y envía la confirmación, y con eso el viaje queda reservado.

- [ ] Descarga [`viaje.bpmn`](/practicas/bpmn/cap02/viaje.bpmn) y ábrelo en Camunda Modeler. Si el navegador lo enseña como texto, usa «Guardar enlace como…».
- [ ] Compáralo con el párrafo de arriba.
- [ ] Borra la tarea que no pinta nada en el diagrama: selecciónala y pulsa `Supr`. Camunda Modeler une solo las dos vecinas; comprueba que hay una flecha entre ellas.
- [ ] Cambia los nombres del inicio y de las cuatro tareas que quedan.
- [ ] Añade el final que falta, con su nombre.
- [ ] Ponlo todo en línea recta, de izquierda a derecha.
- [ ] Guarda. Compara tu diagrama con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

<img src="/img/cursos/bpmn/02-diagramas-que-se-leen/solucion.svg" alt="La reserva de viaje en línea recta: vuelo, hotel, cobro y confirmación" width="690" height="129" loading="lazy" />

Sobraba «Abrir conexión con la BD». Tus nombres pueden ser otros. Lo que importa es que cada tarea diga qué se hace y con qué, y que el inicio y el fin digan cómo está el viaje.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué está mal en una tarea llamada «Pago»?</summary>

No dice qué se hace. ¿Cobrar, devolver, comprobar? Mejor «Cobrar viaje».

</details>

<details class="aviso pregunta">
<summary>¿Por qué «Viaje procesado» es un mal nombre para un fin?</summary>

Porque no dice cómo ha quedado: un viaje rechazado también se ha procesado.

</details>

<details class="aviso pregunta">
<summary>¿Dónde pones el nombre del servicio que hace el cobro?</summary>

En las propiedades de la tarea, no en su nombre.

</details>

<details class="aviso pregunta">
<summary>Una tarea falla a veces por la red. ¿Dibujas un bucle para repetirla?</summary>

En general, no. Camunda puede reintentar las tareas con tipo, y el bucle ensucia el diagrama.

</details>

<details class="aviso pregunta">
<summary>bpmnlint no encuentra errores. ¿Está bien el diagrama?</summary>

Es correcto, pero puede no entenderse. Eso hay que probarlo con una persona.

</details>

## Para la chuleta

<img src="/img/cursos/bpmn/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| Reservar vuelo | Tarea: verbo y objeto |
| Viaje solicitado | Inicio: qué ha pasado |
| Viaje reservado | Fin: cómo ha quedado |
| Reserva de viaje | Proceso: sustantivo |
| Gestionar, procesar | Evítalos: no dicen nada |
| Camino normal | Recto, hacia la derecha |
| Reintentos | No se dibujan |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Buenas prácticas de Camunda, en inglés: [nombrar los elementos](https://docs.camunda.io/docs/components/best-practices/modeling/naming-bpmn-elements/) y [modelos legibles](https://docs.camunda.io/docs/components/best-practices/modeling/creating-readable-process-models/).
- [bpmnlint](https://github.com/bpmn-io/bpmnlint), en inglés.
- Los diagramas son propios, dibujados con [bpmn-js](https://github.com/bpmn-io/bpmn-js), de bpmn.io.

</details>
