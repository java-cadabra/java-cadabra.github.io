---
title: "Conflictos"
description: "Por qué Git no puede juntar dos cambios, cómo leer las marcas que deja en el archivo, y cómo resolver el conflicto o volver atrás sin perder nada."
sidebar: {"order": 7, "label": "07 · Conflictos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Por qué sale un conflicto y por qué no es un error.
- Leer las marcas que deja Git en el archivo.
- Resolverlo y terminar la fusión.
- Quedarte entero con una de las dos versiones.
- Abortar y dejarlo todo como estaba.

</div>

En el capítulo 06, Git juntaba solo el trabajo de dos ramas. Lo hace línea a línea: si cada rama cambió una parte distinta del archivo, junta las dos. Pero si las dos cambiaron **la misma zona** de forma distinta (las mismas líneas, líneas pegadas, o cada una añadió algo en el mismo sitio), no sabe cómo juntarlo y te pregunta. Eso es un **conflicto**: no se ha roto nada, solo falta tu decisión.

## Cuando sale

```bash
git merge rebajas
```

```text
Auto-fusionando Precio.java
CONFLICTO (contenido): Conflicto de fusión en Precio.java
Auto-fusionando README.md
CONFLICTO (contenido): Conflicto de fusión en README.md
Fusión automática falló; arregle los conflictos y luego realice un commit con el resultado.
```

La fusión se queda **a medias**: Git ha juntado lo que ha podido y espera. `git status` dice qué falta:

```text
En la rama main
Tienes rutas no fusionadas.
  (fix conflicts and run "git merge --continue")
  (usa "git merge --abort" para abortar la fusion)

Cambios a ser confirmados:
	modificados:     tienda.properties

Rutas no fusionadas:
  (usa "git add <archivo>..." para marcar una resolución)
	modificados por ambos:  Precio.java
	modificados por ambos:  README.md
```

`tienda.properties` solo cambió en `rebajas`, así que entró sin más y ya está preparado. Los otros dos, *modificados por ambos*, te esperan. La línea que sale en inglés es nueva en Git 2.98 y todavía no tiene traducción.

## Leer las marcas

Git escribe las dos versiones dentro del archivo, entre marcas:

```text
public class Precio {

    static final double IVA = 0.21;
<<<<<<< HEAD
    static final double DESCUENTO = 0.15;
=======
    static final double DESCUENTO = 0.20;
>>>>>>> rebajas
}
```

| Marca | Lo que viene después |
|---|---|
| `<<<<<<< HEAD` | Lo de tu rama, la que recibe la fusión |
| `=======` | Lo que llega de la otra rama |
| `>>>>>>> rebajas` | Fin del conflicto |

Lo que está fuera de las marcas ya está fusionado. Un archivo puede tener varios trozos así; tu editor suele colorearlos y ofrecer botones para elegir.

<div class="aviso consejo">
<p class="aviso-titulo">Ver también cómo era antes</p>

Con `git config --global merge.conflictStyle zdiff3`, Git añade un tercer trozo, tras `|||||||`, con cómo estaban esas líneas antes de que las ramas se separaran (aquí, el 0.10). Ayuda mucho a entender qué cambió cada uno.

</div>

## Resolver

<img src="/img/cursos/git/07-conflictos/pasos.svg" alt="Resolver un conflicto en cuatro pasos, o volver atrás con --abort" width="900" height="243" loading="lazy" />

*`git merge --continue` hace el commit de fusión, igual que si no hubiera habido conflicto.*

1. **Edita** cada archivo y déjalo como tiene que quedar. Puede ser una de las dos versiones, las dos o una mezcla. Borra las tres marcas.
2. **Prepara** cada uno con `git add`. Para Git, eso significa «resuelto».
3. **Termina** con `git merge --continue`. Se abre el editor con el mensaje de siempre, `Merge branch 'rebajas'`: guarda y cierra.

```bash
git add Precio.java README.md
git merge --continue
```

```text
[main 97db6c9] Merge branch 'rebajas'
```

`git commit` hace lo mismo que `git merge --continue`, y lo verás en muchos sitios.

<div class="aviso ojo">
<p class="aviso-titulo">Git no comprueba si has quitado las marcas</p>

Git no mira si has quitado las marcas: `git add` acepta el archivo tal cual. Antes de preparar, busca `<<<<<<<` en el archivo, y compila o pasa los tests. Lo que se junta sin conflicto también puede romper algo.

</div>

Si intentas terminar con algún archivo sin preparar, Git se niega:

```text
error: No es posible realizar un commit porque tienes archivos sin fusionar.
```

## Quedarte con una versión entera

Si sabes que una de las dos versiones vale entera, no hace falta editar:

| Te quedas con… | Orden |
|---|---|
| lo de tu rama | `git restore --ours archivo` |
| lo de la otra rama | `git restore --theirs archivo` |

Después, `git add archivo` como siempre. Elige el archivo entero, no solo el trozo en conflicto, así que úsalo solo si de verdad sobra la otra versión. En tutoriales antiguos verás `git checkout --ours archivo`, que hace lo mismo.

## Volver atrás

```bash
git merge --abort
```

Lo deja todo como estaba antes del `git merge`. Úsalo si el conflicto es más grande de lo que esperabas o si te has liado al resolverlo. Antes de fusionar, haz un commit con lo que tengas a medias: si hay cambios sin guardar, `--abort` no siempre puede recuperarlos.

<div class="aviso info">
<p class="aviso-titulo">No solo al fusionar</p>

`git revert` (capítulo 04), `git rebase` (capítulo 08) y `git cherry-pick` (capítulo 14) juntan cambios igual que `merge`, así que también pueden parar en un conflicto. Las marcas y los pasos son los mismos, con su propio `--continue` y `--abort`.

</div>

Si prefieres una herramienta gráfica para comparar las versiones, `git mergetool` abre la que tengas configurada para cada archivo en conflicto (configúrala antes con `merge.tool`).

## Práctica

La tienda tiene dos ramas que chocan con `main`: `rebajas` hay que fusionarla, y `prueba` era una mala idea.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap07.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap07.sh
  mkdir cap07 && cd cap07 && bash ../cap07.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap07`, para no guardarlo en un commit sin querer.

- [ ] Desde `main`, fusiona `rebajas` y mira `git status`.
- [ ] En `Precio.java` gana el descuento de las rebajas, 0.20: que quede una sola línea de descuento.
- [ ] En `README.md` no hay que elegir: quédate con las dos líneas, primero la del envío gratis. Chocan aunque ninguna rama cambió la línea de la otra, porque las dos añadieron algo en el mismo sitio.
- [ ] No toques `tienda.properties`. Prepara lo resuelto y termina la fusión, con el mensaje que propone Git.
- [ ] Fusiona ahora `prueba`, mira el conflicto y abórtalo: esa rama no tiene que entrar.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap07`:

```bash
git merge rebajas
# Edita Precio.java y README.md
git add Precio.java README.md
git merge --continue
git merge prueba
git merge --abort
```

`Precio.java` y `README.md` quedan así:

```java
public class Precio {

    static final double IVA = 0.21;
    static final double DESCUENTO = 0.20;
}
```

```text
# Tienda

Precios con IVA.
Envío gratis desde 50 €.
Rebajas de enero: 20 %.
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuándo hay conflicto al fusionar?</summary>

Cuando las dos ramas cambiaron la misma zona de forma distinta: las mismas líneas, líneas pegadas o algo añadido en el mismo sitio. Si tocan partes separadas, Git las junta solo.

</details>

<details class="aviso pregunta">
<summary>Entre <code>&lt;&lt;&lt;&lt;&lt;&lt;&lt; HEAD</code> y <code>=======</code>, ¿qué hay?</summary>

La versión de tu rama, la que recibe la fusión.

</details>

<details class="aviso pregunta">
<summary>¿Qué le dice <code>git add</code> a Git durante un conflicto?</summary>

Que ese archivo ya está resuelto. Git no comprueba si quedan marcas.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace <code>git restore --theirs Precio.java</code>?</summary>

Deja el archivo entero como en la rama que llega. Después hay que prepararlo.

</details>

<details class="aviso pregunta">
<summary>Te has liado resolviendo. ¿Cómo vuelves al principio?</summary>

`git merge --abort`: todo queda como antes del `git merge`.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `<<<<<<< HEAD` | Empieza lo tuyo |
| `>>>>>>> rama` | Acaba lo que llega |
| `git add archivo` | Lo marca resuelto |
| `git merge --continue` | Termina la fusión |
| `git restore --theirs a` | Se queda lo que llega |
| `git merge --abort` | Vuelve a antes |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-merge](https://git-scm.com/docs/git-merge) (sobre todo «How conflicts are presented» y «How to resolve conflicts»), [git-restore](https://git-scm.com/docs/git-restore) y [git-mergetool](https://git-scm.com/docs/git-mergetool).
- *Pro Git*, en inglés: [conflictos básicos](https://git-scm.com/book/en/v2/Git-Branching-Basic-Branching-and-Merging) y [fusiones avanzadas](https://git-scm.com/book/en/v2/Git-Tools-Advanced-Merging).
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error.

</details>
