---
title: "Tutorial de Mockito"
description: "Aprende a probar una clase de Java sin depender de las demás con Mockito, y a saber cuándo no conviene usar un mock."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **Mockito 5.25.0**, escrito a partir de su [documentación oficial](https://javadoc.io/doc/org.mockito/mockito-core/5.25.0/org.mockito/org/mockito/Mockito.html) y de su [wiki](https://github.com/mockito/mockito/wiki). Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso. También responde a una pregunta que se olvida a menudo: si hace falta un mock.

Conviene haber hecho antes el [curso de JUnit](/cursos/junit/), al menos los tres primeros capítulos, y el primero del [de AssertJ](/cursos/assertj/).

Las prácticas se hacen sobre [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales): una aplicación pequeña de Spring Boot con arquitectura hexagonal y pocos tests. Para hacerlas, clona el repositorio, crea tu rama desde la etiqueta `base-1` con `git switch -c tutorial/mockito base-1` y añade `<mockito.version>5.25.0</mockito.version>` a las `<properties>` del `pom.xml`.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/mockito/chuleta/).

## Parte 1 · Lo básico

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/mockito/01-primeros-pasos/) <span class="chip chip-borrador">borrador</span> | qué es un mock, `when`, `verify` y qué no conviene simular |
| 02 | [Mockito con JUnit](/cursos/mockito/02-mockito-con-junit/) <span class="chip chip-borrador">borrador</span> | `@Mock`, `@InjectMocks` y las respuestas que sobran |
| 03 | [Verificar llamadas](/cursos/mockito/03-verificar-llamadas/) <span class="chip chip-borrador">borrador</span> | `times`, `never`, el orden y no pasarse verificando |
| 04 | Los argumentos <span class="chip chip-proximamente">próximamente</span> | los matchers, `ArgumentCaptor` y `assertArg` |

## Parte 2 · Respuestas

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 05 | Fallos y respuestas seguidas <span class="chip chip-proximamente">próximamente</span> | `thenThrow`, varias respuestas y la familia `doThrow` |
| 06 | Respuestas calculadas <span class="chip chip-proximamente">próximamente</span> | `thenAnswer` y los valores por defecto |

## Parte 3 · Cuándo sí y cuándo no

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 07 | ¿Mock, objeto real o doble propio? <span class="chip chip-proximamente">próximamente</span> | los tipos ajenos, los tests frágiles y los dobles en memoria |
| 08 | Spies <span class="chip chip-proximamente">próximamente</span> | simular solo una parte de un objeto, y sus trampas |
| 09 | Estáticos, constructores y finales <span class="chip chip-proximamente">próximamente</span> | cómo se simulan y qué dice eso del diseño |

## Parte 4 · En un proyecto real

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 10 | Tests que se leen y se depuran <span class="chip chip-proximamente">próximamente</span> | el estilo BDD, `lenient`, `reset` y el diagnóstico |
| 11 | Mockito con Spring Boot <span class="chip chip-proximamente">próximamente</span> | `@MockitoBean` y el agente de Java |
| 12 | Revisar los mocks de un proyecto real <span class="chip chip-proximamente">próximamente</span> | Spring PetClinic: qué mocks sobran, cuáles se justifican y un test nuevo |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 12 tarjetas con la sintaxis de cada capítulo (Empezar, ¿hace falta un mock?, Mockito con JUnit, Verificar llamadas, Los argumentos, Fallos y respuestas seguidas, Respuestas calculadas, Mock, objeto real o doble propio, Spies, Estáticos, constructores y finales, Tests que se leen y se depuran, Spring boot). Ya hay 4 de 12 abiertas; las que llevan candado se abren al publicarse su capítulo. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/mockito/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/mockito/premio/premio.svg"><img src="/img/cursos/mockito/premio/premio.svg" alt="Chuleta completa de Mockito, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/mockito/premio/premio-2.svg"><img src="/img/cursos/mockito/premio/premio-2.svg" alt="Chuleta completa de Mockito, hoja 2" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/mockito/premio/premio-3.svg"><img src="/img/cursos/mockito/premio/premio-3.svg" alt="Chuleta completa de Mockito, hoja 3" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

Este curso adapta la [documentación oficial de Mockito](https://javadoc.io/doc/org.mockito/mockito-core/5.25.0/org.mockito/org/mockito/Mockito.html), con su [licencia MIT](/licencias/mockito.txt). No es un curso oficial ni tiene relación con el proyecto Mockito, al que pertenece el logo.
