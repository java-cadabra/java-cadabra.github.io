---
title: "Avisar sin esperar"
description: "Un servicio cuenta lo que ha pasado con un evento de RabbitMQ y otro se entera, sin que se pierda ninguno aunque uno de los dos esté parado."
sidebar: {"order": 10, "label": "10 · Avisar sin esperar", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Cuándo conviene contar algo en vez de pedirlo.
- Mandar un evento por RabbitMQ y recibirlo en otro servicio.
- Que no se pierda ninguno, aunque algo esté parado.
- Qué hacer con los que llegan dos veces y con los que no hay manera de procesar.

</div>

## Pedir o contar

La clínica quiere mandar un mensaje al propietario cuando se programa una visita. Mandarlo tarda un segundo, y de eso se encarga un servicio nuevo, `avisos`.

Con lo que sabes, visitas lo llamaría por HTTP. Pero entonces recepción esperaría a que saliera el mensaje, y con `avisos` parado no se podrían programar visitas. No tiene sentido: la visita está programada, se avise o no.

La alternativa es que visitas **cuente lo que ha pasado** y siga a lo suyo. Eso es un **evento**: algo que ya ha ocurrido, con nombre en pasado, como `VisitaProgramada`. Quien lo cuenta no sabe quién escucha.

<pre class="mermaid">flowchart LR
  V[visitas] -- &quot;VisitaProgramada&quot; --&gt; E[&quot;RabbitMQ&quot;]
  E -- &quot;cuando pueda&quot; --&gt; A[avisos]
  A --&gt; T[&quot;mensaje al propietario&quot;]</pre>

| | Pedir (HTTP) | Contar (evento) |
|---|---|---|
| ¿Se espera respuesta? | Sí | No |
| Si el otro está parado | Falla | Llega más tarde |
| Sirve para | Saber algo ahora | Que otros se enteren |

Por eso, preguntar si la mascota existe sigue yendo por HTTP: sin la respuesta no se puede seguir.

En medio está **RabbitMQ**, un programa que recibe mensajes, los guarda en **colas** y los entrega. A estos programas se les llama *brókers*.

## Qué lleva el evento

```java
import java.time.LocalDateTime;
import java.util.UUID;

/** Algo que ya ha pasado: se ha programado una visita. Lleva todo lo que otros necesitan, para que no tengan que preguntar. */
public record VisitaProgramada(UUID visitaId, String mascota, String propietario, String telefono,
                               String veterinario, LocalDateTime fechaHora) {
}
```

Lleva el nombre de la mascota y el teléfono, aunque visitas no los guarda: acaba de pedírselos a Mascotas. Así, `avisos` no tiene que preguntar nada a nadie, y funciona aunque los demás estén parados.

<div class="aviso ojo">
<p class="aviso-titulo">Lo que metas en un evento se queda por ahí</p>

Este lleva un teléfono, que pasará un rato guardado en RabbitMQ, y más si no se puede procesar. Manda solo lo que haga falta.

</div>

## Recibirlo

Spring Cloud Stream conecta métodos normales con el bróker. En `avisos`, basta un `Consumer`:

```java
@Bean
Consumer<VisitaProgramadaDTO> visitaProgramada(AvisarVisitaCasoUso avisos) {
    return avisos::avisar;
}
```

Con qué se conecta se dice en `config/avisos.yml`. El nombre es el del método, más `-in-0`, su primera entrada:

```yaml
spring:
  cloud:
    stream:
      bindings:
        visitaProgramada-in-0:
          destination: visitas.programadas
          group: avisos   # la cola se queda, y guarda lo que llegue mientras avisos no está
          consumer:
            max-attempts: 3   # lo intenta tres veces, esperando 1 y 2 segundos
      rabbit:
        bindings:
          visitaProgramada-in-0:
            consumer:
              auto-bind-dlq: true   # lo que no sale ni a la tercera, a una cola aparte
```

- **`destination`**: de dónde llegan. Tiene que ser el mismo nombre en los dos servicios.
- **`group`**: quién escucha. La cola se llama como el destino más el grupo, `visitas.programadas.avisos`. Con él, la cola sigue ahí cuando `avisos` se para, y guarda lo que llegue. Si hay dos instancias de `avisos`, se reparten los mensajes. **Sin `group`**, la cola es temporal: desaparece al parar el servicio, y con ella los mensajes.
- **`auto-bind-dlq`**: lo que falla las tres veces va a una cola aparte, en vez de perderse. Lo verás más abajo.

Fíjate en que `avisos` tiene su propia clase, `VisitaProgramadaDTO`. No comparte la de visitas: solo coincide el nombre de los campos. Si visitas añade uno, `avisos` ni se entera.

## Enviarlo sin perder ninguno

Lo primero que se le ocurre a cualquiera es guardar la visita y, a continuación, enviar el evento:

```java
visitas.guardar(visita);
puente.send("visitaProgramada-out-0", evento);   // ¿y si esto falla?
```

Probado con RabbitMQ parado, pasa lo peor posible: recepción ve un error 500, pero **la visita se ha guardado**. Si lo intenta otra vez, le dirá que esa hora está ocupada. Y el aviso no sale nunca.

Son dos sitios distintos, la base de datos y RabbitMQ, y no hay una transacción que abarque los dos. La solución es usar solo uno: el evento **se guarda en la misma base de datos**, en la misma transacción que la visita. Otra pieza lo envía después.

<pre class="mermaid">flowchart LR
  P[programar] --&gt;|una transacción| B[(&quot;visitas&lt;br&gt;eventos_pendientes&quot;)]
  B --&gt;|cada segundo| N[EnvioEventos]
  N --&gt; E[RabbitMQ]</pre>

A esto se le llama ***outbox***, bandeja de salida: como en el correo, lo escrito espera ahí hasta que hay conexión.

En `programar`, las dos cosas van juntas:

```java
    transaccion.executeWithoutResult(estado -> {   // las dos cosas, o ninguna
        visitas.guardar(visita);
        eventos.publicar(new VisitaProgramada(visita.getId().valor(), mascota.nombre(), mascota.propietario(),
                mascota.telefono(), visita.getVeterinario(), visita.getFechaHora()));
    });
```

Se usa `TransactionTemplate`, y no `@Transactional`, para que la transacción sea solo ese trozo. Con la anotación abarcaría también la llamada a Mascotas, y ocuparía una conexión con la base de datos mientras espera.

Y esto es lo que envía. `StreamBridge` manda un mensaje cuando tú quieras:

```java
/** Sin @Transactional: con ella, el evento se borra aunque RabbitMQ lo rechace. Si se corta entre medias, se envía otra vez. */
@Scheduled(fixedDelayString = "${visitas.eventos.cada}")
void enviar() {
    List<Pendiente> pendientes = jdbc.sql("select id, salida, contenido from eventos_pendientes order by creado limit 100")
            .query(Pendiente.class).list();
    try {
        for (Pendiente evento : pendientes) {
            puente.send(evento.salida(), evento.contenido());
            jdbc.sql("delete from eventos_pendientes where id = ?").param(evento.id()).update();
        }
    } catch (RuntimeException e) {
        log.warn("No se pueden enviar los eventos, siguen guardados: {}",
                NestedExceptionUtils.getMostSpecificCause(e).toString());
    }
}
```

El orden importa: **primero se envía y después se borra**. Si se corta entre medias, se enviará dos veces. Al revés, se perdería.

Por lo mismo, el método no lleva `@Transactional`. Con ella, el evento se borra aunque RabbitMQ lo rechace: se ha probado, y se pierde sin que salga el aviso de «siguen guardados».

Falta un detalle. Por defecto, `send` no espera a saber si RabbitMQ ha podido con el mensaje. Se arregla en `config/visitas.yml`:

```yaml
spring:
  cloud:
    stream:
      bindings:
        visitaProgramada-out-0:
          destination: visitas.programadas
      rabbit:
        bindings:
          visitaProgramada-out-0:
            producer:
              transacted: true   # espera a que RabbitMQ diga que lo tiene
```

Se ha probado borrando en RabbitMQ el destino del mensaje: con `transacted`, el evento sigue en la tabla y se envía cuando el destino vuelve. Sin él, `send` no da error, el evento se borra de la tabla y se pierde.

<div class="aviso ojo">
<p class="aviso-titulo">Arranca <code>avisos</code> antes que <code>visitas</code> la primera vez</p>

Y también después de borrar los datos con `docker compose down -v`. La cola la crea `avisos` al arrancar. Si se envía un evento antes de que exista, RabbitMQ lo acepta y lo tira, porque nadie escucha. A partir de ahí la cola se queda, y ya da igual el orden.

</div>

<div class="aviso info">
<p class="aviso-titulo">También hay bibliotecas que lo hacen</p>

[Spring Modulith](https://docs.spring.io/spring-modulith/reference/events.html) guarda los eventos en la base de datos y los publica en RabbitMQ. Aquí se hace a mano porque son pocas líneas y se ve qué pasa.

</div>

## El mismo mensaje, dos veces

Ya has visto que un evento puede enviarse dos veces. RabbitMQ también puede entregarlo dos veces, si `avisos` se cae antes de decirle que ha terminado. Hay que contar con ello, y que la segunda vez no haga nada:

```java
public void avisar(VisitaProgramadaDTO visita) {
    if (avisos.buscar(visita.visitaId()).isPresent()) {
        return;
    }
```

Que repetir algo dé el mismo resultado que hacerlo una vez se llama ser **idempotente**.

<div class="aviso info">
<p class="aviso-titulo">No es infalible</p>

Si `avisos` se cae justo entre mandar el mensaje y apuntarlo, el propietario recibirá dos.

También puede pasar con dos instancias de `visitas` y dos de `avisos`: las dos primeras envían los mismos eventos, y las otras dos los tratan a la vez. Con 300 visitas de golpe salieron 327 mensajes. Para un aviso, es mejor que ninguno. Para un cobro, no valdría.

</div>

## Lo que no hay manera de procesar

Si `avisar` lanza una excepción, Spring lo intenta otra vez, hasta tres en total: espera 1 segundo y después 2. Y si sigue fallando, el mensaje pasa a otra cola, `visitas.programadas.avisos.dlq`. Las siglas son de *dead letter queue*, la cola de los mensajes muertos.

Allí espera a que alguien lo mire. Mientras, los demás siguen saliendo. Cuando se arregla la causa, se devuelve a su cola desde la consola de RabbitMQ.

<div class="aviso ojo">
<p class="aviso-titulo">Una cola de fallidos que nadie mira no sirve</p>

Los mensajes no desaparecen, pero tampoco avisan. En el capítulo 11 verás cómo enterarte de estas cosas.

</div>

Esto es lo que se midió con todo puesto:

| Qué está parado | Programar | El aviso |
|---|---|---|
| Nada | 0,04 s | Sale en 1 a 3 s |
| `avisos` | 0,03 s | Sale al arrancarlo |
| RabbitMQ | 0,04 s | Sale unos 5 s después de arrancarlo |
| La compañía telefónica | 0,04 s | A la cola de los fallidos |

## Práctica

Vas a conectar visitas con `avisos`, que ya está hecho: sabe mandar un mensaje, pero nadie se lo pide. Necesitas Java 25, Docker, Git y `curl`.

<div class="aviso info">
<p class="aviso-titulo">El proyecto todavía no es público</p>

La práctica se hace sobre `clinica-microservicios`, que se publicará con el curso. Hasta entonces, puedes leer los pasos y la solución.

</div>

### Preparar

- [ ] En la carpeta del proyecto, guarda tu trabajo del capítulo anterior, si lo has hecho, y crea la rama de este:

  ```bash
  cd clinica-microservicios
  ```

  ```bash
  git add -A && git commit -m "Capítulo 09"
  ```

  ```bash
  git switch -c mi-cap10 cap10-inicio
  ```

  <div class="aviso ojo">
  <p class="aviso-titulo">Si algún puerto está ocupado</p>

  Ejecuta esto en **cada terminal que abras**, antes de las demás órdenes:

  ```bash
  export PUERTO_VISITAS=18080 PUERTO_LABORATORIO=18081 PUERTO_MASCOTAS=18082 PUERTO_REGISTRO=18761 PUERTO_GATEWAY=19000 PUERTO_CONFIGURACION=18888 PUERTO_IDENTIDAD=19100 PUERTO_VAULT=18200 PUERTO_POSTGRES_VISITAS=15432 PUERTO_POSTGRES_LABORATORIO=15433 PUERTO_POSTGRES_MASCOTAS=15434 PUERTO_AVISOS=18084 PUERTO_POSTGRES_AVISOS=15435 PUERTO_RABBITMQ=25671 PUERTO_RABBITMQ_CONSOLA=25672
  ```

  </div>

- [ ] Arranca las bases de datos, Vault y RabbitMQ:

  ```bash
  docker compose up -d --wait
  ```

### Recibir, en avisos

- [ ] Añade a `avisos/pom.xml` la dependencia `spring-cloud-starter-stream-rabbit`, de `org.springframework.cloud` y sin versión. Y, para los tests, `spring-cloud-stream-test-binder`, del mismo grupo y con `<scope>test</scope>`.

- [ ] Crea `EscuchaVisitas` en `infraestructura/adaptador/entrada/mensajes`, con el `Consumer`.

- [ ] En `AvisoServicio`, no mandes el mensaje si esa visita ya tiene su aviso.

- [ ] Pon la entrada, el grupo y la cola de los fallidos en `config/avisos.yml`.

### Enviar, en visitas

- [ ] Añade las mismas dos dependencias a `visitas/pom.xml`.

- [ ] Crea el evento `VisitaProgramada` en `dominio/evento` y el puerto `EventosPuerto` en `aplicacion/puerto/salida`.

- [ ] Crea la tabla, en `visitas/src/main/resources/db/migration/V5__eventos_pendientes.sql`.

- [ ] Crea `EventosPendientes` y `EnvioEventos` en `infraestructura/adaptador/salida/eventos`.

- [ ] En `VisitaServicio`, guarda la visita y publica el evento en la misma transacción.

- [ ] Pon la salida en `config/visitas.yml`, con `transacted`, y cada cuánto se envía.

- [ ] Trae los tests ya adaptados y ejecútalos:

  ```bash
  git checkout cap10-fin -- visitas/src/test avisos/src/test
  ```

  ```bash
  (cd avisos && ./mvnw test) && (cd visitas && ./mvnw test)
  ```

  No necesitan RabbitMQ: lo sustituye un bróker de prueba en memoria.

### Verlo funcionar

- [ ] Abre siete terminales y arranca un servicio en cada una, en este orden: `registro`, `configuracion`, `identidad`, `mascotas`, `avisos`, `visitas` y `gateway`. Espera a que cada uno termine de arrancar. Es la misma orden, dentro de cada carpeta:

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] Programa tres visitas y mira la terminal de `avisos`. Si sale un error 503, espera un minuto y repite:

  ```bash
  ./datos.sh
  ```

- [ ] Para `avisos` con `Ctrl+C` y ejecuta otra vez `./datos.sh`. Abre la consola de RabbitMQ, `http://localhost:15672` (25672 con los puertos alternativos), con usuario `clinica` y contraseña `clinica`. En **Queues and Streams**, la cola `visitas.programadas.avisos` tiene 3 mensajes. Arranca `avisos`: salen.

- [ ] Para RabbitMQ, programa y vuelve a arrancarlo. En la terminal de `visitas` verás que los eventos siguen guardados:

  ```bash
  docker compose stop rabbitmq
  ```

  ```bash
  ./datos.sh
  ```

  ```bash
  docker compose start rabbitmq
  ```

- [ ] Estropea los mensajes: en `config/avisos.yml`, pon `estropeado: true`. Avisa a `avisos` y programa. En unos 10 segundos, los tres mensajes están en la cola que acaba en `.dlq`:

  ```bash
  curl -X POST -H "Authorization: Bearer $(./token.sh operador operaciones)" "http://localhost:${PUERTO_AVISOS:-8084}/actuator/refresh"
  ```

  ```bash
  ./datos.sh
  ```

- [ ] Arréglalo: pon `estropeado: false` y repite el `curl`. En la consola, entra en la cola `.dlq`, despliega **Move messages**, escribe `visitas.programadas.avisos` en **Destination queue** y pulsa **Move messages**. Los avisos salen.

- [ ] Comprueba lo que has visto: con `avisos` parado se siguen programando visitas, y los avisos salen al arrancarlo; con RabbitMQ parado, también. Con los mensajes estropeados, acaban en la cola `.dlq`. Ejecuta `./mvnw verify` en las carpetas `visitas` y `avisos`: los tests tienen que pasar. Después, compara tu código con la solución.
- [ ] Para los servicios con `Ctrl+C` y borra los datos de la práctica:

  ```bash
  docker compose down -v
  ```

<details class="aviso ejemplo">
<summary>Solución</summary>

Cada clase lleva además su `package`, el de la carpeta en la que está.

En `avisos`, `EscuchaVisitas.java`:

```java
import java.util.function.Consumer;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import dev.javacadabra.avisos.aplicacion.dto.VisitaProgramadaDTO;
import dev.javacadabra.avisos.aplicacion.puerto.entrada.AvisarVisitaCasoUso;

/** Cada visita que se programa llega aquí. El nombre del método es el que usa la configuración. */
@Configuration
class EscuchaVisitas {

    @Bean
    Consumer<VisitaProgramadaDTO> visitaProgramada(AvisarVisitaCasoUso avisos) {
        return avisos::avisar;
    }
}
```

`config/avisos.yml`:

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:${PUERTO_POSTGRES_AVISOS:5435}/avisos
    username: avisos   # la contraseña está en Vault
  cloud:
    stream:
      bindings:
        visitaProgramada-in-0:
          destination: visitas.programadas
          group: avisos   # la cola se queda, y guarda lo que llegue mientras avisos no está
          consumer:
            max-attempts: 3   # lo intenta tres veces, esperando 1 y 2 segundos
      rabbit:
        bindings:
          visitaProgramada-in-0:
            consumer:
              auto-bind-dlq: true   # lo que no sale ni a la tercera, a una cola aparte

avisos:
  tarda: 1s   # lo que tarda en salir un mensaje
  estropeado: false   # con true, ningún mensaje sale
```

En `visitas`, `EventosPuerto.java`:

```java
import dev.javacadabra.clinica.visitas.dominio.evento.VisitaProgramada;

/** Cuenta a los demás servicios lo que pasa en este, sin saber quién escucha. */
public interface EventosPuerto {

    void publicar(VisitaProgramada evento);
}
```

`EventosPendientes.java`:

```java
import java.util.UUID;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

import dev.javacadabra.clinica.visitas.aplicacion.puerto.salida.EventosPuerto;
import dev.javacadabra.clinica.visitas.dominio.evento.VisitaProgramada;
import tools.jackson.databind.json.JsonMapper;

/** No lo envía: lo guarda en una tabla, en la misma transacción que la visita. Lo envía {@link EnvioEventos}. */
@Component
class EventosPendientes implements EventosPuerto {

    private final JdbcClient jdbc;
    private final JsonMapper json;

    EventosPendientes(JdbcClient jdbc, JsonMapper json) {
        this.jdbc = jdbc;
        this.json = json;
    }

    @Override
    public void publicar(VisitaProgramada evento) {
        jdbc.sql("insert into eventos_pendientes (id, salida, contenido) values (?, ?, ?)")
                .params(UUID.randomUUID(), "visitaProgramada-out-0", json.writeValueAsString(evento))
                .update();
    }
}
```

`EnvioEventos.java`:

```java
import java.util.List;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.cloud.stream.function.StreamBridge;
import org.springframework.core.NestedExceptionUtils;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** Cada segundo manda a RabbitMQ los eventos pendientes, y borra cada uno cuando ya lo tiene. */
@Component
@EnableScheduling
class EnvioEventos {

    private static final Logger log = LoggerFactory.getLogger(EnvioEventos.class);

    private final JdbcClient jdbc;
    private final StreamBridge puente;

    EnvioEventos(JdbcClient jdbc, StreamBridge puente) {
        this.jdbc = jdbc;
        this.puente = puente;
    }

    /** Sin @Transactional: con ella, el evento se borra aunque RabbitMQ lo rechace. Si se corta entre medias, se envía otra vez. */
    @Scheduled(fixedDelayString = "${visitas.eventos.cada}")
    void enviar() {
        List<Pendiente> pendientes = jdbc.sql("select id, salida, contenido from eventos_pendientes order by creado limit 100")
                .query(Pendiente.class).list();
        try {
            for (Pendiente evento : pendientes) {
                puente.send(evento.salida(), evento.contenido());
                jdbc.sql("delete from eventos_pendientes where id = ?").param(evento.id()).update();
            }
        } catch (RuntimeException e) {
            log.warn("No se pueden enviar los eventos, siguen guardados: {}",
                    NestedExceptionUtils.getMostSpecificCause(e).toString());
        }
    }

    record Pendiente(UUID id, String salida, String contenido) {
    }
}
```

`V5__eventos_pendientes.sql`:

```sql
-- lo que hay que contar a otros servicios y todavía no se ha enviado
create table eventos_pendientes (
    id        uuid primary key,
    salida    text not null,
    contenido text not null,
    creado    timestamp not null default clock_timestamp()
);
```

En `VisitaServicio`, el constructor recibe además `EventosPuerto eventos` y `TransactionTemplate transaccion` (de `org.springframework.transaction.support`), y `programar` queda así:

```java
/** La transacción, solo al guardar: preguntar a otro servicio no debe retener una conexión con la base de datos. */
@Override
public VisitaDTO programar(NuevaVisitaDTO nueva) {
    MascotaId mascotaId = new MascotaId(nueva.mascotaId());
    DatosMascotaDTO mascota = mascotas.buscar(Set.of(nueva.mascotaId())).stream().findFirst()
            .orElseThrow(() -> new NoEncontradoExcepcion("No existe la mascota " + nueva.mascotaId()));
    Visita visita = Visita.programar(mascotaId, nueva.veterinario(), nueva.fechaHora(), nueva.motivo(),
            LocalDateTime.now(reloj));
    if (visitas.estaOcupado(visita.getVeterinario(), visita.getFechaHora())) {
        throw new VisitaNoPermitidaExcepcion(visita.getVeterinario() + " ya tiene una visita a esa hora");
    }
    transaccion.executeWithoutResult(estado -> {   // las dos cosas, o ninguna
        visitas.guardar(visita);
        eventos.publicar(new VisitaProgramada(visita.getId().valor(), mascota.nombre(), mascota.propietario(),
                mascota.telefono(), visita.getVeterinario(), visita.getFechaHora()));
    });
    return mapper.aDTO(visita);
}
```

En `config/visitas.yml`, lo del capítulo dentro de `spring.cloud`, y esto al mismo nivel que `spring`:

```yaml
visitas:
  eventos:
    cada: 1s   # cada cuánto se mira si hay algo que enviar
```

Para ver todos los cambios, archivo por archivo:

```bash
git diff cap10-inicio cap10-fin
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué el aviso va con un evento, y comprobar la mascota, no?</summary>

Porque sin saber si la mascota existe no se puede programar. El aviso puede salir más tarde.

</details>

<details class="aviso pregunta">
<summary>¿Qué problema resuelve guardar el evento en la base de datos?</summary>

Que se guarde la visita y no salga el aviso, o al revés. Con una sola transacción, o están los dos o ninguno.

</details>

<details class="aviso pregunta">
<summary>¿Por qué se envía antes de borrar?</summary>

Porque si se corta en medio es mejor repetir un mensaje que perderlo.

</details>

<details class="aviso pregunta">
<summary>¿Qué tiene que hacer quien recibe, si un mensaje puede llegar dos veces?</summary>

Ser idempotente: comprobar si ya lo ha tratado y, entonces, no hacer nada.

</details>

<details class="aviso pregunta">
<summary>¿Qué pasa si se quita <code>group</code>?</summary>

Que la cola es temporal: lo que llegue con `avisos` parado se pierde.

</details>

<details class="aviso pregunta">
<summary>¿Qué es la cola de los fallidos?</summary>

Donde van los mensajes que no se han podido procesar tras varios intentos, para mirarlos y devolverlos.

</details>

## Para la chuleta

<img src="/img/cursos/microservicios/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `Consumer<Evento>` | Recibe |
| `StreamBridge.send` | Envía |
| `destination` | Por dónde pasan |
| `group` | La cola se queda |
| `auto-bind-dlq` | Cola de los fallidos |
| `eventos_pendientes` | Guardar y enviar luego |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: Spring Cloud Stream, [enviar y recibir](https://docs.spring.io/spring-cloud-stream/reference/spring-cloud-stream/producing-and-consuming-messages.html), [los grupos](https://docs.spring.io/spring-cloud-stream/reference/spring-cloud-stream/consumer-groups.html) y [los ajustes de RabbitMQ](https://docs.spring.io/spring-cloud-stream/reference/rabbit/rabbit_overview/rabbitmq-consumer-properties.html) y [qué colas crea](https://docs.spring.io/spring-cloud-stream/reference/rabbit/rabbit_overview.html).
- En inglés: Spring Modulith, [guardar los eventos](https://docs.spring.io/spring-modulith/reference/events.html), y RabbitMQ, [la cola de los fallidos](https://www.rabbitmq.com/docs/dlx).
- Probado con Java 25, Spring Boot 4.2.1, Spring Cloud 2026.0.1 y RabbitMQ 4.4.2: la versión que falla, los cuatro casos de la tabla, el efecto de `transacted` y de `@Transactional`, y dos instancias de cada servicio. Sin medir: cuántos eventos por segundo aguanta.

</details>
