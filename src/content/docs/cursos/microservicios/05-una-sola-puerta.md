---
title: "Una sola puerta"
description: "Un gateway sobre Spring MVC delante de la clínica y el laboratorio: rutas, filtros, un límite de peticiones con Bucket4j, plazos y qué responde cuando no hay nadie detrás."
sidebar: {"order": 5, "label": "05 · Una sola puerta", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Poner un gateway delante de los servicios y escribir sus rutas.
- Abrir solo lo que debe verse desde fuera.
- Limitar cuántas peticiones puede hacer cada cliente.
- Que el gateway no se atasque ni espere para siempre.

</div>

## Dos direcciones y un nombre repetido

Dentro, los servicios ya se encuentran solos. Fuera, no: la aplicación de recepción llama al 8080. Y ahora otras clínicas quieren mandar sus muestras al laboratorio, que está en el 8081.

Quien está fuera no puede preguntar a Eureka, y no conviene que sepa cómo has repartido el trabajo. En el capítulo 08 saldrán Mascotas y Visitas de la clínica: si cada programa tiene apuntada una dirección, habrá que cambiarlos todos.

Además hay un choque. La clínica y el laboratorio tienen los dos un `/analiticas`, y no son lo mismo: el primero recibe una visita, y el segundo, una muestra.

Un **gateway**, o puerta de enlace, es un servicio que recibe todas las peticiones de fuera y manda cada una a donde toca:

<pre class="mermaid">flowchart TB
  A[&quot;Recepción&quot;] --&gt; G[&quot;Gateway&lt;br&gt;:9000&quot;]
  B[&quot;Otras clínicas&quot;] --&gt; G
  G -- &quot;/mascotas, /visitas,&lt;br&gt;/analiticas&quot; --&gt; C[&quot;Clínica&quot;]
  G -- &quot;/laboratorio/analiticas&quot; --&gt; L[&quot;Laboratorio&quot;]
  C -- &quot;un análisis&quot; --&gt; L</pre>

*Fuera solo se conoce una dirección. Entre ellos, los servicios se siguen llamando directamente.*

## La primera ruta

El gateway está en la carpeta `gateway`, con la dependencia `spring-cloud-starter-gateway-server-webmvc`. También es cliente de Eureka, para saber dónde están los demás. Una **ruta** dice qué peticiones coge y a dónde las manda:

```yaml
spring:
  cloud:
    gateway:
      server:
        webmvc:
          routes:
            - id: clinica
              uri: lb://clinica
              predicates:
                - Path=/mascotas/**,/visitas/**,/analiticas/**
```

Tiene tres partes:

- **`id`**: un nombre, para reconocerla.
- **`uri`**: el destino. Con `lb://` se busca en el registro, como en el capítulo 04, y se reparte si hay varias instancias.
- **`predicates`**: las condiciones. Aquí, la ruta de la petición. También pueden ser el método, una cabecera o la fecha.

La clínica no cambia nada: recibe la petición igual que antes. Lo que no encaja en ninguna ruta recibe un 404 del propio gateway.

<div class="aviso info">
<p class="aviso-titulo">Hay dos gateways de Spring</p>

Este va sobre Spring MVC, lo mismo que usan los demás servicios del curso. El otro, el más antiguo, va sobre WebFlux y se programa de forma reactiva. Mucho de lo que encuentres por internet es del segundo: si ves `GatewayFilter` o `Mono`, no sirve aquí.

</div>

## La segunda, en Java

Las otras clínicas llamarán a `/laboratorio/analiticas`, así que el nombre ya no choca. Pero el laboratorio no conoce esa dirección, solo `/analiticas`. Hay que quitarle el primer trozo por el camino.

De eso se encargan los **filtros**: cambian la petición antes de mandarla, o la respuesta antes de devolverla. Esta ruta va en Java porque lleva un límite que no se puede escribir entero en YAML:

```java
@Configuration
class RutaLaboratorio {

    @Bean
    RouterFunction<ServerResponse> laboratorio() {
        return route("laboratorio")
                .route(path("/laboratorio/analiticas/**"), http())
                .before(stripPrefix(1))
                .filter(lb("laboratorio"))
                .filter(rateLimit(c -> c
                        .setCapacity(10)
                        .setPeriod(Duration.ofMinutes(1))
                        .setKeyResolver(peticion ->
                                peticion.servletRequest()
                                        .getRemoteAddr())))
                .build();
    }
}
```

`stripPrefix(1)` quita el primer trozo, y `lb` hace lo mismo que `lb://` en el YAML. El orden importa: `lb` va después de lo que cambia la dirección.

<div class="aviso ojo">
<p class="aviso-titulo">No abras más de lo que quieres enseñar</p>

Lo primero que apetece escribir es `/laboratorio/**`. En las pruebas, eso dejaba ver desde fuera `/laboratorio/actuator/health`, que es información interna. Una ruta abre todo lo que encaja en ella: **escribe solo lo que quieras publicar**.

El gateway también tiene su `/actuator/health`, y se ve desde fuera. Para practicar vale. En producción se pone en otro puerto, con `management.server.port`, y ese puerto no se abre al exterior.

</div>

## Que nadie se lo lleve todo

El laboratorio tarda dos segundos por muestra. Si otra clínica manda mil de golpe, las tuyas esperan. `rateLimit` lo evita con **Bucket4j**, una biblioteca que usa un cubo de fichas:

- Cada cliente tiene un cubo, aquí con 10 fichas.
- Cada petición gasta una. Sin fichas, recibe un **429**, «demasiadas peticiones», y el laboratorio ni se entera.
- El cubo se rellena poco a poco: 10 por minuto, una cada seis segundos.

En cada respuesta de esta ruta, la cabecera `X-RateLimit-Remaining` dice cuántas quedan.

`setKeyResolver` decide de quién es el cubo. Aquí se usa la dirección IP, porque todavía no hay otra forma de saber quién llama. No es muy justo: una clínica entera sale a internet con la misma. En el capítulo 07 cada una tendrá su identidad, y se usará esa.

<div class="aviso info">
<p class="aviso-titulo">¿Y dónde están los cubos?</p>

En la memoria del gateway, con Caffeine: es la clase `CubosEnMemoria`, que ya viene hecha. Con dos gateways, cada uno llevaría su cuenta y el límite sería el doble. Para compartirla, Bucket4j puede guardar los cubos en Redis, y solo cambian esa clase y una dependencia.

</div>

## Que la puerta no se atasque

Por el gateway pasa todo. Si él se para, da igual que lo de detrás funcione. Tres cosas lo evitan.

### Esperar sin ocupar un hilo

El gateway casi no trabaja: espera a que otros respondan. Con los hilos de siempre, cada espera ocupa uno, y Tomcat tiene doscientos. Es lo que pasaba en el capítulo 03, con una diferencia: aquí se atascan **todos** los servicios a la vez.

Los **hilos virtuales** de Java lo resuelven: una espera deja de ocupar un hilo del sistema. Medido con 300 análisis de otras clínicas en marcha:

| Gateway | Ficha de una mascota | El último análisis |
|---|---:|---:|
| Como viene, con Eureka | 21 s | 60 s |
| Con el cliente de Java | 1 a 2 s | 4 a 5 s |
| Con el cliente de Java e hilos virtuales | 0,01 a 0,2 s | 2 a 3 s |

*Sin el límite de peticiones y con dos laboratorios. La ficha es de la clínica, que no tiene nada que ver con esos análisis.*

La primera fila es la sorpresa del capítulo 04: el cliente HTTP que llega con Eureka abre cinco conexiones por instancia. En un gateway se nota mucho más. Son dos ajustes:

```yaml
spring:
  http:
    clients:
      connect-timeout: 1s
      read-timeout: 10s
      imperative:
        factory: jdk
  threads:
    virtual:
      enabled: true
```

<div class="aviso info">
<p class="aviso-titulo">¿Por qué no ponerlos también en la clínica?</p>

Se puede, y le vendría bien. Pero ella tiene además un número limitado de conexiones a la base de datos, y los hilos virtuales no lo aumentan. Lo suyo se arregla dejando de esperar, en el capítulo 10.

</div>

### Los plazos, de dentro afuera

Sin plazos, con la clínica colgada, el gateway seguía esperando a los 40 segundos, cuando se cortó la prueba. Con los de arriba, se rinde a los 10.

No valen números sueltos. La clínica espera al laboratorio hasta 5 segundos. Si el gateway esperase 3, se rendiría antes que ella y quien llama no vería su mensaje, «El laboratorio no responde». **Cada uno tiene que esperar más que quien tiene detrás.**

### Responder algo que se entienda

Si un servicio contesta con un error, el gateway lo pasa tal cual. Pero cuando no hay respuesta, el error es del gateway, y sin hacer nada es un 500. Se traduce como en la clínica:

```java
@RestControllerAdvice
class ManejadorErrores {

    @ExceptionHandler
    ProblemDetail sinInstancias(HttpServerErrorException e) {
        return respuesta(HttpStatus.SERVICE_UNAVAILABLE);
    }

    @ExceptionHandler
    ProblemDetail noResponde(ResourceAccessException e) {
        return respuesta(e.getCause() instanceof HttpTimeoutException
                ? HttpStatus.GATEWAY_TIMEOUT
                : HttpStatus.SERVICE_UNAVAILABLE);
    }
```

| Qué pasa detrás | Qué responde el gateway |
|---|---|
| Da un error | El mismo error |
| No hay ninguna instancia | 503 |
| No acepta la conexión | 503 |
| No contesta a tiempo | 504 |

El **504** es la versión del 503 para un intermediario: «he preguntado y no me han contestado».

## Lo que un gateway no hace

- **No protege si hay otra entrada.** Los puertos 8080 y 8081 siguen abiertos, y quien los conozca se salta el límite. En producción, la red solo deja pasar al gateway.
- **No es sitio para reglas de negocio.** Si empieza a saber de vacunas, cada cambio de la clínica obligará a cambiar también la puerta.
- **No sale gratis.** Cada petición tarda unos milisegundos más (entre 1 y 6 en las pruebas), y hay otro servicio que mantener en marcha. Si se cae, no entra nadie: en producción se ponen al menos dos.

## Práctica

Vas a poner la puerta, a pasar por ella y a intentar abusar del laboratorio. Necesitas Java 25, Docker, Git y `curl`.

<div class="aviso info">
<p class="aviso-titulo">El proyecto todavía no es público</p>

La práctica se hace sobre `clinica-microservicios`, que se publicará con el curso. Hasta entonces, puedes leer los pasos y la solución.

</div>

- [ ] En la carpeta del proyecto, guarda tu trabajo del capítulo anterior, si lo has hecho, y crea la rama de este:

  ```bash
  cd clinica-microservicios
  ```

  ```bash
  git add -A && git commit -m "Capítulo 04"
  ```

  ```bash
  git switch -c mi-cap05 cap05-inicio
  ```

  <div class="aviso ojo">
  <p class="aviso-titulo">Si algún puerto está ocupado</p>

  Ahora son seis. Ejecuta esto en **cada terminal que abras**, antes de las demás órdenes:

  ```bash
  export PUERTO_CLINICA=18080 PUERTO_LABORATORIO=18081 PUERTO_REGISTRO=18761 PUERTO_GATEWAY=19000 PUERTO_POSTGRES=15432 PUERTO_POSTGRES_LABORATORIO=15433
  ```

  </div>

- [ ] Arranca las bases de datos:

  ```bash
  docker compose up -d --wait
  ```

- [ ] Abre tres terminales y arranca un servicio en cada una, en este orden: `registro`, `laboratorio` y `clinica`. Es la misma orden, dentro de cada carpeta:

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] Termina el gateway, en la carpeta `gateway`. Trae las dependencias, su sitio en Eureka y `CubosEnMemoria`. Te falta:
  1. En `application.yml`, la ruta de la clínica, los plazos, el cliente de Java y los hilos virtuales. Desactiva también la caché del balanceador, como en el capítulo 04. Todo va dentro del bloque `spring` que ya hay.
  2. La clase `RutaLaboratorio`, junto a `GatewayApplication`. Los `import` están en la solución: casi todos son `static`, y el editor no siempre los encuentra.
  3. La clase `ManejadorErrores`.

