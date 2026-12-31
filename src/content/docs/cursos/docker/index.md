---
title: "Tutorial de Docker"
description: "Aprende Docker desde el primer contenedor hasta publicar tus imágenes: volúmenes, redes, Dockerfile, Spring Boot y Compose, con prácticas."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **Docker 29**, pensado para quien programa en Java, con texto, ejemplos y diagramas propios, contrastado con la [documentación oficial](https://docs.docker.com/). Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso.

No hace falta saber nada de contenedores. Las prácticas van sobre la web y la aplicación de una clínica veterinaria: un script pequeño monta el punto de partida de cada una, y sus contenedores llevan un prefijo (`cap01-web`) para no mezclarse con los tuyos. Solo hacen falta Docker y una terminal; en Windows, Git Bash para los scripts.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/docker/chuleta/).

## Parte 1 · Usar contenedores

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/docker/01-primeros-pasos/) <span class="chip chip-borrador">borrador</span> | imagen y contenedor, diferencia con una máquina virtual, instalar, arrancar, publicar un puerto, parar y borrar |
| 02 | [La vida de un contenedor](/cursos/docker/02-la-vida-de-un-contenedor/) <span class="chip chip-borrador">borrador</span> | estados, logs, entrar en uno, variables de entorno, reinicio y códigos de salida |
| 03 | [Imágenes y registros](/cursos/docker/03-imagenes-y-registros/) <span class="chip chip-borrador">borrador</span> | etiquetas, *digest*, capas, Docker Hub y limpieza |
| 04 | Datos que no se pierden <span class="chip chip-proximamente">próximamente</span> | volúmenes y carpetas montadas, con PostgreSQL |
| 05 | Redes <span class="chip chip-proximamente">próximamente</span> | que dos contenedores se encuentren por su nombre y qué puertos quedan expuestos |

## Parte 2 · Crear imágenes

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 06 | Tu primer Dockerfile <span class="chip chip-proximamente">próximamente</span> | instrucciones, contexto, `.dockerignore`, `CMD` y `ENTRYPOINT` |
| 07 | Builds rápidos e imágenes pequeñas <span class="chip chip-proximamente">próximamente</span> | la caché y las imágenes de varias etapas, con Maven |
| 08 | Spring Boot en un contenedor <span class="chip chip-proximamente">próximamente</span> | capas del JAR, memoria de la JVM, parada ordenada y buildpacks |
| 09 | Imágenes seguras <span class="chip chip-proximamente">próximamente</span> | usuario sin privilegios, secretos, versiones fijas y análisis |

## Parte 3 · Compose

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 10 | Varios contenedores con Compose <span class="chip chip-proximamente">próximamente</span> | `compose.yaml`, `up`, `down`, la aplicación y su base de datos |
| 11 | Compose a fondo <span class="chip chip-proximamente">próximamente</span> | orden de arranque, *healthchecks*, perfiles, secretos y varios archivos |

## Parte 4 · Trabajar en serio

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 12 | Cuando algo falla <span class="chip chip-proximamente">próximamente</span> | diagnóstico, límites de memoria y CPU, y disco lleno |
| 13 | Publicar y automatizar <span class="chip chip-proximamente">próximamente</span> | registro, varias plataformas y GitHub Actions |
| 14 | Proyecto final <span class="chip chip-proximamente">próximamente</span> | la clínica entera, de cero a en marcha |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 13 tarjetas con la sintaxis de cada capítulo (Contenedores, Logs y estado, Imágenes, Volúmenes, Redes, Dockerfile, Builds rápidos, Spring boot, Seguridad, Compose, Compose a fondo, Diagnóstico, Publicar). Ya hay 3 de 13 abiertas; las que llevan candado se abren al publicarse su capítulo. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/docker/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/docker/premio/premio.svg"><img src="/img/cursos/docker/premio/premio.svg" alt="Chuleta completa de Docker, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/docker/premio/premio-2.svg"><img src="/img/cursos/docker/premio/premio-2.svg" alt="Chuleta completa de Docker, hoja 2" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/docker/premio/premio-3.svg"><img src="/img/cursos/docker/premio/premio-3.svg" alt="Chuleta completa de Docker, hoja 3" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

El texto, los ejemplos y los diagramas de este curso son propios. Las fuentes de cada capítulo están enlazadas al final y son de sus autores ([detalle](/licencias/docker.txt)). No es un curso oficial ni tiene relación con Docker, Inc. Docker y su logo son marcas de Docker, Inc.
