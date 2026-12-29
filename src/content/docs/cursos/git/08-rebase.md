---
title: "Rebase"
description: "Qué hace git rebase, cómo deja el historial en línea recta, cómo se resuelven sus conflictos, en qué se diferencia de merge y la regla que nunca hay que saltarse."
sidebar: {"order": 8, "label": "08 · Rebase", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué hace `git rebase` con tus commits.
- Poner tu rama al día con `main` sin commits de fusión.
- Resolver los conflictos de un rebase, o cancelarlo.
- Cuándo usar `rebase` y cuándo `merge`.
- La regla que nunca hay que saltarse.

</div>

Tu rama salió de `main` hace días y `main` ha seguido avanzando. Con `merge` (capítulo 06) juntas las dos con un commit de fusión. `rebase` hace otra cosa: **mueve tus commits** para que salgan del último de `main`, como si hubieras empezado hoy.

## Qué hace

```bash
git switch envios
git rebase main
```

```text
Aplicando rebase (1/2)
Aplicando rebase (2/2)
Rebase aplicado satisfactoriamente y actualizado refs/heads/envios.
```

Se lee «pon mi rama encima de `main`». Git aparta tus commits, lleva la rama al último de `main` y vuelve a aplicar tus cambios encima, uno a uno.

<img src="/img/cursos/git/08-rebase/rebase.svg" alt="Antes y después de git rebase main: D y E se copian detrás de B como D2 y E2" width="650" height="607" loading="lazy" />

*D2 y E2 hacen los mismos cambios que D y E, pero son commits nuevos, con otro identificador: tienen otro padre. Los originales quedan fuera de la rama, como con `--amend` en el capítulo 04.*

`main` no cambia. Ahora, desde `main`, la fusión es un avance rápido:

```bash
git switch main
git merge --ff-only envios
```

También se puede escribir `git rebase main envios`, sin cambiar antes de rama. Ojo: esa forma te cambia a `envios` y te deja allí.

## Rebase o merge

Los dos juntan el mismo trabajo y normalmente dejan los mismos archivos. Cambia cómo queda el historial:

<img src="/img/cursos/git/08-rebase/comparar.svg" alt="El mismo trabajo con merge, con un commit de fusión, y con rebase, en línea recta" width="630" height="454" loading="lazy" />

*Con `merge` se ve que hubo una rama. Con `rebase`, el historial se lee de un tirón.*

| | `merge` | `rebase` |
|---|---|---|
| Historial | Cuenta lo que pasó, con sus ramas | En línea recta, más fácil de leer |
| Tus commits | Siguen iguales | Se copian: son otros |
| Conflictos | Se resuelven una vez | Puede haberlos en cada commit que se copia |
| Con lo ya compartido | ✅ | — |

Lo habitual es **`rebase` para poner al día tu rama** mientras trabajas en ella sola, y **`merge` para llevarla a `main`**. En GitHub puedes elegir cómo entra la rama al aceptar los cambios (capítulo 10).

## La regla de oro

<div class="aviso peligro">
<p class="aviso-titulo">No hagas rebase de commits que ya has compartido</p>

Rebase hace commits nuevos y deja los viejos fuera. Si alguien ya tenía los viejos, vuestros historiales dejan de encajar y Git le pedirá juntar dos versiones del mismo trabajo. Mientras la rama solo esté en tu ordenador, o solo trabajes tú en ella, no hay problema. Si ya la habías subido, tendrás que forzar la subida (capítulo 09). Es la misma regla que con `--amend`.

</div>

## Conflictos en un rebase

Al copiar cada commit, Git junta cambios igual que `merge`, así que puede parar en un conflicto:

```text
Aplicando rebase (1/1)
Auto-fusionando README.md
CONFLICTO (contenido): Conflicto de fusión en README.md
error: no se pudo aplicar 2356c8d... Anuncia las ofertas
```

Detrás salen, en inglés, las pistas de qué hacer. Se resuelve como en el capítulo 07, pero se termina con `git rebase --continue`:

```bash
# Edita README.md y quita las marcas
git add README.md
git rebase --continue
```

Se abre el editor con el mensaje del commit que se estaba copiando: guarda y cierra. Si quedaban más commits, Git sigue con ellos, y puede volver a parar.

| Quieres… | Orden |
|---|---|
| seguir, con el conflicto resuelto y preparado | `git rebase --continue` |
| saltarte el commit que choca: sus cambios no estarán en la rama | `git rebase --skip` |
| volver a como estaba todo antes del rebase | `git rebase --abort` |

Si usaste `git rebase main rama`, al abortar te quedas en `rama`: vuelve con `git switch`.

<div class="aviso ojo">
<p class="aviso-titulo">En un rebase, los dos lados del conflicto se invierten</p>

En un rebase, los papeles se dan la vuelta. Entre `<<<<<<< HEAD` y `=======` está lo de **`main`**, la base sobre la que se copia, y debajo, **tu commit**:

```text
<<<<<<< HEAD
Precios con IVA del 21 %.
=======
Precios con IVA. Ofertas cada lunes.
>>>>>>> 2356c8d (Anuncia las ofertas)
```

Por lo mismo, `--ours` es `main` y `--theirs`, lo tuyo.

</div>

Mientras el rebase está parado no estás en ninguna rama: `git status` empieza por «rebase interactivo en progreso», aunque no hayas pedido uno interactivo. Termina o aborta antes de seguir trabajando.

<div class="aviso info">
<p class="aviso-titulo">Más adelante</p>

`git pull --rebase` pone tu rama al día con la del servidor de esta forma (capítulo 09). Con `git rebase -i` se pueden además juntar, reordenar o reescribir commits (capítulo 13).

</div>

## Práctica

Dos ramas de la tienda se han quedado atrás. `envios` tiene que entrar en `main` sin commits de fusión, y `ofertas` solo hay que ponerla al día.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap08.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap08.sh
  mkdir cap08 && cd cap08 && bash ../cap08.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap08`, para no guardarlo en un commit sin querer.

- [ ] Mira el dibujo con `git log --oneline --graph --all`.
- [ ] Pon `envios` encima de `main` con un rebase. Después, desde `main`, fusiónala con avance rápido (`--ff-only`) y borra la rama.
- [ ] Pon `ofertas` encima de `main`, que ya tiene los envíos. Chocará en `README.md`: deja una sola línea, `Precios con IVA del 21 %. Ofertas cada lunes.`, y termina el rebase.
- [ ] Vuelve a `main`. `ofertas` no se fusiona todavía.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap08`:

```bash
git switch envios
git rebase main
git switch main
git merge --ff-only envios
git branch -d envios
git switch ofertas
git rebase main
# Edita README.md: Precios con IVA del 21 %. Ofertas cada lunes.
git add README.md
git rebase --continue
git switch main
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué hace <code>git rebase main</code> estando en <code>envios</code>?</summary>

Copia los commits de `envios` que no están en `main` detrás del último de `main`, y mueve `envios` hasta la copia.

</details>

<details class="aviso pregunta">
<summary>Después de un rebase, ¿son tus commits los mismos?</summary>

No. Hacen los mismos cambios, pero son commits nuevos, con otro identificador.

</details>

<details class="aviso pregunta">
<summary>¿Puedes hacer rebase de una rama que ya ha descargado un compañero?</summary>

No. Él tiene los commits viejos y tú otros nuevos, y los historiales dejan de encajar.

</details>

<details class="aviso pregunta">
<summary>En un conflicto de rebase, ¿qué hay entre <code>&lt;&lt;&lt;&lt;&lt;&lt;&lt; HEAD</code> y <code>=======</code>?</summary>

Lo de la rama sobre la que copias, normalmente `main`. Lo tuyo va debajo.

</details>

<details class="aviso pregunta">
<summary>¿Cómo dejas un rebase como si no hubiera empezado?</summary>

`git rebase --abort`.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git rebase main` | Tu rama, encima de main |
| `git rebase --continue` | Sigue tras resolver |
| `git rebase --skip` | Se salta ese commit |
| `git rebase --abort` | Vuelve a antes |
| `git merge --ff-only r` | Después, sin fusión |
| Regla de oro | Nada ya compartido |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-rebase](https://git-scm.com/docs/git-rebase) y [git-merge](https://git-scm.com/docs/git-merge).
- *Pro Git*, en inglés: [rebase](https://git-scm.com/book/en/v2/Git-Branching-Rebasing), con «The Perils of Rebasing».
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error.

</details>
