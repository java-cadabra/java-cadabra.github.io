---
title: "Tutorial de BPMN, DMN y FEEL"
description: "Aprende a dibujar procesos con BPMN, a ejecutarlos en Camunda 8.10, a tomar decisiones con tablas DMN y a escribir expresiones en FEEL."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **BPMN, DMN y FEEL**, con texto, ejemplos y diagramas propios, contrastado con la [documentación de Camunda 8](https://docs.camunda.io/docs/components/modeler/bpmn/). BPMN dibuja el proceso, DMN toma las decisiones y FEEL es el lenguaje de las expresiones. Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso.

Todas las prácticas van de una agencia que reserva viajes, y no hace falta saber nada de procesos. Para la primera parte basta con [Camunda Modeler](https://camunda.com/download/modeler/), que es gratis.

El curso separa siempre lo que existe en la notación de lo que ejecuta **Camunda 8.10**.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/bpmn/chuleta/).

## Parte 1 · Dibujar

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primer proceso](/cursos/bpmn/01-primer-proceso/) <span class="chip chip-borrador">borrador</span> | inicio, tareas, flechas, fin y el recorrido del token |
| 02 | [Diagramas que se leen](/cursos/bpmn/02-diagramas-que-se-leen/) <span class="chip chip-borrador">borrador</span> | nombres, orden y qué dejar fuera |
| 03 | [Gateways](/cursos/bpmn/03-gateways/) <span class="chip chip-borrador">borrador</span> | un camino, varios o todos, y cómo se unen |
| 04 | [Pools, lanes y mensajes](/cursos/bpmn/04-pools-lanes-y-mensajes/) <span class="chip chip-borrador">borrador</span> | quién hace qué y cómo hablan dos participantes |

## Parte 2 · Ejecutar

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 05 | Tipos de tarea <span class="chip chip-proximamente">próximamente</span> | del dibujo al proceso ejecutable |
| 06 | FEEL: condiciones <span class="chip chip-proximamente">próximamente</span> | variables, comparaciones, condiciones y `null` |
| 07 | FEEL: listas, contextos y fechas <span class="chip chip-proximamente">próximamente</span> | filtrar, recorrer y calcular |

## Parte 3 · Decidir

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 08 | Tablas de decisión <span class="chip chip-proximamente">próximamente</span> | entradas, reglas, salidas y políticas de aciertos |
| 09 | Decisiones en el proceso <span class="chip chip-proximamente">próximamente</span> | DRD y la tarea de regla de negocio |

## Parte 4 · Reaccionar

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 10 | Mensajes y temporizadores <span class="chip chip-proximamente">próximamente</span> | esperar una respuesta y poner plazos |
| 11 | Errores y escalados <span class="chip chip-proximamente">próximamente</span> | salirse del camino previsto |
| 12 | Subprocesos, señales y condicionales <span class="chip chip-proximamente">próximamente</span> | agrupar, reutilizar y reaccionar a datos |
| 13 | Multiinstancia <span class="chip chip-proximamente">próximamente</span> | repetir por cada elemento de una lista |
| 14 | Compensación <span class="chip chip-proximamente">próximamente</span> | deshacer lo que ya terminó |
| 15 | Proyecto final <span class="chip chip-proximamente">próximamente</span> | la reserva completa y lo que Camunda no ejecuta |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 15 tarjetas con la sintaxis de cada capítulo (Proceso, Nombres, Gateways, Participantes, Tareas, FEEL: condiciones, FEEL: listas y fechas, Tablas DMN, Decisiones en el proceso, Esperar, Errores, Subprocesos, Repetir, Deshacer, No se ejecuta). Ya hay 4 de 15 abiertas; las que llevan candado se abren al publicarse su capítulo. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/bpmn/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/bpmn/premio/premio.svg"><img src="/img/cursos/bpmn/premio/premio.svg" alt="Chuleta completa de BPMN, DMN y FEEL, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/bpmn/premio/premio-2.svg"><img src="/img/cursos/bpmn/premio/premio-2.svg" alt="Chuleta completa de BPMN, DMN y FEEL, hoja 2" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/bpmn/premio/premio-3.svg"><img src="/img/cursos/bpmn/premio/premio-3.svg" alt="Chuleta completa de BPMN, DMN y FEEL, hoja 3" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

El texto, los ejemplos y los diagramas de este curso son propios. Los diagramas están dibujados con [bpmn-js](https://github.com/bpmn-io/bpmn-js), de [bpmn.io](https://bpmn.io), y por eso llevan su marca. Las fuentes de cada capítulo están enlazadas al final y son de sus autores ([detalle](/licencias/bpmn.txt)). No es un curso oficial ni tiene relación con Camunda ni con el Object Management Group. Camunda es una marca de Camunda Services GmbH, y BPMN y DMN, del Object Management Group.
