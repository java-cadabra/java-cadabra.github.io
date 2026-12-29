---
title: "Repositorios remotos"
description: "Clonar un repositorio, traer lo de los demás y subir lo tuyo, qué hacer cuando el servidor rechaza tu push, y conectar tu ordenador con GitHub por SSH o HTTPS."
sidebar: {"order": 9, "label": "09 · Repositorios remotos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Clonar un repositorio y qué es `origin`.
- Traer lo de los demás con `fetch` y `pull`, y subir lo tuyo con `push`.
- Qué hacer cuando el servidor rechaza tu `push`.
- Conectar tu ordenador con GitHub, por SSH o por HTTPS.
- Publicar en GitHub un repositorio que ya tienes.

</div>

Hasta aquí todo ha pasado en tu ordenador. Para trabajar con otros hace falta un sitio común: un **repositorio remoto**, una copia del repositorio en un servidor. GitHub es el más conocido; GitLab y Bitbucket hacen lo mismo. Cada persona tiene en su ordenador el repositorio completo, con todo su historial, y lo pone de acuerdo con el servidor cuando quiere.

<img src="/img/cursos/git/09-repositorios-remotos/ordenes.svg" alt="Qué mueve cada orden entre tus archivos, tu repositorio y el servidor" width="640" height="337" loading="lazy" />

*Solo `push` lleva tus commits al servidor. Un `git commit` no sale de tu ordenador.*

## Clonar

Si el repositorio ya existe en un servidor, no se usa `git init`: se **clona**.

```bash
git clone git@github.com:ana/tienda.git
cd tienda
```

`git clone` crea la carpeta `tienda`, descarga el historial entero, te deja en la rama principal y apunta de dónde ha salido. En GitHub, la dirección está en la página del repositorio, en el botón verde *Code*. Hay dos clases de dirección, SSH y HTTPS, y las dos se explican más abajo, en «Conectar con GitHub».

```bash
git remote -v
```

```text
origin	git@github.com:ana/tienda.git (fetch)
origin	git@github.com:ana/tienda.git (push)
```

**`origin`** es el nombre que Git le pone al servidor del que clonaste, para no tener que escribir la dirección cada vez. No tiene nada de especial: es una costumbre.

## Qué es `origin/main`

```bash
git branch -a
```

```text
* main
  remotes/origin/HEAD -> origin/main
  remotes/origin/antigua
  remotes/origin/main
```

- **`main`** es tu rama. Se mueve cuando haces commits.
- **`origin/main`** es una nota de dónde estaba `main` en el servidor **la última vez que hablaste con él**. No trabajas en ella: la mueve Git al hacer `fetch`, `pull` o `push`.

Las demás ramas del servidor también están, pero solo como `origin/…`. Para trabajar en una, `git switch antigua`: si no tienes una rama con ese nombre, Git la crea a partir de `origin/antigua` y las deja unidas.

<div class="aviso ojo">
<p class="aviso-titulo"><code>git status</code> no pregunta al servidor</p>

«Tu rama está actualizada con 'origin/main'» quiere decir que coincide con esa nota, que puede ser de hace días. Para saber cómo está de verdad, primero `git fetch`.

</div>

## Traer lo de los demás

```bash
git fetch
```

```text
Desde github.com:ana/tienda
   3762643..befe35d  main       -> origin/main
```

`git fetch` descarga lo nuevo y mueve `origin/main`. **No toca tu rama ni tus archivos**, así que puedes hacerlo cuando quieras. Después puedes mirar qué ha llegado antes de juntarlo:

```bash
git log --oneline main..origin/main
```

`git pull` hace las dos cosas seguidas: `git fetch` y juntar lo que llega con tu rama. Si tú no has hecho commits nuevos, es un avance rápido (capítulo 06) y no hay nada que decidir.

## Subir lo tuyo

Cuando tienes commits que el servidor no tiene, `git status` lo dice:

```text
En la rama main
Tu rama está adelantada a 'origin/main' por 1 commit.
  (usa "git push" para publicar tus commits locales)
```

`git push` sube los commits de la rama en la que estás, y solo esa rama. Los cambios sin guardar en un commit no se suben.

### Una rama nueva

La primera vez que subes una rama, el servidor no la conoce:

```text
fatal: La rama actual ofertas no tiene una rama upstream.
Para empujar la rama actual y configurar el remoto como upstream, usa

    git push --set-upstream origin ofertas
```

La rama *upstream* de la tuya es la rama del servidor con la que se compara, de la que hace `pull` y a la que hace `push`. Se pone una vez, con `-u`, que es la forma corta de `--set-upstream`:

```bash
git push -u origin ofertas
```

Desde entonces, en esa rama bastan `git push` y `git pull`. Si quieres que Git lo haga solo con cada rama nueva: `git config --global push.autoSetupRemote true`.

## Cuando el servidor rechaza tu push

Mientras trabajabas, Luis ha subido un commit a `main`. Al subir el tuyo:

```text
 ! [rejected]        main -> main (fetch first)
error: falló el empuje de algunas referencias a 'github.com:ana/tienda.git'
```

No has perdido nada. El servidor tiene un commit que tú no tienes y, si aceptara el tuyo, el de Luis se quedaría fuera de la rama. Primero tráelo y junta los dos trabajos; después, vuelve a subir.

```bash
git pull --rebase
git push
```

<img src="/img/cursos/git/09-repositorios-remotos/divergen.svg" alt="Antes y después de git pull --rebase: tu commit se copia detrás del de Luis" width="520" height="509" loading="lazy" />

*`--rebase` hace con `origin/main` lo que viste en el capítulo 08: copia tus commits, que aún no tenía nadie más, detrás de los que han llegado.*

Si haces solo `git pull` cuando los dos habéis avanzado, Git no elige por ti:

```text
fatal: Necesita especificar cómo reconciliar las ramas divergentes.
```

| Orden | Si los dos habéis avanzado |
|---|---|
| `git pull` | Se para y pide que elijas |
| `git pull --rebase` | Pone tus commits detrás, en línea recta |
| `git pull --no-rebase` | Los junta con un commit de fusión |

Para que `git pull` use siempre rebase: `git config --global pull.rebase true`. Puede haber conflictos, y se resuelven igual que en los capítulos 07 y 08. Con cambios a medias, el rebase no empieza: haz antes un commit.

## Forzar la subida

Si rehaces un commit que ya habías subido, con `--amend` o con un rebase, tu rama y la del servidor dejan de encajar y `git push` se rechaza (*non-fast-forward*). Aquí no hay nada que traer: quieres que el servidor cambie los commits viejos por los nuevos.

```bash
git push --force-with-lease
```

```text
 + e8d780d...06c916d ofertas -> ofertas (forced update)
```

`--force-with-lease` solo fuerza si el servidor sigue como lo viste la última vez. Si alguien ha subido algo mientras tanto, se niega (`stale info`), y así no borras su trabajo. `--force` no mira nada.

<div class="aviso peligro">
<p class="aviso-titulo">Solo en tus ramas</p>

No fuerces nunca `main` ni una rama en la que trabaja más gente. Es la regla de oro del capítulo 08: los demás se quedarían con los commits viejos.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Después de un rebase, no hagas caso a <code>git pull</code></p>

Después de un rebase o de un `--amend`, `git status` dice que las ramas «han divergido» y te propone `git pull`. Si has sido tú quien ha rehecho los commits, no le hagas caso: traerías otra vez los viejos y tendrías el trabajo repetido. Lo que toca es `--force-with-lease`.

Si `--force-with-lease` se niega, alguien ha subido algo. Tráelo con `git fetch` y míralo con `git log ofertas..origin/ofertas`; saldrán también tus commits antiguos. No vuelvas a forzar hasta tener lo suyo en tu rama: desde ese `fetch`, la orden ya no te protege.

</div>

## Ramas que ya no están

```bash
git push origin --delete antigua
```

borra la rama `antigua` del servidor. En los ordenadores de los demás, `origin/antigua` sigue apareciendo hasta que alguien lo limpia:

```bash
git fetch --prune
```

```text
 - [eliminado]       (nada)     -> origin/antigua
```

Solo quita esas notas, no tus ramas. Con `git config --global fetch.prune true` se hace en cada `fetch`.

## Conectar con GitHub

Cualquiera puede clonar un repositorio público. Para subir, o para clonar uno privado, GitHub tiene que saber quién eres, y desde la terminal no acepta la contraseña de tu cuenta. Si no tienes cuenta, créala en [github.com/signup](https://github.com/signup) y confirma tu correo: sin eso no deja crear repositorios.

| | SSH | HTTPS |
|---|---|---|
| Dirección | `git@github.com:ana/tienda.git` | `https://github.com/ana/tienda.git` |
| Te identificas con | Una clave en tu ordenador | El navegador, o un token |
| Conviene si | Trabajas siempre en tu ordenador | Tu red no deja pasar SSH |

Elige una de las dos; no hacen falta ambas.

### Con SSH

SSH usa dos claves que van juntas: la **privada**, que no sale nunca de tu ordenador, y la **pública**, que se la das a GitHub. Mira primero si ya tienes una:

```bash
ls ~/.ssh/*.pub
```

Si sale algún archivo, sáltate el paso 1 y usa su nombre en el 2.

1. Crea las claves, con tu correo como etiqueta. Pulsa Intro para dejarlas donde propone y pon una contraseña para proteger la privada:

   ```bash
   ssh-keygen -t ecdsa -b 384 -C "ana@example.com"
   ```

2. Enseña la pública, la que acaba en `.pub`, y copia la línea entera:

   ```bash
   cat ~/.ssh/id_ecdsa.pub
   ```

3. En GitHub, pulsa tu foto de perfil y ve a *Settings* → *SSH and GPG keys* → *New SSH key* (o abre [github.com/settings/ssh/new](https://github.com/settings/ssh/new)). Pon un título que te diga de qué ordenador es, pega la clave en *Key* y pulsa *Add SSH key*.
4. Compruébalo:

   ```bash
   ssh -T git@github.com
   ```

   La primera vez pregunta si te fías del servidor. Compara la huella que enseña con [las que publica GitHub](https://docs.github.com/es/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints) y escribe `yes`. Si todo va bien, responde:

   ```text
   Hi ana! You've successfully authenticated, but GitHub does not provide shell access.
   ```

<div class="aviso consejo">
<p class="aviso-titulo">Si te pide la contraseña de la clave cada vez</p>

Es la que pusiste en el paso 1, no la de GitHub. Para escribirla una sola vez por sesión, dale la clave a `ssh-agent`, un programa que la recuerda: `ssh-add ~/.ssh/id_ecdsa`. Si no está en marcha, los pasos de cada sistema están en [la guía de GitHub](https://docs.github.com/es/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent#adding-your-ssh-key-to-the-ssh-agent).

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>Permission denied (publickey)</code>: GitHub no reconoce tu clave</p>

`Permission denied (publickey)` quiere decir que GitHub no reconoce tu clave: no la has añadido a tu cuenta, o tiene otro nombre y SSH no la encuentra. Y no pegues nunca en ningún sitio la que **no** acaba en `.pub`.

</div>

### Con HTTPS

Lo más cómodo es que un programa guarde el acceso por ti:

- **GitHub CLI**, la herramienta de GitHub para la terminal ([cli.github.com](https://cli.github.com)): `gh auth login`, elige HTTPS y sigue los pasos en el navegador.
- **Git Credential Manager**, que viene con Git para Windows: la primera vez que haces `push`, abre el navegador para que entres en tu cuenta.

Sin ninguno de los dos, Git pide usuario y contraseña, y en la contraseña se pega un **token**: una clave larga que creas en GitHub, con permisos y fecha de caducidad. Para crearlo:

1. Pulsa tu foto de perfil y ve a *Settings* → *Developer settings* → *Personal access tokens* → *Fine-grained tokens* → *Generate new token* (o abre [github.com/settings/personal-access-tokens/new](https://github.com/settings/personal-access-tokens/new)).
2. Ponle un nombre y una fecha de caducidad.
3. En *Repository access*, marca *Only select repositories* y elige los que necesites.
4. En *Permissions*, da a *Contents* lectura y escritura.
5. Pulsa *Generate token* y guárdalo como una contraseña: GitHub no lo vuelve a enseñar.

Este token solo llega a los repositorios de la cuenta u organización que elijas en *Resource owner*. Para subir al repositorio personal de otra persona, usa SSH o GitHub CLI.

### Tu correo en los commits

Al subir commits, su correo queda a la vista de cualquiera que pueda ver el repositorio. Para usar el que te da GitHub, pulsa tu foto de perfil y ve a *Settings* → *Emails* (o abre [github.com/settings/emails](https://github.com/settings/emails)), marca *Keep my email addresses private* y copia la dirección que sale ahí, con un número delante de tu usuario:

```bash
git config --global user.email "12345678+ana@users.noreply.github.com"
```

GitHub sigue reconociendo esos commits como tuyos. Los que ya tenías conservan el correo de antes. En la misma página, *Block command line pushes that expose my email* hace que GitHub rechace un `push` si el último commit lleva tu correo privado.

## Publicar un repositorio que ya tienes

1. Crea en [github.com/new](https://github.com/new) un repositorio **vacío**: con su nombre, y sin marcar que añada un README, un `.gitignore` ni una licencia. Así no tendrá commits que choquen con los tuyos.
2. Dentro de tu repositorio, dile a Git dónde está y sube tu rama:

   ```bash
   git remote add origin git@github.com:ana/recetario.git
   git push -u origin main
   ```

Si te equivocas de dirección, no repitas `git remote add`, que daría `error: remoto origin ya existe.` Se cambia con `git remote set-url origin dirección`; sirve también para pasar de HTTPS a SSH.

<div class="aviso ojo">
<p class="aviso-titulo">Al publicar, se publica todo el historial</p>

Antes de publicar, repasa el historial. Una contraseña guardada en un commit antiguo se publica también, aunque ya no esté en los archivos. Si te pasa, cámbiala: borrarla en un commit nuevo no la quita del historial.

</div>

## Práctica

No necesitas cuenta en GitHub. La preparación crea una carpeta, `servidor.git`, que hace de servidor: para Git, una carpeta vale igual que una dirección de internet. Es un repositorio *bare*, que solo tiene el historial, sin archivos con los que trabajar, como los que hay en los servidores. Luis, tu compañero, es un guion: `luis.sh`.

- [ ] Descarga el [script que monta el repositorio](/practicas/git/cap09.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/git/cap09.sh
  mkdir cap09 && cd cap09 && bash ../cap09.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap09`, para no guardarlo en un commit sin querer.

- [ ] Clona `servidor.git` en una carpeta llamada `tienda` y entra en ella: `git clone servidor.git tienda`. Mira `git remote -v` y `git branch -a`.
- [ ] En `main`, crea `Envio.java` con lo que quieras y guárdalo con el mensaje `Añade los envíos`. No lo subas todavía.
- [ ] Haz que Luis suba un cambio: `bash ../luis.sh`.
- [ ] Sube tu commit. El servidor lo rechazará: pon el tuyo detrás del de Luis, sin commit de fusión, y súbelo.
- [ ] Crea la rama `ofertas`, con `Oferta.java` y el mensaje `Anuncia las ofertas`. Súbela y déjala unida a la del servidor.
- [ ] Borra del servidor la rama `antigua`.
- [ ] Compara el resultado con la solución: `git status` y `git log --oneline` enseñan cómo ha quedado el repositorio.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap09`:

```bash
git clone servidor.git tienda
cd tienda
# Crea Envio.java
git add Envio.java
git commit -m "Añade los envíos"
bash ../luis.sh
git push              # rechazado
git pull --rebase
git push
git switch -c ofertas
# Crea Oferta.java
git add Oferta.java
git commit -m "Anuncia las ofertas"
git push -u origin ofertas
git push origin --delete antigua
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>git fetch</code> y <code>git pull</code>?</summary>

`fetch` descarga lo nuevo y mueve `origin/main`, sin tocar tu rama ni tus archivos. `pull` hace eso y además lo junta con tu rama.

</details>

<details class="aviso pregunta">
<summary><code>git status</code> dice que estás al día. ¿Puede haber algo nuevo en el servidor?</summary>

Sí. Compara con la última vez que hablaste con el servidor. Para saberlo de verdad, `git fetch`.

</details>

<details class="aviso pregunta">
<summary>El servidor rechaza tu <code>push</code> con <code>fetch first</code>. ¿Qué haces?</summary>

`git pull --rebase`, resolver si hay conflictos, y otra vez `git push`.

</details>

<details class="aviso pregunta">
<summary>¿Para qué sirve <code>-u</code> en <code>git push -u origin ofertas</code>?</summary>

Une tu rama con la del servidor. Desde entonces bastan `git push` y `git pull`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>--force-with-lease</code> y no <code>--force</code>?</summary>

Porque se niega si alguien ha subido algo que no has visto. `--force` lo borraría de la rama.

</details>

<details class="aviso pregunta">
<summary>¿Cuál de tus dos claves SSH se pega en GitHub?</summary>

La pública, la que acaba en `.pub`. La privada no sale de tu ordenador.

</details>

## Para la chuleta

<img src="/img/cursos/git/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `git clone url` | Copia un repositorio |
| `git fetch` | Descarga sin tocar nada |
| `git pull --rebase` | Descarga y va detrás |
| `git push` | Sube tus commits |
| `git push -u origin r` | Sube una rama nueva |
| `… --force-with-lease` | Fuerza, con cuidado |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Manual de Git, en inglés: [git-clone](https://git-scm.com/docs/git-clone), [git-fetch](https://git-scm.com/docs/git-fetch), [git-pull](https://git-scm.com/docs/git-pull), [git-push](https://git-scm.com/docs/git-push) y [git-remote](https://git-scm.com/docs/git-remote).
- *Pro Git*, en inglés: [ramas remotas](https://git-scm.com/book/en/v2/Git-Branching-Remote-Branches).
- Documentación de GitHub: [conectar con SSH](https://docs.github.com/es/authentication/connecting-to-github-with-ssh), [tokens](https://docs.github.com/es/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens), [repositorios remotos](https://docs.github.com/es/get-started/git-basics/about-remote-repositories) y [el correo de tus commits](https://docs.github.com/es/account-and-profile/how-tos/email-preferences/setting-your-commit-email-address).
- Comprobado con Git 2.98.0: las órdenes, sus salidas y los mensajes de error, con un servidor en local. En los ejemplos, la dirección del servidor está cambiada por una de GitHub.

</details>
