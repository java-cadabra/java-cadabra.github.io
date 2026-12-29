---
title: "Etiquetas y versiones"
description: "Marcar una versión con una etiqueta, subirla, elegir su número, volver a una versión publicada y escribir mensajes de commit que sirvan después."
sidebar: {"order": 11, "label": "11 · Etiquetas y versiones", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Marcar una versión con una etiqueta y subirla.
- Elegir el número de la versión siguiente.
- Volver a una versión publicada y ver qué ha cambiado desde ella.
- Escribir mensajes de commit que ayuden meses después.

</div>

«En la 1.0 funcionaba.» Para comprobarlo hay que saber qué commit era la 1.0. Una **etiqueta** (*tag*) es un nombre fijo para un commit. Se parece a una rama, con una diferencia: la rama avanza con cada commit y la etiqueta **se queda donde la pusiste**.

<img src="/img/cursos/git/11-etiquetas-y-versiones/versiones.svg" alt="Cinco commits con las etiquetas v1.0.0, v1.0.1 y v1.1.0; main está en el último" width="660" height="173" loading="lazy" />

*Con el próximo commit, `main` se irá a la derecha. Las etiquetas no se moverán.*

## Crear una etiqueta

```bash
git tag -a v1.0.0 -m "Primera versión de la tienda"
```

Marca el commit en el que estás. Para marcar uno anterior, pon su identificador al final:

```bash
git tag -a v1.0.1 -m "Corrige el redondeo" 43b586c
```

La `v` de delante es una costumbre, no una obligación. Elige con ella o sin ella, y siempre igual.

Hay dos clases de etiqueta:

| | Anotada: `git tag -a` | Ligera: `git tag nombre` |
|---|---|---|
| Guarda autor, fecha y mensaje | ✅ | — |
| La usa `git describe` | ✅ | — |
| Para | Versiones publicadas | Una marca tuya, de paso |

Para las versiones, siempre `-a`: dentro de un año querrás saber quién la publicó y cuándo.

## Verlas

```bash
git tag
git show v1.0.0
```

`git tag` las enumera, y `git tag -n` añade su mensaje. `git show` enseña la etiqueta y, debajo, su commit:

```text
tag v1.0.0
Tagger: Ana Ruiz <ana@example.com>
Date:   Wed Dec 2 12:00:00 2026 +0100

Primera versión de la tienda

commit fc4ec94358e30987687d78c2561360d1debb0edc
```

<div class="aviso consejo">
<p class="aviso-titulo">La 1.10 va después de la 1.9</p>

`git tag` ordena por letras y pone `v1.10.0` antes que `v1.9.0`. Con `git tag --sort=version:refname` salen en el orden de las versiones.

</div>

## Subirlas

<div class="aviso ojo">
<p class="aviso-titulo"><code>git push</code> no sube las etiquetas</p>

Es el olvido más común: la versión está etiquetada en tu ordenador y nadie más la ve.

</div>

| Quieres subir… | Orden |
|---|---|
| una | `git push origin v1.1.0` |
| todas las que falten | `git push --tags` |
| los commits, con sus etiquetas anotadas | `git push --follow-tags` |

`--tags` sube también las ligeras, las que eran solo para ti. Al revés no hay que hacer nada especial: `git fetch` y `git pull` traen las etiquetas de los commits que descargan.

## Borrar una etiqueta

```bash
git tag -d version-final
git push origin --delete version-final
```

La primera orden la borra de tu ordenador y la segunda, del servidor. Los commits no se tocan.

<div class="aviso peligro">
<p class="aviso-titulo">Una versión publicada no se mueve</p>

Si te equivocas de commit y la etiqueta no ha salido de tu ordenador, bórrala y créala otra vez. Si ya la has subido, déjala y publica la siguiente, `v1.0.2`. Quien ya la tenga no recibe el cambio, y habría dos `v1.0.1` distintas por el mundo.

</div>

## Qué número toca

Lo más usado es el **versionado semántico** (*SemVer*), con tres números: `MAYOR.MENOR.PARCHE`.

| Si el cambio… | Sube | De 1.4.2 a |
|---|---|---|
| corrige un fallo | El parche | 1.4.3 |
| añade algo, y lo de antes sigue funcionando | El menor | 1.5.0 |
| rompe algo a quien ya lo usaba | El mayor | 2.0.0 |

Al subir un número, los de su derecha vuelven a cero. «Romper» se mira desde fuera: si alguien que usa tu biblioteca tiene que cambiar su código para actualizar, es una versión mayor, aunque tú hayas tocado una sola línea. Con `0.` delante, el proyecto está empezando y puede cambiar cualquier cosa.

## Usar las versiones

`git describe` dice en qué versión estás:

```bash
git describe
```

```text
v1.0.0-2-gb4b47b0
```

Se lee: dos commits después de `v1.0.0`, en el commit `b4b47b0` (la `g` es de Git). Justo en una versión, sale solo su nombre. Muchos proyectos lo usan para poner el número al programa al compilarlo.

Una etiqueta vale en cualquier sitio donde sirva un commit:

| Quieres… | Orden |
|---|---|
| ver qué ha cambiado entre dos versiones | `git log --oneline v1.0.0..v1.1.0` |
| probar una versión antigua | `git switch --detach v1.0.0` |
| arreglar una versión antigua | `git switch -c arreglo-1.0 v1.0.0` |

Con `--detach` no estás en ninguna rama (capítulo 05): mira y prueba, y vuelve con `git switch main`. Si vas a hacer commits, crea una rama, como en la última fila. Sin una cosa ni la otra, Git se niega:

```text
fatal: se esperaba un branch, se obtuvo tag 'v1.0.0'
```

<div class="aviso info">
<p class="aviso-titulo">Las <em>releases</em> de GitHub</p>

Una *release* es una página de GitHub sobre una etiqueta, con sus notas y los archivos para descargar. En la página del repositorio, a la derecha de la lista de archivos, pulsa *Releases* → *Draft a new release*. Elige la etiqueta en *Choose a tag* y escribe las notas, o pulsa *Generate release notes* para que las saque de los pull requests. Termina con *Publish release*. Desde la terminal, `gh release create v1.1.0`.

</div>

## Mensajes que sirven

Las notas de una versión salen de los mensajes de los commits. Compara:

| Poco útil | Útil |
|---|---|
| `cambios` | `Añade el envío a domicilio` |
| `arreglo` | `Corrige el redondeo de los precios` |
| `Cambia 30 por 50 en Envio.java` | `Sube el envío gratis a 50 €` |

- **El título**, en una línea corta: el manual aconseja no pasar de 50 caracteres. Di qué hace el commit.
- **Una línea en blanco.** Git toma como título todo lo que hay hasta ella, y es lo que enseñan `git log --oneline` y GitHub.
- **La explicación**, si hace falta: por qué se cambia. Lo que cambia ya se ve en el `diff`; el porqué solo lo sabes tú.

```bash
git commit
```

Sin `-m`, se abre el editor y puedes escribirlo entero. También vale un `-m` para cada parte:

```bash
git commit -m "Sube el envío gratis a 50 €" -m "Con 30 € se perdía dinero en los pedidos pequeños."
```

<div class="aviso info">
<p class="aviso-titulo"><em>Conventional Commits</em></p>

Algunos equipos empiezan el título con una palabra fija: `feat: añade el envío a domicilio` si añade algo, `fix: corrige el redondeo` si corrige un fallo y, si rompe algo, una exclamación: `feat!: …`. Un programa puede leerlo y decidir solo el número de versión: `fix`, parche; `feat`, menor; `!`, mayor. Úsalo si lo usa tu equipo.

</div>

## Práctica

La tienda publicó la 1.0.0 y desde entonces hay dos commits sin versión: una corrección y algo nuevo. Además, alguien subió una etiqueta que no dice nada, `version-final`.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap11.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap11.sh
  mkdir cap11 && cd cap11 && bash ../cap11.sh
  cd tienda
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap11`, para no guardarlo en un commit sin querer.

- [ ] Mira `git log --oneline`, `git tag -n` y `git describe`.
- [ ] En `Envio.java`, sube `GRATIS_DESDE` de 30 a 50. Guárdalo con el título `Sube el envío gratis a 50 €` y, debajo, una frase con el porqué.
- [ ] Etiqueta el commit `Corrige el redondeo de los precios` con el número que le toca después de la 1.0.0. Usa una etiqueta anotada, con la `v` delante.
- [ ] Etiqueta también el último commit. Desde la versión anterior se ha añadido el envío a domicilio: ¿qué número es?
- [ ] Borra `version-final` de tu ordenador y del servidor.
- [ ] Sube `main` y las dos etiquetas.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap11/tienda`:

```bash
# Edita Envio.java: GRATIS_DESDE = 50
git add Envio.java
git commit -m "Sube el envío gratis a 50 €" -m "Con 30 € se perdía dinero en los pedidos pequeños."
git tag -a v1.0.1 -m "Corrige el redondeo" HEAD~2
git tag -a v1.1.0 -m "Envío a domicilio"
git tag -d version-final
git push origin --delete version-final
git push
git push --tags
```

La primera es `v1.0.1`, porque solo corrige un fallo. La segunda, `v1.1.0`: añade algo sin romper lo que había.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿En qué se diferencia una etiqueta de una rama?</summary>

La rama avanza con cada commit. La etiqueta se queda siempre en el mismo.

</details>

<details class="aviso pregunta">
<summary>Has creado <code>v1.2.0</code> y has hecho <code>git push</code>. ¿La ven los demás?</summary>

No. Las etiquetas se suben aparte: `git push origin v1.2.0`, `--tags` o `--follow-tags`.

</details>

<details class="aviso pregunta">
<summary>Estás en la 2.3.1 y añades una función sin romper nada. ¿Qué versión toca?</summary>

La 2.4.0: sube el segundo número y el tercero vuelve a cero.

</details>

<details class="aviso pregunta">
<summary>Has publicado <code>v1.0.1</code> en el commit equivocado. ¿La mueves?</summary>

No. Publicas la `v1.0.2`. Quien ya tenga la `v1.0.1` no recibiría el cambio.

</details>

<details class="aviso pregunta">
<summary>¿Qué va en la explicación de un commit, debajo del título?</summary>

El porqué. Lo que ha cambiado ya se ve en el `diff`.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/11-chuleta.svg" alt="Lo que añade el capítulo 11 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git tag -a v1.0.0` | Marca una versión |
| `git tag -n` | Las que hay, con mensaje |
| `git push origin v1.0.0` | Sube esa etiqueta |
| `git push --tags` | Sube todas |
| `git describe` | En qué versión estás |
| `git switch --detach v1` | Prueba esa versión |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-tag](https://git-scm.com/docs/git-tag) (sobre todo «On Re-tagging»), [git-describe](https://git-scm.com/docs/git-describe), [git-push](https://git-scm.com/docs/git-push) y [git-commit](https://git-scm.com/docs/git-commit).
- *Pro Git*, en inglés: [etiquetas](https://git-scm.com/book/en/v2/Git-Basics-Tagging).
- [Versionado semántico 2.0.0](https://semver.org/lang/es/) y [Conventional Commits 1.0.0](https://www.conventionalcommits.org/es/v1.0.0/).
- Documentación de GitHub: [las *releases*](https://docs.github.com/es/repositories/releasing-projects-on-github/about-releases).
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error.

</details>
