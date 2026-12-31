---
title: "Tutorial de AssertJ"
description: "Aprende a escribir aserciones con AssertJ que se leen como una frase y explican por qué falla un test, sobre una aplicación real."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **AssertJ Core 3.27.7**, la versión que trae Spring Boot 4.2.0, escrito a partir de su [guía oficial](https://docs.assertj.dev/assertj-core/3.27/). Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso. Conviene haber hecho antes el [curso de JUnit](/cursos/junit/), al menos los dos primeros capítulos.

Las prácticas se hacen sobre [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales): una aplicación pequeña de Spring Boot con arquitectura hexagonal y pocos tests. En cada capítulo escribes algunos de los que faltan. Para hacerlas, clona el repositorio y crea tu rama desde la etiqueta `base-1`: `git switch -c tutorial/assertj base-1`.

El curso está completo, y los capítulos que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/assertj/chuleta/).

## Parte 1 · Escribir aserciones

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/assertj/01-primeros-pasos/) <span class="chip chip-borrador">borrador</span> | `assertThat`, el autocompletado, encadenar, `as` y el test que no comprueba nada |
| 02 | [Textos, números y fechas](/cursos/assertj/02-textos-numeros-y-fechas/) <span class="chip chip-borrador">borrador</span> | las aserciones de cada tipo, los márgenes y `Optional` |
| 03 | [Excepciones](/cursos/assertj/03-excepciones/) <span class="chip chip-borrador">borrador</span> | `assertThatThrownBy`, `assertThatExceptionOfType`, el mensaje y la causa |

## Parte 2 · Listas y objetos

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 04 | [Listas](/cursos/assertj/04-listas/) <span class="chip chip-borrador">borrador</span> | la familia `contains…`, con orden y sin él |
| 05 | [Filtrar y extraer](/cursos/assertj/05-filtrar-y-extraer/) <span class="chip chip-borrador">borrador</span> | `extracting`, `filteredOn`, `allSatisfy` y `singleElement` |
| 06 | [Comparar objetos](/cursos/assertj/06-comparar-objetos/) <span class="chip chip-borrador">borrador</span> | la comparación recursiva, campo a campo |

## Parte 3 · Fallos que ayudan

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 07 | [Ver todos los fallos](/cursos/assertj/07-ver-todos-los-fallos/) <span class="chip chip-borrador">borrador</span> | las soft assertions |
| 08 | [Mensajes a medida](/cursos/assertj/08-mensajes-a-medida/) <span class="chip chip-borrador">borrador</span> | `withFailMessage`, la representación y la configuración |

## Parte 4 · En un proyecto real

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 09 | [Aserciones propias](/cursos/assertj/09-aserciones-propias/) <span class="chip chip-borrador">borrador</span> | `Condition` y una clase `VisitaAssert` |
| 10 | [De JUnit a AssertJ](/cursos/assertj/10-de-junit-a-assertj/) <span class="chip chip-borrador">borrador</span> | convertir tests con OpenRewrite, repasarlos y encontrar aserciones olvidadas con SpotBugs |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 11 tarjetas con la sintaxis de cada capítulo (Empezar, Textos, booleanos y as, Números, fechas y Optional, Excepciones, Listas, Filtrar y extraer, Comparar objetos, Ver todos los fallos, Mensajes a medida, Aserciones propias, De JUnit a AssertJ). Ya están todas abiertas. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/assertj/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/assertj/premio/premio.svg"><img src="/img/cursos/assertj/premio/premio.svg" alt="Chuleta completa de AssertJ, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/assertj/premio/premio-2.svg"><img src="/img/cursos/assertj/premio/premio-2.svg" alt="Chuleta completa de AssertJ, hoja 2" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/assertj/premio/premio-3.svg"><img src="/img/cursos/assertj/premio/premio-3.svg" alt="Chuleta completa de AssertJ, hoja 3" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

Este curso adapta la [guía oficial de AssertJ](https://docs.assertj.dev/assertj-core/3.27/), con su [licencia Apache 2.0](/licencias/assertj.txt). No es un curso oficial ni tiene relación con el proyecto AssertJ, al que pertenece el logo.
