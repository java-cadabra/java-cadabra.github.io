---
title: "Primer proceso"
description: "Qué es BPMN, las cuatro piezas de un proceso, cómo lo recorre un token y cómo dibujar el primero en Camunda Modeler."
sidebar: {"order": 1, "label": "01 · Primer proceso", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es BPMN y para qué sirve.
- Las cuatro piezas de cualquier proceso: inicio, tarea, flecha y fin.
- Seguir un diagrama con un token.
- Dibujar tu primer proceso en Camunda Modeler.

</div>

## Qué es BPMN

Un **proceso** es una serie de pasos para conseguir algo: reservar un viaje, aprobar una factura, dar de alta a un cliente. **BPMN** (*Business Process Model and Notation*) es la forma estándar de dibujarlos. Cada símbolo significa siempre lo mismo, uses la herramienta que uses.

Lo especial es que el dibujo también se puede **ejecutar**. Una persona entiende el diagrama al mirarlo, y un programa como Camunda lee su archivo y va dando los pasos.

<div class="aviso info">
<p class="aviso-titulo">BPMN y Camunda no son lo mismo</p>

BPMN es el estándar: dice qué símbolos hay y qué significan. Camunda es un **motor**, un programa que ejecuta esos diagramas, y no admite todo lo que hay en BPMN. Es como SQL y PostgreSQL. En este curso, lo que es propio de Camunda 8.10 se dice siempre.

</div>

## Las cuatro piezas

<img src="/img/cursos/bpmn/01-primer-proceso/viaje.svg" alt="Un proceso con un inicio, dos tareas y un fin, unidos por flechas" width="560" height="166" loading="lazy" />

*Se lee de izquierda a derecha: alguien pide un viaje, se busca el vuelo, se reserva y el viaje queda reservado.*

| Pieza | Símbolo | Qué dice |
|---|---|---|
| Evento de inicio | Círculo de borde fino | Qué pone en marcha el proceso |
| Tarea | Rectángulo | Un trabajo que hay que hacer |
| Flecha | Línea con punta | Qué va después |
| Evento de fin | Círculo de borde grueso | Cómo ha acabado |

La diferencia entre un evento y una tarea es sencilla: la tarea **se hace** y el evento **ocurre**. Por eso «Reservar vuelo» es una tarea y «Viaje reservado», un evento.

En BPMN, la flecha se llama **flujo de secuencia** (*sequence flow*). Hay otros tipos de línea, que llegan más adelante.

## El token: por dónde va

Para entender un diagrama, imagina una ficha que lo recorre. Se llama **token**:

1. Al empezar el proceso, aparece un token en el inicio.
2. Sigue la flecha y llega a la primera tarea. Ahí espera hasta que alguien la haga.
3. Cuando la tarea termina, pasa a la siguiente.
4. Al llegar al fin, desaparece. Si no queda ningún otro, el proceso ha terminado.

<img src="/img/cursos/bpmn/01-primer-proceso/token.svg" alt="El mismo proceso con un token en la tarea Reservar vuelo" width="560" height="166" loading="lazy" />

*El punto naranja es el token: el vuelo ya se ha buscado y se está reservando.*

El token no forma parte del dibujo. Es una manera de leerlo, y sirve para todo lo que viene después: cada vez que dudes de qué hace un diagrama, sigue el token.

## Un diagrama, muchos viajes

El diagrama es el plan. Cada vez que alguien pide un viaje, el plan se pone en marcha otra vez, y a cada una de esas veces se la llama **instancia**. Si programas en Java, el diagrama es la clase y la instancia, el objeto.

<img src="/img/cursos/bpmn/01-primer-proceso/instancias.svg" alt="El mismo proceso con dos tokens: uno en Buscar vuelo y otro en Reservar vuelo" width="560" height="166" loading="lazy" />

*Dos viajes a la vez: el de Ana espera la reserva y el de Luis todavía busca vuelo. Son dos instancias, cada una con su token, y no se estorban.*

## Lo que hay dentro del archivo

Un `.bpmn` es un archivo de texto en XML. No hace falta escribirlo a mano, pero conviene saber qué tiene. Esta es la parte del proceso, sin las líneas que repiten las flechas dentro de cada elemento:

```xml
<bpmn:process id="reserva-viaje" name="Reserva de viaje" isExecutable="true">
  <bpmn:startEvent id="inicio" name="Viaje solicitado" />
  <bpmn:task id="buscar" name="Buscar vuelo" />
  <bpmn:task id="reservar" name="Reservar vuelo" />
  <bpmn:endEvent id="fin" name="Viaje reservado" />
  <bpmn:sequenceFlow id="f1" sourceRef="inicio" targetRef="buscar" />
  <bpmn:sequenceFlow id="f2" sourceRef="buscar" targetRef="reservar" />
  <bpmn:sequenceFlow id="f3" sourceRef="reservar" targetRef="fin" />
</bpmn:process>
```

- **`id`** es el nombre para la máquina, y **`name`**, el que se ve en el dibujo.
- **`isExecutable`** dice si el proceso es para ejecutarlo o solo para explicarlo.
- Después de esta parte va otra con las posiciones de cada figura.

Como es texto, se guarda en Git igual que el código.

## Dibujarlo en Camunda Modeler

Camunda Modeler es gratis y funciona sin conexión ni cuenta. Se descarga de [camunda.com](https://camunda.com/download/modeler/).

1. En la pantalla de inicio, elige **BPMN diagram** en el grupo de Camunda 8. El de Camunda 7 crea diagramas para la versión anterior.
2. Aparece un evento de inicio. Haz clic en él y, en los iconos que salen al lado, elige el rectángulo: añade una tarea ya unida por su flecha.
3. Haz doble clic en la tarea y escribe su nombre.
4. Repite con las demás. Para acabar, elige el círculo de borde grueso (*Append end event*).
5. Guarda con `Ctrl+S` (`Cmd+S` en macOS).

Para unir dos elementos que ya están en el dibujo, haz clic en el primero, elige la flecha (*Connect to other element*) y haz clic en el segundo.

En la documentación, el programa sale también como *Desktop Modeler*. Es el mismo.

<div class="aviso consejo">
<p class="aviso-titulo">Ver moverse el token</p>

El [simulador de bpmn.io](https://bpmn-io.github.io/bpmn-js-token-simulation/modeler.html) funciona en el navegador: arrastra tu archivo, activa *Token Simulation* y pulsa el botón del inicio. También existe como complemento de Camunda Modeler.

</div>

## Qué hace Camunda con esto

| En el diagrama | En BPMN | En Camunda 8.10 |
|---|---|---|
| Tarea sin tipo | Vale | Pasa de largo |
| Sin evento de inicio | Vale, si tampoco hay fin | Lo rechaza |
| Sin evento de fin | Vale, si tampoco hay inicio | El camino acaba ahí |
| Dos inicios sin tipo | Vale | Lo rechaza |

Al desplegar un diagrama sin inicio, Camunda lo rechaza con `Must have at least one start event`. Con dos inicios sin tipo, dice `Multiple none start events are not allowed`.

Las tareas de este capítulo **no tienen tipo**. Valen para dibujar y para leer el diagrama siguiendo el token, pero Camunda no sabe quién las hace: si lo ejecutas, el token no espera en ellas y sigue adelante. En el capítulo 05 se les pone tipo, y entonces sí espera.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

Pon siempre un inicio y un fin, aunque BPMN deje quitarlos. Sin ellos, quien lee no sabe qué arranca el proceso ni cómo acaba.

</div>

## Práctica

Un cliente pide un presupuesto. La agencia busca opciones, calcula el precio y le envía el presupuesto. Dibújalo desde cero.

- [ ] En Camunda Modeler, crea un diagrama de BPMN para Camunda 8 y guárdalo como `presupuesto.bpmn`.
- [ ] Llama al inicio `Presupuesto pedido`.
- [ ] Añade tres tareas, en este orden: `Buscar opciones`, `Calcular precio` y `Enviar presupuesto`.
- [ ] Termina con un evento de fin llamado `Presupuesto enviado`.
- [ ] Guarda. Compara tu diagrama con la solución.
- [ ] Borra la flecha que va de `Calcular precio` a `Enviar presupuesto` y sigue el token. ¿Hasta dónde llega? Deshazlo con `Ctrl+Z`.

<details class="aviso ejemplo">
<summary>Solución</summary>

<img src="/img/cursos/bpmn/01-primer-proceso/solucion.svg" alt="Presupuesto pedido, Buscar opciones, Calcular precio, Enviar presupuesto y Presupuesto enviado, en línea" width="690" height="170" loading="lazy" />

Al borrar la flecha, el token se queda sin camino después de `Calcular precio`, y a `Enviar presupuesto` no llega nadie.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿En qué se diferencian una tarea y un evento?</summary>

La tarea es un trabajo que se hace. El evento es algo que ocurre.

</details>

<details class="aviso pregunta">
<summary>¿Cómo distingues el inicio del fin, si los dos son círculos?</summary>

Por el borde: fino en el inicio y grueso en el fin.

</details>

<details class="aviso pregunta">
<summary>Hay tres clientes con su reserva a medias. ¿Cuántos diagramas hay? ¿Y cuántas instancias?</summary>

Un diagrama y tres instancias, cada una con su token.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace el token al llegar a una tarea?</summary>

Espera a que la tarea termine y sigue por la flecha. En Camunda, solo si la tarea tiene tipo.

</details>

<details class="aviso pregunta">
<summary>Ejecutas en Camunda un proceso con tareas sin tipo. ¿Qué pasa?</summary>

Que el token las atraviesa sin esperar y la instancia termina enseguida. Camunda no sabe quién tiene que hacerlas.

</details>

## Para la chuleta

<img src="/img/cursos/bpmn/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| Círculo fino | Inicio: qué lo arranca |
| Rectángulo | Tarea: un trabajo |
| Flecha | Qué va después |
| Círculo grueso | Fin: cómo acaba |
| Token | Por dónde va |
| Instancia | Cada vez que se ejecuta |
| Tarea sin tipo | Camunda pasa de largo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Camunda 8, en inglés: [introducción a BPMN](https://docs.camunda.io/docs/components/modeler/bpmn/bpmn-primer/), [eventos sin tipo](https://docs.camunda.io/docs/components/modeler/bpmn/none-events/), [tareas sin tipo](https://docs.camunda.io/docs/components/modeler/bpmn/undefined-tasks/), [modelos legibles](https://docs.camunda.io/docs/components/best-practices/modeling/creating-readable-process-models/) y [tu primer diagrama](https://docs.camunda.io/docs/components/modeler/desktop-modeler/model-your-first-diagram/).
- Los diagramas son propios, dibujados con [bpmn-js](https://github.com/bpmn-io/bpmn-js), de bpmn.io.

</details>
