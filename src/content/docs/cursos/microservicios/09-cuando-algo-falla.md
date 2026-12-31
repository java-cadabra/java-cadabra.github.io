---
title: "Cuando algo falla"
description: "Plazos, reintentos e interruptores para que la caída de un servicio no arrastre a los demás, con Spring Framework y Resilience4j."
sidebar: {"order": 9, "label": "09 · Cuando algo falla", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Distinguir un tropiezo de una caída, y qué hacer en cada caso.
- Reintentar solo cuando ayuda.
- Dejar de llamar a un servicio que no contesta, con un interruptor.
- Decidir qué se puede responder cuando faltan datos.

</div>

## Tres maneras de fallar

En el capítulo 08, la agenda empezó a depender de Mascotas. Y un servicio que se llama por la red puede fallar de varias maneras:

| Qué le pasa | Qué le ocurre a la agenda |
|---|---|
| Una de sus dos instancias se cae de golpe | Un 503 cada dos peticiones, más de un minuto |
| Está colgado: ni contesta ni se cae | Un 503 cada vez, tras esperar 2 s |
| No hay ninguna instancia | Un 503 al momento |

Si la instancia se para bien, con `Ctrl+C`, avisa al registro y dura menos: unos 30 segundos.

La segunda es la peor. Mientras se espera, la petición sigue ocupando sitio, y si llegan muchas, el servicio sano se queda también sin poder atender. Así se cae un sistema entero por un solo servicio.

Cada caso se trata con una pieza distinta:

- **Plazo**: no esperar para siempre. Ya lo tienes desde el capítulo 03: 2 segundos para Mascotas.
- **Reintento**: probar otra vez, por si era un tropiezo.
- **Interruptor**: dejar de llamar un rato, si no lo era.
- **Respuesta de repuesto**: qué se contesta mientras tanto.

## Reintentar, con cuidado

Si una instancia se cae, el registro tarda en enterarse, y la mitad de las peticiones van a una dirección donde no hay nadie. Basta repetirlas: la siguiente va a la otra.

Spring lo trae desde la versión 7, sin añadir nada:

```java
RetryTemplate reintento = new RetryTemplate(RetryPolicy.builder()
        .includes(IOException.class)
        .excludes(HttpTimeoutException.class)
        .maxRetries(2)
        .delay(Duration.ofMillis(100))
        .jitter(Duration.ofMillis(50))
        .build());
```

- **`includes`**: solo se repite si la conexión falla. Un «no existe» no va a cambiar por preguntar otra vez.
- **`excludes`**: si se ha agotado el plazo, no. Sería esperar otros 2 segundos por lo mismo.
- **`jitter`**: varía un poco la espera. Si cien peticiones fallan a la vez, así no vuelven todas en el mismo instante.

Con estos dos reintentos y una instancia recién caída, salieron con nombres las 100 agendas que se pidieron. Antes fallaba una de cada dos. Las que tropiezan tardan una décima más.

<div class="aviso ojo">
<p class="aviso-titulo">No todo se puede repetir</p>

Consultar una mascota dos veces no cambia nada. Pedir un análisis dos veces puede hacer **dos análisis**: quizá el primero llegó y lo que se perdió fue la respuesta. Reintenta solo lo que dé igual repetir. Por eso, la llamada al laboratorio no lleva reintento.

</div>

<div class="aviso info">
<p class="aviso-titulo">También hay una anotación</p>

`@Retryable` hace lo mismo sobre un método. Aquí se usa `RetryTemplate` porque hace falta que el reintento quede **dentro** del interruptor, y así se ve en el código.

</div>

## El interruptor

Con Mascotas colgado, repetir no sirve. Lo que hace falta es dejar de llamar, como el interruptor de la luz de casa que salta cuando algo va mal. En inglés, *circuit breaker*.

<pre class="mermaid">stateDiagram-v2
  direction LR
  state &quot;Cerrado: llama&quot; as C
  state &quot;Abierto: no llama&quot; as A
  state &quot;Medio abierto: prueba&quot; as M
  [*] --&gt; C
  C --&gt; A: falla la mitad
  A --&gt; M: pasan 10 s
  M --&gt; C: van bien
  M --&gt; A: falla otra vez</pre>

*Los nombres despistan: como en la electricidad, cerrado es que pasa la corriente.*

Con la dependencia `spring-cloud-starter-circuitbreaker-resilience4j`, se pide a una fábrica y se envuelve la llamada:

```java
CircuitBreaker interruptor = interruptores.create("mascotas");

interruptor.run(
        () -> reintento.invoke(() -> pedir(ids)),
        fallo -> {
            throw new MascotasNoDisponibleExcepcion(fallo);
        });
```

Lo primero es la llamada. Lo segundo, qué se hace si falla o si el interruptor está abierto.

El reintento va dentro a propósito: el interruptor solo ve el resultado final. Al revés, con una de las dos instancias caída contaría la mitad de fallos y se abriría, aunque la otra esté bien.

Cuándo salta se dice en la configuración:

```yaml
resilience4j:
  circuitbreaker:
    instances:
      mascotas:
        sliding-window-size: 10          # mira las 10 últimas llamadas
        minimum-number-of-calls: 5       # y no decide con menos de 5
        failure-rate-threshold: 50       # se abre si falla la mitad
        wait-duration-in-open-state: 10s # cuánto está sin llamar
        permitted-number-of-calls-in-half-open-state: 2   # las de prueba
        ignore-exceptions:   # un 4xx no cuenta para abrirlo
          - org.springframework.web.client.HttpClientErrorException
```

Con Mascotas colgado, pidiendo la agenda sin parar, esto es lo que se midió:

| Momento | Tiempo de cada agenda |
|---|---|
| Las primeras, hasta que se abre | 2 s |
| Con el interruptor abierto | Menos de 0,1 s |
| Cada 10 s, las de prueba | 2 s |
| Al volver Mascotas | Los nombres salen en unos 10 s |

Y todo solo, sin reiniciar nada.

## Qué responder mientras tanto

¿Se puede ver la agenda sin los nombres? Sí: la hora y el veterinario ya sirven para trabajar. ¿Se puede programar una visita sin saber si la mascota existe? No.

Por eso el interruptor no se inventa nada: lanza la excepción, y **cada caso de uso decide**. La agenda la captura:

```java
/** Los datos de cada mascota. Si su servicio no responde, la agenda sale igual, sin los nombres. */
private Map<UUID, DatosMascotaDTO> datosDe(Set<UUID> ids) {
    try {
        Map<UUID, DatosMascotaDTO> encontradas = mascotas.buscar(ids).stream()   // todas de una vez
                .collect(Collectors.toMap(DatosMascotaDTO::id, Function.identity()));
        return ids.stream().collect(Collectors.toMap(Function.identity(),
                id -> encontradas.getOrDefault(id, sinDatos(id, "(no encontrada)"))));
    } catch (MascotasNoDisponibleExcepcion e) {
        return ids.stream().collect(Collectors.toMap(Function.identity(), id -> sinDatos(id, "(sin datos ahora)")));
    }
}
```

Programar no la captura, y responde un 503.

<div class="aviso ojo">
<p class="aviso-titulo">Que se note que falta algo</p>

La agenda dice «(sin datos ahora)», no deja el hueco en blanco ni pone «(no encontrada)». Una respuesta de repuesto que parece normal es peor que un error: alguien tomará decisiones con ella.

</div>

## Tres sorpresas al ponerlo

Al preparar este capítulo, la agenda salía siempre sin nombres, con Mascotas funcionando bien. En la agenda no se veía ningún error: **el interruptor lo escondía**. Solo asomaba al programar una visita: `servletRequest cannot be null`. Todo se arregla en la configuración:

```yaml
spring:
  cloud:
    circuitbreaker:
      resilience4j:
        disable-time-limiter: true
        disable-thread-pool: true
      http-services:
        enabled: false
```

1. **Llama desde otro hilo.** Lo hace para poder cortar la espera. Pero al pedir el token, Spring Security busca la petición en curso, y en ese otro hilo no está. Se apaga con `disable-thread-pool`.
2. **Ese otro hilo tiene un plazo de 1 segundo**, aparte de los tuyos: cortaría un análisis, que tarda 2. Sin el otro hilo no se aplica, pero se apaga también, para que quede claro que los plazos son los del cliente.
3. **Se pone también solo.** Al añadir la dependencia, Spring Cloud envuelve todos los clientes HTTP, también el del laboratorio, que no lo ha pedido. Con `http-services` apagado, solo hay el interruptor que has puesto tú.

Para que no te pase, escribe en el registro cada fallo y cada cambio de estado. Es la clase `AvisoInterruptores` de la solución:

```text
Interruptor mascotas: State transition from CLOSED to OPEN
```

## Práctica

Vas a estropear Mascotas de tres maneras, y a conseguir que la agenda siga saliendo. Necesitas Java 25, Docker, Git y `curl`.

<div class="aviso info">
<p class="aviso-titulo">El proyecto todavía no es público</p>

La práctica se hace sobre `clinica-microservicios`, que se publicará con el curso. Hasta entonces, puedes leer los pasos y la solución.

</div>

### Cómo falla hoy

- [ ] En la carpeta del proyecto, guarda tu trabajo del capítulo anterior, si lo has hecho, y crea la rama de este:

  ```bash
  cd clinica-microservicios
  ```

  ```bash
  git add -A && git commit -m "Capítulo 08"
  ```

  ```bash
  git switch -c mi-cap09 cap09-inicio
  ```

  <div class="aviso ojo">
  <p class="aviso-titulo">Si algún puerto está ocupado</p>

  Ejecuta esto en **cada terminal que abras**, antes de las demás órdenes:

  ```bash
  export PUERTO_VISITAS=18080 PUERTO_LABORATORIO=18081 PUERTO_MASCOTAS=18082 PUERTO_REGISTRO=18761 PUERTO_GATEWAY=19000 PUERTO_CONFIGURACION=18888 PUERTO_IDENTIDAD=19100 PUERTO_VAULT=18200 PUERTO_POSTGRES_VISITAS=15432 PUERTO_POSTGRES_LABORATORIO=15433 PUERTO_POSTGRES_MASCOTAS=15434
  ```

  </div>

- [ ] Arranca las bases de datos y Vault:

  ```bash
  docker compose up -d --wait
  ```

- [ ] Abre seis terminales y arranca un servicio en cada una, en este orden: `registro`, `configuracion`, `identidad`, `mascotas`, `visitas` y `gateway`. El laboratorio no hace falta. Espera a que cada uno termine de arrancar. Es la misma orden, dentro de cada carpeta:

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] En otra terminal, mete los datos. Si sale un error 503, espera un minuto y repite:

  ```bash
  ./datos.sh
  ```

