---
title: "Primeros pasos"
description: "Qué son una imagen y un contenedor, en qué se diferencian de una máquina virtual, cómo instalar Docker y cómo arrancar, publicar, parar y borrar un contenedor."
sidebar: {"order": 1, "label": "01 · Primeros pasos"}
---

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es una imagen, qué es un contenedor y qué problema resuelven.
- En qué se diferencia un contenedor de una máquina virtual.
- Instalar Docker y comprobar que funciona.
- Arrancar un servidor web con una sola orden y abrirlo en el navegador.
- Parar y borrar contenedores, y qué se pierde al borrarlos.

</div>

## «En mi equipo funciona»

Una aplicación necesita más que su código. Una API en Java, por ejemplo, necesita un JDK concreto y una base de datos concreta, cada uno con su configuración. Si en tu equipo hay un JDK 25 y en el servidor un 21, lo que aquí funciona allí puede fallar. Y si otro proyecto tuyo pide otra versión de PostgreSQL, toca tener las dos instaladas.

Docker lo resuelve metiendo el programa **con todo lo que necesita** en un paquete. Ese paquete se ejecuta igual en cualquier equipo con Docker, sin instalar nada más y sin mezclarse con lo que ya tienes.

## Imagen y contenedor

Son las dos palabras de todo el curso:

- **Imagen**: el paquete. Lleva el programa, sus bibliotecas y sus archivos. No cambia.
- **Contenedor**: lo que se crea desde una imagen para ejecutar su programa, aislado del resto del equipo. Tiene sus propios archivos y puede estar en marcha o parado.

Si vienes de Java, piensa en una clase y sus objetos: de una imagen puedes crear los contenedores que quieras, y cada uno tiene su propio estado.

<img src="/img/cursos/docker/01-primeros-pasos/imagen-y-contenedor.svg" alt="De una misma imagen salen tres contenedores: dos en marcha y uno parado" width="600" height="276" loading="lazy" />

*Lo que cambies en un contenedor no toca la imagen ni los demás contenedores.*