- [ ] Arráncalo en otra terminal, dentro de `gateway`, con la misma orden.

- [ ] Vuelve a la terminal de las bases de datos y lanza la carga contra el gateway en vez de contra la clínica. Si se corta con un error 503, el gateway aún no tiene la lista: repítelo en medio minuto. Al final, la mascota tiene que responder enseguida aunque haya 30 análisis en marcha:

  ```bash
  PUERTO_CLINICA=${PUERTO_GATEWAY:-9000} ./carga.sh
  ```

- [ ] Manda una muestra como si fueras otra clínica. Mira la cabecera `X-RateLimit-Remaining`:

  ```bash
  curl -i "http://localhost:${PUERTO_GATEWAY:-9000}/laboratorio/analiticas" -H 'Content-Type: application/json' -d '{"referencia":"11111111-1111-1111-1111-111111111111"}'
  ```

- [ ] Ahora abusa: quince consultas seguidas. Las primeras dan 404, porque ese análisis no existe, y las últimas, 429. Si acabas de mandar la muestra, serán unos nueve 404 y seis 429:

  ```bash
  for i in $(seq 15); do curl -s -o /dev/null -w '%{http_code} ' "http://localhost:${PUERTO_GATEWAY:-9000}/laboratorio/analiticas/11111111-1111-1111-1111-111111111111"; done; echo
  ```

