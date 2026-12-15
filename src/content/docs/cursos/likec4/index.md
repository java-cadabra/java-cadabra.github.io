---
title: "Tutorial de LikeC4"
description: "Aprende a describir la arquitectura como código con LikeC4, modelando paso a paso un sistema real de microservicios."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **LikeC4 1.61.1**, escrito a partir de su [documentación oficial](https://likec4.dev/). Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso.

Las prácticas modelan [sistema-reservas-viaje](https://github.com/java-cadabra/sistema-reservas-viaje): seis microservicios Spring Boot orquestados por Camunda 8. Cada una parte de la anterior, así que al terminar tendrás el modelo completo. Para hacerlas, clona el repositorio y trabaja en una rama propia.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. La sintaxis de los que ya están se recoge en la [chuleta](/cursos/likec4/chuleta/).

## Parte 1 · El modelo

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/likec4/01-primeros-pasos/) | qué es la arquitectura como código, el editor (VS Code o IntelliJ), el primer modelo y verlo con `likec4 start` |
| 02 | [La especificación](/cursos/likec4/02-especificacion/) | tipos de elemento y de relación, tags y colores propios |
| 03 | [El modelo](/cursos/likec4/03-modelo/) <span class="chip chip-borrador">borrador</span> | elementos, jerarquía, propiedades y metadatos |
| 04 | [Relaciones](/cursos/likec4/04-relaciones/) <span class="chip chip-borrador">borrador</span> | relaciones con tipo, título y tecnología; relaciones dentro de la jerarquía |
| 05 | [Nombres y varios archivos](/cursos/likec4/05-nombres-y-varios-archivos/) <span class="chip chip-borrador">borrador</span> | ámbito, nombres ambiguos, nombres completos y `extend` |

## Parte 2 · Las vistas

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 06 | [Vistas y predicados](/cursos/likec4/06-vistas-y-predicados/) <span class="chip chip-borrador">borrador</span> | vistas de elemento, `include` y `exclude`, `*`, `.*`, `.**` y `where` |
| 07 | [Estilos, notaciones y Markdown](/cursos/likec4/07-estilos-notaciones-y-markdown/) <span class="chip chip-borrador">borrador</span> | estilos del modelo y de las vistas, iconos, notaciones, descripciones y enlaces |
| 08 | [Layout y organización](/cursos/likec4/08-layout-y-organizacion/) <span class="chip chip-borrador">borrador</span> | layout automático y manual, grupos y organizar las vistas |
| 09 | Vistas dinámicas <span class="chip chip-proximamente">próximamente</span> | pasos, respuestas, `parallel`, notas y la variante de secuencia |
| 10 | Despliegue <span class="chip chip-proximamente">próximamente</span> | nodos, instancias, relaciones físicas y vistas de despliegue |

## Parte 3 · El proyecto y las herramientas

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 11 | Configuración y proyectos <span class="chip chip-proximamente">próximamente</span> | archivos de configuración, `include` y `exclude`, varios proyectos e `import` |
| 12 | La CLI <span class="chip chip-proximamente">próximamente</span> | `validate`, `format`, `export` (PNG, JSON, draw.io) y Docker |
| 13 | Publicar y CI <span class="chip chip-proximamente">próximamente</span> | `build`, la ruta base, GitHub Pages y la acción de GitHub |
| 14 | Planificar cambios con diffs <span class="chip chip-proximamente">próximamente</span> | `diff`, añadir y quitar, y aplicar los cambios |

## Parte 4 · Avanzado (opcional)

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 15 | Incrustar diagramas en una aplicación <span class="chip chip-proximamente">próximamente</span> | Vite, React, web components, configuración de la aplicación y personalización |
| 16 | El modelo en código <span class="chip chip-proximamente">próximamente</span> | Model API, builder, edición y generación de código |
| 17 | IA y MCP <span class="chip chip-proximamente">próximamente</span> | el servidor MCP, las skills de agentes y `likec4-forja` |

## Licencia

Este curso adapta la [documentación oficial de LikeC4](https://likec4.dev/) y usa algunas de sus imágenes, con su [licencia MIT](/licencias/likec4.txt): Copyright (c) 2023-2026 Denis Davydkov. No es un curso oficial ni tiene relación con el proyecto LikeC4.
