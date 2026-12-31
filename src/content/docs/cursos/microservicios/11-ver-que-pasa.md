---
title: "Ver qué pasa"
description: "Métricas, trazas y logs de una petición que cruza varios servicios, con Micrometer, OpenTelemetry y Grafana."
sidebar: {"order": 11, "label": "11 · Ver qué pasa", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Seguir una petición por todos los servicios que toca.
- Saber cuál de ellos va lento o falla.
- Encontrar en los registros las líneas de esa petición.
- Medir algo propio, para enterarte antes que nadie.

</div>

## «Va lento»

En recepción dicen que algo va lento. En el monolito, mirarías un registro. Ahora una petición pasa por el gateway, visitas, Mascotas, el laboratorio y, un rato después, `avisos`. Son cinco registros, en cinco terminales, y las líneas de todo el mundo están mezcladas.

Hay tres maneras de mirar, y cada una responde a una pregunta:

| | Responde a | Ejemplo |
|---|---|---|
| **Métricas** | ¿Va mal? | 2 s de media al pedir análisis |
| **Trazas** | ¿Dónde? | De esos 2 s, 2 son del laboratorio |
| **Logs** | ¿Por qué? | «La compañía telefónica no funciona» |

Los *logs* son lo que cada servicio escribe en su registro. A las tres cosas juntas se las llama **observabilidad**.

## Un número para cada petición

Una **traza** es el recorrido de una petición. La clave es sencilla: el primero que la recibe, el gateway, le pone un número al azar, y cada servicio se lo pasa al siguiente en una cabecera, `traceparent`.

Cada parte del camino es un **tramo**, *span* en inglés, con su inicio y su final. Cada servicio manda los suyos a un sitio común, que los junta por el número:

<pre class="mermaid">flowchart LR
  G[gateway] -- &quot;traceparent&quot; --&gt; V[visitas]
  V -- &quot;traceparent&quot; --&gt; L[laboratorio]
  G -. tramos .-&gt; O[(&quot;Grafana&quot;)]
  V -. tramos .-&gt; O
  L -. tramos .-&gt; O</pre>

Esta es la petición de un análisis, resumida, con los tiempos medidos. En Grafana verás algún tramo más, porque cada llamada se apunta al salir y al llegar:

```text
gateway        POST /analiticas   2248 ms
  visitas      POST /analiticas   2242 ms
    laboratorio  POST /analiticas   2140 ms
```

Los tres tardan más de dos segundos, pero los dos primeros solo están esperando. Con las métricas de cada uno parecerían lentos los tres.

## Ponerlo

Casi todo lo hace Spring Boot. En los cinco servicios que atienden a la clínica, una dependencia:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-opentelemetry</artifactId>
</dependency>
```

**OpenTelemetry** es el formato común en el que se mandan estos datos: lo entienden casi todas las herramientas, así que cambiar de una a otra no obliga a tocar los servicios.

Y en `config/application.yml`, que reciben todos, a dónde mandarlos:

```yaml
management:
  opentelemetry:
    otlp:
      endpoint: http://localhost:${PUERTO_OBSERVABILIDAD_ENTRADA:4318}   # a quién se le mandan las métricas y las trazas
  otlp:
    metrics:
      export:
        step: 10s   # por defecto, cada minuto
  observations:
    enable:
      spring.security: false   # cinco tramos más por servicio
      tasks.scheduled: false   # una traza cada segundo, por EnvioEventos
  tracing:
    sampling:
      probability: 1.0   # todas; por defecto, una de cada diez
  endpoints:
    web:
      exposure:
        include: health, refresh
```

- **`endpoint`**: sirve a la vez para las métricas y para las trazas.
- **`observations.enable`**: apaga lo que estorba. Spring Security añade cinco tramos en cada servicio, y la tarea que envía los eventos crearía una traza nueva cada segundo.
- **`probability`**: de cuántas peticiones se guarda la traza. Para practicar, de todas. Por defecto, de una de cada diez, porque con mucho tráfico guardarlas todas cuesta dinero. Las métricas cuentan siempre todas las peticiones.

El gateway no lee la configuración del servidor, así que lleva lo mismo en su `application.yml`.

En `compose.yaml` hay un contenedor nuevo, `observabilidad`. Recibe los datos, los guarda y los enseña con **Grafana**: Prometheus para las métricas y Tempo para las trazas, todo junto.

<div class="aviso ojo">
<p class="aviso-titulo">Es una imagen para probar</p>

`grafana/otel-lgtm` no pide contraseña, y al borrar el contenedor se pierde todo. En producción, cada pieza va por separado.

</div>

<div class="aviso info">
<p class="aviso-titulo">Si Grafana se para, la clínica sigue</p>

Los datos se mandan aparte, sin que la petición espere. Con el contenedor parado, programar una visita tardó lo mismo, y solo salieron errores en el registro. Los datos de ese rato se pueden perder.

Y encendido tampoco se nota: 200 agendas seguidas tardaron 1,34 s con todo esto, y 1,32 s sin ello.

</div>

## Donde se corta la traza

La petición de programar una visita acaba en `avisos`. Pero, tal como está, la traza no llega: se corta en la tabla `eventos_pendientes`. Quien envía el evento es otra tarea, un rato después, y no sabe de qué petición viene.

La solución es la misma que entre servicios: pasar el número. Aquí, en una columna más. Al guardar el evento, se apunta:

```java
/** Lo mismo que se manda a otro servicio en la cabecera traceparent: de qué traza es esta petición. */
private String traza() {
    Map<String, String> cabeceras = new HashMap<>();
    if (trazador.currentSpan() != null) {
        propagador.inject(trazador.currentSpan().context(), cabeceras, Map::put);
    }
    return cabeceras.get("traceparent");
}
```

Y al enviarlo, se sigue desde ahí:

```java
/** Sigue la traza de la petición que lo creó: si no, empezaría otra. */
private void enviar(Pendiente evento) {
    Span tramo = propagador.extract(evento, (e, clave) -> clave.equals("traceparent") ? e.traza() : null)
            .name("enviar evento").start();
    try (Tracer.SpanInScope _ = trazador.withSpan(tramo)) {
        puente.send(evento.salida(), evento.contenido());
    } finally {
        tramo.end();
    }
}
```

`Tracer` crea los tramos, y `Propagator` lee y escribe la cabecera. Son de Micrometer, la biblioteca que usa Spring para medir. Lo demás no cambia: Spring Cloud Stream ya pasa el número por RabbitMQ.

Esto es lo que se ve con la compañía telefónica estropeada, también resumido:

```text
gateway      POST /visitas            +0 ms      26 ms
  visitas    POST /visitas            +4 ms      19 ms
    mascotas   GET /mascotas          +10 ms      6 ms
    visitas  enviar evento            +807 ms     3 ms
      avisos   visitaProgramada       +811 ms     ❌
      avisos   visitaProgramada       +1818 ms    ❌
      avisos   visitaProgramada       +3821 ms    ❌
```

Recepción tuvo su respuesta en 26 ms. El evento salió casi un segundo después, y `avisos` lo intentó tres veces, esperando 1 segundo y luego 2. Todo lo del capítulo 10, en una pantalla. Así te enteras de los que acaban en la cola de los fallidos: cada uno deja una traza con error.

## De la traza al registro

El número también sale en los registros de cada servicio, sin hacer nada. Va entre corchetes, delante de quien escribe:

```text
INFO --- [laboratorio] [...] [1655ebce462f40fffd57e7c0ecc3369d-16cb94c41f78eb66] ... : Analizando la muestra dfe8af78-...
```

La primera parte es la traza; la segunda, el tramo. Con copiar la primera en Grafana aparece el recorrido entero. Y al revés: con el número de una traza se buscan sus líneas en cualquier servicio.

<div class="aviso info">
<p class="aviso-titulo">También se pueden mandar los registros a Grafana</p>

Así se busca en todos a la vez, sin ir terminal por terminal. Spring Boot no lo trae hecho: hace falta una biblioteca más. Aquí basta con el número.

</div>

## Medir lo tuyo

Spring mide lo suyo: peticiones, conexiones, memoria, interruptores. Lo que importa en **tu** negocio lo tienes que medir tú. ¿Qué número diría que los avisos no están saliendo? Los eventos sin enviar:

```java
@Bean
MeterBinder eventosSinEnviar(JdbcClient jdbc) {
    return medidas -> Gauge.builder("visitas.eventos.pendientes",
                    () -> jdbc.sql("select count(*) from eventos_pendientes").query(Integer.class).single())
            .description("Eventos guardados y sin enviar")
            .register(medidas);
}
```

Un ***gauge*** es una medida que sube y baja, como la de un depósito. Lo normal es que esté a cero. Parando RabbitMQ y programando tres visitas, subió a 3, y volvió a cero al arrancarlo.

<div class="aviso ojo">
<p class="aviso-titulo">Nada de identificadores en las métricas</p>

Cada etiqueta distinta crea una serie nueva que hay que guardar. Con el servicio o la ruta son unas pocas. Con el número de cada visita serían miles. Eso va en las trazas.

</div>

## Práctica

Vas a seguir una petición por toda la clínica y a averiguar, mirando solo Grafana, qué va lento y qué falla. Necesitas Java 25, Docker, Git y `curl`.

<div class="aviso info">
<p class="aviso-titulo">El proyecto todavía no es público</p>

La práctica se hace sobre `clinica-microservicios`, que se publicará con el curso. Hasta entonces, puedes leer los pasos y la solución. La imagen nueva ocupa casi 3 GB, y usa algo más de 1 GB de memoria.

</div>

### Preparar

- [ ] En la carpeta del proyecto, guarda tu trabajo del capítulo anterior, si lo has hecho, y crea la rama de este:

  ```bash
  cd clinica-microservicios
  ```

  ```bash
  git add -A && git commit -m "Capítulo 10"
  ```

  ```bash
  git switch -c mi-cap11 cap11-inicio
  ```

  <div class="aviso ojo">
  <p class="aviso-titulo">Si algún puerto está ocupado</p>

  Ejecuta esto en **cada terminal que abras**, antes de las demás órdenes:

  ```bash
  export PUERTO_VISITAS=18080 PUERTO_LABORATORIO=18081 PUERTO_MASCOTAS=18082 PUERTO_REGISTRO=18761 PUERTO_GATEWAY=19000 PUERTO_CONFIGURACION=18888 PUERTO_IDENTIDAD=19100 PUERTO_VAULT=18200 PUERTO_POSTGRES_VISITAS=15432 PUERTO_POSTGRES_LABORATORIO=15433 PUERTO_POSTGRES_MASCOTAS=15434 PUERTO_AVISOS=18084 PUERTO_POSTGRES_AVISOS=15435 PUERTO_RABBITMQ=25671 PUERTO_RABBITMQ_CONSOLA=25672 PUERTO_OBSERVABILIDAD=13000 PUERTO_OBSERVABILIDAD_ENTRADA=14318
  ```

  </div>

- [ ] Arranca los contenedores. La primera vez tarda, por la descarga:

  ```bash
  docker compose up -d --wait
  ```

### Métricas y trazas

- [ ] Añade `spring-boot-starter-opentelemetry` al `pom.xml` de `gateway`, `visitas`, `mascotas`, `laboratorio` y `avisos`.

- [ ] Pon en `config/application.yml` el bloque `management` del capítulo. `endpoints` ya estaba: déjalo como está.

- [ ] Copia lo mismo en `gateway/src/main/resources/application.yml`, sin `endpoints` ni `tasks.scheduled`.

- [ ] Trae la configuración de los tests, para que no manden sus métricas:

  ```bash
  git checkout cap11-fin -- visitas/src/test mascotas/src/test laboratorio/src/test avisos/src/test
  ```

- [ ] Abre ocho terminales y arranca un servicio en cada una, en este orden: `registro`, `configuracion`, `identidad`, `mascotas`, `laboratorio`, `avisos`, `visitas` y `gateway`. Espera a que cada uno termine de arrancar. Es la misma orden, dentro de cada carpeta:

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] En otra terminal, programa unas visitas. Si sale un error 503, espera un minuto y repite:

  ```bash
  ./datos.sh
  ```

- [ ] Pide unos análisis, espera 15 segundos y repite la orden. Prometheus calcula la media con lo que crece entre dos envíos, y con una sola vez no saldría nada:

  ```bash
  TOKEN=$(./token.sh recepcion clinica) ./carga.sh 5
  ```

- [ ] Abre Grafana, `http://localhost:3000` (13000 con los puertos alternativos). En el menú de la izquierda, **Explore**. Arriba, elige **Prometheus** en la lista y, a la derecha de la consulta, **Code**. Pega esto y pulsa el botón azul. Es la media, en milisegundos, de cada ruta en cada servicio. ¿Cuáles van lentas?

  ```text
  sum by (service_name, uri) (rate(http_server_requests_milliseconds_sum[5m]))
    / sum by (service_name, uri) (rate(http_server_requests_milliseconds_count[5m]))
  ```

- [ ] Ahora, quién tiene la culpa. Cambia **Prometheus** por **Tempo**, elige **TraceQL**, pega esto y pulsa el botón azul. Entra en una traza de `/analiticas` pulsando su **Trace ID**:

  ```text
  { resource.service.name = "laboratorio" }
  ```

- [ ] Copia el número de la traza y búscalo en la terminal de `laboratorio`.

### Hasta el aviso

- [ ] Busca en Tempo una petición que empiece en el gateway y acabe en `avisos`. No hay ninguna:

  ```text
  { resource.service.name = "gateway" } >> { resource.service.name = "avisos" && name =~ "visitaProgramada.*" }
  ```

- [ ] Crea `V6__traza_de_los_eventos.sql` junto a las otras migraciones de `visitas`, con la columna `traza`. Guárdala en `EventosPendientes` y síguela en `EnvioEventos`.

- [ ] Crea `MedidaEventos` en la misma carpeta, con el *gauge*.

- [ ] Reinicia `visitas`, ejecuta `./datos.sh`, espera medio minuto y repite la búsqueda. Ahora sí.

### Averigua qué falla

- [ ] Estropea los mensajes: en `config/avisos.yml`, pon `estropeado: true`. Avisa a `avisos` y programa:

  ```bash
  curl -X POST -H "Authorization: Bearer $(./token.sh operador operaciones)" "http://localhost:${PUERTO_AVISOS:-8084}/actuator/refresh"
  ```

  ```bash
  ./datos.sh
  ```

- [ ] Encuéntralo en Tempo. Abre una de las tres más recientes y mira los intentos: dentro de cada uno está el error. Las anteriores, si hay, son los 503 del arranque:

  ```text
  { status = error }
  ```

- [ ] Vuelve a poner `estropeado: false` y repite el `curl`.

- [ ] Para RabbitMQ y programa más visitas:

  ```bash
  docker compose stop rabbitmq
  ```

  ```bash
  ./datos.sh
  ```

- [ ] Espera medio minuto y mira en Prometheus tu medida. Se busca con guiones bajos en vez de puntos, y tiene que valer 3:

  ```text
  visitas_eventos_pendientes
  ```

- [ ] Arranca RabbitMQ. En medio minuto vuelve a cero:

  ```bash
  docker compose start rabbitmq
  ```

- [ ] Comprueba lo que has visto en Grafana: una traza va del gateway al laboratorio, y la de programar una visita llega hasta `avisos`. Con RabbitMQ parado, `visitas_eventos_pendientes` sube, y vuelve a cero al arrancarlo. Ejecuta `./mvnw verify` en la carpeta `visitas`: los tests tienen que pasar. Después, compara tu código con la solución.
- [ ] Para los servicios con `Ctrl+C` y borra los datos de la práctica:

  ```bash
  docker compose down -v
  ```

<details class="aviso ejemplo">
<summary>Solución</summary>

Cada clase lleva además su `package`, el de la carpeta en la que está.

`V6__traza_de_los_eventos.sql`:

```sql
-- de qué petición sale cada evento, para seguirle la pista
alter table eventos_pendientes add column traza text;
```

`EventosPendientes.java`:

```java
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

import dev.javacadabra.clinica.visitas.aplicacion.puerto.salida.EventosPuerto;
import dev.javacadabra.clinica.visitas.dominio.evento.VisitaProgramada;
import io.micrometer.tracing.Tracer;
import io.micrometer.tracing.propagation.Propagator;
import tools.jackson.databind.json.JsonMapper;

/** No lo envía: lo guarda en una tabla, en la misma transacción que la visita. Lo envía {@link EnvioEventos}. */
@Component
class EventosPendientes implements EventosPuerto {

    private final JdbcClient jdbc;
    private final JsonMapper json;
    private final Tracer trazador;
    private final Propagator propagador;

    EventosPendientes(JdbcClient jdbc, JsonMapper json, Tracer trazador, Propagator propagador) {
        this.jdbc = jdbc;
        this.json = json;
        this.trazador = trazador;
        this.propagador = propagador;
    }

    @Override
    public void publicar(VisitaProgramada evento) {
        jdbc.sql("insert into eventos_pendientes (id, salida, contenido, traza) values (?, ?, ?, ?)")
                .params(UUID.randomUUID(), "visitaProgramada-out-0", json.writeValueAsString(evento), traza())
                .update();
    }

    /** Lo mismo que se manda a otro servicio en la cabecera traceparent: de qué traza es esta petición. */
    private String traza() {
        Map<String, String> cabeceras = new HashMap<>();
        if (trazador.currentSpan() != null) {
            propagador.inject(trazador.currentSpan().context(), cabeceras, Map::put);
        }
        return cabeceras.get("traceparent");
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

import io.micrometer.tracing.Span;
import io.micrometer.tracing.Tracer;
import io.micrometer.tracing.propagation.Propagator;

/** Cada segundo manda a RabbitMQ los eventos pendientes, y borra cada uno cuando ya lo tiene. */
@Component
@EnableScheduling
class EnvioEventos {

    private static final Logger log = LoggerFactory.getLogger(EnvioEventos.class);

    private final JdbcClient jdbc;
    private final StreamBridge puente;
    private final Tracer trazador;
    private final Propagator propagador;

    EnvioEventos(JdbcClient jdbc, StreamBridge puente, Tracer trazador, Propagator propagador) {
        this.jdbc = jdbc;
        this.puente = puente;
        this.trazador = trazador;
        this.propagador = propagador;
    }

    /** Sin @Transactional: con ella, el evento se borra aunque RabbitMQ lo rechace. Si se corta entre medias, se envía otra vez. */
    @Scheduled(fixedDelayString = "${visitas.eventos.cada}")
    void enviar() {
        List<Pendiente> pendientes = jdbc.sql("select id, salida, contenido, traza from eventos_pendientes order by creado limit 100")
                .query(Pendiente.class).list();
        try {
            for (Pendiente evento : pendientes) {
                enviar(evento);
                jdbc.sql("delete from eventos_pendientes where id = ?").param(evento.id()).update();
            }
        } catch (RuntimeException e) {
            log.warn("No se pueden enviar los eventos, siguen guardados: {}",
                    NestedExceptionUtils.getMostSpecificCause(e).toString());
        }
    }

    /** Sigue la traza de la petición que lo creó: si no, empezaría otra. */
    private void enviar(Pendiente evento) {
        Span tramo = propagador.extract(evento, (e, clave) -> clave.equals("traceparent") ? e.traza() : null)
                .name("enviar evento").start();
        try (Tracer.SpanInScope _ = trazador.withSpan(tramo)) {
            puente.send(evento.salida(), evento.contenido());
        } finally {
            tramo.end();
        }
    }

    record Pendiente(UUID id, String salida, String contenido, String traza) {
    }
}
```

`MedidaEventos.java`:

```java
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.simple.JdbcClient;

import io.micrometer.core.instrument.Gauge;
import io.micrometer.core.instrument.binder.MeterBinder;

/** Cuántos eventos están sin enviar. Lo normal es que sean cero: si sube, algo va mal. */
@Configuration
class MedidaEventos {

    @Bean
    MeterBinder eventosSinEnviar(JdbcClient jdbc) {
        return medidas -> Gauge.builder("visitas.eventos.pendientes",
                        () -> jdbc.sql("select count(*) from eventos_pendientes").query(Integer.class).single())
                .description("Eventos guardados y sin enviar")
                .register(medidas);
    }
}
```

En `gateway/src/main/resources/application.yml`, al final:

```yaml
management:
  opentelemetry:
    otlp:
      endpoint: http://localhost:${PUERTO_OBSERVABILIDAD_ENTRADA:4318}   # a quién se le mandan las métricas y las trazas
  otlp:
    metrics:
      export:
        step: 10s   # por defecto, cada minuto
  observations:
    enable:
      spring.security: false   # cinco tramos más en cada traza
  tracing:
    sampling:
      probability: 1.0   # todas; por defecto, una de cada diez
```

Para ver todos los cambios, archivo por archivo:

```bash
git diff cap11-inicio cap11-fin
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué pregunta responde cada cosa: métricas, trazas y logs?</summary>

Si algo va mal, dónde, y por qué.

</details>

<details class="aviso pregunta">
<summary>¿Cómo sabe Tempo que dos tramos de servicios distintos son de la misma petición?</summary>

Porque llevan el mismo número, que pasa de uno a otro en la cabecera `traceparent`.

</details>

<details class="aviso pregunta">
<summary>El gateway, visitas y el laboratorio tardan 2 segundos. ¿Quién es el lento?</summary>

El último de la traza, si no llama a nadie más. Los otros están esperándolo.

</details>

<details class="aviso pregunta">
<summary>¿Por qué se cortaba la traza en los eventos?</summary>

Porque los envía otra tarea, un rato después. Hay que guardar el número con el evento.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se guardan todas las trazas en producción?</summary>

Por lo que cuesta guardarlas. Con unas pocas basta para ver dónde se va el tiempo.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se pone el identificador de la visita como etiqueta de una métrica?</summary>

Porque cada valor distinto crea una serie nueva, y serían miles.

</details>

## Para la chuleta

<img src="/img/cursos/microservicios/comunes/11-chuleta.svg" alt="Lo que añade el capítulo 11 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `traceparent` | El número de la traza |
| `sampling.probability` | Cuántas se guardan |
| `observations.enable` | Apaga lo que estorba |
| `Gauge` | Medida que sube y baja |
| `{ status = error }` | Trazas con fallos |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: Spring Boot, [observabilidad](https://docs.spring.io/spring-boot/reference/actuator/observability.html) y [trazas](https://docs.spring.io/spring-boot/reference/actuator/tracing.html).
- En inglés: Grafana, [la imagen con todo](https://github.com/grafana/docker-otel-lgtm), y Micrometer, [los *gauges*](https://docs.micrometer.io/micrometer/reference/concepts/gauges.html).
- Probado con Java 25, Spring Boot 4.2.1, Spring Cloud 2026.0.1 y Grafana 13.4: las trazas, las métricas, los dos fallos, Grafana parado y lo que cuesta tenerlo encendido. Sin medir: ese coste con muchas peticiones a la vez.

</details>
