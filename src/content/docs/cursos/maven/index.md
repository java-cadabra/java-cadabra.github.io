---
title: "Tutorial de Maven"
description: "Aprende a crear y construir proyectos Java con Maven 3.10: el pom.xml, el ciclo de vida, las dependencias, los plugins y los proyectos con varios módulos."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **Maven 3.10**, con texto, ejemplos y diagramas propios, contrastado con la [documentación oficial](https://maven.apache.org/guides/). Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso.

Cada práctica es un proyecto pequeño, y algunos ya vienen rotos: hay que leer lo que dice Maven y arreglarlos. Un script los prepara en una carpeta nueva. Hacen falta el JDK 25, Maven 3.10 y una terminal; en Windows, Git Bash para los scripts.

Avisa de lo que cambia respecto a Maven 3.9, y el último capítulo mira a Maven 4.

Están los 12 capítulos; los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/maven/chuleta/).

## Parte 1 · Lo de cada día

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/maven/01-primeros-pasos/) <span class="chip chip-borrador">borrador</span> | crear un proyecto, compilarlo, empaquetarlo y el *wrapper* |
| 02 | [El pom.xml](/cursos/maven/02-el-pom/) <span class="chip chip-borrador">borrador</span> | coordenadas, versión de Java, propiedades y carpetas |
| 03 | [El ciclo de vida](/cursos/maven/03-el-ciclo-de-vida/) <span class="chip chip-borrador">borrador</span> | qué hace cada fase: `compile`, `test`, `package`, `verify`, `install` |
| 04 | [Dependencias](/cursos/maven/04-dependencias/) <span class="chip chip-borrador">borrador</span> | añadirlas, ámbitos (`scope`) y repositorios |

## Parte 2 · Controlar el proyecto

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 05 | [Conflictos de versiones](/cursos/maven/05-conflictos-de-versiones/) <span class="chip chip-borrador">borrador</span> | dependencias transitivas, `dependency:tree` y exclusiones |
| 06 | [Plugins](/cursos/maven/06-plugins/) <span class="chip chip-borrador">borrador</span> | *goals*, configuración y ejecuciones |
| 07 | [Tests](/cursos/maven/07-tests/) <span class="chip chip-borrador">borrador</span> | Surefire, Failsafe, y lanzar o saltar tests |
| 08 | [Recursos y perfiles](/cursos/maven/08-recursos-y-perfiles/) <span class="chip chip-borrador">borrador</span> | filtrado y configuración por entorno |

## Parte 3 · Proyectos grandes

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 09 | [Herencia y BOM](/cursos/maven/09-herencia-y-bom/) <span class="chip chip-borrador">borrador</span> | `parent`, `dependencyManagement` y el caso de Spring Boot |
| 10 | [Varios módulos](/cursos/maven/10-varios-modulos/) <span class="chip chip-borrador">borrador</span> | reactor, orden y compilar solo una parte |
| 11 | [Publicar y automatizar](/cursos/maven/11-publicar-y-automatizar/) <span class="chip chip-borrador">borrador</span> | `settings.xml`, `deploy` y CI |
| 12 | [Hacia Maven 4](/cursos/maven/12-hacia-maven-4/) <span class="chip chip-borrador">borrador</span> | qué cambia y cómo prepararse |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 12 tarjetas con la sintaxis de cada capítulo (Empezar, Pom, Ciclo de vida, Dependencias, Conflictos, Plugins, Tests, Recursos y perfiles, Herencia y bom, Módulos, Publicar, Maven 4). Ya están todas abiertas. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/maven/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/maven/premio/premio.svg"><img src="/img/cursos/maven/premio/premio.svg" alt="Chuleta completa de Maven, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/maven/premio/premio-2.svg"><img src="/img/cursos/maven/premio/premio-2.svg" alt="Chuleta completa de Maven, hoja 2" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/maven/premio/premio-3.svg"><img src="/img/cursos/maven/premio/premio-3.svg" alt="Chuleta completa de Maven, hoja 3" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

El texto, los ejemplos y los diagramas de este curso son propios. Las fuentes de cada capítulo están enlazadas al final y son de sus autores ([detalle](/licencias/maven.txt)). No es un curso oficial ni tiene relación con The Apache Software Foundation. Apache Maven y Maven son marcas de The Apache Software Foundation.