- [ ] Comprueba que lo interno no se ve. Tiene que dar 404:

  ```bash
  curl -i "http://localhost:${PUERTO_GATEWAY:-9000}/laboratorio/actuator/health"
  ```

- [ ] Para la clínica con `Ctrl+C` y pide la agenda. El gateway responde un 503 con su mensaje:

  ```bash
  curl -i "http://localhost:${PUERTO_GATEWAY:-9000}/visitas?dia=2099-01-15"
  ```

- [ ] Comprueba lo que has visto: `./carga.sh` funciona a través del gateway, `/laboratorio/analiticas` llega al laboratorio, `/laboratorio/actuator/health` da un 404 y, al pasarte del límite, recibes un 429. Con la clínica parada, el gateway tiene que responder un 503 con su mensaje, no un 500. Después, compara tu código con la solución.
- [ ] Para los servicios con `Ctrl+C` y borra las bases de datos de la práctica:

  ```bash
  docker compose down -v
  ```

<details class="aviso ejemplo">
<summary>Solución</summary>

El bloque `spring` del `application.yml`, entero:

```yaml
spring:
  application:
    name: gateway
  cloud:
    gateway:
      server:
        webmvc:
          routes:
            - id: clinica
              uri: lb://clinica
              predicates:
                - Path=/mascotas/**,/visitas/**,/analiticas/**
    loadbalancer:
      cache:
        enabled: false
  http:
    clients:
      connect-timeout: 1s
      read-timeout: 10s
      imperative:
        factory: jdk
  threads:
    virtual:
      enabled: true
```