- [ ] Deja esto en marcha. Pide la agenda sin parar y enseña el código, lo que tarda y la primera mascota:

  ```bash
  ./agenda.sh
  ```

- [ ] Cuelga Mascotas: con su base de datos en pausa, recibe peticiones y no contesta. Mira qué hace la agenda:

  ```bash
  docker compose pause postgres-mascotas
  ```

- [ ] Devuélvela a su estado, y para `agenda.sh` con `Ctrl+C`:

  ```bash
  docker compose unpause postgres-mascotas
  ```

### Que aguante

- [ ] Añade a `visitas` la dependencia `spring-cloud-starter-circuitbreaker-resilience4j`, de `org.springframework.cloud` y sin versión.

- [ ] En `MascotasHttp`, pon el reintento y el interruptor. Quita el `catch`: ahora la excepción la lanza el interruptor.

- [ ] En `VisitaServicio`, haz que la agenda salga sin los nombres si Mascotas no está. El `datosDe` del capítulo 08 se sustituye por el nuevo. Programar una visita se queda como estaba.

- [ ] Pon los ajustes en `config/visitas.yml`: los del interruptor y los tres de «Tres sorpresas al ponerlo».

- [ ] Crea `AvisoInterruptores` en `infraestructura/adaptador/salida`, para ver cuándo salta y por qué.

