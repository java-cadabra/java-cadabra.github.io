---
title: "Tutorial de MapStruct"
description: "Aprende a convertir objetos con MapStruct sin escribir el código a mano: el primer mapper, tipos, Lombok, Spring y casos reales sobre una aplicación."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **MapStruct 1.7.0** con Java 25 y Spring Boot 4.2.0. Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso. Lombok no hace falta hasta el capítulo 05.

Las prácticas se hacen sobre [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales): una aplicación pequeña de Spring Boot con arquitectura hexagonal. Convierte sus objetos de dominio en DTO con código escrito a mano, y en el curso lo escribe MapStruct. Para hacerlas, clona el repositorio y crea tu rama desde la etiqueta `base-1`: `git switch -c tutorial/mapstruct base-1`.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/mapstruct/chuleta/).

## Parte 1 · El primer mapper

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/mapstruct/01-primeros-pasos/) <span class="chip chip-borrador">borrador</span> | qué genera MapStruct, la instalación, `@Mapper` y el primer `@Mapping` |
| 02 | Nombres y datos anidados <span class="chip chip-proximamente">próximamente</span> | aplanar y agrupar datos, varios parámetros y `target = "."` |
| 03 | Que no se pierda ningún dato <span class="chip chip-proximamente">próximamente</span> | `unmappedTargetPolicy`, `ignore` y `@Ignored` |
| 04 | Records, constructores y builders <span class="chip chip-proximamente">próximamente</span> | cómo crea MapStruct el objeto de destino |
| 05 | MapStruct con Lombok <span class="chip chip-proximamente">próximamente</span> | el orden de los procesadores, `lombok-mapstruct-binding` y `@Builder` |
| 06 | Mappers en Spring <span class="chip chip-proximamente">próximamente</span> | `componentModel`, la inyección, `uses` y `Mappers.getMapper` |

## Parte 2 · Convertir valores

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 07 | Tipos y formatos <span class="chip chip-proximamente">próximamente</span> | conversiones automáticas, fechas, números y `locale` |
| 08 | Métodos propios <span class="chip chip-proximamente">próximamente</span> | `default`, `@Named`, `qualifiedByName` y `@Context` |
| 09 | Enums <span class="chip chip-proximamente">próximamente</span> | `@ValueMapping` y los valores sin pareja |
| 10 | Colecciones, mapas y streams <span class="chip chip-proximamente">próximamente</span> | listas, `@IterableMapping` y `@MapMapping` |

## Parte 3 · Casos reales

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 11 | Actualizar un objeto <span class="chip chip-proximamente">próximamente</span> | `@MappingTarget` y qué hacer con los nulos |
| 12 | Nulos, Optional y condiciones <span class="chip chip-proximamente">próximamente</span> | valores por defecto, `Optional`, `@Condition` y JSpecify |
| 13 | Reutilizar y personalizar <span class="chip chip-proximamente">próximamente</span> | `@MapperConfig`, `@InheritInverseConfiguration`, `@AfterMapping` y decoradores |
| 14 | Llevarlo a sistema-reservas-viaje <span class="chip chip-proximamente">próximamente</span> | revisar los mappers de un proyecto real |

## Parte 4 · Avanzado (opcional)

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 15 | El resto <span class="chip chip-proximamente">próximamente</span> | `@SubclassMapping`, fábricas de objetos, de `Map` a bean y la SPI |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 15 tarjetas con la sintaxis de cada capítulo (Empezar, Mapear, Nombres y datos anidados, Datos sin mapear, Crear el destino, Con Lombok, En Spring, Tipos y formatos, Métodos propios, Enums, Colecciones, Actualizar, Nulos y condiciones, Reutilizar, Avanzado). Ya hay 2 de 15 abiertas; las que llevan candado se abren al publicarse su capítulo. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/mapstruct/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/mapstruct/premio/premio.svg"><img src="/img/cursos/mapstruct/premio/premio.svg" alt="Chuleta completa de MapStruct, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/mapstruct/premio/premio-2.svg"><img src="/img/cursos/mapstruct/premio/premio-2.svg" alt="Chuleta completa de MapStruct, hoja 2" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/mapstruct/premio/premio-3.svg"><img src="/img/cursos/mapstruct/premio/premio-3.svg" alt="Chuleta completa de MapStruct, hoja 3" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

El texto, los ejemplos y los diagramas de este curso son propios. Las fuentes, como la [guía de referencia de MapStruct](https://mapstruct.org/documentation/1.7/reference/html/), están enlazadas al final de cada capítulo ([detalle](/licencias/mapstruct.txt)). No es un curso oficial ni tiene relación con el proyecto MapStruct, al que pertenece el logo.
