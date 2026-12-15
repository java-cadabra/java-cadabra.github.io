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
| 01 | [Primeros pasos](/cursos/lombok/01-primeros-pasos/) <small>borrador</small> | qué genera Lombok, la instalación con Maven, el IDE y el primer `@Getter` |
| 02 | [Acceso y texto](/cursos/lombok/02-acceso-y-texto/) <small>borrador</small> | `@Getter`, `@Setter` y `@ToString` |
| 03 | [Igualdad](/cursos/lombok/03-igualdad/) <small>borrador</small> | `@EqualsAndHashCode` y la herencia |
| 04 | Constructores y nulos <small>próximamente</small> | las tres anotaciones de constructor y `@NonNull` |
| 05 | Todo en uno <small>próximamente</small> | `@Data`, `@Value` y cuándo no usarlas |

## Parte 2 · Crear objetos y quitar código repetitivo

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 06 | Builder <small>próximamente</small> | `@Builder`, `@Singular` y sus trampas |
| 07 | Copias y herencia <small>próximamente</small> | `@With` y `@SuperBuilder` |
| 08 | Logs <small>próximamente</small> | `@Slf4j` y compañía |
| 09 | Excepciones, recursos y concurrencia <small>próximamente</small> | `@SneakyThrows`, `@Cleanup`, `@Locked`, `@Synchronized` y `@Getter(lazy=true)` |

## Parte 3 · En un proyecto real

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 10 | Configuración y delombok <small>próximamente</small> | `lombok.config` y ver el código generado |
| 11 | Llevarlo a sistema-reservas-viaje <small>próximamente</small> | revisar cómo se usa Lombok en un proyecto real |

## Parte 4 · Avanzado (opcional)

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 12 | Experimentales para el día a día <small>próximamente</small> | `@FieldDefaults`, `@UtilityClass`, `@StandardException`, `@Accessors`, `@Jacksonized` y `@FieldNameConstants` |
| 13 | El resto <small>próximamente</small> | `val`, `var`, `@Delegate`, `@ExtensionMethod`, `onX`, `@Helper` y `@Tolerate` |

## Licencia

Este curso adapta la [documentación oficial de Lombok](https://projectlombok.org/features/), con su [licencia MIT](/licencias/lombok.txt). No es un curso oficial ni tiene relación con el proyecto Lombok.