- [ ] Trae los tests ya adaptados:

  ```bash
  git checkout cap09-fin -- visitas/src/test
  ```

- [ ] Reinicia `visitas` y repite lo de antes: `agenda.sh`, pausa y vuelta. Mira a la vez la terminal de `visitas`.

- [ ] Ahora, dos instancias. En una terminal nueva, dentro de la carpeta `mascotas`, arranca otra y espera un minuto:

  ```bash
  ./mvnw spring-boot:run -Dspring-boot.run.arguments=--server.port=18083
  ```

- [ ] Con `agenda.sh` en marcha, para esa segunda instancia con `Ctrl+C`. Los nombres tienen que seguir saliendo.

- [ ] Para también la primera. La agenda sigue saliendo, sin nombres.

- [ ] Comprueba lo que has visto: con la base de datos de Mascotas en pausa, la agenda sale sin nombres, tarda 2 segundos las primeras veces y responde al momento después; al quitar la pausa, los nombres vuelven solos. Con dos instancias, parar una no se nota. Ejecuta `./mvnw verify` en la carpeta `visitas`: los tests tienen que pasar. Después, compara tu código con la solución.
- [ ] Para los servicios con `Ctrl+C` y borra las bases de datos de la práctica:

  ```bash
  docker compose down -v
  ```

<details class="aviso ejemplo">
<summary>Solución</summary>

`MascotasHttp.java`:

