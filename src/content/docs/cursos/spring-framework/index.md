---
title: "Tutorial de Spring Framework"
description: "Aprende lo que Spring hace por debajo, sin Spring Boot: el contenedor, los beans, la inyección de dependencias, los proxies y las transacciones."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **Spring Framework 7.1.1**, la versión que usa Spring Boot 4.2.1, escrito a partir de su [documentación oficial](https://docs.spring.io/spring-framework/reference/). Enseña lo que Spring hace por debajo, **sin Spring Boot**: cuando llegues a él, sabrás qué está haciendo por ti. Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso.

Las prácticas se hacen sobre una clínica veterinaria mínima, que empieza en Java normal y crece en cada capítulo. El código de partida está en el capítulo 01. Hacen falta el JDK 25 y Maven.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/spring-framework/chuleta/).

## Parte 1 · El contenedor

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/spring-framework/01-primeros-pasos/) <span class="chip chip-borrador">borrador</span> | qué problema resuelve Spring, `@Configuration`, `@Bean` y arrancar el contenedor |
| 02 | [Inyección de dependencias](/cursos/spring-framework/02-inyeccion-de-dependencias/) <span class="chip chip-borrador">borrador</span> | constructor, setter y dependencias circulares |
| 03 | [Detectar componentes](/cursos/spring-framework/03-detectar-componentes/) <span class="chip chip-borrador">borrador</span> | `@Component`, `@ComponentScan` y `@Autowired` |
| 04 | Elegir entre varios <span class="chip chip-proximamente">próximamente</span> | `@Primary`, `@Fallback`, `@Qualifier`, listas y opcionales |
| 05 | Vida de un bean <span class="chip chip-proximamente">próximamente</span> | ámbitos, inicio, cierre y carga diferida |

## Parte 2 · Configurar

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 06 | Configuración por dentro <span class="chip chip-proximamente">próximamente</span> | `@Import`, `proxyBeanMethods` y registro por código |
| 07 | Propiedades y perfiles <span class="chip chip-proximamente">próximamente</span> | `Environment`, `@Value` y `@Profile` |
| 08 | Eventos y recursos <span class="chip chip-proximamente">próximamente</span> | `@EventListener` y `Resource` |
| 09 | Ampliar el contenedor <span class="chip chip-proximamente">próximamente</span> | postprocesadores y `@Conditional`, la base de la autoconfiguración de Boot |

## Parte 3 · Proxies

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 10 | Aspectos <span class="chip chip-proximamente">próximamente</span> | AOP, pointcuts y advices |
| 11 | Proxies por dentro <span class="chip chip-proximamente">próximamente</span> | JDK y CGLIB, y por qué falla la autoinvocación |
| 12 | Transacciones <span class="chip chip-proximamente">próximamente</span> | `@Transactional` y `JdbcClient` |
| 13 | Asíncrono y resistente <span class="chip chip-proximamente">próximamente</span> | `@Async`, `@Scheduled` y `@Retryable` |

## Parte 4 · En una aplicación

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 14 | Tests con Spring <span class="chip chip-proximamente">próximamente</span> | contexto de test y `@MockitoBean` |
| 15 | Spring MVC sin Boot <span class="chip chip-proximamente">próximamente</span> | `DispatcherServlet`, un controlador y qué pondrá Boot |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 16 tarjetas con la sintaxis de cada capítulo (Contenedor, Beans, Inyección, Componentes, Elegir entre varios, Vida de un bean, Configuración, Propiedades, Eventos y recursos, Ampliar, Aspectos, Proxies, Transacciones, Asíncrono y reintentos, Tests, Spring MVC). Ya hay 4 de 16 abiertas; las que llevan candado se abren al publicarse su capítulo. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/spring-framework/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/spring-framework/premio/premio.svg"><img src="/img/cursos/spring-framework/premio/premio.svg" alt="Chuleta completa de Spring Framework, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/spring-framework/premio/premio-2.svg"><img src="/img/cursos/spring-framework/premio/premio-2.svg" alt="Chuleta completa de Spring Framework, hoja 2" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/spring-framework/premio/premio-3.svg"><img src="/img/cursos/spring-framework/premio/premio-3.svg" alt="Chuleta completa de Spring Framework, hoja 3" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/spring-framework/premio/premio-4.svg"><img src="/img/cursos/spring-framework/premio/premio-4.svg" alt="Chuleta completa de Spring Framework, hoja 4" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

Este curso adapta la [documentación oficial de Spring Framework](https://docs.spring.io/spring-framework/reference/), con su [licencia Apache 2.0](/licencias/spring-framework.txt). No es un curso oficial ni tiene relación con el proyecto Spring. Spring es una marca de Broadcom.
