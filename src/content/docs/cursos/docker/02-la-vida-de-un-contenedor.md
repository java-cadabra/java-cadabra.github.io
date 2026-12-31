---
title: "La vida de un contenedor"
description: "Por qué estados pasa un contenedor y cómo saber qué le ocurre: logs, variables de entorno, entrar en él, códigos de salida y reinicio automático."
sidebar: {"order": 2, "label": "02 · La vida de un contenedor", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Por qué estados pasa un contenedor y qué orden lleva de uno a otro.
- Averiguar por qué se ha parado, con sus logs y su código de salida.
- Configurarlo con variables de entorno.
- Ejecutar órdenes dentro de uno en marcha.
- Hacer que se levante solo si falla o si reinicias el equipo.

</div>

## Los estados

Un contenedor puede estar creado (aún sin arrancar), en marcha o parado, hasta que lo borras:

<img src="/img/cursos/docker/02-la-vida-de-un-contenedor/estados.svg" alt="docker start lleva de creado a en marcha; si el programa acaba o lo paras, pasa a parado, y docker rm lo borra" width="690" height="260" loading="lazy" />

*`docker run` crea el contenedor y lo arranca, en un paso.*

`docker ps -a` enseña el estado en la columna `STATUS`:

| STATUS | Qué significa |
|---|---|
| `Created` | Creado, pero no ha llegado a arrancar |
| `Up 5 minutes` | En marcha |
| `Exited (0)` | Parado, y su código de salida |
| `Restarting (1)` | Ha fallado y Docker lo va a arrancar otra vez |

*Los tiempos y los números entre paréntesis son de ejemplo. Qué significa cada código de salida lo verás más adelante, en este capítulo.*

También existe la pausa (`docker pause`), que lo congela sin pararlo. Se usa poco.

## Un contenedor que no arranca

Pon en marcha una base de datos PostgreSQL:

```bash
docker run -d --name bd postgres:18-alpine
```

Docker escribe el identificador, como siempre. Pero no sale en `docker ps`. Búscalo entre los parados:

```bash
docker ps -a
```

```text
IMAGE                STATUS                     NAMES
postgres:18-alpine   Exited (1) 3 seconds ago   bd
```

*Sin las columnas `CONTAINER ID`, `COMMAND`, `CREATED` y `PORTS`.*

Con `-d`, el programa trabaja en segundo plano y no ves lo que escribe. Docker lo guarda, también cuando el contenedor ya está parado:

```bash
docker logs bd
```

```text
Error: Database is uninitialized and superuser password is not specified.
       You must specify POSTGRES_PASSWORD to a non-empty value for the
       superuser. For example, "-e POSTGRES_PASSWORD=password" on "docker run".
…
```

Ahí está el motivo: falta la contraseña del administrador. **Ante un contenedor que se para, primero `docker ps -a` y después `docker logs`.**

## Variables de entorno

La imagen es la misma para todos, así que lo que cambia de un sitio a otro se le da al arrancar. Lo habitual es usar **variables de entorno**: pares de nombre y valor que el programa lee. Se ponen con `-e`.

Un contenedor ya creado no admite variables nuevas: se borra y se crea otro.

```bash
docker rm -v bd
```

```bash
docker run -d --name bd -e POSTGRES_PASSWORD=secreta -e POSTGRES_DB=huellas postgres:18-alpine
```

<div class="aviso info">
<p class="aviso-titulo">Por qué <code>-v</code></p>

PostgreSQL guarda sus datos en un **volumen**, fuera del contenedor. Sin `-v`, `docker rm` deja ese volumen ocupando sitio. Los verás en el capítulo 04.

</div>

Qué variables admite cada imagen lo dice su página de Docker Hub. En la de [PostgreSQL](https://hub.docker.com/_/postgres), `POSTGRES_PASSWORD` es obligatoria y `POSTGRES_DB` es el nombre de la base de datos que crea.

Si son muchas, van mejor en un archivo, una por línea. Crea `bd.env`:

```properties
# Base de datos de la clínica
POSTGRES_PASSWORD=secreta
POSTGRES_DB=huellas
```

Y úsalo así, desde la carpeta del archivo:

```bash
docker rm -f -v bd
```

```bash
docker run -d --name bd --env-file bd.env postgres:18-alpine
```

<div class="aviso ojo">
<p class="aviso-titulo">En el archivo, sin comillas ni espacios alrededor del <code>=</code></p>

Las comillas pasan a ser parte del valor: con `POSTGRES_DB="huellas"`, la base de datos se llamaría `"huellas"`, comillas incluidas. Un espacio antes del `=` da un error: `variable 'X ' contains whitespaces`. Uno después no da error, pero pasa a ser parte del valor.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Una variable no es un sitio secreto</p>

Quien pueda usar Docker en el equipo lee las variables de cualquier contenedor con `docker inspect`. Para practicar vale. No subas a Git un archivo como `bd.env` con contraseñas reales; en el capítulo 11 verás los secretos de Compose.

</div>

## Leer los logs

Un contenedor en marcha sigue escribiendo. Estas opciones ayudan a encontrar lo que buscas:

| Orden | Qué enseña |
|---|---|
| `docker logs bd` | Todo, desde que se creó |
| `docker logs --tail 20 bd` | Las últimas 20 líneas |
| `docker logs --since 10m bd` | Lo de los últimos 10 minutos |
| `docker logs -t bd` | Con la fecha y la hora delante |
| `docker logs -f bd` | Se queda esperando líneas nuevas |

*Se pueden combinar: `docker logs -f --tail 20 bd` enseña las últimas 20 líneas y espera las nuevas.*

De `-f` se sale con Ctrl + C, y el contenedor sigue en marcha.

Mira las últimas líneas:

```bash
docker logs --tail 30 bd
```

```text
…
PostgreSQL init process complete; ready for start up.
…
2026-12-30 20:02:35.851 UTC [1] LOG:  database system is ready to accept connections
```

Con esas dos líneas, y en ese orden, la base de datos ya admite conexiones. Entre que arranca el contenedor y está listo su programa pasan unos segundos: **en marcha no quiere decir listo**.

Docker solo recoge lo que el programa escribe en la salida normal y en la de errores. Una aplicación que escriba sus logs solo en un archivo no enseña nada aquí. Spring Boot escribe en la consola si no le dices otra cosa, así que sus logs salen bien.

<div class="aviso ojo">
<p class="aviso-titulo">Los logs crecen sin límite</p>

Por defecto, Docker guarda todo lo que escribe el contenedor hasta que lo borras. En uno que escriba mucho y dure meses, pueden llenar el disco. Con estas opciones de `docker run` se quedan en tres archivos de 10 MB como mucho: `--log-opt max-size=10m --log-opt max-file=3`.

</div>

## Entrar en un contenedor

`docker exec` ejecuta otra orden dentro de un contenedor en marcha. Detrás del nombre va la orden:

```bash
docker exec bd env
```

Salen las variables que ve el programa, entre ellas las dos tuyas. Si la orden espera que escribas, añade `-it`. Por ejemplo, `psql`, el cliente de PostgreSQL, que ya viene en la imagen:

```bash
docker exec -it bd psql -U postgres -d huellas
```

Has entrado en la base de datos `huellas` sin instalar nada en tu equipo. Escribe esta consulta y pulsa Intro:

```sql
select version();
```

Sal con `\q`. Para mirar los archivos del contenedor, abre una terminal dentro:

```bash
docker exec -it bd sh
```

Prueba `ls` y sal con `exit`. El contenedor sigue en marcha, porque solo has cerrado tu terminal.

| Opción | Para qué |
|---|---|
| `-i` | Le llega lo que escribes |
| `-t` | Se comporta como una terminal |

*Para abrir una terminal hacen falta las dos, `-it`. Para una orden suelta, como `env`, ninguna.*

<div class="aviso ojo">
<p class="aviso-titulo"><code>&quot;bash&quot;: executable file not found in $PATH</code></p>

La imagen no trae `bash`. Muchas de las que usan Alpine solo tienen `sh`. Algunas imágenes muy recortadas no tienen ni eso: en el capítulo 12 verás cómo mirarlas.

</div>

<div class="aviso consejo">
<p class="aviso-titulo">Entrar es para mirar, no para arreglar</p>

Lo que cambies dentro se pierde al borrar el contenedor. Si hace falta un cambio, que esté en la orden que lo crea o en la imagen.

</div>

## Todo lo que Docker sabe de él

```bash
docker inspect bd
```

Son más de 200 líneas de JSON: estado, variables, red, puertos y opciones. Con `-f`, que aquí es de formato, pides solo un dato, por su ruta:

```bash
docker inspect -f '{{.State.Status}}' bd
```

```text
running
```

## Códigos de salida

Al terminar, un programa deja un número: 0 si ha ido bien y otro si no. Docker lo guarda y lo enseña entre paréntesis: `Exited (1)`.

| Código | Qué ha pasado |
|---|---|
| 0 | Ha terminado bien |
| 125 | Ha fallado `docker run`, por ejemplo una opción mal escrita |
| 126 | El programa que pides existe en la imagen, pero no se puede ejecutar |
| 127 | El programa que pides no existe en la imagen |
| 137 | Lo han matado: `docker kill`, falta de memoria o una parada que tarda |
| 143 | Ha terminado al recibir `SIGTERM`, la señal de parada |
| Otro, como 1 o 3 | Error del programa: mira sus logs |

*137 y 143 son 128 más el número de la señal: 9 es `SIGKILL` y 15, `SIGTERM`.*

El 125 es de la orden `docker run` y no sale en `docker ps -a`. Con 126 y 127, si lo que falla es el programa que arranca el contenedor, se queda en `Created` y el motivo lo escribe `docker run`.

<div class="aviso info">
<p class="aviso-titulo">Qué programa es el que pides</p>

El que va detrás de la imagen en `docker run`, o detrás del nombre en `docker exec`. Si no pones ninguno, `docker run` ejecuta el que trae la imagen.

Aquí se pide `gato`, que no existe, y sale 127:

```bash
docker run --rm alpine:3.25 gato
```

Y aquí `/etc`, que existe pero es una carpeta, y sale 126:

```bash
docker run --rm alpine:3.25 /etc
```

`echo $?`, justo después, enseña el código de la última orden de tu terminal.

</div>

Los programas en Java suelen acabar con 143 cuando los paras: es normal.

`docker stop` no corta de golpe. Envía una señal que pide al programa que termine, casi siempre `SIGTERM`, y espera 10 segundos. Si no ha acabado, envía `SIGKILL`, que lo mata:

<img src="/img/cursos/docker/02-la-vida-de-un-contenedor/parada.svg" alt="Si el programa atiende la señal, cierra bien; si no, a los 10 segundos Docker lo mata y sale con 137" width="690" height="268" loading="lazy" />

*La imagen puede elegir otra señal. La de PostgreSQL usa `SIGINT`: cierra sus archivos y sale con 0 en menos de un segundo.*

Si un contenedor tuyo tarda siempre 10 segundos en pararse y sale con 137, su programa no atiende la señal o tarda demasiado en cerrar. En el capítulo 08 lo harás bien con Spring Boot.

## Que se levante solo

Por defecto, un contenedor que se para se queda parado, y al reiniciar el equipo también. La opción `--restart` lo cambia:

| Valor | Si falla | Si acaba bien | Al reiniciar Docker |
|---|---|---|---|
| `no` (por defecto) | — | — | — |
| `on-failure` | ✅ | — | Solo si salió con error |
| `always` | ✅ | ✅ | ✅ |
| `unless-stopped` | ✅ | ✅ | ✅, salvo si lo paraste tú |

*Cuándo vuelve a arrancar Docker un contenedor, según el valor de `--restart`.*

Si lo paras tú, ninguna lo levanta en ese momento. La diferencia entre las dos últimas se ve al reiniciar Docker, por ejemplo con el equipo: `always` arranca también los que habías parado. Para una base de datos o una web, `unless-stopped` suele ser la buena.

<div class="aviso info">
<p class="aviso-titulo"><code>on-failure</code> al reiniciar Docker</p>

La documentación dice que no arranca nada. Probado con Docker 29.10.2, sí arranca los que habían acabado con un código distinto de 0.

</div>

No hace falta crear otro contenedor para cambiarla:

```bash
docker update --restart unless-stopped bd
```

Reintentar no arregla nada si el fallo es siempre el mismo. Este contenedor escribe una línea y falla; `on-failure:3` limita los reintentos a tres:

```bash
docker run -d --name tozudo --restart on-failure:3 alpine:3.25 sh -c "echo intento; exit 1"
```

Espera unos segundos y mira sus logs:

```bash
docker logs tozudo
```

```text
intento
intento
intento
intento
```

Son el primer arranque y los tres reintentos. Con `unless-stopped` seguiría sin fin, y `docker ps` lo enseñaría casi siempre como `Restarting (1)`. Si ves eso, no esperes: mira los logs. `docker stop` corta el bucle.

## Contenedores de un solo uso

Para una orden suelta, `--rm` borra el contenedor en cuanto termina:

```bash
docker run --rm alpine:3.25 cat /etc/alpine-release
```

```text
3.25.1
```

Detrás de la imagen va la orden que quieres ejecutar en lugar de la suya. No uses `--rm` con algo que pueda fallar en segundo plano: se borraría con sus logs.

Limpia lo del capítulo:

```bash
docker rm -f -v bd tozudo
```

## Práctica

En la clínica Huellas han fallado dos cosas esta noche: la copia de seguridad y la base de datos de las citas. Vas a averiguar qué le pasó a la primera y a dejar la segunda en marcha.

- [ ] Descarga el [script que monta la práctica](/practicas/docker/cap02.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/docker/cap02.sh
  mkdir cap02 && cd cap02 && bash ../cap02.sh
  ```

  En Windows, usa Git Bash.

- [ ] El contenedor `cap02-copia` hace la copia y se ha parado. Apunta en `respuestas.txt` su código de salida y la ruta completa del archivo que no encontró.
- [ ] El contenedor `cap02-bd` es la base de datos y tampoco está en marcha. Averigua por qué.
- [ ] Bórralo y crea otro con el mismo nombre y la imagen `postgres:18-alpine`. Las variables están en `bd.env`, y tiene que levantarse solo, salvo si lo paras tú.
- [ ] Cuando la base de datos admita conexiones, entra en `huellas` con `psql` y crea la tabla de citas: copia lo que hay en `citas.sql` y pégalo.
- [ ] Comprueba el resultado. En `docker ps`, `cap02-bd` tiene que salir en marcha. `docker inspect -f '{{.HostConfig.RestartPolicy.Name}}' cap02-bd` tiene que responder `unless-stopped`, y `docker exec cap02-bd psql -U postgres -d huellas -c "select * from citas"`, enseñar tres citas. Lo que has apuntado en `respuestas.txt` está en la solución.
- [ ] Cuando esté bien, borra los dos contenedores: los siguientes capítulos no los usan.

<details class="aviso ejemplo">
<summary>Solución</summary>

Ejecuta cada orden en la terminal, dentro de `cap02`.

El código de salida de la copia, en la columna `STATUS`:

```bash
docker ps -a
```

El archivo que falta:

```bash
docker logs cap02-copia
```

`respuestas.txt` queda así:

```properties
codigo=3
archivo=/datos/fichas.csv
```

Por qué no arranca la base de datos: le falta `POSTGRES_PASSWORD`.

```bash
docker logs cap02-bd
```

Bórrala y créala con sus variables:

```bash
docker rm -v cap02-bd
```

```bash
docker run -d --name cap02-bd --env-file bd.env --restart unless-stopped postgres:18-alpine
```

Comprueba que ya admite conexiones: las dos líneas de «Leer los logs»:

```bash
docker logs --tail 30 cap02-bd
```

Entra, pega el contenido de `citas.sql`, pulsa Intro y sal con `\q`:

```bash
docker exec -it cap02-bd psql -U postgres -d huellas
```

Con la práctica corregida, borra los dos:

```bash
docker rm -f -v cap02-copia cap02-bd
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>Arrancas un contenedor con <code>-d</code> y no sale en <code>docker ps</code>. ¿Qué dos órdenes usas?</summary>

`docker ps -a`, para ver que se ha parado y con qué código, y `docker logs`, para saber por qué.

</details>

<details class="aviso pregunta">
<summary>¿Cómo añades una variable a un contenedor que ya existe?</summary>

No se puede: se borra y se crea otro con `-e` o `--env-file`.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>docker run</code> y <code>docker exec</code>?</summary>

`run` crea un contenedor nuevo desde una imagen. `exec` ejecuta otra orden en uno que ya está en marcha.

</details>

<details class="aviso pregunta">
<summary>Tu aplicación sale con <code>Exited (137)</code> cada vez que haces <code>docker stop</code>. ¿Qué ocurre?</summary>

No atiende la señal de parada o tarda demasiado en cerrar. Docker espera 10 segundos y la mata con `SIGKILL`.

</details>

<details class="aviso pregunta">
<summary>¿En qué se diferencian <code>always</code> y <code>unless-stopped</code>?</summary>

En lo que pasa al reiniciar Docker con un contenedor que habías parado tú: `always` lo arranca y `unless-stopped` no.

</details>

<details class="aviso pregunta">
<summary>Un contenedor sale como <code>Restarting (1)</code> una y otra vez. ¿Qué haces?</summary>

Mirar sus logs: falla siempre por lo mismo y reintentar no lo arregla. Mientras tanto, `docker stop` corta el bucle.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no conviene guardar los logs de tu aplicación solo en un archivo dentro del contenedor?</summary>

Porque `docker logs` no los ve y se pierden al borrarlo. Lo que se escribe en la consola lo recoge Docker.

</details>

## Para la chuleta

<img src="/img/cursos/docker/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="378" loading="lazy" />

*Las entradas de este capítulo, como salen en la chuleta del curso.*

| Entrada | Qué hace |
|---|---|
| `docker logs bd` | Lo que ha escrito |
| `docker logs -f bd` | Sigue los logs |
| `docker logs --tail 20 bd` | Las últimas líneas |
| `docker exec bd env` | Ejecuta una orden dentro |
| `docker exec -it bd sh` | Abre una terminal dentro |
| `docker inspect bd` | Todos sus datos |
| `-e CLAVE=valor` | Variable de entorno |
| `--env-file bd.env` | Variables de un archivo |
| `--restart unless-stopped` | Se levanta solo |
| `docker run --rm` | Se borra al terminar |
| `Exited (137)` | Lo han matado |

*Las mismas entradas, en texto. `bd` y `bd.env` son nombres de ejemplo: pon los tuyos.*

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [ejecutar contenedores](https://docs.docker.com/engine/containers/run/), con los códigos de salida; [`docker ps`](https://docs.docker.com/reference/cli/docker/container/ls/), con los estados; [`docker logs`](https://docs.docker.com/reference/cli/docker/container/logs/), [configurar los logs](https://docs.docker.com/engine/logging/configure/) y [sus límites](https://docs.docker.com/engine/logging/drivers/json-file/); [`docker exec`](https://docs.docker.com/reference/cli/docker/container/exec/), [`docker stop`](https://docs.docker.com/reference/cli/docker/container/stop/), [arranque automático](https://docs.docker.com/engine/containers/start-containers-automatically/) e [imagen de PostgreSQL](https://hub.docker.com/_/postgres).
- Comprobado con Docker 29.10.2, PostgreSQL 18.7 y Alpine 3.25.1: las órdenes, las salidas y los mensajes de error.

</details>
