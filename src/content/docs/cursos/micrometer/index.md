---
title: "Tutorial de Micrometer"
description: "Aprende a medir una aplicación Spring Boot con Micrometer, desde la primera métrica hasta contadores, gauges y temporizadores con sus etiquetas."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **Micrometer 1.18.0**, el que trae Spring Boot 4.2.0, escrito a partir de su [documentación oficial](https://docs.micrometer.io/micrometer/reference/). Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso.

Las prácticas se hacen sobre [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales): una aplicación pequeña de Spring Boot con arquitectura hexagonal que programa visitas y pide analíticas a un laboratorio simulado, que falla una de cada tres veces. Empieza sin ninguna métrica y en cada capítulo se mide algo más. Para hacerlas, clona el repositorio y crea tu rama desde la etiqueta `base-1`: `git switch -c tutorial/micrometer base-1`.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/micrometer/chuleta/).

## Parte 1 · Medir

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/micrometer/01-primeros-pasos/) <span class="chip chip-borrador">borrador</span> | qué es una métrica, Actuator y las que ya vienen hechas |
| 02 | [Contadores](/cursos/micrometer/02-contadores/) <span class="chip chip-borrador">borrador</span> | `Counter`, dónde sumar y qué no contar |
| 03 | [Nombres y etiquetas](/cursos/micrometer/03-nombres-y-etiquetas/) <span class="chip chip-borrador">borrador</span> | convención de nombres, etiquetas y etiquetas comunes |
| 04 | [Gauges](/cursos/micrometer/04-gauges/) <span class="chip chip-borrador">borrador</span> | medir valores que suben y bajan |
| 05 | [Temporizadores](/cursos/micrometer/05-temporizadores/) <span class="chip chip-borrador">borrador</span> | `Timer`, `Timer.Sample` y `@Timed` |

## Parte 2 · Prometheus y Grafana

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 06 | Prometheus <span class="chip chip-proximamente">próximamente</span> | publicar las métricas y recogerlas con Docker |
| 07 | Histogramas y percentiles <span class="chip chip-proximamente">próximamente</span> | percentiles, histogramas y SLO |
| 08 | Un panel en Grafana <span class="chip chip-proximamente">próximamente</span> | las consultas y las gráficas de la clínica |
| 09 | Filtros y cardinalidad <span class="chip chip-proximamente">próximamente</span> | `MeterFilter` y las etiquetas que se desbordan |

## Parte 3 · Observaciones

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 10 | Observation y @Observed <span class="chip chip-proximamente">próximamente</span> | una instrumentación para métrica y traza |
| 11 | Convenciones y tests <span class="chip chip-proximamente">próximamente</span> | nombres propios y comprobar lo que se mide |

## Parte 4 · Trazas

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 12 | Trazas con Zipkin <span class="chip chip-proximamente">próximamente</span> | Micrometer Tracing, spans y Zipkin con Docker |
| 13 | Trazas en los logs <span class="chip chip-proximamente">próximamente</span> | los identificadores de traza y span en cada línea |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 12 tarjetas con la sintaxis de cada capítulo (Empezar, Consultar, Contadores, Nombres y etiquetas, Gauges, Temporizadores, Prometheus, Percentiles, Grafana, Filtros, Observaciones, Trazas). Ya hay 6 de 12 abiertas; las que llevan candado se abren al publicarse su capítulo. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/micrometer/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/micrometer/premio/premio.svg"><img src="/img/cursos/micrometer/premio/premio.svg" alt="Chuleta completa de Micrometer, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/micrometer/premio/premio-2.svg"><img src="/img/cursos/micrometer/premio/premio-2.svg" alt="Chuleta completa de Micrometer, hoja 2" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

Este curso adapta la [documentación oficial de Micrometer](https://docs.micrometer.io/micrometer/reference/), con su [licencia Apache 2.0](/licencias/micrometer.txt). No es un curso oficial ni tiene relación con el proyecto Micrometer.
