---
title: "Chuleta de LikeC4"
description: "La sintaxis de LikeC4 vista hasta ahora en el curso."
sidebar: {"order": 99, "label": "Chuleta", "attrs": {"class": "icono icono-chuleta"}}
---

La sintaxis de los capítulos revisados. Debajo, la de los que siguen en borrador.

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

## Capítulos en borrador

### [03 · El modelo](/cursos/likec4/03-modelo/)

<img src="/img/cursos/likec4/comunes/03-chuleta.svg" alt="Chuleta del capítulo 03" width="853" height="326" loading="lazy" />

### [04 · Relaciones](/cursos/likec4/04-relaciones/)

<img src="/img/cursos/likec4/comunes/04-chuleta.svg" alt="Chuleta del capítulo 04" width="853" height="326" loading="lazy" />

### [05 · Nombres y varios archivos](/cursos/likec4/05-nombres-y-varios-archivos/)

<img src="/img/cursos/likec4/comunes/05-chuleta.svg" alt="Chuleta del capítulo 05" width="853" height="218" loading="lazy" />

### [06 · Vistas y predicados](/cursos/likec4/06-vistas-y-predicados/)

<img src="/img/cursos/likec4/comunes/06-chuleta.svg" alt="Chuleta del capítulo 06" width="853" height="353" loading="lazy" />

### [07 · Estilos, notaciones y Markdown](/cursos/likec4/07-estilos-notaciones-y-markdown/)

<img src="/img/cursos/likec4/comunes/07-chuleta.svg" alt="Chuleta del capítulo 07" width="853" height="472" loading="lazy" />

### [08 · Layout y organización](/cursos/likec4/08-layout-y-organizacion/)

<img src="/img/cursos/likec4/comunes/08-chuleta.svg" alt="Chuleta del capítulo 08" width="853" height="380" loading="lazy" />