```java
import java.io.IOException;
import java.net.http.HttpTimeoutException;
import java.time.Duration;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import org.springframework.cloud.client.circuitbreaker.CircuitBreaker;
import org.springframework.cloud.client.circuitbreaker.CircuitBreakerFactory;
import org.springframework.core.retry.RetryPolicy;
import org.springframework.core.retry.RetryTemplate;
import org.springframework.stereotype.Component;
import org.springframework.web.service.registry.ImportHttpServices;

import dev.javacadabra.clinica.visitas.aplicacion.dto.DatosMascotaDTO;
import dev.javacadabra.clinica.visitas.aplicacion.puerto.salida.MascotasPuerto;
import dev.javacadabra.clinica.visitas.dominio.excepcion.MascotasNoDisponibleExcepcion;

/** Las mascotas, que están en otro servicio. Un tropiezo se reintenta; si falla de verdad, se deja de llamar un rato. */
@Component
@ImportHttpServices(group = "mascotas", types = MascotasCliente.class)
class MascotasHttp implements MascotasPuerto {

    /** Hasta dos veces más, y solo si no hubo respuesta. Si se ha agotado el plazo, no: sería esperar otra vez lo mismo. */
    private final RetryTemplate reintento = new RetryTemplate(RetryPolicy.builder()
            .includes(IOException.class)
            .excludes(HttpTimeoutException.class)
            .maxRetries(2)
            .delay(Duration.ofMillis(100))
            .jitter(Duration.ofMillis(50))
            .build());

    private final MascotasCliente cliente;
    private final CircuitBreaker interruptor;

    MascotasHttp(MascotasCliente cliente, CircuitBreakerFactory<?, ?> interruptores) {
        this.cliente = cliente;
        this.interruptor = interruptores.create("mascotas");   // sus ajustes, en config/visitas.yml
    }

    @Override
    public List<DatosMascotaDTO> buscar(Set<UUID> ids) {
        return interruptor.run(
                () -> reintento.invoke(() -> pedir(ids)),
                fallo -> {
                    throw new MascotasNoDisponibleExcepcion(fallo);
                });
    }

    private List<DatosMascotaDTO> pedir(Set<UUID> ids) {
        return cliente.consultarVarias(ids).stream()
                .map(m -> new DatosMascotaDTO(m.id(), m.nombre(), m.nombrePropietario(), m.telefono()))
                .toList();
    }
}
```

En `VisitaServicio`, la agenda usa `datosDe`, que está en el capítulo, y este otro método:

```java
@Override
public List<CitaDTO> agenda(LocalDate dia) {
    List<Visita> delDia = visitas.programadasEl(dia);
    if (delDia.isEmpty()) {
        return List.of();
    }
    Set<UUID> ids = delDia.stream().map(visita -> visita.getMascotaId().valor()).collect(Collectors.toSet());
    Map<UUID, DatosMascotaDTO> datos = datosDe(ids);
    return delDia.stream()
            .map(visita -> mapper.aCita(visita, datos.get(visita.getMascotaId().valor())))
            .toList();
}

private static DatosMascotaDTO sinDatos(UUID id, String motivo) {
    return new DatosMascotaDTO(id, motivo, null, null);
}
```

`AvisoInterruptores.java`, en `infraestructura/adaptador/salida`:

```java
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.annotation.Configuration;

import io.github.resilience4j.circuitbreaker.CircuitBreaker;
import io.github.resilience4j.circuitbreaker.CircuitBreakerRegistry;

/** Escribe en el registro cuándo se abre y se cierra cada interruptor, y los fallos: sin esto, no se ven. */
@Configuration
class AvisoInterruptores {

    private static final Logger LOG = LoggerFactory.getLogger(AvisoInterruptores.class);

    AvisoInterruptores(CircuitBreakerRegistry interruptores) {
        interruptores.getEventPublisher().onEntryAdded(nuevo -> avisar(nuevo.getAddedEntry()));
        interruptores.getAllCircuitBreakers().forEach(AvisoInterruptores::avisar);
    }

    private static void avisar(CircuitBreaker interruptor) {
        interruptor.getEventPublisher().onStateTransition(cambio ->
                LOG.warn("Interruptor {}: {}", cambio.getCircuitBreakerName(), cambio.getStateTransition()));
        interruptor.getEventPublisher().onError(error ->
                LOG.warn("Interruptor {}: falla la llamada: {}", error.getCircuitBreakerName(), error.getThrowable().toString()));
        interruptor.getEventPublisher().onIgnoredError(error ->
                LOG.warn("Interruptor {}: falla, pero no cuenta: {}", error.getCircuitBreakerName(), error.getThrowable().toString()));
    }
}
```

