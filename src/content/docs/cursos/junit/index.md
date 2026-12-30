---
title: "Tutorial de JUnit"
description: "Aprende a escribir tests en Java con JUnit 6, desde el primer test hasta los parametrizados, repetidos y dinámicos, sobre una aplicación real."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **JUnit 6.1.3**, escrito a partir de su [guía oficial](https://docs.junit.org/6.1.3/). Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso.

Las prácticas se hacen sobre [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales): una aplicación pequeña de Spring Boot con arquitectura hexagonal y pocos tests. En cada capítulo escribes algunos de los que faltan. Para hacerlas, clona el repositorio y crea tu rama desde la etiqueta `base-1`: `git switch -c tutorial/junit base-1`.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/junit/chuleta/).

## Parte 1 · Escribir tests

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/junit/01-primeros-pasos/) <span class="chip chip-borrador">borrador</span> | qué es JUnit, la dependencia, el primer `@Test`, lanzarlo con Maven y leer un fallo |
| 02 | [Aserciones y excepciones](/cursos/junit/02-aserciones-y-excepciones/) <span class="chip chip-borrador">borrador</span> | `assertAll`, `assertThrows` y mensajes que ayudan |
| 03 | [Organizar los tests](/cursos/junit/03-organizar-los-tests/) <span class="chip chip-borrador">borrador</span> | ciclo de vida, nombres visibles y `@Nested` |

## Parte 2 · Un test, muchos casos

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 04 | [Tests parametrizados](/cursos/junit/04-tests-parametrizados/) <span class="chip chip-borrador">borrador</span> | `@ValueSource`, `@EnumSource` y `@CsvSource` |
| 05 | [Parametrizados a fondo](/cursos/junit/05-parametrizados-a-fondo/) <span class="chip chip-borrador">borrador</span> | `@MethodSource`, conversión de argumentos y clases parametrizadas |
| 06 | [Repetidos y dinámicos](/cursos/junit/06-repetidos-y-dinamicos/) <span class="chip chip-borrador">borrador</span> | `@RepeatedTest` y `@TestFactory` |

## Parte 3 · Controlar la ejecución

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 07 | Cuándo se ejecuta un test <span class="chip chip-proximamente">próximamente</span> | suposiciones, `@Disabled` y condiciones |
| 08 | Etiquetas, orden y timeouts <span class="chip chip-proximamente">próximamente</span> | `@Tag`, `@Order`, `@Timeout` y la configuración |
| 09 | Extensiones <span class="chip chip-proximamente">próximamente</span> | `@TempDir`, inyectar parámetros y una extensión propia |

## Parte 4 · En un proyecto real

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 10 | JUnit con Spring Boot <span class="chip chip-proximamente">próximamente</span> | qué añade Spring y cuándo no hace falta |
| 11 | Llevarlo a sistema-reservas-viaje <span class="chip chip-proximamente">próximamente</span> | mejorar los tests de un proyecto real |
| 12 | Ejecución en paralelo (opcional) <span class="chip chip-proximamente">próximamente</span> | `@Execution` y recursos compartidos |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 12 tarjetas con la sintaxis de cada capítulo (Empezar, Aserciones, Excepciones, Organizar, Parametrizados, Más fuentes de argumentos, Repetidos y dinámicos, Condiciones, Etiquetas, orden y timeouts, Extensiones, Spring boot, En paralelo). Ya hay 7 de 12 abiertas; las que llevan candado se abren al publicarse su capítulo. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/junit/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/junit/premio/premio.svg"><img src="/img/cursos/junit/premio/premio.svg" alt="Chuleta completa de JUnit, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/junit/premio/premio-2.svg"><img src="/img/cursos/junit/premio/premio-2.svg" alt="Chuleta completa de JUnit, hoja 2" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/junit/premio/premio-3.svg"><img src="/img/cursos/junit/premio/premio-3.svg" alt="Chuleta completa de JUnit, hoja 3" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

Este curso adapta la [guía oficial de JUnit](https://docs.junit.org/6.1.3/), con su [licencia EPL-2.0](/licencias/junit.txt); el código fuente de este curso está en el [repositorio de la web](https://github.com/java-cadabra/java-cadabra.github.io). No es un curso oficial ni tiene relación con el proyecto JUnit. El [logo de JUnit](https://junit.org/logo/) es del equipo de JUnit, con licencia [CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/).
