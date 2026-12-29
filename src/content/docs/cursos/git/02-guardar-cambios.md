---
title: "Guardar cambios"
description: "Las tres zonas por las que pasa un cambio, elegir qué entra en cada commit, comparar antes de guardar y decirle a Git qué archivos no debe mirar."
sidebar: {"order": 2, "label": "02 · Guardar cambios", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Por qué guardar son dos pasos, `add` y `commit`.
- Leer `git status`, también en su forma corta.
- Ver qué has cambiado antes de guardarlo.
- Repartir tus cambios en varios commits con sentido.
- Decirle a Git qué archivos no debe guardar nunca.

</div>

## Las tres zonas

Un cambio pasa por tres sitios hasta quedar guardado:

<img src="/img/cursos/git/02-guardar-cambios/zonas.svg" alt="Las tres zonas: carpeta de trabajo, preparado e historial" width="690" height="222" loading="lazy" />

*`git add` prepara y `git commit` guarda lo preparado.*

La zona del medio es lo que hace distinto a Git. Imagina que preparas un paquete: con `git add` metes cosas en la caja, y con `git commit` la cierras y le pones la etiqueta. Lo que dejes fuera se queda en tu carpeta, sin perderse.

Sirve para que cada commit cuente **una sola cosa**. Si has corregido una errata y además has añadido una función, son dos commits, aunque lo hayas hecho todo a la vez.

<div class="aviso info">
<p class="aviso-titulo">Otros nombres de la zona del medio</p>

En inglés es *staging area* o *index*. Los mensajes de Git en español dicen «área de stage».

</div>

## Preparar y guardar

| Orden | Qué prepara |
|---|---|
| `git add notas.md` | Ese archivo |
| `git add src/` | Todo lo que hay en esa carpeta |
| `git add .` | Todo, desde la carpeta en la que estás |
| `git add -p` | Te pregunta trozo a trozo |

Con `-p`, contesta `y` para preparar ese trozo, `n` para dejarlo y `q` para terminar.

Si te equivocas, `git restore --staged notas.md` lo saca de lo preparado. El archivo no cambia.

<div class="aviso ojo">
<p class="aviso-titulo">Si editas después de <code>git add</code>, repítelo</p>

`git add` prepara el archivo **tal como está en ese momento**. Si lo editas después, el cambio nuevo no entra en el commit hasta que vuelvas a hacer `git add`.

</div>

`git commit -am "Mensaje"` se salta el primer paso: prepara y guarda todos los archivos que Git ya conocía. Los **nuevos** se quedan fuera.

## Leer `git status`

Este repositorio tiene un archivo preparado y editado después, y otro nuevo:

```text
En la rama main
Cambios a ser confirmados:
  (usa "git restore --staged <archivo>..." para sacar del área de stage)
	modificados:     tortilla.md

Cambios no rastreados para el commit:
  (usa "git add <archivo>..." para actualizar lo que será confirmado)
  (usa "git restore <archivo>..." para descartar los cambios en el directorio de trabajo)
	modificados:     tortilla.md

Archivos sin seguimiento:
  (usa "git add <archivo>..." para incluirlo a lo que será confirmado)
	gazpacho.md
```

- **Cambios a ser confirmados**: lo preparado, lo que entrará en el commit.
- **Cambios no rastreados para el commit**: lo que has editado y no has preparado. El nombre despista: son archivos que Git sí sigue.
- **Archivos sin seguimiento**: los nuevos, que Git no guarda todavía.

`tortilla.md` sale dos veces, y no es un error: una parte del cambio está preparada y otra no.

<div class="aviso ojo">
<p class="aviso-titulo"><code>git restore</code> sin <code>--staged</code> borra tus cambios</p>

La segunda sugerencia, `git restore <archivo>` sin `--staged`, **borra** esos cambios de tu carpeta. Git no los puede recuperar, porque nunca los guardó.

</div>

`git status -s` dice lo mismo en una línea por archivo:

```text
MM tortilla.md
?? gazpacho.md
```

La primera letra es lo preparado y la segunda, lo que está sin preparar:

| Letras | Significa |
|---|---|
| `??` | Nuevo, sin seguimiento |
| `A` | Nuevo, preparado |
| `M` a la izquierda | Cambiado y preparado |
| `M` a la derecha | Cambiado y sin preparar |
| `D` | Borrado: preparado a la izquierda, sin preparar a la derecha |
| `AM` | Nuevo y preparado, y cambiado después |

## Ver qué has cambiado

Antes de guardar, mira qué vas a guardar. Cada forma de `git diff` compara dos zonas:

<img src="/img/cursos/git/02-guardar-cambios/diff.svg" alt="Qué compara cada forma de git diff" width="690" height="270" loading="lazy" />

*Justo antes de un commit, la que interesa es `git diff --staged`: enseña lo que va a entrar. `HEAD` es aquí el último commit.*

En el repositorio de antes:

```bash
git diff --staged
```

```text
diff --git a/tortilla.md b/tortilla.md
index 36621db..c81d475 100644
--- a/tortilla.md
+++ b/tortilla.md
@@ -1 +1,2 @@
 # Tortilla
+- sal
```

Las líneas con `+` son nuevas y las que llevan `-` se han quitado. Una línea cambiada sale dos veces: la vieja con `-` y la nueva con `+`. Si el texto no cabe en la pantalla, Git lo abre para leerlo por páginas: se avanza con la barra espaciadora y se sale con `q`.

<div class="aviso ojo">
<p class="aviso-titulo">Si <code>git diff</code> no enseña nada, prueba con <code>--staged</code></p>

Si `git diff` no enseña nada, puede que ya lo hayas preparado todo. Prueba con `--staged`. Los archivos nuevos tampoco salen en `git diff`: cuando los preparas, salen con `--staged`.

</div>

## Un buen mensaje

El mensaje lo leerás tú dentro de seis meses. Di **qué hace** el cambio, en una línea corta:

| En lugar de | Mejor |
|---|---|
| `cambios` | `Corrige el total con descuento` |
| `arreglos varios` | Dos commits, cada uno con lo suyo |

## Lo que Git no debe guardar

Hay archivos que no van en el historial: lo que genera el compilador, los de tu editor y, sobre todo, las contraseñas. Se escriben en un archivo llamado `.gitignore`, en la carpeta principal del repositorio, la que contiene `.git`:

```text
# Lo que genera Maven
target/

# Registros
*.log

# Claves
claves.txt
```

| Línea | Ignora |
|---|---|
| `target/` | Las carpetas con ese nombre |
| `*.log` | Todo lo que acabe en `.log` |
| `/notas.txt` | Solo el de la carpeta del `.gitignore` |
| `!importante.log` | Nada: es una excepción, ese sí se guarda |

`.gitignore` sí se guarda en un commit: así vale para todo el equipo. Para saber qué línea ignora un archivo, `git check-ignore -v target/Agenda.class`.

<div class="aviso ojo">
<p class="aviso-titulo"><code>.gitignore</code> no afecta a lo que ya está guardado</p>

`.gitignore` solo vale para archivos que Git **todavía no guarda**. Si ya está en el historial, Git lo sigue mirando. Para que deje de hacerlo sin borrarlo de tu disco: `git rm --cached archivo` y un commit.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Una contraseña guardada sigue en el historial</p>

Si has guardado una contraseña en un commit, quitarla en el siguiente no basta: sigue en el historial. Si el repositorio está publicado, cámbiala cuanto antes.

</div>

## Práctica

Una agenda en Java a la que le has hecho varias cosas a la vez. Te toca repartirlas en commits; el orden da igual.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap02.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap02.sh
  mkdir cap02 && cd cap02 && bash ../cap02.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap02`, para no guardarlo en un commit sin querer.

- [ ] Mira qué hay con `git status` y `git diff`. Verás dos archivos cambiados y dos cosas que no deberían guardarse nunca.
- [ ] Crea un `.gitignore` que ignore la carpeta `target/` y el archivo `claves.txt`, y guárdalo solo a él en un commit: `Ignora lo generado`.
- [ ] Guarda el cambio de `README.md` en otro commit: `Corrige el README`.
- [ ] Guarda el de `Agenda.java` en otro: `Añade la búsqueda por nombre`.
- [ ] Crea `pendiente.md` con la línea `- Exportar a CSV` y prepáralo, **sin** hacer el commit. Después añádele otra línea, `- Importar de CSV`, y no la prepares. Mira `git status -s` y las dos formas de `git diff`.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap02`:

```bash
printf 'target/\nclaves.txt\n' > .gitignore
git add .gitignore
git commit -m "Ignora lo generado"
git add README.md
git commit -m "Corrige el README"
git add Agenda.java
git commit -m "Añade la búsqueda por nombre"
echo '- Exportar a CSV' > pendiente.md
git add pendiente.md
echo '- Importar de CSV' >> pendiente.md
```

`git status -s` termina así: `AM pendiente.md`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>git add</code> y <code>git commit</code>?</summary>

`git add` elige lo que va a entrar. `git commit` lo guarda en el historial.

</details>

<details class="aviso pregunta">
<summary>Preparas un archivo y lo vuelves a editar. ¿Qué entra en el commit?</summary>

Lo que había al hacer `git add`. El cambio posterior se queda sin preparar.

</details>

<details class="aviso pregunta">
<summary>¿Cómo ves exactamente lo que va a entrar en el commit?</summary>

Con `git diff --staged`.

</details>

<details class="aviso pregunta">
<summary>¿Guarda <code>git commit -am</code> un archivo nuevo?</summary>

No. Solo los que Git ya conocía. Uno nuevo necesita su `git add`.

</details>

<details class="aviso pregunta">
<summary>Añades <code>datos.db</code> a <code>.gitignore</code>, pero Git lo sigue mirando. ¿Por qué?</summary>

Porque ya estaba en el historial. Hay que quitarlo con `git rm --cached datos.db` y hacer un commit.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git add -p` | Elige trozo a trozo |
| `git status -s` | Estado en corto |
| `git diff` | Lo que falta por preparar |
| `git diff --staged` | Lo que va a entrar |
| `git rm --cached a` | Deja de seguirlo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-add](https://git-scm.com/docs/git-add), [git-commit](https://git-scm.com/docs/git-commit), [git-status](https://git-scm.com/docs/git-status), [git-diff](https://git-scm.com/docs/git-diff), [gitignore](https://git-scm.com/docs/gitignore) y [git-rm](https://git-scm.com/docs/git-rm).
- *Pro Git*, en inglés: [guardar cambios](https://git-scm.com/book/en/v2/Git-Basics-Recording-Changes-to-the-Repository).
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error.

</details>