Los `import` de `RutaLaboratorio`:

```java
import static org.springframework.cloud.gateway.server.mvc.filter.BeforeFilterFunctions.stripPrefix;
import static org.springframework.cloud.gateway.server.mvc.filter.Bucket4jFilterFunctions.rateLimit;
import static org.springframework.cloud.gateway.server.mvc.filter.LoadBalancerFilterFunctions.lb;
import static org.springframework.cloud.gateway.server.mvc.handler.GatewayRouterFunctions.route;
import static org.springframework.cloud.gateway.server.mvc.handler.HandlerFunctions.http;
import static org.springframework.web.servlet.function.RequestPredicates.path;

import java.time.Duration;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.function.RouterFunction;
import org.springframework.web.servlet.function.ServerResponse;
```

Lo que falta de `ManejadorErrores`. `HttpTimeoutException` es la de `java.net.http`; `HttpServerErrorException` y `ResourceAccessException`, las de `org.springframework.web.client`:

```java
    private static ProblemDetail respuesta(HttpStatus estado) {
        return ProblemDetail.forStatusAndDetail(estado,
                "El servicio no responde: inténtalo más tarde");
    }
}
```

Para ver todos los cambios, archivo por archivo:

```bash
git diff cap05-inicio cap05-fin
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Para qué sirve un gateway si los servicios ya se encuentran con Eureka?</summary>

Para los de fuera. Les da una sola dirección y esconde cómo está repartido el trabajo. Entre ellos, los servicios se siguen llamando directamente.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre un predicado y un filtro?</summary>

El predicado decide si la ruta coge la petición. El filtro la cambia, o la frena, por el camino.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace stripPrefix(1) con /laboratorio/analiticas/7?</summary>

Quita el primer trozo: al laboratorio le llega `/analiticas/7`.

</details>

<details class="aviso pregunta">
<summary>Un cliente gasta sus 10 fichas de golpe. ¿Cuánto espera para la siguiente?</summary>

Seis segundos. El cubo se rellena poco a poco, no de golpe al acabar el minuto.

</details>

<details class="aviso pregunta">
<summary>¿Por qué son tan importantes los hilos virtuales en un gateway?</summary>

Porque casi todo su trabajo es esperar. Sin ellos, un servicio lento ocupa todos los hilos, y dejan de responder también los que van bien.

</details>

<details class="aviso pregunta">
<summary>La clínica espera 5 segundos al laboratorio. ¿Cuánto tiene que esperar el gateway a la clínica?</summary>

Más de 5. Si espera menos, se rinde antes que ella, y nadie recibe la respuesta que ya tenía preparada.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo da un 503 y cuándo un 504?</summary>

El 503, si no hay a quién mandar la petición. El 504, si la ha mandado y no le contestan a tiempo.

</details>

## Para la chuleta

<img src="/img/cursos/microservicios/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `uri: lb://clinica` | A dónde va |
| `Path=/visitas/**` | Qué peticiones coge |
| `stripPrefix(1)` | Quita el primer trozo |
| `rateLimit(…)` | Límite por cliente |
| `429` | Demasiadas peticiones |
| `504` | No contesta a tiempo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [Spring Cloud Gateway sobre Spring MVC](https://docs.spring.io/spring-cloud-gateway/reference/spring-cloud-gateway-server-webmvc.html), con las rutas, los predicados y los filtros.
- En inglés: [el límite de peticiones](https://docs.spring.io/spring-cloud-gateway/reference/spring-cloud-gateway-server-webmvc/filters/ratelimiter.html) y [el balanceador](https://docs.spring.io/spring-cloud-gateway/reference/spring-cloud-gateway-server-webmvc/filters/loadbalancer.html).
- En inglés: [Bucket4j](https://bucket4j.com/), con el cubo de fichas y dónde guardarlo.
- Medido o probado con Java 25, Spring Boot 4.2.1, Spring Cloud 2026.0.1 y Bucket4j 8.22: las rutas, el límite, los hilos, los plazos y las respuestas de error. Sin probar: los cubos en Redis.

</details>
