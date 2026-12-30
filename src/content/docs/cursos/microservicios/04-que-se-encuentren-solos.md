---
title: "Que se encuentren solos"
description: "Un registro de servicios con Eureka, clientes HTTP que buscan por nombre y reparten entre dos instancias, y qué pasa mientras la lista no está al día."
sidebar: {"order": 4, "label": "04 · Que se encuentren solos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Montar un registro de servicios con Eureka y apuntar en él los tuyos.
- Llamar a un servicio por su nombre, sin saber dónde está ni cuántos hay.
- Repartir el trabajo entre dos instancias del laboratorio.
- Qué pasa cuando la lista de instancias no está al día, y cuánto dura.

</div>

## Una dirección escrita a mano

La clínica sabe dónde está el laboratorio porque lo pone en su configuración: `http://localhost:8081`. Con un laboratorio basta. El problema llega con el segundo.

Hay muchos análisis y arrancas otra **instancia**, es decir, otra copia del mismo programa en marcha, en el puerto 8082. La clínica no se entera: en su configuración solo cabe una dirección. Y si mañana el laboratorio se muda de máquina, hay que cambiar la configuración de todos los que lo llaman y volver a arrancarlos.

La solución es la de cualquier recepción con muchas extensiones: una lista. Cada servicio se apunta al llegar, con su nombre y su dirección, y quien lo necesita pregunta por el nombre. A eso se le llama **descubrimiento de servicios**, y el que guarda la lista es el **registro**. Aquí será **Eureka**, creado en Netflix e integrado en Spring Cloud.

<pre class="mermaid">flowchart TB
  R[&quot;Registro (Eureka)&lt;br&gt;:8761&quot;]
  L1[&quot;Laboratorio&lt;br&gt;:8081&quot;] -- &quot;«soy laboratorio»&quot; --&gt; R
  L2[&quot;Laboratorio&lt;br&gt;:8082&quot;] -- &quot;«soy laboratorio»&quot; --&gt; R
  C[&quot;Clínica&lt;br&gt;:8080&quot;] -- &quot;¿dónde está laboratorio?&quot; --&gt; R
  C -- &quot;un análisis&quot; --&gt; L1
  C -- &quot;el siguiente&quot; --&gt; L2</pre>

*El registro da las direcciones. Las peticiones van directas, sin pasar por él.*

## El registro

Es otra aplicación de Spring Boot, en la carpeta `registro`. Todo su código es una anotación:

```java
@SpringBootApplication
@EnableEurekaServer
public class RegistroApplication {
```

La dependencia es `spring-cloud-starter-netflix-eureka-server`. Un registro es también cliente de otros registros, porque en producción se ponen varios que se copian entre sí. Con uno solo, hay que decirle que no busque compañeros:

```yaml
eureka:
  instance:
    hostname: localhost
  client:
    register-with-eureka: false
    fetch-registry: false
    service-url:
      defaultZone: http://localhost:${server.port}/eureka
```

`hostname` y la última línea son su propia dirección. Sin ninguna de las dos, si cambias el puerto, busca un compañero en el 8761 y llena la terminal de errores. Y `defaultZone` se escribe así, con la zeta mayúscula: si pones `default-zone`, se ignora sin avisar y se usa el 8761.

<div class="aviso info">
<p class="aviso-titulo">Las versiones de Spring Cloud</p>

Spring Cloud reúne muchos proyectos, cada uno con su versión. Para no elegirlas una a una, se importa en el `pom.xml` una lista ya probada, `spring-cloud-dependencies`. La **2026.0** es la que corresponde a Spring Boot 4.2. Al subir de versión Spring Boot, hay que mirar cuál le toca.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">El registro no pide contraseña</p>

Tal como está, cualquiera que llegue a su puerto puede ver la lista o apuntarse como `laboratorio` y recibir las muestras. Para practicar vale. Fuera de tu equipo va en una red privada y protegido.

</div>

## Apuntarse

A la clínica y al laboratorio les hacen falta la dependencia `spring-cloud-starter-netflix-eureka-client` y la dirección del registro:

```yaml
eureka:
  client:
    service-url:
      defaultZone: http://localhost:${PUERTO_REGISTRO:8761}/eureka
  instance:
    hostname: localhost   # todo está en tu equipo
```

No hay que anotar ninguna clase. Al arrancar, cada uno se apunta con su `spring.application.name`, que pasa a ser importante: **es el nombre por el que lo van a buscar**. Después manda un latido cada 30 segundos para decir que sigue ahí.

`hostname` es la dirección que dará a los demás. Sin esa línea sería el nombre de tu equipo o su IP, según cómo esté configurada la red. Con cada servicio en una máquina no pondrías `localhost`, sino `prefer-ip-address: true`, para que dé su dirección IP.

## Llamar por el nombre

En la clínica, el cambio consiste en borrar una línea, la `base-url`:

```yaml
spring:
  cloud:
    loadbalancer:
      cache:
        enabled: false   # Eureka ya guarda su copia
  http:
    serviceclient:
      laboratorio:
        connect-timeout: 1s
        read-timeout: 5s
```

El grupo del cliente se llama `laboratorio`, igual que el servicio. Cuando un grupo no tiene dirección, Spring Cloud **usa su nombre para buscar en el registro**. Los plazos se quedan donde estaban, y la interfaz `LaboratorioCliente` no cambia.

El balanceador, la pieza que elige a quién llamar, guarda además su propia copia de la lista. Sumada a la de Eureka, los cambios tardarían aún más en verse, y por eso se desactiva. Con el primer análisis saldrá un aviso, «LoadBalancerCacheManager not available», que es justo eso.

<div class="aviso ojo">
<p class="aviso-titulo">Con una dirección http:// no se reparte nada</p>

Si dejas la `base-url` con `http://`, el cliente va a esa dirección y no mira el registro, sin avisar. Si el grupo y el servicio se llaman distinto, escribe `lb://nombre-del-servicio`.

</div>

### Una dependencia que cambia otra cosa

Con Eureka llega de rebote otra biblioteca para hacer peticiones, Apache HttpClient, y Spring la usa en cuanto la ve. Por defecto solo abre **cinco conexiones a la vez con cada instancia**. Las demás peticiones esperan su turno, sin ningún aviso.

Pedir treinta análisis a la vez a un laboratorio tardaba 2,2 segundos. Con Eureka recién añadido, 12,6. Para volver al cliente de Java, que no tiene ese límite, se dice en la configuración de la clínica:

```yaml
spring:
  http:
    clients:
      imperative:
        factory: jdk
```

Merece la pena medir después de añadir una dependencia, aunque no hayas tocado el código.

### Repartir

Con dos instancias hay que elegir a cuál llamar. Lo hace el balanceador, **Spring Cloud LoadBalancer**, que viene con el cliente de Eureka, y por defecto va por turnos: una vez a cada una. Con 24 análisis seguidos, en la prueba salieron 12 y 12.

Como elige quien llama, y no un aparato en medio, se llama **balanceo en el lado del cliente**. No hay otra máquina que mantener. A cambio, cada servicio tiene que saber hacerlo, y tener la lista.

### Dos instancias, una base de datos

Las dos instancias comparten el PostgreSQL del laboratorio, y está bien: la regla del capítulo 03 separa **servicios**, y estas son dos copias del mismo. Por eso un análisis hecho en una se puede consultar en la otra.

Lo que no comparten es la memoria. Si el laboratorio guardara algo en un `Map`, la mitad de las veces no lo encontraría. Para tener varias instancias, **lo que haya que recordar va en la base de datos**.

## La lista nunca está del todo al día

La clínica no pregunta al registro en cada petición: guarda una copia de la lista y la renueva cada 30 segundos. El registro, a su vez, prepara sus respuestas cada 30. Un cambio puede tardar en verse **alrededor de un minuto**. Medido en la clínica, sin parar de pedir:

| Qué pasa | Qué ve la clínica | Cuánto dura |
|---|---|---:|
| Arranca otra instancia | No le llega trabajo | 65 s |
| Una instancia se para bien | Falla una de cada dos | 52 s |
| Una instancia muere de golpe | Falla una de cada dos | más de 7 min |
| Se para el registro | Nada: usa su copia | — |
| La clínica arranca sin registro | Fallan todas | hasta que vuelve, y 24 s más |

*Con los tiempos por defecto. Las dos primeras varían: desde casi nada hasta algo más de un minuto, según en qué momento pille.*

La cuarta fila tranquiliza: el registro puede caerse un rato sin que lo note quien usa la clínica. La tercera, no tanto.

### La instancia que no se borra

Al pararse bien, una instancia se despide y el registro la quita. Si muere de golpe, no hay despedida. El registro espera 90 segundos sin latidos para darla por perdida, y aun así puede que no la borre.

Es a propósito. Si de repente dejan de llegar muchos latidos, lo más probable es que falle la red y no que se hayan muerto todos, así que Eureka prefiere una lista con sobras a una lista vacía. Es la **autoconservación**, y salta cuando llegan menos del 85 % de los latidos esperados. Con cien instancias, perder una no la activa. Con tres, sí: la clínica siguió fallando la mitad de las veces durante los siete minutos que duró la prueba. La página del registro lo avisa en rojo, con un «EMERGENCY!».

Con tan pocas instancias, el aviso puede salir aunque estén todas vivas. En la práctica es probable que lo veas, y no has hecho nada mal.

En tu equipo se puede apagar en el registro, con `eureka.server.enable-self-preservation: false`. En la misma prueba, la instancia muerta tardó entonces más de tres minutos en desaparecer. En producción se deja puesta.

<div class="aviso info">
<p class="aviso-titulo">Se puede ir más deprisa</p>

Bajar `eureka.client.registry-fetch-interval-seconds` acorta la espera, a cambio de más peticiones al registro. La espera de los latidos es mejor no tocarla: el registro hace sus cuentas con ella. Lo que de verdad resuelve estos fallos es **volver a intentarlo con otra instancia**, y es del capítulo 09.

</div>

### Cuando no hay ninguna

Si la lista está vacía, no hay a quién llamar. No es un fallo de red, y no llega como `RestClientException` sino como `IllegalStateException`: «No instances available for laboratorio». El adaptador del capítulo 03 no la esperaba, y la clínica respondía con un 500 en vez del 503. Se arregla en `llamar`:

```java
} catch (RestClientException | IllegalStateException e) {
    throw new LaboratorioNoDisponibleExcepcion(e);
}
```

Pasa más de lo que parece: por ejemplo, durante el primer medio minuto, si la clínica arranca justo después del laboratorio.

## Qué se ha ganado y qué ha costado

Ahora puedes arrancar un tercer laboratorio sin tocar la clínica, y pararlo cuando sobre. Ninguna dirección está escrita en dos sitios, salvo la del registro.

A cambio hay otra aplicación que mantener en marcha, y un estado nuevo en el que pensar: instancias que ya no están y aún salen en la lista.

<div class="aviso info">
<p class="aviso-titulo">¿Siempre hace falta Eureka?</p>

No. Si tus servicios van a vivir en Kubernetes, él ya sabe dónde está cada uno y reparte las peticiones. Lo verás en el capítulo 12, donde este registro sobra. Eureka tiene sentido cuando no hay una plataforma que lo haga por ti.

</div>

## Práctica

Vas a poner en marcha el registro, a borrar la dirección del laboratorio y a arrancar una segunda instancia. Necesitas Java 25, Docker, Git y `curl`.

<div class="aviso info">
<p class="aviso-titulo">El proyecto todavía no es público</p>

La práctica se hace sobre `clinica-microservicios`, que se publicará con el curso. Hasta entonces, puedes leer los pasos y la solución.

</div>

- [ ] En la carpeta del proyecto, guarda tu trabajo del capítulo anterior, si lo has hecho, y crea la rama de este:

  ```bash
  cd clinica-microservicios
  ```

  ```bash
  git add -A && git commit -m "Capítulo 03"
  ```

  ```bash
  git switch -c mi-cap04 cap04-inicio
  ```

  <div class="aviso ojo">
  <p class="aviso-titulo">Si algún puerto está ocupado</p>

  Ahora son cinco. Ejecuta esto en **cada terminal que abras**, antes de las demás órdenes, y abre el registro en el 18761:

  ```bash
  export PUERTO_CLINICA=18080 PUERTO_LABORATORIO=18081 PUERTO_REGISTRO=18761 PUERTO_POSTGRES=15432 PUERTO_POSTGRES_LABORATORIO=15433
  ```

  </div>

- [ ] Arranca las bases de datos:

  ```bash
  docker compose up -d --wait
  ```

- [ ] Termina el registro. En la carpeta `registro` tienes el proyecto con su dependencia puesta: añade la anotación y la configuración que has visto arriba. Sin la anotación no arranca.

- [ ] En una **segunda terminal**, arráncalo y abre [localhost:8761](http://localhost:8761). En «Instances currently registered with Eureka» no hay nadie:

  ```bash
  cd clinica-microservicios/registro
  ```

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] Apunta los dos servicios. En el laboratorio **y** en la clínica:
  1. Copia del `pom.xml` del registro la propiedad `spring-cloud.version` y el bloque `dependencyManagement` entero.
  2. Añade la dependencia `spring-cloud-starter-netflix-eureka-client`, del grupo `org.springframework.cloud`.
  3. Pon en su `application.yml`, a la altura de `spring`, el bloque `eureka` de «Apuntarse». No es el del registro.

- [ ] Solo en la clínica:
  1. Borra la `base-url`, desactiva la caché del balanceador y elige el cliente de Java, como has visto arriba.
  2. En `LaboratorioHttp`, trata también el caso de que no haya ninguna instancia.

- [ ] Arranca el laboratorio en una **tercera terminal**:

  ```bash
  cd clinica-microservicios/laboratorio
  ```

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] Y la clínica en una **cuarta**:

  ```bash
  cd clinica-microservicios/clinica
  ```

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] Recarga la página del registro: salen `CLINICA` y `LABORATORIO`, en mayúsculas. Al lado de cada uno puede verse la IP de tu equipo aunque hayas puesto `localhost`: es solo su identificador. Vuelve a la primera terminal y pide cuatro análisis. Si alguno da 503, la clínica todavía no tiene la lista: repítelo en medio minuto.

  ```bash
  ./carga.sh 4
  ```

