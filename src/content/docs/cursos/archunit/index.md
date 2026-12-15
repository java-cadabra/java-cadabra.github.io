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
| 02 | [Paquetes y dependencias](/cursos/archunit/02-paquetes-y-dependencias/) <small>borrador</small> | patrones de paquete, quién puede depender de quién y explicar el motivo de una regla |
| 03 | [Nombres, anotaciones y herencia](/cursos/archunit/03-nombres-anotaciones-y-herencia/) <small>borrador</small> | reglas sobre cómo se llaman las clases, qué anotaciones llevan y de quién heredan |
| 04 | [Métodos, campos y reglas generales](/cursos/archunit/04-metodos-campos-y-reglas-generales/) <small>borrador</small> | reglas sobre miembros y las reglas de codificación ya hechas |

## Parte 2 · La arquitectura

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 05 | Capas <small>próximamente</small> | `layeredArchitecture()` |
| 06 | Arquitectura de cebolla <small>próximamente</small> | `onionArchitecture()`: dominio, aplicación y adaptadores |
| 07 | Slices y ciclos <small>próximamente</small> | dividir el código en porciones sin ciclos ni dependencias entre ellas |

## Parte 3 · En un proyecto real

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 08 | Ignorar y congelar <small>próximamente</small> | convivir con infracciones conocidas sin dejar pasar nuevas |
| 09 | JUnit y configuración <small>próximamente</small> | agrupar reglas, la caché y `archunit.properties` |
| 10 | Core API y reglas propias <small>próximamente</small> | predicados y condiciones a medida |
| 11 | Llevarlo a sistema-reservas-viaje <small>próximamente</small> | actualizar ArchUnit y descubrir las infracciones de un proyecto real |

## Parte 4 · Avanzado (opcional)

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 12 | Importación y clases que faltan <small>próximamente</small> | opciones de importación y resolución de clases |
| 13 | Módulos, PlantUML y métricas <small>próximamente</small> | un diagrama como regla y las métricas de arquitectura |

## Licencia

Este curso adapta la [guía oficial de ArchUnit](https://www.archunit.org/userguide/html/000_Index.html), con su [licencia Apache 2.0](/licencias/archunit.txt). No es un curso oficial ni tiene relación con el proyecto ArchUnit.
