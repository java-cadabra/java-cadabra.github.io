---
title: "Datos que no se pierden"
description: "Dónde escribe un contenedor, cómo guardar sus datos en un volumen, cómo usar una carpeta de tu equipo y cómo hacer y restaurar copias, con PostgreSQL."
sidebar: {"order": 4, "label": "04 · Datos que no se pierden", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Dónde acaba lo que escribe un contenedor y qué se pierde al borrarlo.
- Guardar los datos de PostgreSQL en un volumen y cambiar de contenedor sin perderlos.
- Usar una carpeta de tu equipo dentro de un contenedor.
- Hacer una copia de una base de datos y restaurarla.
- Borrar volúmenes sin llevarte los de otro proyecto.

</div>

## Los tres sitios

En el capítulo 03 viste que cada contenedor escribe en su propia capa, que se borra con él. Para que algo dure más que el contenedor, tiene que estar fuera de esa capa:

<img src="/img/cursos/docker/04-datos-que-no-se-pierden/sitios.svg" alt="Un contenedor puede escribir en su capa, que se borra con él; en un volumen, que guarda Docker; o en una carpeta de tu equipo" width="690" height="386" loading="lazy" />

*Desde dentro del contenedor los tres se ven igual: son carpetas.*

- **Volumen**: un espacio que crea y guarda Docker. No necesitas saber dónde está.
- **Carpeta montada** (*bind mount*): una carpeta tuya que el contenedor también ve. Los dos trabajáis con los mismos archivos.

*Montar* es hacer que ese volumen o esa carpeta aparezca en una ruta del contenedor. Se hace con la opción `-v` de `docker run`, y solo al crear el contenedor: uno que ya existe no admite volúmenes nuevos.

## Una base de datos que se queda vacía

Arranca PostgreSQL como en el capítulo 02:

```bash
docker run -d --name bd -e POSTGRES_PASSWORD=secreta -e POSTGRES_DB=huellas postgres:19-alpine
```

Espera unos segundos, hasta que la base de datos esté lista, y crea una tabla con dos mascotas:

```bash
docker exec bd psql -U postgres -d huellas -c "create table mascotas (nombre text)" -c "insert into mascotas values ('Luna'), ('Toby')"
```

Apunta este nombre tan largo, que te hará falta dentro de un momento:

```bash
docker inspect -f '{{range .Mounts}}{{.Name}}{{end}}' bd
```

```text
6224b90b45852e7588eff04dbac797ad2faaf50345022dce366dbb715c128134
```

Ahora borra el contenedor y crea otro igual, como harías para actualizar la imagen:

```bash
docker rm -f bd
```

```bash
docker run -d --name bd -e POSTGRES_PASSWORD=secreta -e POSTGRES_DB=huellas postgres:19-alpine
```

Cuando esté lista, busca las mascotas:

```bash
docker exec bd psql -U postgres -d huellas -c "select * from mascotas"
```

```text
ERROR:  relation "mascotas" does not exist
LINE 1: select * from mascotas
                      ^
```

No están. Pero tampoco se han borrado. Mira los volúmenes que hay en tu equipo:

```bash
docker volume ls
```

```text
DRIVER    VOLUME NAME
local     16b4246aa85e842eff281f8e8869c15d9280485dedb8d884d684907d9b6bcfde
local     6224b90b45852e7588eff04dbac797ad2faaf50345022dce366dbb715c128134
```

*Si ya usabas Docker, puede que tengas más.*

La imagen de PostgreSQL pide que su carpeta de datos esté siempre en un volumen. Como no has dicho en cuál, Docker ha creado uno con un nombre al azar para cada contenedor: es un **volumen sin nombre** (*anonymous volume*). El que has apuntado es el del primer contenedor, y ahí siguen tus mascotas. El nuevo ha estrenado otro.

<div class="aviso consejo">
<p class="aviso-titulo">Los datos de un volumen sin nombre se pueden recuperar</p>

Mientras no borres el volumen, crea otro contenedor que lo monte por su nombre largo: `-v 6224b90b…:/var/lib/postgresql`, con el nombre completo. Si no lo apuntaste, mira qué hay en cada uno, sin poder escribir. Los de PostgreSQL 19 tienen dentro una carpeta `19`:

```bash
docker run --rm -v 6224b90b…:/v:ro alpine:3.25 ls /v
```

</div>

Aquí no hace falta. Borra el contenedor, esta vez con su volumen:

```bash
docker rm -f -v bd
```

Queda el de las mascotas. Bórralo con `docker volume rm` y el nombre que apuntaste.

## Un volumen con nombre

Con `-v`, delante de los dos puntos va el nombre del volumen y detrás, la ruta del contenedor donde se monta. Si el volumen no existe, Docker lo crea:

```bash
docker run -d --name bd -e POSTGRES_PASSWORD=secreta -e POSTGRES_DB=huellas -v datos:/var/lib/postgresql postgres:19-alpine
```

Cuando la base de datos esté lista, crea la misma tabla:

```bash
docker exec bd psql -U postgres -d huellas -c "create table mascotas (nombre text)" -c "insert into mascotas values ('Luna'), ('Toby')"
```

Repite el cambio de contenedor. A una base de datos conviene pararla antes de borrarla: así cierra bien sus archivos. Con `docker rm -f` se corta de golpe y, al arrancar otra vez, PostgreSQL tiene que repararlos.

```bash
docker stop bd
```

```bash
docker rm bd
```

```bash
docker run -d --name bd -e POSTGRES_PASSWORD=secreta -e POSTGRES_DB=huellas -v datos:/var/lib/postgresql postgres:19-alpine
```

```bash
docker exec bd psql -U postgres -d huellas -c "select * from mascotas"
```

```text
 nombre 
--------
 Luna
 Toby
(2 rows)
```

<img src="/img/cursos/docker/04-datos-que-no-se-pierden/volumen.svg" alt="Sin nombre, el contenedor nuevo estrena un volumen y la base de datos está vacía; con nombre, usa el mismo y los datos siguen" width="690" height="292" loading="lazy" />

*Con nombre, el contenedor se puede cambiar cuando haga falta. Lo que hay que cuidar es el volumen.*

<div class="aviso ojo">
<p class="aviso-titulo">La ruta depende de la versión de PostgreSQL</p>

Desde la 18 es `/var/lib/postgresql`. Hasta la 17 era `/var/lib/postgresql/data`, y así sale en muchos ejemplos. Con la 19 y la ruta antigua, el contenedor se para, y en sus logs pone `there appears to be PostgreSQL data in` y la ruta antigua.

Al revés es peor. Con la 17 y la ruta nueva, o con cualquier otra ruta equivocada, no hay ningún aviso: los datos van a un volumen sin nombre. Cuál es la carpeta de datos lo dice la página de cada imagen.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Las variables solo cuentan la primera vez</p>

`POSTGRES_PASSWORD` y `POSTGRES_DB` sirven para crear la base de datos. Si el volumen ya tiene una, no cambian nada, y el log lo dice: `Skipping initialization`. Por eso, si creas el contenedor con otra contraseña, al conectarte desde fuera sigue valiendo la de antes.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un volumen, una sola base de datos en marcha</p>

Dos contenedores pueden montar el mismo volumen a la vez, y Docker no avisa. Con dos PostgreSQL, los dos arrancan y escriben en los mismos archivos: puedes estropear los datos.

</div>

## Una carpeta de tu equipo

Un volumen es cómodo para lo que solo toca el programa. Si los archivos los editas tú, como las páginas de una web, es mejor montar tu carpeta. Crea una carpeta `web` con este `index.html`:

```html
<meta charset="utf-8">
<h1>Clínica Huellas</h1>
<p>Abierto de 9 a 14 h.</p>
```

Desde la carpeta que contiene a `web`, arranca nginx con ella montada:

```bash
docker run -d --name demo -p 127.0.0.1:8080:80 -v ./web:/usr/share/nginx/html:ro nginx:1.30-alpine
```

Abre [http://localhost:8080](http://localhost:8080) y verás tu página. Cambia el horario en el archivo, guarda y recarga el navegador. El cambio ya está, sin copiar nada ni tocar el contenedor.

El `:ro` del final es de *read-only*, solo lectura. Sin él, el contenedor puede cambiar y borrar los archivos de tu carpeta. Ponlo siempre que solo tenga que leer.

Lo que la imagen tuviera en esa ruta queda tapado mientras dure el montaje: aquí, la página de bienvenida de nginx. Con un volumen vacío pasa otra cosa: Docker copia dentro lo que había en la imagen.

Borra el contenedor. Tu carpeta se queda como está:

```bash
docker rm -f demo
```

### Los tres tropiezos

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>./</code> no es tu carpeta, es un volumen</p>

`-v web:/usr/share/nginx/html` crea un volumen que se llama `web`, sin ningún aviso, y sale la página de nginx en vez de la tuya. Para que sea una carpeta, escribe `./web` o la ruta completa.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Si la carpeta no existe, Docker la crea vacía</p>

Con `-v ./wbe:…`, por una letra cambiada, el contenedor arranca y nginx responde `403 Forbidden`. En Linux, además, te queda una carpeta `wbe` que es de `root`. La opción `--mount` también monta carpetas, con otra forma de escribirlo, y no crea la que falta: da un error.

```bash
docker run -d --name demo --mount type=bind,src=./wbe,dst=/usr/share/nginx/html,ro nginx:1.30-alpine
```

```text
docker: Error response from daemon: invalid mount config for type "bind": bind source path does not exist: …/wbe
```

Si ya has probado con `-v`, borra antes el contenedor y la carpeta `wbe`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">En Linux, lo que crea el contenedor puede no ser tuyo</p>

Los archivos son del usuario con el que trabaja el programa, muchas veces `root`, y luego no puedes cambiarlos sin `sudo`. Si es una orden suelta, ejecútala con tu usuario: `docker run --rm --user "$(id -u):$(id -g)" …`.

</div>

<div class="aviso info">
<p class="aviso-titulo">En otros sistemas</p>

- **Windows con Git Bash**: cambia por su cuenta las rutas que empiezan por `/`. La documentación propone poner `MSYS_NO_PATHCONV=1` delante de la orden. Aquí no se ha probado.
- **Fedora y otras con SELinux**, un sistema de permisos añadido: si el contenedor no puede leer tu carpeta, acaba el montaje en `:z`, o en `:ro,z`. Cambia las etiquetas de tus archivos, así que no lo uses con carpetas del sistema. Tampoco se ha probado aquí.

</div>

## ¿Volumen o carpeta?

| Qué guardas | Volumen | Carpeta |
|---|---|---|
| Los datos de una base de datos | ✅ | — |
| Lo que solo usa el programa | ✅ | — |
| Código o páginas que editas | — | ✅ |
| Un archivo de configuración | — | ✅, con `:ro` |
| Resultados que quieres abrir | — | ✅ |

*Si los archivos los tocas tú, carpeta. Si solo los toca el programa, volumen.*

Los volúmenes, además, no dependen de las rutas de tu equipo: la misma orden vale en cualquiera. No edites sus archivos a mano, aunque los encuentres: la documentación avisa de que se pueden estropear.

Hay otro tipo de montaje, `--tmpfs /ruta`, que guarda en memoria y se pierde al parar el contenedor. Solo existe en contenedores de Linux y sirve para datos temporales.

### Los dos a la vez

La imagen de PostgreSQL ejecuta al crear la base de datos los archivos `.sql` que encuentre en `/docker-entrypoint-initdb.d`. Así puedes tener las tablas en una carpeta de tu proyecto y los datos en un volumen:

```text
-v datos:/var/lib/postgresql -v ./inicio:/docker-entrypoint-initdb.d:ro
```

Van por orden alfabético, y por eso se suelen llamar `01-tablas.sql`, `02-datos.sql`. **Solo se ejecutan si el volumen está vacío**: si cambias uno después, no pasa nada hasta que empieces con un volumen nuevo. Lo mismo si uno falla: la base de datos se queda a medias, así que corrígelo y empieza con otro volumen.

## Copias

Un volumen te protege de borrar el contenedor. No te protege de un `delete` equivocado ni de un disco roto: para eso hace falta una copia fuera.

`pg_dump` escribe las tablas y los datos de una base de datos como órdenes SQL, con el contenedor en marcha:

```bash
docker exec bd pg_dump -U postgres -d huellas > copia.sql
```

El `>` lo hace tu terminal, así que `copia.sql` queda en tu equipo. Una copia que nunca has restaurado no sabes si vale. Pruébala en otra base de datos, con otro volumen:

```bash
docker run -d --name prueba -e POSTGRES_PASSWORD=secreta -e POSTGRES_DB=huellas -v datos-prueba:/var/lib/postgresql postgres:19-alpine
```

Cuando esté lista, dale el archivo. La `-i` hace que le llegue:

```bash
docker exec -i prueba psql -U postgres -d huellas < copia.sql
```

```bash
docker exec prueba psql -U postgres -d huellas -c "select * from mascotas"
```

La primera orden escribe muchas líneas, como `SET` y `COPY 2`. Lo que importa es que ninguna diga `ERROR`, porque `psql` no se para si algo falla. Con la segunda salen Luna y Toby.

<div class="aviso info">
<p class="aviso-titulo">Los usuarios no van en la copia</p>

Si has creado usuarios en PostgreSQL, además de `postgres`, créalos también en la base de datos nueva antes de restaurar. Si no, sale `role "ana" does not exist`.

</div>

Ya puedes borrar la prueba. El volumen tiene nombre, así que se borra aparte:

```bash
docker rm -f prueba
```

```bash
docker volume rm datos-prueba
```

<div class="aviso ojo">
<p class="aviso-titulo">Para pasar de PostgreSQL 18 a 19 no basta con cambiar la etiqueta</p>

Cada versión principal guarda los archivos a su manera, y la nueva no arranca con los de la anterior: sale el mismo mensaje, `there appears to be PostgreSQL data in`. Los datos no se tocan, y con la 18 siguen funcionando. Un camino sencillo: copia con `pg_dump` en la vieja, contenedor nuevo con un volumen nuevo, y restaurar. Entre correcciones de la misma versión, como de la 18.6 a la 18.7, vale el mismo volumen.

</div>

### El volumen entero

Si el programa no tiene su propia orden de copia, se puede guardar el volumen en un archivo. PostgreSQL la tiene, pero sirve para probarlo. Primero se para, para que nadie escriba mientras copias:

```bash
docker stop bd
```

```bash
docker run --rm -v datos:/datos:ro -v .:/copia alpine:3.25 tar czf /copia/datos.tar.gz -C /datos .
```

Es un contenedor de un solo uso con dos montajes: el volumen, para leerlo, y tu carpeta, para dejar la copia. Cuando acabe, ya podrías arrancar `bd` otra vez con `docker start bd`. Para restaurarla en un volumen vacío, por ejemplo `datos2`:

```bash
docker run --rm -v datos2:/datos -v .:/copia:ro alpine:3.25 tar xzf /copia/datos.tar.gz -C /datos
```

Con una base de datos, esta copia solo vale para la misma versión principal. La de `pg_dump` vale también para las siguientes.

## Borrar volúmenes

Los volúmenes con nombre no se borran solos. Los que no lo tienen, tampoco, salvo que crees el contenedor con `--rm`: se van con él. `docker volume rm` borra los que le digas, y se niega si alguno lo usa un contenedor, aunque esté parado:

```bash
docker volume rm datos
```

```text
Error response from daemon: remove datos: volume is in use - [911eb385f131…]
```

*El identificador del contenedor sale entero; aquí está recortado.*

Las demás órdenes no borran lo mismo:

| Orden | Sin nombre | Con nombre |
|---|---|---|
| `docker rm` | — | — |
| `docker rm -v` | Los suyos | — |
| `docker run --rm`, al acabar | Los suyos | — |
| `docker volume prune` | ✅ | — |
| `docker volume prune -a` | ✅ | ✅ |
| `docker system prune` | — | — |
| `docker system prune --volumes` | ✅ | — |

*Qué volúmenes borra cada orden. Las de `prune` solo tocan los que no usa ningún contenedor, ni siquiera uno parado.*

<div class="aviso ojo">
<p class="aviso-titulo"><code>docker volume prune -a</code> no distingue proyectos</p>

Si has borrado el contenedor de una base de datos para volver a crearlo, su volumen no lo usa nadie en ese momento, y se va con los demás. No se puede deshacer. Con `system prune --volumes` pasa algo parecido con los que no tienen nombre: antes borra los contenedores parados.

</div>

Borra lo del capítulo, y los dos archivos de copia si no los quieres:

```bash
docker rm bd
```

```bash
docker volume rm datos datos2
```

## Práctica

La base de datos de las fichas de la clínica Huellas lleva meses funcionando con sus datos en un volumen sin nombre. El día que alguien cambie el contenedor, parecerá que se han perdido. Vas a pasarlos a un volumen con nombre y a poner la web de forma que se pueda editar sin entrar en ningún contenedor.

- [ ] Descarga el [script que monta la práctica](/practicas/docker/cap04.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/docker/cap04.sh
  mkdir cap04 && cd cap04 && bash ../cap04.sh
  ```

  En Windows, usa Git Bash.

- [ ] El contenedor `cap04-bd` tiene la base de datos `huellas`, con cinco mascotas. Haz una copia con `pg_dump` en `copia.sql` y ábrela: las cinco tienen que salir debajo de `COPY public.mascotas`.
- [ ] Con la copia comprobada, borra el contenedor con su volumen sin nombre y crea otro con el mismo nombre, la imagen `postgres:19-alpine` y las variables de `bd.env`, con los datos en el volumen `cap04-datos`.
- [ ] Restaura la copia en él y comprueba que la tabla `mascotas` tiene cinco filas.
- [ ] Arranca en segundo plano un contenedor `cap04-web` con `nginx:1.30-alpine` que sirva tu carpeta `web`, sin poder escribir en ella. Publica el puerto 80 en el 8094, solo para tu equipo.
- [ ] Abre [http://localhost:8094](http://localhost:8094). La clínica cierra ahora a las 20: cambia el horario de `web/index.html` a «de 9 a 20 h.» sin tocar el contenedor.
- [ ] Comprueba el resultado. En `docker ps`, `cap04-bd` y `cap04-web` tienen que salir en marcha, el segundo con el puerto `127.0.0.1:8094->80/tcp`. `docker exec cap04-bd psql -U postgres -d huellas -c "select * from mascotas"` tiene que enseñar cinco mascotas, y `docker inspect -f '{{range .Mounts}}{{.Name}}{{end}}' cap04-bd`, responder `cap04-datos`. `docker inspect -f '{{range .Mounts}}{{.Source}} {{.RW}}{{end}}' cap04-web` tiene que acabar en tu carpeta `web` y `false`, que es solo lectura. En [http://localhost:8094](http://localhost:8094) tiene que salir el horario nuevo, de 9 a 20 h.
- [ ] Cuando esté bien, borra los dos contenedores y el volumen `cap04-datos`: los siguientes capítulos no los usan.

<details class="aviso ejemplo">
<summary>Solución</summary>

Ejecuta cada orden en la terminal, dentro de `cap04`.

La copia:

```bash
docker exec cap04-bd pg_dump -U postgres -d huellas > copia.sql
```

Mírala antes de seguir. Tienen que salir las cinco mascotas, debajo de `COPY public.mascotas`:

```bash
cat copia.sql
```

Con la copia hecha, borra el contenedor viejo y su volumen sin nombre:

```bash
docker stop cap04-bd
```

```bash
docker rm -v cap04-bd
```

El contenedor nuevo, con su volumen:

```bash
docker run -d --name cap04-bd --env-file bd.env -v cap04-datos:/var/lib/postgresql postgres:19-alpine
```

Espera unos segundos, restaura la copia y comprueba que hay cinco:

```bash
docker exec -i cap04-bd psql -U postgres -d huellas < copia.sql
```

```bash
docker exec cap04-bd psql -U postgres -d huellas -c "select * from mascotas"
```

La web:

```bash
docker run -d --name cap04-web -p 127.0.0.1:8094:80 -v ./web:/usr/share/nginx/html:ro nginx:1.30-alpine
```

Edita `web/index.html` con tu editor, cambia «de 9 a 14 h.» por «de 9 a 20 h.», guarda y recarga el navegador.

Con la práctica corregida, borra los contenedores:

```bash
docker rm -f cap04-bd cap04-web
```

Y el volumen:

```bash
docker volume rm cap04-datos
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>Creas una base de datos sin <code>-v</code>, borras el contenedor y creas otro igual. ¿Dónde están los datos?</summary>

En un volumen sin nombre, el del primer contenedor, si lo borraste sin `-v`. El segundo ha estrenado otro. Se recuperan montando el primero por su nombre largo.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>-v web:/datos</code> y <code>-v ./web:/datos</code>?</summary>

La primera monta un volumen que se llama `web`. La segunda, la carpeta `web` de tu equipo.

</details>

<details class="aviso pregunta">
<summary>Cambias <code>POSTGRES_PASSWORD</code>, creas otra vez el contenedor con el mismo volumen y la contraseña nueva no entra. ¿Por qué?</summary>

Esa variable solo se usa al crear la base de datos. El volumen ya tenía una, con la contraseña de antes.

</details>

<details class="aviso pregunta">
<summary>¿Dónde pondrías el código de una web que estás editando? ¿Y los datos de su base de datos?</summary>

El código, en una carpeta montada, para editarlo desde tu equipo. Los datos, en un volumen.

</details>

<details class="aviso pregunta">
<summary>¿<code>docker rm -v</code> borra un volumen con nombre?</summary>

No, solo los volúmenes sin nombre del contenedor. Los que tienen nombre se borran con `docker volume rm`.

</details>

<details class="aviso pregunta">
<summary>Tienes los datos en un volumen con nombre. ¿Para qué quieres una copia?</summary>

Para un borrado equivocado, un `docker volume prune -a`, un disco roto o un cambio de versión principal de PostgreSQL.

</details>

## Para la chuleta

<img src="/img/cursos/docker/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="356" loading="lazy" />

*Las entradas de este capítulo, como salen en la chuleta del curso.*

| Entrada | Qué hace |
|---|---|
| `-v datos:/ruta` | Monta un volumen |
| `-v ./web:/ruta:ro` | Tu carpeta, solo lectura |
| `--mount type=bind,…` | Falla si no existe |
| `docker volume ls` | Los que tienes |
| `docker volume rm datos` | Borra uno |
| `docker volume prune` | Borra los sin nombre |
| `docker rm -v bd` | Y sus volúmenes sin nombre |
| `/var/lib/postgresql` | Datos de PostgreSQL 19 |
| `pg_dump … > copia.sql` | Copia la base de datos |
| `psql … < copia.sql` | Restaura la copia |

*Las mismas entradas, en texto. `datos`, `web`, `bd` y `/ruta` son nombres de ejemplo: pon los tuyos. Las dos últimas van detrás de `docker exec`; la de restaurar, con `-i`.*

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [dónde guarda sus datos un contenedor](https://docs.docker.com/engine/storage/), [volúmenes](https://docs.docker.com/engine/storage/volumes/), con las copias; [carpetas montadas](https://docs.docker.com/engine/storage/bind-mounts/), con SELinux; [`tmpfs`](https://docs.docker.com/engine/storage/tmpfs/), [`docker volume prune`](https://docs.docker.com/reference/cli/docker/volume/prune/), [limpiar](https://docs.docker.com/engine/manage-resources/pruning/), [rutas en Windows](https://docs.docker.com/desktop/troubleshoot-and-support/troubleshoot/topics/) e [imagen de PostgreSQL](https://hub.docker.com/_/postgres), con la ruta de los datos y los archivos de inicio.
- Comprobado en Linux con Docker 29.10.2, en una instalación nueva y en una con el sistema antiguo de imágenes, y con PostgreSQL 19.0 y nginx 1.30.9 (lo de las rutas y el cambio de versión, también con PostgreSQL 17 y 18.7): las órdenes, las salidas y los mensajes de error. Lo de Windows y SELinux sale de la documentación.

</details>
