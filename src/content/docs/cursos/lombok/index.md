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
| 04 | [Constructores y nulos](/cursos/lombok/04-constructores-y-nulos/) <span class="chip chip-borrador">borrador</span> | las tres anotaciones de constructor y `@NonNull` |
| 05 | [Todo en uno](/cursos/lombok/05-todo-en-uno/) <span class="chip chip-borrador">borrador</span> | `@Data`, `@Value` y cuándo no usarlas |

## Parte 2 · Crear objetos y quitar código repetitivo

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 06 | [Builder](/cursos/lombok/06-builder/) <span class="chip chip-borrador">borrador</span> | `@Builder`, `@Singular` y sus trampas |
| 07 | [Copias y herencia](/cursos/lombok/07-copias-y-herencia/) <span class="chip chip-borrador">borrador</span> | `@With` y `@SuperBuilder` |
| 08 | [Logs](/cursos/lombok/08-logs/) <span class="chip chip-borrador">borrador</span> | `@Slf4j` y compañía |
| 09 | [Excepciones, recursos y concurrencia](/cursos/lombok/09-excepciones-recursos-y-concurrencia/) <span class="chip chip-borrador">borrador</span> | `@SneakyThrows`, `@Cleanup`, `@Locked`, `@Synchronized` y `@Getter(lazy=true)` |

## Parte 3 · En un proyecto real

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 10 | [Configuración y delombok](/cursos/lombok/10-configuracion-y-delombok/) <span class="chip chip-borrador">borrador</span> | `lombok.config` y ver el código generado |
| 11 | [Llevarlo a sistema-reservas-viaje](/cursos/lombok/11-llevarlo-a-sistema-reservas-viaje/) <span class="chip chip-borrador">borrador</span> | revisar cómo se usa Lombok en un proyecto real |

## Parte 4 · Avanzado (opcional)

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 12 | [Experimentales para el día a día](/cursos/lombok/12-experimentales-para-el-dia-a-dia/) <span class="chip chip-borrador">borrador</span> | `@FieldDefaults`, `@UtilityClass`, `@StandardException`, `@Accessors`, `@Jacksonized` y `@FieldNameConstants` |
| 13 | [El resto](/cursos/lombok/13-el-resto/) <span class="chip chip-borrador">borrador</span> | `val`, `var`, `@Delegate`, `@ExtensionMethod`, `onX`, `@Helper` y `@Tolerate` |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 12 tarjetas con la sintaxis de cada capítulo (Empezar, Getters y setters, toString, Igualdad, Constructores y nulos, @Data y @Value, Builder, Copias y herencia, Logs, Excepciones y locks, Configuración, Experimental). Ya están todas abiertas. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/lombok/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/lombok/premio/premio.svg"><img src="/img/cursos/lombok/premio/premio.svg" alt="Chuleta completa de Lombok, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/lombok/premio/premio-2.svg"><img src="/img/cursos/lombok/premio/premio-2.svg" alt="Chuleta completa de Lombok, hoja 2" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

Este curso adapta la [documentación oficial de Lombok](https://projectlombok.org/features/), con su [licencia MIT](/licencias/lombok.txt). No es un curso oficial ni tiene relación con el proyecto Lombok.
