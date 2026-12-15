---
title: "Tutorial de Lombok"
description: "Aprende a quitar el código repetitivo de Java con Lombok, sustituyendo paso a paso los getters, constructores y builders escritos a mano de un proyecto real."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **Lombok 1.18.48**, escrito a partir de su [documentación oficial](https://projectlombok.org/features/). Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso.

Las prácticas se hacen sobre [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales): una aplicación pequeña de Spring Boot con arquitectura hexagonal, escrita en Java normal, con getters, constructores, un builder y un logger a mano. En cada capítulo, Lombok sustituye una parte. Para hacerlas, clona el repositorio y crea tu rama desde la etiqueta `base-1`: `git switch -c tutorial/lombok base-1`.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/lombok/chuleta/).

## Parte 1 · Las clases de datos

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/lombok/01-primeros-pasos/) <span class="chip chip-borrador">borrador</span> | qué genera Lombok, la instalación con Maven, el IDE y el primer `@Getter` |
| 02 | [Acceso y texto](/cursos/lombok/02-acceso-y-texto/) <span class="chip chip-borrador">borrador</span> | `@Getter`, `@Setter` y `@ToString` |
| 03 | [Igualdad](/cursos/lombok/03-igualdad/) <span class="chip chip-borrador">borrador</span> | `@EqualsAndHashCode` y la herencia |
| 04 | Constructores y nulos <span class="chip chip-proximamente">próximamente</span> | las tres anotaciones de constructor y `@NonNull` |
| 05 | Todo en uno <span class="chip chip-proximamente">próximamente</span> | `@Data`, `@Value` y cuándo no usarlas |

## Parte 2 · Crear objetos y quitar código repetitivo

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 06 | Builder <span class="chip chip-proximamente">próximamente</span> | `@Builder`, `@Singular` y sus trampas |
| 07 | Copias y herencia <span class="chip chip-proximamente">próximamente</span> | `@With` y `@SuperBuilder` |
| 08 | Logs <span class="chip chip-proximamente">próximamente</span> | `@Slf4j` y compañía |
| 09 | Excepciones, recursos y concurrencia <span class="chip chip-proximamente">próximamente</span> | `@SneakyThrows`, `@Cleanup`, `@Locked`, `@Synchronized` y `@Getter(lazy=true)` |

## Parte 3 · En un proyecto real

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 10 | Configuración y delombok <span class="chip chip-proximamente">próximamente</span> | `lombok.config` y ver el código generado |
| 11 | Llevarlo a sistema-reservas-viaje <span class="chip chip-proximamente">próximamente</span> | revisar cómo se usa Lombok en un proyecto real |

## Parte 4 · Avanzado (opcional)

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 12 | Experimentales para el día a día <span class="chip chip-proximamente">próximamente</span> | `@FieldDefaults`, `@UtilityClass`, `@StandardException`, `@Accessors`, `@Jacksonized` y `@FieldNameConstants` |
| 13 | El resto <span class="chip chip-proximamente">próximamente</span> | `val`, `var`, `@Delegate`, `@ExtensionMethod`, `onX`, `@Helper` y `@Tolerate` |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 12 tarjetas con la sintaxis de cada capítulo (Empezar, Getters y setters, toString, Igualdad, Constructores y nulos, @Data y @Value, Builder, Copias y herencia, Logs, Excepciones y locks, Configuración, Experimental). Ya hay 4 de 12 abiertas; las que llevan candado se abren al publicarse su capítulo. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/lombok/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/lombok/premio/premio.svg"><img src="/img/cursos/lombok/premio/premio.svg" alt="Chuleta completa de Lombok" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

Este curso adapta la [documentación oficial de Lombok](https://projectlombok.org/features/), con su [licencia MIT](/licencias/lombok.txt). No es un curso oficial ni tiene relación con el proyecto Lombok.
