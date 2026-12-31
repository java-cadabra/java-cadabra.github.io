---
title: "Tutorial de microservicios con Spring"
description: "Aprende cuándo conviene separar una aplicación en microservicios y cómo hacerlo con Spring Boot y Spring Cloud, paso a paso, desde un monolito que funciona."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **microservicios con Spring Boot 4.2 y Spring Cloud 2026.0**, con texto, código y diagramas propios, contrastado con la documentación oficial. Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso. Conviene conocer antes Spring Boot.

El hilo conductor es una clínica veterinaria que empieza como un monolito. Cada capítulo da un paso en su separación y explica por qué se da, qué se gana y qué se complica.

El proyecto de las prácticas, `clinica-microservicios`, todavía no es público: se publicará con el curso. Harán falta Java 25, Docker, Git y `curl`; en Windows, Git Bash para los scripts.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/microservicios/chuleta/).

## Parte 1 · Decidir y cortar

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [¿Microservicios? Cuándo sí y cuándo no](/cursos/microservicios/01-cuando-si-y-cuando-no/) <span class="chip chip-borrador">borrador</span> | arrancar el monolito, ver qué duele y qué cuesta separarlo |
| 02 | [Dónde cortar](/cursos/microservicios/02-donde-cortar/) <span class="chip chip-borrador">borrador</span> | contextos delimitados y mapa de servicios de la clínica |
| 03 | [El primer servicio fuera](/cursos/microservicios/03-el-primer-servicio-fuera/) <span class="chip chip-borrador">borrador</span> | sacar Laboratorio sin parar el resto y llamarlo por HTTP |

## Parte 2 · La infraestructura común

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 04 | [Que se encuentren solos](/cursos/microservicios/04-que-se-encuentren-solos/) <span class="chip chip-borrador">borrador</span> | descubrimiento con Eureka y balanceo entre dos instancias |
| 05 | [Una sola puerta](/cursos/microservicios/05-una-sola-puerta/) <span class="chip chip-borrador">borrador</span> | rutas, predicados y filtros en un API gateway |
| 06 | [La configuración, en un sitio](/cursos/microservicios/06-la-configuracion-en-un-sitio/) <span class="chip chip-borrador">borrador</span> | Config Server, y los secretos en Vault |
| 07 | [Quién puede entrar](/cursos/microservicios/07-quien-puede-entrar/) <span class="chip chip-borrador">borrador</span> | OAuth 2.0 y JWT, en el gateway y en cada servicio |

## Parte 3 · Datos y comunicación

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 08 | [Cada servicio, sus datos](/cursos/microservicios/08-cada-servicio-sus-datos/) <span class="chip chip-borrador">borrador</span> | sacar Mascotas y Visitas, cada uno con su base de datos |
| 09 | [Cuando algo falla](/cursos/microservicios/09-cuando-algo-falla/) <span class="chip chip-borrador">borrador</span> | tiempos de espera, reintentos y circuit breaker |
| 10 | [Avisar sin esperar](/cursos/microservicios/10-avisar-sin-esperar/) <span class="chip chip-borrador">borrador</span> | crear Avisos con eventos y RabbitMQ |

## Parte 4 · Operar

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 11 | [Ver qué pasa](/cursos/microservicios/11-ver-que-pasa/) <span class="chip chip-borrador">borrador</span> | métricas, trazas y logs de una petición que cruza varios servicios |
| 12 | Llevarlo a Kubernetes <span class="chip chip-proximamente">próximamente</span> | la clínica en un clúster local, y qué piezas de Spring Cloud sobran |
| 13 | Proyecto final y balance <span class="chip chip-proximamente">próximamente</span> | un servicio nuevo de principio a fin; qué ha costado y si compensa |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 13 tarjetas con la sintaxis de cada capítulo (El monolito, Dónde cortar, El primer servicio, Descubrimiento, Gateway, Configuración, Seguridad, Datos, Resiliencia, Eventos, Observar, Kubernetes, Balance). Ya hay 11 de 13 abiertas; las que llevan candado se abren al publicarse su capítulo. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/microservicios/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/microservicios/premio/premio.svg"><img src="/img/cursos/microservicios/premio/premio.svg" alt="Chuleta completa de Microservicios con Spring, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/microservicios/premio/premio-2.svg"><img src="/img/cursos/microservicios/premio/premio-2.svg" alt="Chuleta completa de Microservicios con Spring, hoja 2" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/microservicios/premio/premio-3.svg"><img src="/img/cursos/microservicios/premio/premio-3.svg" alt="Chuleta completa de Microservicios con Spring, hoja 3" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/microservicios/premio/premio-4.svg"><img src="/img/cursos/microservicios/premio/premio-4.svg" alt="Chuleta completa de Microservicios con Spring, hoja 4" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

El texto, el código y los diagramas de este curso son propios. Las fuentes de cada capítulo están enlazadas al final y son de sus autores ([detalle](/licencias/microservicios.txt)). No es un curso oficial ni tiene relación con los proyectos que explica. Spring es una marca de Broadcom.