- [ ] Arranca otro laboratorio en una **quinta terminal**, con otro puerto. Si has cambiado los puertos, usa el 18082:

  ```bash
  cd clinica-microservicios/laboratorio
  ```

  ```bash
  PUERTO_LABORATORIO=8082 ./mvnw spring-boot:run
  ```

- [ ] Espera un minuto y medio y pide diez. Las líneas «Analizando la muestra…» se reparten entre las dos terminales, cinco en cada una, sin haber tocado la clínica. Si salen todas en la misma, repítelo en medio minuto:

  ```bash
  ./carga.sh 10
  ```

- [ ] Para el segundo laboratorio con `Ctrl+C` y repite **enseguida** `./carga.sh 10`. La mitad falla con un `503`: la clínica sigue contando con él. Al cabo de un minuto ya no falla ninguno.

- [ ] Para el registro con `Ctrl+C` y pide otros cuatro análisis. Funcionan: la clínica usa su copia de la lista. En las terminales de los servicios saldrán errores cada 30 segundos, porque no pueden mandar el latido. Es normal.

- [ ] Comprueba lo que has visto: el registro enseña los dos servicios, con dos laboratorios los análisis se reparten y, al parar uno, la clínica deja de contar con él al cabo de un minuto. Arranca otra vez el registro y espera un minuto; para después el laboratorio que queda y espera otro: pedir un análisis tiene que dar un 503, no un 500. Ejecuta además `./mvnw verify` en las carpetas `clinica` y `laboratorio`: los tests tienen que pasar. Después, compara tu código con la solución.
- [ ] Para los servicios con `Ctrl+C` y borra las bases de datos de la práctica:

  ```bash
  docker compose down -v
  ```

