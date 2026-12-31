---
title: "Imágenes y registros"
description: "Cómo se llama una imagen y de dónde sale, por qué una etiqueta puede cambiar y un digest no, qué son las capas y cómo recuperar espacio sin borrar de más."
sidebar: {"order": 3, "label": "03 · Imágenes y registros", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Leer el nombre completo de una imagen y saber de qué servidor sale.
- Elegir una imagen y una etiqueta en Docker Hub.
- Por qué una etiqueta puede cambiar de imagen y cómo fijar una con su *digest*.
- Qué son las capas y por qué dos imágenes pueden ocupar menos que su suma.
- Borrar las imágenes que sobran sin llevarte otras por delante.

</div>

## El nombre completo

Cuando escribes `nginx:1.30-alpine`, Docker completa lo que falta. El nombre entero es este:

```text
docker.io/library/nginx:1.30-alpine
```

| Parte | Qué es | Si no la pones |
|---|---|---|
| `docker.io` | El registro, el servidor del que se descarga | Docker Hub |
| `library` | De quién es la imagen | Las oficiales de Docker Hub |
| `nginx` | El repositorio: todas las versiones de una imagen | — |
| `1.30-alpine` | La etiqueta | `latest` |

*En el orden en que se escriben. Lo único obligatorio es el repositorio.*

Con otro registro, el nombre empieza por su dirección. Keycloak, por ejemplo, publica en Quay, el registro de Red Hat: `quay.io/keycloak/keycloak:26.8`. En GitHub, las imágenes empiezan por `ghcr.io`. Las empresas suelen tener el suyo, con sus imágenes privadas.

<div class="aviso ojo">
<p class="aviso-titulo"><code>pull access denied</code>: casi siempre es el nombre</p>

Con un nombre mal escrito, Docker Hub responde lo mismo que con una imagen privada:

```text
pull access denied for noexiste/web, repository does not exist or may require 'docker login'
```

Revisa primero el nombre. Si la imagen es privada, entra antes con `docker login`. Si el nombre está bien y lo que no existe es la etiqueta, el mensaje acaba en `not found` o en `manifest unknown`.

</div>

## Elegir una imagen

En [Docker Hub](https://hub.docker.com) puede publicar cualquiera. Antes de usar una imagen, mira quién la mantiene. Estas llevan una insignia en su página:

| Insignia | Quién responde de ella |
|---|---|
| Docker Official Image | Docker, con un equipo que la revisa |
| Docker Hardened Image | Docker; lleva lo mínimo, para producción |
| Verified Publisher | Una empresa que Docker ha verificado |
| Sponsored OSS | Un proyecto libre que Docker patrocina |

*Una imagen sin insignia puede ser buena, pero te toca a ti comprobar quién la publica.*

En las oficiales, la página tiene un apartado con las etiquetas que se mantienen. **Las de una misma línea son la misma imagen con varios nombres.** Una etiqueta suele decir dos cosas: la versión del programa y sobre qué está hecha.

| Etiqueta | Qué lleva |
|---|---|
| `nginx:1.30` | nginx 1.30 sobre Debian, una distribución de Linux completa |
| `nginx:1.30-alpine` | Lo mismo sobre Alpine, mucho más pequeña |
| `nginx:1.30-alpine-slim` | Sobre Alpine y con menos módulos de nginx |

*De la más grande a la más pequeña. Las tres llevan nginx 1.30.*

Las de Alpine descargan menos y traen menos programas dentro. A cambio, usan otra biblioteca básica de C (musl en lugar de glibc), y algún programa preparado para Debian puede fallar. Con nginx y PostgreSQL no lo notarás.

Descarga las dos primeras:

```bash
docker pull nginx:1.30-alpine
```

```bash
docker pull nginx:1.30
```

Y compáralas:

```bash
docker images nginx
```

```text
IMAGE               ID             DISK USAGE   CONTENT SIZE   EXTRA
nginx:1.30          3365b0811db5        243MB         66.6MB
nginx:1.30-alpine   83cc137be609        102MB         29.4MB
```

`DISK USAGE` es lo que ocupa en tu disco y `CONTENT SIZE`, lo que se descarga, que va comprimido. Una `U` en `EXTRA` quiere decir que algún contenedor la usa, aunque esté parado.

<div class="aviso info">
<p class="aviso-titulo">Si tus números son otros</p>

Docker 29 guarda las imágenes de otra manera en las instalaciones nuevas. Si la tuya viene de una versión anterior, sigue con el sistema antiguo: `CONTENT SIZE` sale a `0B`, los tamaños son menores (68.4MB la de Alpine) y la columna `ID` enseña otros identificadores. Las órdenes son las mismas, aunque algún mensaje cambia un poco.

</div>

<div class="aviso info">
<p class="aviso-titulo">Docker Hub limita las descargas</p>

Según su documentación, sin cuenta son 100 cada 6 horas por dirección IP, que en una oficina puede ser la misma para todos; con una cuenta gratuita, 200. Al pasarte sale `429 Too Many Requests` o `You have reached your unauthenticated pull rate limit`. Se arregla esperando o con `docker login`.

</div>

## Las etiquetas se mueven

Una etiqueta es un nombre que señala a una imagen, y quien la publica puede cambiarla de sitio. Es lo normal: cuando salga nginx 1.30.10, `1.30-alpine` pasará a señalar a esa.

<img src="/img/cursos/docker/03-imagenes-y-registros/etiqueta.svg" alt="Hoy la etiqueta 1.30-alpine señala a la imagen con nginx 1.30.9; cuando salga la 1.30.10, señalará a otra" width="690" height="409" loading="lazy" />

*La etiqueta es la misma. La imagen, no.*

Cuantos más números escribes, menos se mueve:

| Etiqueta | A qué salta |
|---|---|
| `nginx:latest` | A cualquier versión |
| `nginx:1.30` | A las correcciones de la 1.30 |
| `nginx:1.30.9` | A la misma versión, reconstruida |

*De la que más cambia a la que menos.*

La última también puede cambiar: si se corrige un fallo de Debian o de Alpine, se vuelve a construir con la misma versión de nginx.

<div class="aviso ojo">
<p class="aviso-titulo"><code>latest</code> no quiere decir «la última»</p>

Es la etiqueta que se usa si no escribes ninguna, y señala a lo que decida quien publica. En nginx es la rama de desarrollo, hoy la 1.31, y no la estable, la 1.30. En una imagen que nadie cuide puede llevar años sin moverse.

</div>

### El contenedor no se entera

Vas a mover una etiqueta para verlo. `docker tag` le pone otro nombre a una imagen que ya tienes, sin copiarla:

```bash
docker tag nginx:1.30-alpine huellas-web:actual
```

```bash
docker run -d --name demo huellas-web:actual
```

Ahora, la misma etiqueta para la otra imagen:

```bash
docker tag nginx:1.30 huellas-web:actual
```

```bash
docker ps
```

```text
IMAGE          STATUS         PORTS     NAMES
83cc137be609   Up 9 seconds   80/tcp    demo
```

*Sin las columnas `CONTAINER ID`, `COMMAND` y `CREATED`.*

En `IMAGE` ya no sale `huellas-web:actual`, porque ese nombre es de otra imagen. Docker enseña el identificador de la que usa el contenedor. Búscalo en la columna `ID`:

```bash
docker images
```

```text
IMAGE                ID             DISK USAGE   CONTENT SIZE   EXTRA
huellas-web:actual   3365b0811db5        243MB         66.6MB
nginx:1.30           3365b0811db5        243MB         66.6MB
nginx:1.30-alpine    83cc137be609        102MB         29.4MB   U
```

`demo` sigue con la de Alpine. **Un contenedor se queda con la imagen con la que se creó**, y `docker restart` no lo cambia. Con una etiqueta de un registro pasa igual, así que para actualizar un contenedor hacen falta tres pasos:

1. `docker pull`, que descarga la imagen a la que señala ahora la etiqueta.
2. `docker rm -f`, para borrar el contenedor viejo.
3. `docker run`, con las mismas opciones, para crear el nuevo.

<div class="aviso ojo">
<p class="aviso-titulo"><code>docker run</code> no busca una versión más nueva</p>

Si la etiqueta ya está en tu equipo, la usa tal cual, aunque en el registro señale a otra imagen. Por eso el primer paso es `docker pull`.

</div>

Borra el contenedor:

```bash
docker rm -f demo
```

## El digest, que no se mueve

Cada imagen tiene un ***digest***: una huella calculada con su contenido, como la suma de comprobación de un archivo. Si cambia un solo byte, es otro. La última parte de lo que escribe `docker pull` lo dice:

```bash
docker pull nginx:1.30-alpine
```

```text
1.30-alpine: Pulling from library/nginx
Digest: sha256:83cc137be6094da4a311e2882a048eb15d463ff06250f4c05dd611d27468bdce
Status: Image is up to date for nginx:1.30-alpine
docker.io/library/nginx:1.30-alpine
```

El tuyo será distinto si la etiqueta se ha movido desde que se escribió esto. En una instalación nueva, la columna `ID` de `docker images` es el principio del digest. Los de todas tus imágenes salen con `--digests`:

```bash
docker images --digests nginx
```

Para pedir justo esa imagen, el digest va detrás de una `@`. Si el tuyo es otro, pon el tuyo:

```bash
docker run -d --name demo nginx:1.30-alpine@sha256:83cc137be6094da4a311e2882a048eb15d463ff06250f4c05dd611d27468bdce
```

Hoy, dentro de un mes y en otro equipo, esa orden usa la misma imagen o falla. Nunca usa otra.

<div class="aviso info">
<p class="aviso-titulo">También en un equipo con otro procesador</p>

El digest de una imagen oficial es el de una lista con una variante para cada procesador. En uno ARM, como los Mac con chip de Apple, la misma orden descarga la variante para ARM.

</div>

`docker ps` no enseña el digest. Para saber con qué se creó el contenedor:

```bash
docker inspect -f '{{.Config.Image}}' demo
```

```text
nginx:1.30-alpine@sha256:83cc137be6094da4a311e2882a048eb15d463ff06250f4c05dd611d27468bdce
```

<div class="aviso ojo">
<p class="aviso-titulo">Con digest, la etiqueta es solo un comentario</p>

Docker no comprueba que coincidan. Si pones `nginx:1.30-alpine@` y el digest de la imagen de Debian, arranca la de Debian y no avisa. Cópialos siempre de la misma línea.

</div>

Lo que fijas con un digest tampoco recibe las correcciones de seguridad: hay que cambiarlo a mano, o con una herramienta como Dependabot, que propone el cambio. Una forma de decidir:

| Dónde | Qué escribir |
|---|---|
| Para probar algo | `nginx:1.30-alpine` |
| En un proyecto compartido | La versión completa, `nginx:1.30.9-alpine` |
| Si tiene que ser idéntica siempre | La versión y su digest |

*Cuanto más abajo, menos cambia la imagen y más te toca a ti actualizarla.*

Kubernetes nombra las imágenes igual, con etiqueta o con digest: lo que has visto aquí te vale allí.

## Una imagen son capas

Al descargar una imagen salen varias líneas con un identificador. Cada una es una **capa**: un grupo de archivos que se añaden, cambian o quitan sobre las anteriores. Todas juntas forman el disco que ve el contenedor. Descarga una imagen más:

```bash
docker pull nginx:1.30-alpine-slim
```

```text
1.30-alpine-slim: Pulling from library/nginx
…
881fc932939e: Already exists
e38ccb9e5447: Already exists
bc6d69485e49: Already exists
…
Status: Downloaded newer image for nginx:1.30-alpine-slim
```

`Already exists`: no ha bajado ninguna capa, porque ya las tenías. `1.30-alpine` está hecha encima de `1.30-alpine-slim`, así que lleva las mismas y una más.

<img src="/img/cursos/docker/03-imagenes-y-registros/capas.svg" alt="Las capas de nginx:1.30-alpine-slim están también en nginx:1.30-alpine, que añade una; el contenedor añade la suya encima" width="690" height="216" loading="lazy" />

*Las capas de una imagen son de solo lectura. Cada contenedor escribe en la suya, que se borra con él.*

Eso explica lo del capítulo 01: tu página estaba en la capa del contenedor. También explica que diez contenedores de la misma imagen no ocupen diez veces más: comparten sus capas, y cada uno suma solo lo que escribe.

`docker history` enseña de dónde sale cada capa, con la más nueva arriba:

```bash
docker history nginx:1.30-alpine
```

```text
IMAGE          CREATED BY                                      SIZE
83cc137be609   RUN /bin/sh -c set -x     && apkArch="$(cat …   51.8MB
<missing>      ENV ACME_VERSION=0.4.2                          0B
…
<missing>      ADD alpine-minirootfs-3.24.4-x86_64.tar.gz /…   9.09MB
```

*Sin las columnas `CREATED` y `COMMENT`, y sin las capas intermedias.*

Abajo está Alpine, con 9 MB; arriba, los módulos que no tiene la `slim`, con casi 52 MB. Las líneas con `0B` son ajustes, no archivos. `<missing>` no es un error: ese paso se hizo en otro equipo. En el capítulo 06 escribirás tú esos pasos.

## Recuperar espacio

Las imágenes se quedan en tu disco hasta que las borras. Mira cuánto ocupa todo:

```bash
docker system df
```

La columna `RECLAIMABLE` es lo que podrías recuperar. Con `-v` sale el detalle, y ahí `SHARED SIZE` es lo que una imagen comparte con otras: al borrarla, esa parte no se libera.

### Borrar una imagen

Primero, los contenedores que la usan; si no, no se deja:

```bash
docker rmi nginx:1.30-alpine
```

```text
Error response from daemon: conflict: unable to delete nginx:1.30-alpine (must be forced) - container 7f9a23800a13 is using its referenced image 83cc137be609
```

```bash
docker rm -f demo
```

Si una imagen tiene varias etiquetas, `docker rmi` quita solo la que le dices. `huellas-web:actual` y `nginx:1.30` son la misma:

```bash
docker rmi huellas-web:actual
```

```text
Untagged: huellas-web:actual
```

Con la última etiqueta se va también la imagen, y sale además `Deleted`:

```bash
docker rmi nginx:1.30
```

```text
Untagged: nginx:1.30
Deleted: sha256:3365b0811db5367912f2591c660ec6b4ec3795f3a9e02f675104d1bd25bbb652
```

<div class="aviso ojo">
<p class="aviso-titulo"><code>docker rmi -f</code> no te libra del contenedor</p>

El mensaje invita a forzar, pero con un contenedor en marcha `-f` solo quita la etiqueta: la imagen sigue ocupando lo mismo, y ahora sin nombre. Borra antes el contenedor.

</div>

### Las que se quedan sin nombre

Cuando una etiqueta se mueve a otra imagen, la anterior puede quedarse sin ninguna. Docker las llama *dangling*, y `docker images` no las enseña: hace falta `-a`, y salen como `<untagged>`. Se acumulan al actualizar y, sobre todo, al construir las tuyas. Esta orden las borra:

```bash
docker image prune
```

Las órdenes `prune` preguntan antes. Lee lo que van a borrar, porque no todas borran lo mismo:

| Orden | Sin nombre ni contenedor | Con nombre y sin contenedor | Contenedores parados |
|---|---|---|---|
| `docker image prune` | ✅ | — | — |
| `docker image prune -a` | ✅ | ✅ | — |
| `docker system prune` | ✅ | — | ✅ |
| `docker system prune -a` | ✅ | ✅ | ✅ |

*Qué borra cada orden de limpieza. La opción `-a` añade las imágenes con nombre que no usa ningún contenedor.*

Una imagen que usa un contenedor, aunque esté parado, no se borra. Pero las dos de `system` borran antes los contenedores parados, así que sus imágenes también pueden caer. Además, se llevan las redes que nadie usa y la caché de construcción.

Una imagen de un registro se vuelve a descargar. Una que solo estaba en tu equipo, no.

<div class="aviso ojo">
<p class="aviso-titulo"><code>docker system prune</code> se lleva los contenedores parados de todos tus proyectos</p>

También la base de datos que paraste ayer. Los volúmenes se quedan, pero lo que estuviera escrito solo en el contenedor se pierde. Si solo te falta espacio, empieza por `docker image prune`.

</div>

Borra las dos que quedan:

```bash
docker rmi nginx:1.30-alpine nginx:1.30-alpine-slim
```

## Práctica

La clínica Huellas ha pasado al horario de invierno. La imagen nueva está hecha, pero la web sigue con el de verano, y nadie entiende por qué.

- [ ] Descarga el [script que monta la práctica](/practicas/docker/cap03.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/docker/cap03.sh
  mkdir cap03 && cd cap03 && bash ../cap03.sh
  ```

  En Windows, usa Git Bash.

- [ ] Abre [http://localhost:8093](http://localhost:8093): sale el horario de verano. El contenedor se llama `cap03-web` y se creó con `cap03-web:latest`.
- [ ] Sin tocar nada todavía, apunta en `respuestas.txt` qué versión de la imagen `cap03-web` está en marcha y a qué versión señala ahora `latest`. Detrás de cada `=` va solo el número, como `2.0`.
- [ ] Cambia el contenedor por otro con el mismo nombre y el mismo puerto (el 80 en el 8093, solo para tu equipo) que use la versión nueva. Escribe su número, para que no vuelva a pasar.
- [ ] Borra la imagen de la versión vieja y la etiqueta `cap03-web:latest`. La versión nueva se queda.
- [ ] La pantalla de la sala de espera necesita exactamente la misma nginx siempre. Arranca en segundo plano un contenedor `cap03-sala` con `nginx:1.30-alpine` fijada por su digest. No hace falta publicar ningún puerto.
- [ ] Comprueba el resultado. En `docker ps`, `cap03-web` tiene que salir con la imagen `cap03-web:1.1` y el puerto `127.0.0.1:8093->80/tcp`, y en [http://localhost:8093](http://localhost:8093), el horario de invierno. `docker images -a cap03-web` tiene que enseñar solo la 1.1. `docker inspect -f '{{.Config.Image}}' cap03-sala` tiene que acabar en `@sha256:` y el digest que da `docker pull nginx:1.30-alpine`. Lo que has apuntado en `respuestas.txt` está en la solución.
- [ ] Cuando esté bien, borra los dos contenedores y la imagen `cap03-web:1.1`: los siguientes capítulos no los usan.

<details class="aviso ejemplo">
<summary>Solución</summary>

Ejecuta cada orden en la terminal, dentro de `cap03`.

Qué imagen usa el contenedor. En `IMAGE` sale un identificador, señal de que la etiqueta se ha movido:

```bash
docker ps
```

De qué versión es ese identificador, y con cuál coincide `latest`:

```bash
docker images cap03-web
```

El del contenedor es el de la 1.0, y `latest` tiene el mismo que la 1.1. `respuestas.txt` queda así:

```properties
en_marcha=1.0
latest=1.1
```

El contenedor nuevo:

```bash
docker rm -f cap03-web
```

```bash
docker run -d --name cap03-web -p 127.0.0.1:8093:80 cap03-web:1.1
```

La imagen vieja y la etiqueta:

```bash
docker rmi cap03-web:1.0
```

```bash
docker rmi cap03-web:latest
```

El digest de nginx, en la línea `Digest`:

```bash
docker pull nginx:1.30-alpine
```

La pantalla de la sala, con el digest que te haya salido:

```bash
docker run -d --name cap03-sala nginx:1.30-alpine@sha256:83cc137be6094da4a311e2882a048eb15d463ff06250f4c05dd611d27468bdce
```

Con la práctica corregida, borra los contenedores:

```bash
docker rm -f cap03-web cap03-sala
```

Y la imagen:

```bash
docker rmi cap03-web:1.1
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿De qué servidor se descarga <code>quay.io/keycloak/keycloak:26.8</code>? ¿Y <code>postgres:18-alpine</code>?</summary>

La primera, de `quay.io`. La segunda no lleva registro, así que de Docker Hub: es `docker.io/library/postgres:18-alpine`.

</details>

<details class="aviso pregunta">
<summary>Ha salido una corrección de la imagen que usas y haces <code>docker restart</code>. ¿Ya la tienes?</summary>

No. El contenedor sigue con la imagen con la que se creó. Hace falta `docker pull`, borrar el contenedor y crear otro.

</details>

<details class="aviso pregunta">
<summary>En <code>docker ps</code>, la columna <code>IMAGE</code> enseña un identificador en vez de un nombre. ¿Qué ha pasado?</summary>

La etiqueta con la que se creó el contenedor señala ahora a otra imagen.

</details>

<details class="aviso pregunta">
<summary>¿Qué ganas y qué pierdes al fijar una imagen por su digest?</summary>

Ganas que sea siempre la misma, en cualquier equipo. Pierdes las correcciones automáticas: hay que cambiar el digest para recibirlas.

</details>

<details class="aviso pregunta">
<summary>Dos imágenes de 100 MB comparten 80 MB de capas. ¿Cuánto ocupan juntas?</summary>

120 MB: las capas compartidas se guardan una sola vez.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>docker image prune</code> y <code>docker image prune -a</code>?</summary>

Las dos respetan las que usa un contenedor. De las demás, la primera borra solo las que no tienen etiqueta; con `-a`, todas.

</details>

## Para la chuleta

<img src="/img/cursos/docker/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="356" loading="lazy" />

*Las entradas de este capítulo, como salen en la chuleta del curso.*

| Entrada | Qué hace |
|---|---|
| `docker pull nginx:1.30` | Descarga una imagen |
| `docker images` | Las que tienes |
| `docker images -a` | También las sin nombre |
| `docker images --digests` | Con su digest |
| `docker tag web:1 web:2` | Otro nombre, misma imagen |
| `nginx@sha256:…` | Fijada por su digest |
| `docker history web:1` | Sus capas |
| `docker rmi web:1` | Quita etiqueta o imagen |
| `docker image prune` | Borra las sin nombre |
| `docker system df` | Cuánto ocupa todo |

*Las mismas entradas, en texto. `web:1` y `web:2` son nombres de ejemplo: pon los tuyos.*

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [`docker pull`](https://docs.docker.com/reference/cli/docker/image/pull/), con el digest; [`docker images`](https://docs.docker.com/reference/cli/docker/image/ls/), [`docker tag`](https://docs.docker.com/reference/cli/docker/image/tag/), [`docker rmi`](https://docs.docker.com/reference/cli/docker/image/rm/) y [`docker history`](https://docs.docker.com/reference/cli/docker/image/history/); [imágenes de confianza en Docker Hub](https://docs.docker.com/docker-hub/image-library/trusted-content/) y [límites de descarga](https://docs.docker.com/docker-hub/usage/); [capas](https://docs.docker.com/engine/storage/drivers/), [cómo guarda Docker las imágenes](https://docs.docker.com/engine/storage/containerd/), [fijar versiones](https://docs.docker.com/build/building/best-practices/#pin-base-image-versions) y [limpiar](https://docs.docker.com/engine/manage-resources/pruning/).
- Comprobado con Docker 29.10.2, en una instalación nueva y en una con el sistema antiguo de imágenes, y con nginx 1.30.9 y 1.31.11: las órdenes, las salidas y los mensajes de error. Las cifras del límite de descargas salen de la documentación.

</details>