Las imágenes se guardan en un **registro**, un servidor del que se descargan, como Maven Central con las bibliotecas. El que usa Docker por defecto es [Docker Hub](https://hub.docker.com).

## No es una máquina virtual

Una máquina virtual imita un ordenador completo, con su propio sistema operativo. Un contenedor es un proceso normal de tu equipo, pero con sus propios archivos y su propia red: no ve tus archivos ni los de otros contenedores.

| | Contenedor | Máquina virtual |
|---|---|---|
| Archivos propios | ✅ | ✅ |
| Red propia | ✅ | ✅ |
| Núcleo propio | — | ✅ |
| Arranca un sistema | — | ✅ |

*Diferencias entre un contenedor y una máquina virtual. La principal es el núcleo: la máquina virtual trae el suyo y el contenedor usa uno que ya está en marcha.*

<div class="aviso info">
<p class="aviso-titulo">Qué es el núcleo</p>

El **núcleo** (*kernel*) es la parte del sistema operativo que habla con el hardware y reparte la memoria y el procesador. En Linux, con Docker Engine, todos los contenedores usan el núcleo de tu equipo.

</div>

Como no hay ningún sistema que arrancar, un contenedor empieza a funcionar en alrededor de un segundo, y caben muchos a la vez. A cambio, el aislamiento es menor que el de una máquina virtual, justo porque el núcleo se comparte.

<div class="aviso info">
<p class="aviso-titulo">En Windows y macOS</p>

Los contenedores de este curso son de Linux y necesitan un núcleo de Linux. En esos sistemas, Docker Desktop lo pone con una máquina virtual que gestiona él. Las órdenes son las mismas.

</div>

## Instalar Docker

| Tu sistema | Qué instalar |
|---|---|
| Linux | [Docker Engine](https://docs.docker.com/engine/install/) |
| Windows y macOS | [Docker Desktop](https://docs.docker.com/desktop/) |

*Las órdenes del curso son las mismas con los dos. Docker Desktop añade una ventana para manejar los contenedores.*

En Ubuntu, Debian o Fedora, sigue los pasos de su página: los paquetes salen del repositorio de Docker. En Arch y Manjaro están en los repositorios de la distribución:

```bash
sudo pacman -S docker docker-buildx docker-compose
```

Arranca el servicio. Con `enable`, además, se iniciará cada vez que enciendas el equipo, aunque no lo uses:

```bash
sudo systemctl enable --now docker
```

<div class="aviso consejo">
<p class="aviso-titulo">Si prefieres que arranque solo cuando lo uses</p>

Sin contenedores en marcha, Docker gasta poco. Aun así, puedes hacer que espere a tu primera orden `docker`, que tardará un poco más. Quita el inicio automático:

```bash
sudo systemctl disable docker.service
```

Y deja el sistema a la escucha:

```bash
sudo systemctl enable --now docker.socket
```

A cambio, los contenedores que configures para levantarse solos, como verás en el capítulo 02, no volverán al encender el equipo, sino con esa primera orden.

</div>

Para usar `docker` sin `sudo`, añade tu usuario al grupo `docker`. Después, cierra la sesión y vuelve a entrar:

```bash
sudo usermod -aG docker $USER
```

<div class="aviso ojo">
<p class="aviso-titulo">El grupo <code>docker</code> equivale a ser administrador</p>

Quien está en él puede hacer en el equipo lo mismo que `root`. En tu ordenador es lo habitual; en un servidor compartido, piensa a quién metes.

</div>

<div class="aviso info">
<p class="aviso-titulo">Docker Desktop no es gratis para todo el mundo</p>

Lo es para uso personal, educación, proyectos libres no comerciales y empresas pequeñas (menos de 250 empleados y menos de 10 millones de dólares de ingresos al año). Las demás, y los organismos públicos, necesitan una suscripción. Docker Engine es software libre, con licencia Apache 2.0.

</div>

Comprueba que el programa y el servicio se entienden:

```bash
docker version
```

Tienen que salir dos bloques, `Client` y `Server`. El **cliente** es la orden `docker` que escribes. El **servidor** (*daemon*) es el servicio que descarga imágenes y ejecuta contenedores. El curso usa la versión 29.10; con otra 29, algún mensaje puede cambiar.

<div class="aviso ojo">
<p class="aviso-titulo">Si solo sale <code>Client</code>, falta el servicio o el permiso</p>

El mensaje del final dice cuál de los dos. Con este, tu usuario no está en el grupo `docker`, o no has vuelto a entrar en la sesión:

```text
permission denied while trying to connect to the docker API at unix:///var/run/docker.sock
```

Con `failed to connect to the docker API`, el servicio está parado: en Linux, `sudo systemctl start docker`; en Windows y macOS, abre Docker Desktop.

</div>

## Tu primer contenedor

```bash
docker run hello-world
```

```text
Unable to find image 'hello-world:latest' locally
latest: Pulling from library/hello-world
…
Status: Downloaded newer image for hello-world:latest

Hello from Docker!
This message shows that your installation appears to be working correctly.
…
```

Docker no ha encontrado la imagen en tu equipo, la ha descargado, ha creado un contenedor y lo ha arrancado. El programa ha escrito su mensaje y ha terminado. **Un contenedor vive lo que vive su programa**: cuando acaba, el contenedor se para.

<img src="/img/cursos/docker/01-primeros-pasos/pull-y-run.svg" alt="De Docker Hub se descarga una imagen a tu equipo, y de la imagen se crea el contenedor" width="690" height="224" loading="lazy" />

*`docker run` ha hecho los dos pasos, porque la imagen no estaba en tu equipo. Con `docker pull` solo se descarga.*

Parado no es borrado. `docker ps` enseña los que están en marcha; con `-a`, también los parados:

```bash
docker ps -a
```

```text
IMAGE         STATUS                     NAMES
hello-world   Exited (0) 9 seconds ago   lucid_panini
```

*Solo las columnas que importan ahora. En tu terminal salen también `CONTAINER ID`, `COMMAND`, `CREATED` y `PORTS`.*

Como no le has puesto nombre, Docker se ha inventado uno. El tuyo será otro.

<div class="aviso consejo">
<p class="aviso-titulo">Si la tabla sale descolocada en tu terminal</p>

`docker ps` escribe líneas muy largas. Si no caben, la terminal las parte y las columnas dejan de cuadrar. Ensancha la ventana o pide solo las columnas que quieras:

```bash
docker ps -a --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
```

En este curso, las salidas anchas se enseñan recortadas, y debajo se dice qué columnas faltan.

</div>

## Un servidor web, en una orden

nginx es un servidor web. Instalarlo sería buscar el paquete, configurarlo y acordarse de quitarlo. Con Docker es esto:

```bash
docker run -d --name prueba -p 127.0.0.1:8080:80 nginx:1.30-alpine
```

| Parte | Qué hace |
|---|---|
| `-d` | Lo deja en segundo plano |
| `--name prueba` | Le pone nombre |
| `-p 127.0.0.1:8080:80` | Publica un puerto |
| `nginx:1.30-alpine` | La imagen y su etiqueta |

*En el orden en que se escriben: primero las opciones y, al final, la imagen.*

La **etiqueta**, detrás de los dos puntos, dice qué versión de la imagen quieres: aquí, nginx 1.30 sobre Alpine, una distribución de Linux muy pequeña. Sin etiqueta, Docker pide `latest`, que hoy puede ser una versión y mañana otra. Mejor escribirla siempre: `1.30-alpine` recibe las correcciones de la 1.30, pero no salta a otra versión.

La primera vez se descarga la imagen. La última línea, muy larga, es el identificador del contenedor nuevo.

Abre [http://localhost:8080](http://localhost:8080) en el navegador: sale la página de bienvenida de nginx. Mira también el contenedor:

```bash
docker ps
```

```text
IMAGE               STATUS         PORTS                    NAMES
nginx:1.30-alpine   Up 4 seconds   127.0.0.1:8080->80/tcp   prueba
```

*Sin las columnas `CONTAINER ID`, `COMMAND` y `CREATED`.*

<div class="aviso ojo">
<p class="aviso-titulo">Las opciones van antes de la imagen</p>

Lo que escribas detrás del nombre de la imagen no es para Docker, sino para el programa del contenedor. Con `docker run -d nginx:1.30-alpine -p 8080:80 --name prueba` Docker no avisa de nada, pero el contenedor se para al momento: ha recibido `-p` como si fuera una orden suya. `docker ps -a` lo enseña como `Exited (2)`, sin puerto y con un nombre inventado. Bórralo con `docker rm` y ese nombre.

</div>

## Publicar un puerto

nginx escucha en el puerto 80, pero en el 80 **del contenedor**, que tiene su propia red. Para llegar desde el navegador hay que unir un puerto de tu equipo con el suyo. Es lo que hace `-p`:

<img src="/img/cursos/docker/01-primeros-pasos/puerto.svg" alt="El navegador pide localhost:8080, Docker lo recoge en tu equipo y lo lleva al puerto 80 del contenedor" width="690" height="119" loading="lazy" />

*Se lee de fuera adentro: dirección, puerto de tu equipo, puerto del contenedor.*

El puerto de la izquierda lo eliges tú. El de la derecha lo decide la imagen; lo normal es que lo diga su página de Docker Hub.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>-p 8080:80</code> también entra la red</p>

Sin dirección, Docker publica el puerto en todas las del equipo, y cualquiera que llegue a él por la red puede abrirlo. Además, si usas `ufw`, un cortafuegos habitual en Linux, Docker se lo salta, aunque lo tengas configurado para cerrar ese puerto. En `docker ps` se ve como `0.0.0.0:8080->80/tcp, [::]:8080->80/tcp`: todas las direcciones, IPv4 e IPv6. Con `127.0.0.1` delante solo entras tú.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>port is already allocated</code>: el puerto está ocupado</p>

Otro contenedor ya usa ese puerto de tu equipo. Si lo usa otro programa, el mensaje es `address already in use`. Elige otro número a la izquierda, por ejemplo `-p 127.0.0.1:8085:80`.

El contenedor se queda creado, aunque no arranque. Antes de repetir la orden con el mismo nombre, bórralo con `docker rm`.

</div>

## Cambiar la página

El contenedor tiene sus propios archivos. nginx sirve los de su carpeta `/usr/share/nginx/html`. En una carpeta cualquiera, crea una página:

```bash
echo '<h1>Hola desde mi equipo</h1>' > index.html
```

Cópiala dentro del contenedor. Los dos puntos separan el nombre del contenedor de la ruta:

```bash
docker cp index.html prueba:/usr/share/nginx/html/index.html
```

Recarga el navegador y verás tu página. Si sigue saliendo la anterior, recarga con Ctrl + F5.

## Parar, arrancar y borrar

```bash
docker stop prueba
```

La página deja de responder. El contenedor sigue ahí, parado, con sus archivos. Arráncalo otra vez:

```bash
docker start prueba
```

Tu página sigue en su sitio. Ahora bórralo. Un contenedor en marcha no se deja borrar, así que primero se para:

```bash
docker stop prueba
```

```bash
docker rm prueba
```

Y crea otro igual, con la misma orden de antes:

```bash
docker run -d --name prueba -p 127.0.0.1:8080:80 nginx:1.30-alpine
```

Vuelve a salir la página de nginx. **Tu cambio estaba en el contenedor, no en la imagen**, y se ha ido con él. Es lo más importante del capítulo: un contenedor es de usar y tirar. En el capítulo 04 verás cómo guardar datos fuera, y en el 06, cómo hacer una imagen con tus archivos dentro.

| Orden | ¿Sigue existiendo? | ¿Conserva los cambios? |
|---|---|---|
| `docker stop` | ✅ | ✅ |
| `docker start` | ✅ | ✅ |
| `docker rm` | — | — |

*Qué queda del contenedor después de cada orden. Pararlo no pierde nada; borrarlo lo pierde todo.*

Ya no lo necesitas. `docker rm -f` lo para de golpe y lo borra, en un paso:

```bash
docker rm -f prueba
```

<div class="aviso ojo">
<p class="aviso-titulo"><code>The container name &quot;/prueba&quot; is already in use</code></p>

Ya hay un contenedor con ese nombre, quizá parado: `docker ps` no lo enseña, pero `docker ps -a` sí. Si es el que quieres, arráncalo con `docker start prueba`. Si no, bórralo.

</div>

## Práctica

La web de la clínica veterinaria Huellas lleva meses diciendo «cerrada por obras». Vas a poner en marcha la nueva y a retirar la vieja.

- [ ] Descarga el [script que monta la práctica](/practicas/docker/cap01.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/docker/cap01.sh
  mkdir cap01 && cd cap01 && bash ../cap01.sh
  ```

  En Windows, usa Git Bash.

- [ ] Ha creado el contenedor `cap01-vieja`. Búscalo con `docker ps`, mira en qué puerto está y ábrelo en el navegador.
- [ ] Arranca un contenedor nuevo que se llame `cap01-web`, en segundo plano, con la imagen `nginx:1.30-alpine`. Su puerto 80 tiene que salir por el 8090 de tu equipo, y solo para tu equipo.
- [ ] Copia dentro el `index.html` de la carpeta `cap01` y ábrelo en [http://localhost:8090](http://localhost:8090). Tiene que salir el horario de la clínica.
- [ ] Para `cap01-vieja` y bórralo.
- [ ] Comprueba el resultado. `docker ps -a` tiene que enseñar `cap01-web` en marcha, con el puerto `127.0.0.1:8090->80/tcp`, y ya no `cap01-vieja`. En [http://localhost:8090](http://localhost:8090) tiene que salir el horario de la clínica.
- [ ] Cuando esté bien, borra `cap01-web`: los siguientes capítulos no lo usan.

<details class="aviso ejemplo">
<summary>Solución</summary>

Ejecuta cada orden en la terminal, dentro de `cap01`.

La web nueva:

```bash
docker run -d --name cap01-web -p 127.0.0.1:8090:80 nginx:1.30-alpine
```

Su página:

```bash
docker cp index.html cap01-web:/usr/share/nginx/html/index.html
```

Para la vieja:

```bash
docker stop cap01-vieja
```

Y bórrala:

```bash
docker rm cap01-vieja
```

Con la práctica corregida, borra también la nueva:

```bash
docker rm -f cap01-web
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre una imagen y un contenedor?</summary>

La imagen es el paquete: el programa con todo lo que necesita, y no cambia. El contenedor se crea desde ella para ejecutarlo, y puede estar en marcha o parado. De una imagen salen los contenedores que quieras.

</details>

<details class="aviso pregunta">
<summary>¿Por qué un contenedor arranca antes que una máquina virtual?</summary>

Porque no arranca ningún sistema operativo. Es un proceso que usa el núcleo que ya está en marcha.

</details>

<details class="aviso pregunta">
<summary>En <code>-p 127.0.0.1:9000:80</code>, ¿qué dirección abres en el navegador?</summary>

`http://localhost:9000`. El 80 es el puerto de dentro del contenedor.

</details>

<details class="aviso pregunta">
<summary>Has arrancado un contenedor y <code>docker ps</code> no lo enseña. ¿Dónde está?</summary>

Su programa ha terminado, así que está parado. Sale con `docker ps -a`.

</details>

<details class="aviso pregunta">
<summary>Cambias un archivo dentro de un contenedor. ¿Qué pasa si lo paras y lo arrancas? ¿Y si lo borras y creas otro?</summary>

Al pararlo y arrancarlo, el cambio sigue. Al borrarlo se pierde: el nuevo sale de la imagen, que no ha cambiado.

</details>

<details class="aviso pregunta">
<summary>¿Por qué conviene escribir <code>nginx:1.30-alpine</code> y no solo <code>nginx</code>?</summary>

Sin etiqueta se usa `latest`, que puede saltar a otra versión sin que lo pidas. `1.30-alpine` se queda en la 1.30.

</details>

## Para la chuleta

<img src="/img/cursos/docker/01-primeros-pasos/chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="400" loading="lazy" />

*Las entradas de este capítulo, como salen en la chuleta del curso.*

| Entrada | Qué hace |
|---|---|
| `docker run nginx:1.30` | Crea y arranca uno |
| `docker run -d` | En segundo plano |
| `--name web` | Le pone nombre |
| `-p 127.0.0.1:8080:80` | Publica el puerto 80 |
| `docker ps` | Los que están en marcha |
| `docker ps -a` | También los parados |
| `docker stop web` | Lo para |
| `docker start web` | Lo arranca otra vez |
| `docker rm web` | Lo borra, ya parado |
| `docker rm -f web` | Lo para y lo borra |
| `docker cp a.txt web:/` | Copia un archivo dentro |
| `docker version` | Cliente y servidor |

*Las mismas entradas, en texto. `web` y `a.txt` son nombres de ejemplo: pon los tuyos.*

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [qué es un contenedor](https://docs.docker.com/learn/content/what-is-a-container/), [instalación](https://docs.docker.com/engine/install/) y [pasos posteriores en Linux](https://docs.docker.com/engine/install/linux-postinstall/), [licencia de Docker Desktop](https://docs.docker.com/subscription-billing/desktop-license/), [`docker run`](https://docs.docker.com/reference/cli/docker/container/run/), [publicar puertos](https://docs.docker.com/engine/network/port-publishing/), [Docker y `ufw`](https://docs.docker.com/engine/network/packet-filtering-firewalls/), [`docker cp`](https://docs.docker.com/reference/cli/docker/container/cp/), [`docker stop`](https://docs.docker.com/reference/cli/docker/container/stop/) y [`docker rm`](https://docs.docker.com/reference/cli/docker/container/rm/).
- Comprobado con Docker 29.10.2 y nginx 1.30.9: las órdenes, las salidas y los mensajes de error. La instalación sale de la documentación.

</details>
