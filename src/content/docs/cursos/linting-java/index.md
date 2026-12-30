---
title: "Tutorial de Linting en Java"
description: "Aprende a que el build revise tu código Java: los avisos de javac, el formato, el estilo, los errores y los nulos, y qué herramientas elegir."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **linting en Java**, con texto, ejemplos y diagramas propios, contrastado con la documentación oficial de cada herramienta. Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso.

Cada práctica es un proyecto Maven pequeño, el de una clínica veterinaria, con fallos puestos a propósito: hay que leer los avisos y arreglarlos. Un script lo prepara en una carpeta nueva. Hacen falta el JDK 25, Maven 3.10 y una terminal; en algunas, también Git, y en la última, Docker. En Windows, Git Bash para los scripts.

Están los 10 capítulos; los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/linting-java/chuleta/).

## Parte 1 · Formato y estilo

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Qué es el linting](/cursos/linting-java/01-que-es-el-linting/) | formato, estilo, errores y arquitectura: quién mira qué; los avisos de `javac -Xlint` |
| 02 | [Spotless: formato sin discusiones](/cursos/linting-java/02-spotless/) | Spotless con google-java-format: comprobar, corregir y aplicarlo a un proyecto que ya existe |
| 03 | [Checkstyle: tus convenciones, en reglas](/cursos/linting-java/03-checkstyle/) <span class="chip chip-borrador">borrador</span> | la configuración, partir de la de Google, elegir reglas y qué dejar al formateador |

## Parte 2 · Errores

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 04 | [PMD y CPD](/cursos/linting-java/04-pmd-y-cpd/) <span class="chip chip-borrador">borrador</span> | malas prácticas, código duplicado y un conjunto de reglas propio |
| 05 | [Error Prone](/cursos/linting-java/05-error-prone/) <span class="chip chip-borrador">borrador</span> | errores que no llegan a compilar, niveles de aviso y convivencia con Lombok |
| 06 | [Adiós al `NullPointerException`](/cursos/linting-java/06-adios-al-nullpointerexception/) <span class="chip chip-borrador">borrador</span> | `@NullMarked` y `@Nullable` de JSpecify, y NullAway para hacerlos cumplir |
| 07 | [SpotBugs](/cursos/linting-java/07-spotbugs/) <span class="chip chip-borrador">borrador</span> | lo que se ve en el bytecode, y seguridad con Find Security Bugs |

## Parte 3 · En un proyecto de verdad

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 08 | [Falsos positivos y código heredado](/cursos/linting-java/08-falsos-positivos-y-codigo-heredado/) <span class="chip chip-borrador">borrador</span> | silenciar con motivo, filtros, línea base y adopción gradual |
| 09 | [IDE, commit y CI](/cursos/linting-java/09-ide-commit-y-ci/) <span class="chip chip-borrador">borrador</span> | qué se ejecuta en cada momento, para que el aviso llegue pronto y el build no se haga lento |
| 10 | [SonarQube, y qué combinación elegir](/cursos/linting-java/10-sonarqube-y-que-combinacion-elegir/) <span class="chip chip-borrador">borrador</span> | panel y umbral de calidad; qué herramientas poner en un proyecto nuevo y en uno heredado |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 10 tarjetas con la sintaxis de cada capítulo (Javac, Formato, Checkstyle, Pmd y cpd, Error prone, Nulos, Spotbugs, Código heredado, Ide, commit y ci, Sonarqube). Ya están todas abiertas. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/linting-java/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/linting-java/premio/premio.svg"><img src="/img/cursos/linting-java/premio/premio.svg" alt="Chuleta completa de Linting en Java, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/linting-java/premio/premio-2.svg"><img src="/img/cursos/linting-java/premio/premio-2.svg" alt="Chuleta completa de Linting en Java, hoja 2" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/linting-java/premio/premio-3.svg"><img src="/img/cursos/linting-java/premio/premio-3.svg" alt="Chuleta completa de Linting en Java, hoja 3" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

El texto, los ejemplos y los diagramas de este curso son propios. Las fuentes de cada capítulo están enlazadas al final y son de sus autores ([detalle](/licencias/linting-java.txt)). No es un curso oficial ni tiene relación con los proyectos que explica. Java es una marca registrada de Oracle; Apache Maven y Maven son marcas de The Apache Software Foundation.
