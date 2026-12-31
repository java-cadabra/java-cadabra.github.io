---
title: "Chuleta de Docker"
description: "La sintaxis de Docker vista hasta ahora en el curso."
sidebar: {"order": 99, "label": "Chuleta", "attrs": {"class": "icono icono-chuleta"}}
---

La sintaxis de los capítulos revisados. Debajo, la de los que siguen en borrador.

<img src="/img/cursos/docker/chuleta/docker-cheatsheet.svg" alt="Chuleta de Docker en imagen, hoja 1: Usar contenedores" width="700" height="886" loading="lazy" />

## Contenedores

| Entrada | Qué hace | Cap. |
|---|---|---|
| `docker run nginx:1.30` | Crea y arranca uno | [01](/cursos/docker/01-primeros-pasos/) |
| `docker run -d` | En segundo plano | [01](/cursos/docker/01-primeros-pasos/) |
| `--name web` | Le pone nombre | [01](/cursos/docker/01-primeros-pasos/) |
| `-p 127.0.0.1:8080:80` | Publica el puerto 80 | [01](/cursos/docker/01-primeros-pasos/) |
| `docker ps` | Los que están en marcha | [01](/cursos/docker/01-primeros-pasos/) |
| `docker ps -a` | También los parados | [01](/cursos/docker/01-primeros-pasos/) |
| `docker stop web` | Lo para | [01](/cursos/docker/01-primeros-pasos/) |
| `docker start web` | Lo arranca otra vez | [01](/cursos/docker/01-primeros-pasos/) |
| `docker rm web` | Lo borra, ya parado | [01](/cursos/docker/01-primeros-pasos/) |
| `docker rm -f web` | Lo para y lo borra | [01](/cursos/docker/01-primeros-pasos/) |
| `docker cp a.txt web:/` | Copia un archivo dentro | [01](/cursos/docker/01-primeros-pasos/) |
| `docker version` | Cliente y servidor | [01](/cursos/docker/01-primeros-pasos/) |

## Capítulos en borrador

### [02 · La vida de un contenedor](/cursos/docker/02-la-vida-de-un-contenedor/)

<img src="/img/cursos/docker/comunes/02-chuleta.svg" alt="Chuleta del capítulo 02" width="853" height="461" loading="lazy" />

### [03 · Imágenes y registros](/cursos/docker/03-imagenes-y-registros/)

<img src="/img/cursos/docker/comunes/03-chuleta.svg" alt="Chuleta del capítulo 03" width="853" height="434" loading="lazy" />

### [04 · Datos que no se pierden](/cursos/docker/04-datos-que-no-se-pierden/)

<img src="/img/cursos/docker/comunes/04-chuleta.svg" alt="Chuleta del capítulo 04" width="853" height="434" loading="lazy" />
