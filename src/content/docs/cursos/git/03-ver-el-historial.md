---
title: "Ver el historial"
description: "Filtrar el historial, nombrar cualquier commit, ver qué cambió y quién escribió cada línea, y recuperar un archivo como estaba antes."
sidebar: {"order": 3, "label": "03 · Ver el historial", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Encontrar un commit por autor, fecha, archivo o contenido.
- Nombrar cualquier commit sin copiar su identificador.
- Ver qué cambió en un commit, o entre dos.
- Averiguar quién escribió una línea y por qué.
- Ver un archivo como estaba hace tiempo.

</div>

Las órdenes de Git de este capítulo solo **miran**: no cambian tus archivos ni tu historial. Los ejemplos salen del repositorio de la práctica, así que puedes prepararlo ya y probarlos sobre la marcha.

## Leer el historial

```bash
git log --oneline
```

```text
73d4ea3 Explica los precios en el README
33fd25e Prepara la Navidad
fe87574 Añade los huevos
b582bd8 Ajusta la campaña de otoño
f9f1c5e Añade los primeros productos
a090c91 Añade el cálculo del precio
a2ad1a1 Añade el README
```

El más nuevo sale arriba.

`git log` admite opciones que se pueden juntar:

| Opción | Enseña |
|---|---|
| `-3` | Solo los tres últimos |
| `--stat` | Los archivos que cambió cada uno |
| `-p` | Los cambios, línea a línea |
| `--graph` | El dibujo de las ramas (capítulo 05) |

## Buscar un commit

| Quieres los commits… | Orden |
|---|---|
| de una persona | `git log --author=Luis` |
| desde una fecha | `git log --since=2026-10-15` |
| de la última semana | `git log --since="1 week ago"` |
| con una palabra en el mensaje, en mayúsculas o minúsculas | `git log --grep=precio -i` |
| que tocaron un archivo | `git log -- productos.csv` |
| que añadieron o quitaron un texto | `git log -S"DESCUENTO = 0.15"` |

La última es la más útil cuando algo ha dejado de funcionar: encuentra los commits en los que cambia cuántas veces aparece ese texto. Casi siempre son los que lo añaden o lo quitan, aunque el mensaje no lo diga.

```bash
git log --oneline -S"DESCUENTO = 0.15"
```

```text
b582bd8 Ajusta la campaña de otoño
```

<div class="aviso info">
<p class="aviso-titulo">Para qué son los dos guiones</p>

En `git log -- productos.csv`, los `--` sueltos separan los commits y las ramas, que van antes, de los archivos, que van después. Sin ellos suele funcionar, pero hacen falta si el archivo ya no existe o se llama igual que una rama.

</div>

## Nombrar un commit

El identificador siempre vale, pero hay nombres más cómodos. `HEAD` es el commit en el que estás, y con `~` se cuenta hacia atrás:

<img src="/img/cursos/git/03-ver-el-historial/nombres.svg" alt="Cuatro commits con sus nombres: HEAD~3, HEAD~2, HEAD~1 y HEAD" width="560" height="115" loading="lazy" />

*`HEAD~1` es el anterior; `HEAD~2`, el de antes.*

| Nombre | Es |
|---|---|
| `33fd25e` | El commit con ese identificador |
| `HEAD` o `@` | En el que estás |
| `HEAD~1` o `HEAD~` | El anterior |
| `main` | El último de esa rama |
| `main~3` | Tres antes del último de `main` |

<div class="aviso ojo">
<p class="aviso-titulo"><code>HEAD~1</code> cambia con cada commit</p>

`HEAD~1` no es fijo: si haces otro commit, señala a uno distinto. Si lo vas a citar en un mensaje o en una nota, usa su identificador.

</div>

Si te equivocas al escribirlo, Git no sabe si es un commit o un archivo. El error empieza así:

```text
fatal: argumento ambiguo 'noexiste': revisión desconocida o ruta fuera del árbol de trabajo.
```

Una *revisión* es cualquier forma de nombrar un commit, y una *ruta*, un archivo con sus carpetas.

### Un tramo del historial

Con dos puntos se pide un tramo: `git log HEAD~2..HEAD`.

<img src="/img/cursos/git/03-ver-el-historial/rango.svg" alt="El tramo HEAD~2..HEAD contiene C y D, pero no B" width="560" height="222" loading="lazy" />

*El primero no entra: se lee «lo que hay en `HEAD` que no estaba en `HEAD~2`».*

## Ver un commit

```bash
git show HEAD~1
```

```text
commit 33fd25e392f449683e0a3d32a6f4f5734bd7b654
Author: Luis Vega <luis@example.com>
Date:   Thu Nov 5 10:00:00 2026 +0100

    Prepara la Navidad

diff --git a/Precio.java b/Precio.java
index 31ab7e3..7c3a7ef 100644
--- a/Precio.java
+++ b/Precio.java
@@ -1,6 +1,6 @@
 public class Precio {
 
-    static final double IVA = 0.21;
+    static final double IVA = 0.10;
     static final double DESCUENTO = 0.15;
 
     static double total(double base) {
```

Primero, quién, cuándo y por qué. Después, los cambios, como en `git diff`. Con `git show --stat HEAD~1`, en lugar de los cambios sale la lista de archivos y cuántas líneas cambiaron en cada uno.

Para comparar dos momentos, `git diff` con dos nombres: `git diff HEAD~2 HEAD`. El orden importa: primero el viejo.

## Un archivo como estaba

Un commit y un archivo, separados por `:`, son ese archivo en ese momento:

```bash
git show HEAD~2:Precio.java
```

Sale en la pantalla. Para guardarlo en otro archivo y compararlos con calma:

```bash
git show HEAD~2:Precio.java > antes.txt
```

La ruta se escribe entera desde la carpeta principal del repositorio, aunque estés en otra: `git show HEAD~2:src/Precio.java`.

## Quién escribió esto

`git blame` dice, para cada línea, el último commit que la cambió:

```bash
git blame -L 3,4 Precio.java
```

```text
33fd25e (Luis Vega 2026-11-05 10:00:00 +0100 3)     static final double IVA = 0.10;
b582bd8 (Luis Vega 2026-10-02 10:00:00 +0100 4)     static final double DESCUENTO = 0.15;
```

`-L 3,4` se queda con esas líneas; sin ella sale el archivo entero. Con el identificador, `git show 33fd25e` explica el porqué.

<div class="aviso ojo">
<p class="aviso-titulo"><code>git blame</code> no dice quién escribió la línea primero</p>

Dice quién la **cambió por última vez**, no quién la inventó. Si alguien solo cambió los espacios, sale esa persona: con `git blame -w` no cuentan.

</div>

## Práctica

Una tienda en Java con el historial ya hecho. El IVA y el descuento no son los de siempre, y te toca averiguar qué ha pasado.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap03.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap03.sh
  mkdir cap03 && cd cap03 && bash ../cap03.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap03`, para no guardarlo en un commit sin querer.

- [ ] Mira el historial con `git log --oneline`. En esta práctica no hagas commits.
- [ ] Crea `respuestas.txt` con estas cinco líneas, con la respuesta detrás de los dos puntos:

  | Línea | Qué hay que averiguar |
  |---|---|
  | `total:` | cuántos commits hay |
  | `luis:` | cuántos son de Luis |
  | `iva:` | quién cambió por última vez la línea del IVA de `Precio.java` |
  | `descuento:` | el mensaje, sin el identificador, del commit en el que el descuento pasó a 0.15 |
  | `archivo:` | qué archivo cambió el commit anterior al último, `HEAD~1` |

- [ ] Guarda en `antes.txt` cómo era `Precio.java` hace dos commits, en `HEAD~2`.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Las órdenes para averiguarlo:

```bash
git log --oneline
git log --oneline --author=Luis
git blame Precio.java
git log --oneline -S"DESCUENTO = 0.15"
git show --stat HEAD~1
git show HEAD~2:Precio.java > antes.txt
```

Y `respuestas.txt`:

```text
total: 7
luis: 3
iva: Luis Vega
descuento: Ajusta la campaña de otoño
archivo: Precio.java
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué commit es <code>HEAD~3</code>?</summary>

El que está tres antes del commit en el que estás.

</details>

<details class="aviso pregunta">
<summary>¿Entra <code>HEAD~2</code> en el tramo <code>HEAD~2..HEAD</code>?</summary>

No. Entran los dos que van después.

</details>

<details class="aviso pregunta">
<summary>Un método ha desaparecido y nadie sabe cuándo. ¿Qué usas?</summary>

`git log -S"nombreDelMetodo"`: el primero de la lista suele ser el que lo quitó.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>git show HEAD~1</code> y <code>git show HEAD~1:Precio.java</code>?</summary>

El primero enseña lo que **cambió** en ese commit. El segundo, el archivo **entero** como estaba entonces.

</details>

<details class="aviso pregunta">
<summary>¿Qué dice <code>git blame</code> de una línea?</summary>

El último commit que la cambió, con su autor y su fecha.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git log -p -- archivo` | Cambios de un archivo |
| `git log -S"texto"` | Cuándo entró o salió |
| `git show HEAD~1` | El commit anterior |
| `git show HEAD~2:a` | Un archivo como estaba |
| `git blame archivo` | Quién cambió cada línea |
| `A..B` | De A, sin él, hasta B |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-log](https://git-scm.com/docs/git-log), [git-show](https://git-scm.com/docs/git-show), [git-blame](https://git-scm.com/docs/git-blame) y [gitrevisions](https://git-scm.com/docs/gitrevisions).
- *Pro Git*, en inglés: [ver el historial](https://git-scm.com/book/en/v2/Git-Basics-Viewing-the-Commit-History) y [nombrar commits](https://git-scm.com/book/en/v2/Git-Tools-Revision-Selection).
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error.

</details>
