---
title: "Pools, lanes y mensajes"
description: "Cómo decir quién hace cada cosa, cómo se comunican dos participantes y qué hace Camunda con todo eso."
sidebar: {"order": 4, "label": "04 · Pools, lanes y mensajes", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Separar a los participantes con pools.
- Unirlos con flujos de mensaje.
- Repartir el trabajo dentro de una organización con lanes, y cuándo no hacerlo.
- Qué parte de todo esto ejecuta Camunda.

</div>

## Pools: quién participa

Hasta ahora, los diagramas no decían quién hace las cosas. Un **pool** es un rectángulo que representa a un **participante**: una empresa, un cliente, un sistema de fuera.

<img src="/img/cursos/bpmn/04-pools-lanes-y-mensajes/pool.svg" alt="El pool del cliente, cerrado, y el de la agencia con su proceso, unidos por dos flujos de mensaje" width="690" height="339" loading="lazy" />

*El cliente pide un presupuesto y la agencia se lo envía. Lo que hace el cliente por su cuenta no se ve.*

Hay dos formas de dibujarlo:

| Pool | Qué enseña | Cuándo |
|---|---|---|
| Abierto | Su proceso, por dentro | El participante que te interesa |
| Cerrado | Solo el nombre | Los demás: no sabes qué hacen, o da igual |

El cerrado se llama también **caja negra**. Camunda recomienda que un pool abierto se llame como su proceso, y si quieres, con quien lo hace. Aquí usamos solo quién participa, que para empezar se ve mejor. En la mayoría de los diagramas hay uno abierto, el tuyo, y los de fuera cerrados.

Cada pool abierto tiene **un proceso entero**, con su inicio y su fin. El del cliente y el de la agencia van cada uno a su ritmo.

## Flujos de mensaje: cómo se hablan

La línea **discontinua** es un **flujo de mensaje** (*message flow*): algo que un participante envía a otro. Puede ser una llamada a una API, un correo o una carta.

| | Flujo de secuencia | Flujo de mensaje |
|---|---|---|
| Línea | Continua | Discontinua |
| Dónde | Dentro de un pool | Entre dos pools |
| Significa | Qué va después | Qué se envía |

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

Las dos reglas que más se incumplen: una flecha continua **nunca** sale de su pool, y una discontinua **nunca** une dos elementos del mismo pool. El token tampoco cruza: se queda siempre en su proceso.

</div>

Fíjate en el inicio de la agencia: lleva un **sobre**. Es un **evento de inicio de mensaje**, y quiere decir que el proceso empieza cuando llega uno. Para ejecutarlo hay que decir además qué mensaje es, y eso llega en el capítulo 10.

## Lanes: quién hace qué por dentro

Un pool se puede partir en franjas, los **lanes**, con el nombre de quien se encarga: un puesto, un departamento o un sistema.

<img src="/img/cursos/bpmn/04-pools-lanes-y-mensajes/lanes.svg" alt="El pool de la agencia con dos lanes: Ventas y Administración" width="690" height="302" loading="lazy" />

*El mismo proceso, repartido: el precio lo calcula Administración y el resto es de Ventas.*

Sigue siendo **un solo proceso**. Por eso las flechas continuas sí cruzan de un lane a otro: el token pasa de unas manos a otras, pero no sale de casa.

### ¿Pool o lane?

- **Otro lane**, si forma parte de tu proceso y puedes decirle cuándo le toca.
- **Otro pool**, si va por su cuenta y solo puedes enviarle algo y esperar su respuesta.

El hotel no es un departamento de la agencia, así que va en otro pool.

<div class="aviso consejo">
<p class="aviso-titulo">Úsalos con medida</p>

Camunda aconseja **evitar los lanes** en la mayoría de los modelos. Obligan a que las flechas suban y bajen, el camino normal deja de ir recto y cualquier cambio cuesta más. Compensan cuando lo importante es ver quién se encarga de qué. Si no, el diagrama se lee mejor sin ellos.

</div>

## Qué hace Camunda con esto

| En el diagrama | En Camunda 8.10 |
|---|---|
| Pool con proceso | Ejecuta el proceso |
| Pool cerrado | Lo acepta y lo ignora |
| Lane | Lo acepta y lo ignora |
| Flujo de mensaje | Lo acepta y lo ignora |

Dibujar una flecha discontinua **no envía nada**, y poner una tarea en el lane de Administración **no se la asigna** a nadie. Los mensajes se envían y se reciben con eventos y tareas propias (capítulo 10), y a quién le toca una tarea se dice en sus propiedades (capítulo 05).

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

Un archivo puede llevar varios pools con proceso, y Camunda despliega **todos los que estén marcados como ejecutables**. Si has dibujado por dentro el proceso del cliente solo para explicarlo, quítale la marca *Executable* en las propiedades del pool.

</div>

## En Camunda Modeler

- **Envolver un proceso ya hecho**: arrastra *Create pool/participant*, en la barra de la izquierda, y suéltalo encima. El proceso queda dentro.
- **Cerrar un pool**: selecciónalo, elige *Change element* y *Empty pool/participant*. Borra lo que tenga dentro.
- **Añadir lanes**: selecciona el pool y elige *Divide into two lanes* o *Add lane below*.
- **Flujo de mensaje**: selecciona el origen, elige la flecha y haz clic en un elemento de otro pool. Modeler pone la línea discontinua él solo.
- **Inicio de mensaje**: selecciona el inicio, elige *Change element* y *Message start event*.

## Práctica

Un proceso que ya conoces, sin decir quién hace cada cosa. El reparto es este: el **cliente** envía una solicitud a la **agencia**. En la agencia, **Ventas** reserva el vuelo y el hotel, **Administración** cobra y Ventas envía la confirmación al cliente. El **hotel** es otra empresa: al reservar, se le envía una petición.

- [ ] Descarga [`viaje.bpmn`](/practicas/bpmn/cap04/viaje.bpmn) y ábrelo en Camunda Modeler. Si el navegador lo enseña como texto, usa «Guardar enlace como…».
- [ ] Mete el proceso en un pool llamado `Agencia`.
- [ ] Divídelo en dos lanes, `Ventas` y `Administración`, y pon cada elemento en el suyo. El inicio y el fin van en Ventas.
- [ ] Añade dos pools cerrados, `Cliente` arriba y `Hotel` abajo.
- [ ] Haz que el inicio sea de mensaje.
- [ ] Dibuja los tres flujos de mensaje: la solicitud, la petición al hotel y la confirmación.
- [ ] Guarda. Compara tu diagrama con la solución.
<div class="aviso info">
<p class="aviso-titulo">Los avisos de Modeler</p>

Camunda Modeler puede marcar un error en el sobre porque no dice qué mensaje es. Aquí es normal: se arregla en el capítulo 10.

</div>

<details class="aviso ejemplo">
<summary>Solución</summary>

<img src="/img/cursos/bpmn/04-pools-lanes-y-mensajes/solucion.svg" alt="La agencia con sus dos lanes, entre el cliente y el hotel, y tres mensajes" width="760" height="516" loading="lazy" />

El inicio y el fin también van en un lane. Están en Ventas porque es quien recibe la solicitud y cierra el viaje.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Puede una flecha continua ir de la agencia al cliente?</summary>

No. Entre pools solo hay flujos de mensaje, con línea discontinua.

</details>

<details class="aviso pregunta">
<summary>Un proceso tiene tres lanes. ¿Cuántos tokens aparecen al empezar?</summary>

Uno. Los lanes reparten el trabajo, no crean procesos.

</details>

<details class="aviso pregunta">
<summary>La agencia cobra con un banco externo. ¿El banco es un lane o un pool?</summary>

Un pool, y cerrado: va por su cuenta y no sabes qué hace por dentro.

</details>

<details class="aviso pregunta">
<summary>Dibujas un flujo de mensaje de una tarea al hotel y despliegas el proceso en Camunda. ¿Le llega algo al hotel?</summary>

No. La flecha es solo dibujo. Hay que enviarlo desde la tarea.

</details>

<details class="aviso pregunta">
<summary>¿Por qué se aconseja no abusar de los lanes?</summary>

Porque las flechas suben y bajan, se pierde el camino recto y cambiar el diagrama cuesta más.

</details>

## Para la chuleta

<img src="/img/cursos/bpmn/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| Pool | Un participante |
| Pool cerrado | No se ve por dentro |
| Lane | Quién se encarga |
| Línea continua | Dentro de un pool |
| Línea discontinua | Mensaje entre pools |
| Inicio con sobre | Empieza con un mensaje |
| En Camunda | Lanes: solo dibujo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Buenas prácticas de Camunda, en inglés: [modelos legibles](https://docs.camunda.io/docs/components/best-practices/modeling/creating-readable-process-models/) y [nombrar los elementos](https://docs.camunda.io/docs/components/best-practices/modeling/naming-bpmn-elements/).
- Documentación de Camunda 8, en inglés: [introducción a BPMN](https://docs.camunda.io/docs/components/modeler/bpmn/bpmn-primer/) y [cobertura de BPMN](https://docs.camunda.io/docs/components/modeler/bpmn/bpmn-coverage/).
- Los diagramas son propios, dibujados con [bpmn-js](https://github.com/bpmn-io/bpmn-js), de bpmn.io.

</details>
