---
title: "Chuleta de LikeC4"
description: "La sintaxis de LikeC4 vista hasta ahora en el curso."
sidebar: {"order": 99, "label": "Chuleta", "attrs": {"class": "icono icono-chuleta"}}
---

La sintaxis de los capítulos publicados. Crece con cada capítulo nuevo.

<img src="/img/cursos/likec4/chuleta/likec4-cheatsheet.svg" alt="Chuleta de LikeC4 en imagen, hoja 1: El modelo" width="700" height="886" loading="lazy" />

<img src="/img/cursos/likec4/chuleta/likec4-cheatsheet-2.svg" alt="Chuleta de LikeC4 en imagen, hoja 2: Las vistas" width="700" height="886" loading="lazy" />

## Empezar

| Entrada | Qué hace | Cap. |
|---|---|---|
| `npx likec4 start` | Abre la vista previa | [01](/cursos/likec4/01-primeros-pasos/) |
| `.c4` · `.likec4` | Archivos del modelo | [01](/cursos/likec4/01-primeros-pasos/) |

## Especificación

| Entrada | Qué hace | Cap. |
|---|---|---|
| `specification { … }` | Tipos del proyecto | [01](/cursos/likec4/01-primeros-pasos/) |
| `element <tipo>` | Tipo de elemento | [02](/cursos/likec4/02-especificacion/) |
| `relationship <tipo>` | Tipo de relación | [02](/cursos/likec4/02-especificacion/) |
| `tag <nombre>` | Declara un tag | [02](/cursos/likec4/02-especificacion/) |
| `color <nombre> #AABBCC` | Color propio | [02](/cursos/likec4/02-especificacion/) |
| `style { color gray }` | Estilo común del tipo | [02](/cursos/likec4/02-especificacion/) |

## Modelo

| Entrada | Qué hace | Cap. |
|---|---|---|
| `model { … }` | Elementos y relaciones | [01](/cursos/likec4/01-primeros-pasos/) |
| `cliente = actor 'Cliente'` | Crea un elemento | [01](/cursos/likec4/01-primeros-pasos/) |

## Relaciones

| Entrada | Qué hace | Cap. |
|---|---|---|
| `a -> b 'título'` | Relación con título | [01](/cursos/likec4/01-primeros-pasos/) |
| `a .<tipo> b` | Relación de un tipo | [02](/cursos/likec4/02-especificacion/) |
| `a -[<tipo>]-> b` | Lo mismo, con corchetes | [02](/cursos/likec4/02-especificacion/) |

## Vistas

| Entrada | Qué hace | Cap. |
|---|---|---|
| `views { … }` | Bloque de vistas | [01](/cursos/likec4/01-primeros-pasos/) |
| `view index { include * }` | Vista de nivel superior | [01](/cursos/likec4/01-primeros-pasos/) |
