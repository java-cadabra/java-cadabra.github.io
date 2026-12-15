---
title: "Tutorial de ArchUnit"
description: "Aprende a proteger la arquitectura de una aplicación Java con tests, desde la primera regla hasta un proyecto real."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **ArchUnit 1.5.1**, escrito a partir de su [guía oficial](https://www.archunit.org/userguide/html/000_Index.html). Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso.

Las prácticas se hacen sobre [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales): una aplicación pequeña de Spring Boot con arquitectura hexagonal y unos cuantos fallos de arquitectura puestos a propósito, que irás descubriendo con tus reglas. Para hacerlas, clona el repositorio y trabaja en la rama `tutorial/archunit`.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en los que ya están se recoge en la [chuleta](/cursos/archunit/chuleta/).

## Parte 1 · Las reglas

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/archunit/01-primeros-pasos/) | qué es ArchUnit, la dependencia, la primera regla y cómo se lee un fallo |
| 02 | [Paquetes y dependencias](/cursos/archunit/02-paquetes-y-dependencias/) <span class="chip chip-borrador">borrador</span> | patrones de paquete, quién puede depender de quién y explicar el motivo de una regla |
| 03 | [Nombres, anotaciones y herencia](/cursos/archunit/03-nombres-anotaciones-y-herencia/) <span class="chip chip-borrador">borrador</span> | reglas sobre cómo se llaman las clases, qué anotaciones llevan y de quién heredan |
| 04 | [Métodos, campos y reglas generales](/cursos/archunit/04-metodos-campos-y-reglas-generales/) <span class="chip chip-borrador">borrador</span> | reglas sobre miembros y las reglas de codificación ya hechas |

## Parte 2 · La arquitectura

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 05 | Capas <span class="chip chip-proximamente">próximamente</span> | `layeredArchitecture()` |
| 06 | Arquitectura de cebolla <span class="chip chip-proximamente">próximamente</span> | `onionArchitecture()`: dominio, aplicación y adaptadores |
| 07 | Slices y ciclos <span class="chip chip-proximamente">próximamente</span> | dividir el código en porciones sin ciclos ni dependencias entre ellas |

## Parte 3 · En un proyecto real

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 08 | Ignorar y congelar <span class="chip chip-proximamente">próximamente</span> | convivir con infracciones conocidas sin dejar pasar nuevas |
| 09 | JUnit y configuración <span class="chip chip-proximamente">próximamente</span> | agrupar reglas, la caché y `archunit.properties` |
| 10 | Core API y reglas propias <span class="chip chip-proximamente">próximamente</span> | predicados y condiciones a medida |
| 11 | Llevarlo a sistema-reservas-viaje <span class="chip chip-proximamente">próximamente</span> | actualizar ArchUnit y descubrir las infracciones de un proyecto real |

## Parte 4 · Avanzado (opcional)

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 12 | Importación y clases que faltan <span class="chip chip-proximamente">próximamente</span> | opciones de importación y resolución de clases |
| 13 | Módulos, PlantUML y métricas <span class="chip chip-proximamente">próximamente</span> | un diagrama como regla y las métricas de arquitectura |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 12 tarjetas con la sintaxis de cada capítulo (Empezar, Reglas, Paquetes, Dependencias, Clases, Miembros, Capas y cebolla, Slices y ciclos, Ignorar y congelar, JUnit y configuración, Reglas propias, Avanzado). Ya hay 6 de 12 abiertas; las que llevan candado se abren al publicarse su capítulo. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/archunit/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/archunit/premio/premio.svg"><img src="/img/cursos/archunit/premio/premio.svg" alt="Chuleta completa de ArchUnit" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

Este curso adapta la [guía oficial de ArchUnit](https://www.archunit.org/userguide/html/000_Index.html), con su [licencia Apache 2.0](/licencias/archunit.txt). No es un curso oficial ni tiene relación con el proyecto ArchUnit.