<details class="aviso ejemplo">
<summary>Solución</summary>

Lo que se añade al `pom.xml` del laboratorio y al de la clínica. La propiedad va en el bloque `properties` que ya hay, y la dependencia, con las demás:

```xml
<spring-cloud.version>2026.0.1</spring-cloud.version>
```

```xml
<dependencyManagement>
    <dependencies>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-dependencies</artifactId>
            <version>${spring-cloud.version}</version>
            <type>pom</type>
            <scope>import</scope>
        </dependency>
    </dependencies>
</dependencyManagement>
```

```xml
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-netflix-eureka-client</artifactId>
</dependency>
```

En `RegistroApplication`, además de la anotación, su `import`:

```java
import org.springframework.cloud.netflix.eureka.server.EnableEurekaServer;
```

El resto son los fragmentos de arriba. Los tests no se apuntan en el registro porque el punto de partida ya trae un `src/test/resources/config/application.yml` con `eureka.client.enabled: false`.

Para ver todos los cambios, archivo por archivo:

```bash
git diff cap04-inicio cap04-fin
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué guarda el registro?</summary>

El nombre y la dirección de cada instancia en marcha. Las peticiones entre servicios no pasan por él.

</details>

<details class="aviso pregunta">
<summary>¿Con qué nombre se apunta un servicio?</summary>

Con su `spring.application.name`. En la clínica, el grupo del cliente HTTP se llama igual, y por eso lo encuentra.

</details>

<details class="aviso pregunta">
<summary>Has dejado la base-url con http://localhost:8081 y arrancas otra instancia. ¿Qué pasa?</summary>

Nada: todo sigue yendo a la primera. Con una dirección `http://` el cliente no mira el registro.

