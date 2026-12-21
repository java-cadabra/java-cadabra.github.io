---
title: "Tutorial de Git"
description: "Aprende Git desde el primer commit hasta salir de los líos: guardar cambios, ramas y trabajo con otros, con diagramas y prácticas."
sidebar: {"order": 0, "label": "Presentación", "attrs": {"class": "icono icono-presentacion"}}
---

Un curso práctico de **Git 2.56**, con texto, ejemplos y diagramas propios, contrastado con el [manual oficial](https://git-scm.com/docs). Cada capítulo explica un tema, propone una práctica con su solución y termina con preguntas de repaso.

Cada práctica tiene su propio repositorio, con una situación ya montada: un script pequeño lo prepara en una carpeta nueva, así que puedes romperlo sin miedo. Solo hacen falta Git y una terminal; en Windows, Git Bash, que se instala con Git.

Las órdenes son `git switch` y `git restore`, las de hoy, y se explica `git checkout` para entenderlo cuando salga en otros sitios. Los mensajes de Git aparecen en español: si tu Git está en inglés, dicen lo mismo.

Los capítulos se publican poco a poco, y los que llevan la etiqueta «Borrador» aún no están revisados. Lo que se ve en ellos se recoge en la [chuleta](/cursos/git/chuleta/).

## Parte 1 · Lo de cada día

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 01 | [Primeros pasos](/cursos/git/01-primeros-pasos/) <span class="chip chip-borrador">borrador</span> | configurar Git, crear un repositorio y el primer commit |
| 02 | [Guardar cambios](/cursos/git/02-guardar-cambios/) <span class="chip chip-borrador">borrador</span> | las tres zonas, `status`, `add`, `diff` y `.gitignore` |
| 03 | [Ver el historial](/cursos/git/03-ver-el-historial/) <span class="chip chip-borrador">borrador</span> | `log`, `show`, `blame` y cómo nombrar un commit |
| 04 | [Deshacer sin miedo](/cursos/git/04-deshacer-sin-miedo/) <span class="chip chip-borrador">borrador</span> | `restore`, `commit --amend` y `revert` |

## Parte 2 · Ramas

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 05 | Ramas <span class="chip chip-proximamente">próximamente</span> | `switch`, `branch` y `checkout` para entenderlo en otros sitios |
| 06 | Fusionar <span class="chip chip-proximamente">próximamente</span> | `merge`, avance rápido y commit de fusión |
| 07 | Conflictos <span class="chip chip-proximamente">próximamente</span> | por qué salen, leer las marcas, resolver o abortar |
| 08 | Rebase <span class="chip chip-proximamente">próximamente</span> | cuándo usarlo, cuándo no, y en qué se diferencia de `merge` |

## Parte 3 · Con otros

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 09 | Repositorios remotos <span class="chip chip-proximamente">próximamente</span> | `clone`, `fetch`, `pull`, `push`, SSH y tokens |
| 10 | Pull requests <span class="chip chip-proximamente">próximamente</span> | ramas cortas, revisión y las tres formas de fusionar en GitHub |
| 11 | Etiquetas y versiones <span class="chip chip-proximamente">próximamente</span> | `tag`, versiones y mensajes de commit útiles |

## Parte 4 · Cuando se complica

| N.º | Capítulo | Qué se aprende |
|---|---|---|
| 12 | Reescribir y recuperar <span class="chip chip-proximamente">próximamente</span> | `reset`, `rebase -i` y `reflog` |
| 13 | Herramientas útiles <span class="chip chip-proximamente">próximamente</span> | `stash`, `cherry-pick`, `worktree` y `bisect` |
| 14 | Git por dentro <span class="chip chip-proximamente">próximamente</span> | objetos, referencias, `gc` y `maintenance` |

## Tu premio al terminar

Al terminar el curso te llevas su chuleta completa: 14 tarjetas con la sintaxis de cada capítulo (Empezar, Guardar, Historial, Deshacer, Ramas, Fusionar, Conflictos, Rebase, Remotos, Pull requests, Etiquetas, Recuperar, Útiles, Por dentro). Ya hay 4 de 14 abiertas; las que llevan candado se abren al publicarse su capítulo. Lo visto hasta ahora, en tablas, está en la [chuleta](/cursos/git/chuleta/).

<div class="premio-hojas not-content"><a class="ampliar" href="/img/cursos/git/premio/premio.svg"><img src="/img/cursos/git/premio/premio.svg" alt="Chuleta completa de Git, hoja 1" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/git/premio/premio-2.svg"><img src="/img/cursos/git/premio/premio-2.svg" alt="Chuleta completa de Git, hoja 2" width="853" height="1080" loading="lazy" /></a><a class="ampliar" href="/img/cursos/git/premio/premio-3.svg"><img src="/img/cursos/git/premio/premio-3.svg" alt="Chuleta completa de Git, hoja 3" width="853" height="1080" loading="lazy" /></a></div>

## Licencia

El texto, los ejemplos y los diagramas de este curso son propios. Las fuentes de cada capítulo están enlazadas al final y son de sus autores ([detalle](/licencias/git.txt)). No es un curso oficial ni tiene relación con el proyecto Git. Git es una marca registrada de Software Freedom Conservancy.
