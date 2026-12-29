---
title: "Chuleta de Linting en Java"
description: "La sintaxis de Linting en Java vista hasta ahora en el curso."
sidebar: {"order": 99, "label": "Chuleta", "attrs": {"class": "icono icono-chuleta"}}
---

La sintaxis de los capítulos revisados. Debajo, la de los que siguen en borrador.

<img src="/img/cursos/linting-java/chuleta/linting-java-cheatsheet.svg" alt="Chuleta de Linting en Java en imagen, hoja 1: Formato y estilo" width="700" height="886" loading="lazy" />

## Javac

| Entrada | Qué hace | Cap. |
|---|---|---|
| `-Xlint:all` | Enciende todos los avisos | [01](/cursos/linting-java/01-que-es-el-linting/) |
| `-Xlint:all,-processing` | Todos menos un grupo | [01](/cursos/linting-java/01-que-es-el-linting/) |
| `javac --help-lint` | Lista de grupos | [01](/cursos/linting-java/01-que-es-el-linting/) |
| `<failOnWarning>` | Un aviso para el build | [01](/cursos/linting-java/01-que-es-el-linting/) |
| `mvn clean compile` | Repite los avisos | [01](/cursos/linting-java/01-que-es-el-linting/) |
| `@SuppressWarnings` | Silencia un aviso | [01](/cursos/linting-java/01-que-es-el-linting/) |

## Formato

| Entrada | Qué hace | Cap. |
|---|---|---|
| `mvn spotless:check` | Falla si está mal colocado | [02](/cursos/linting-java/02-spotless/) |
| `mvn spotless:apply` | Lo recoloca | [02](/cursos/linting-java/02-spotless/) |
| `<style>AOSP` | Cuatro espacios | [02](/cursos/linting-java/02-spotless/) |
| `<toggleOffOn/>` | Permite proteger un trozo | [02](/cursos/linting-java/02-spotless/) |
| `// spotless:off` | No tocar hasta on | [02](/cursos/linting-java/02-spotless/) |
| `<ratchetFrom>` | Solo lo que ha cambiado | [02](/cursos/linting-java/02-spotless/) |
| `.git-blame-ignore-revs` | Commits que blame salta | [02](/cursos/linting-java/02-spotless/) |

## Capítulos en borrador

### [03 · Checkstyle: tus convenciones, en reglas](/cursos/linting-java/03-checkstyle/)

<img src="/img/cursos/linting-java/comunes/03-chuleta.svg" alt="Chuleta del capítulo 03" width="853" height="353" loading="lazy" />

### [04 · PMD y CPD](/cursos/linting-java/04-pmd-y-cpd/)

<img src="/img/cursos/linting-java/comunes/04-chuleta.svg" alt="Chuleta del capítulo 04" width="853" height="353" loading="lazy" />