`config/visitas.yml`:

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:${PUERTO_POSTGRES_VISITAS:5432}/visitas
    username: visitas   # la contraseña está en Vault
  security:
    oauth2:
      client:
        registration:
          mascotas:   # con qué nombre se presenta a cada uno. Los secretos están en Vault
            provider: identidad
            client-id: visitas
            authorization-grant-type: client_credentials
            scope: clinica
          laboratorio:
            provider: identidad
            client-id: visitas
            authorization-grant-type: client_credentials
            scope: laboratorio
        provider:
          identidad:
            token-uri: http://localhost:${PUERTO_IDENTIDAD:9100}/oauth2/token
  cloud:
    circuitbreaker:
      resilience4j:
        disable-time-limiter: true   # ya hay plazos en cada cliente
        disable-thread-pool: true    # en el mismo hilo: al pedir el token hace falta la petición en curso
      http-services:
        enabled: false   # sin otro interruptor en cada cliente: lo pone MascotasHttp
    loadbalancer:
      cache:
        enabled: false   # Eureka ya guarda su propia copia de la lista
  http:
    clients:
      imperative:
        factory: jdk   # Eureka trae otro, que solo abre 5 conexiones por instancia
    serviceclient:
      mascotas:
        connect-timeout: 1s
        read-timeout: 2s
      laboratorio:
        connect-timeout: 1s
        read-timeout: 5s   # un análisis tarda 2 s

resilience4j:
  circuitbreaker:
    instances:
      mascotas:
        sliding-window-size: 10          # mira las 10 últimas llamadas
        minimum-number-of-calls: 5       # y no decide con menos de 5
        failure-rate-threshold: 50       # se abre si falla la mitad
        wait-duration-in-open-state: 10s # cuánto está sin llamar
        permitted-number-of-calls-in-half-open-state: 2   # las de prueba
        ignore-exceptions:   # un 4xx no cuenta para abrirlo
          - org.springframework.web.client.HttpClientErrorException
```

Para ver todos los cambios, archivo por archivo:

```bash
git diff cap09-inicio cap09-fin
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué es peor un servicio colgado que uno caído?</summary>

Porque quien lo llama se queda esperando, y va acumulando peticiones a medias hasta que tampoco puede atender.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se reintenta cuando se agota el plazo?</summary>

Porque se tardaría el doble o el triple para acabar igual. Para eso está el interruptor.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se reintenta un análisis?</summary>

Porque el laboratorio pudo recibir la primera petición, y se harían dos.

</details>

<details class="aviso pregunta">
<summary>El interruptor está abierto. ¿Qué pasa con la siguiente llamada?</summary>

No se hace. Se va directamente al plan de repuesto, y por eso responde al momento.

</details>

<details class="aviso pregunta">
<summary>¿Cómo se entera de que el servicio ha vuelto?</summary>

Pasados 10 segundos, deja pasar dos llamadas de prueba. Si van bien, se cierra.

</details>

<details class="aviso pregunta">
<summary>¿Por qué el reintento va dentro del interruptor?</summary>

Para que el interruptor cuente el resultado final, y no cada intento.

</details>

<details class="aviso pregunta">
<summary>¿Quién decide qué se responde cuando faltan datos?</summary>

Cada caso de uso. La agenda puede salir sin nombres; programar una visita, no.

</details>

## Para la chuleta

<img src="/img/cursos/microservicios/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `read-timeout` | No esperar para siempre |
| `RetryTemplate` | Repite un tropiezo |
| `interruptor.run(a, b)` | Llama, o plan B |
| `CLOSED` | Llama |
| `OPEN` | No llama |
| `HALF_OPEN` | Prueba con unas pocas |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: Spring Cloud, [los ajustes del interruptor](https://docs.spring.io/spring-cloud-circuitbreaker/reference/spring-cloud-circuitbreaker-resilience4j/circuit-breaker-properties-configuration.html) y [en los clientes HTTP](https://docs.spring.io/spring-cloud-commons/reference/spring-cloud-circuitbreaker.html).
- En inglés: Spring Framework, [reintentos](https://docs.spring.io/spring-framework/reference/core/resilience.html), y Resilience4j, [los estados del interruptor](https://resilience4j.readme.io/docs/circuitbreaker).
- Probado con Java 25, Spring Boot 4.2.1, Spring Cloud 2026.0.1 y Resilience4j 2.4.0: las tres maneras de fallar, los tiempos y la vuelta. Que llame desde otro hilo y que envuelva todos los clientes se ha visto al ejecutarlo: la documentación no lo explica. Sin medir: cuántas peticiones a la vez aguanta `visitas` con Mascotas colgado.

</details>