</details>

<details class="aviso pregunta">
<summary>Añades Eureka y, con muchos análisis a la vez, todo va más lento. ¿Por qué?</summary>

Con Eureka llega otro cliente HTTP, que abre cinco conexiones por instancia. Las demás peticiones hacen cola. Se arregla con `spring.http.clients.imperative.factory: jdk`.

</details>

<details class="aviso pregunta">
<summary>¿Pueden compartir base de datos dos instancias del laboratorio?</summary>

Sí, son el mismo servicio. Lo que no pueden es guardar cosas en memoria y esperar que la otra las vea.

</details>

<details class="aviso pregunta">
<summary>Se cae el registro. ¿Se cae la clínica?</summary>

No. Sigue con su copia de la lista. Lo que no funciona es enterarse de cambios, ni arrancar servicios nuevos y que encuentren a los demás.

</details>

<details class="aviso pregunta">
<summary>Una instancia muere de golpe y sigue en la lista varios minutos. ¿Es un error?</summary>

No: es la autoconservación. Si faltan muchos latidos a la vez, Eureka sospecha de la red y no borra a nadie.

</details>

## Para la chuleta

<img src="/img/cursos/microservicios/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@EnableEurekaServer` | Es el registro |
| `….service-url.defaultZone` | Dirección del registro |
| `spring.application.name` | Su nombre en la lista |
| sin `base-url` | Busca por el grupo |
| `lb://nombre` | Busca otro nombre |
| `IllegalStateException` | No hay ninguna instancia |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [Spring Cloud Netflix](https://docs.spring.io/spring-cloud-netflix/reference/spring-cloud-netflix.html), con el servidor y el cliente de Eureka, sus tiempos y cómo protegerlo.
- En inglés: [Spring Cloud LoadBalancer](https://docs.spring.io/spring-cloud-commons/reference/spring-cloud-commons/loadbalancer.html), con los clientes HTTP de Spring y la caché que conviene quitar con Eureka.
- En inglés: [Spring Cloud 2026.0](https://docs.spring.io/spring-cloud-release/reference/2026.0/), con el Spring Boot que le corresponde.
- Medido o probado con Java 25, Spring Boot 4.2.1, Spring Cloud 2026.0.1 y PostgreSQL 18.7: el reparto, el límite de conexiones, los tiempos de la tabla, la autoconservación y el 500 sin instancias.

</details>
