---
title: "El primer servicio fuera"
description: "Sacar Laboratorio del monolito poco a poco, darle su propia base de datos, llamarlo por HTTP desde la clínica con un cliente de Spring y decidir qué pasa cuando no responde."
sidebar: {"order": 3, "label": "03 · El primer servicio fuera", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Sacar una parte de un monolito sin parar el resto.
- Llamar a otro servicio con un cliente HTTP de Spring, sin escribir las peticiones a mano.
- Poner plazos a esas llamadas y decidir qué pasa cuando no hay respuesta.
- Qué se gana y qué se paga con el primer servicio, con números.

</div>

## Un cable en lugar de un método

Laboratorio ya no conoce a nadie, y en las visitas solo una clase sabe que existe. Sacarlo parece un trámite: copiar una carpeta y cambiar esa clase.

El código es, en efecto, casi un trámite. Lo nuevo está en medio. Una llamada a un método llega siempre y responde o lanza una excepción. Una petición por la red, además, puede no llegar, llegar y que nadie conteste, o contestar cuando ya no la esperas. Buena parte de este capítulo trata de eso.

## Sin parar la clínica

Sustituir de golpe un sistema que funciona sale mal a menudo. La alternativa es ir moviendo partes, con lo antiguo y lo nuevo en marcha a la vez. Martin Fowler lo llama **higuera estranguladora** (*strangler fig*), por una planta que crece alrededor de un árbol hasta que se sostiene sola.

<img src="/img/cursos/microservicios/03-el-primer-servicio-fuera/migracion-gradual.svg" alt="Los cuatro pasos para sacar el laboratorio, de estar todo dentro a borrar lo antiguo" width="690" height="125" loading="lazy" />

*En cada paso, la clínica funciona. Y hasta el último, se puede volver atrás.*

La clínica sigue atendiendo `/analiticas`, igual que siempre. Quien la usa no se entera de que detrás ha cambiado algo.

## El servicio nuevo

En la carpeta `laboratorio` del proyecto hay otra aplicación de Spring Boot, con su `pom.xml` y su puerto, el 8081. Las clases del dominio, la aplicación y la persistencia son las mismas que ordenaste en el capítulo 02, con otro nombre de paquete. Hay tres cosas nuevas:

- **Un controlador.** Antes lo llamaban desde Java; ahora, por HTTP.
- **Comprueba lo que recibe.** Dentro del monolito solo lo llamaban las visitas. Ahora puede llamarlo cualquiera, y una muestra sin referencia se rechaza con un 400.
- **Su propia base de datos.** En `compose.yaml` hay un segundo PostgreSQL, con su usuario y su contraseña. La clínica no los tiene, así que no puede consultar sus tablas aunque quiera, y el laboratorio puede cambiarlas sin romper a nadie.

<pre class="mermaid">flowchart TB
  U[&quot;Recepción&quot;] -- &quot;POST /analiticas&lt;br&gt;{visitaId}&quot; --&gt; C[&quot;Clínica&lt;br&gt;:8080&quot;]
  C -- &quot;POST /analiticas&lt;br&gt;{referencia}&quot; --&gt; L[&quot;Laboratorio&lt;br&gt;:8081&quot;]
  C --&gt; DC[(&quot;clinica&quot;)]
  L --&gt; DL[(&quot;laboratorio&quot;)]</pre>

*Dos aplicaciones, dos bases de datos y una petición entre ellas.*

<div class="aviso info">
<p class="aviso-titulo">¿Y no se repite código?</p>

Sí: `NoEncontradoExcepcion` está en los dos proyectos. Podría ir en una biblioteca común, pero entonces cambiarla obligaría a actualizar los dos servicios. Entre servicios, repetir unas líneas suele salir más barato que compartirlas.

</div>

## La clínica llama al laboratorio

Spring puede escribir el cliente por ti. Tú describes la API del otro servicio con una interfaz:

```java
@HttpExchange("/analiticas")
interface LaboratorioCliente {

    @PostExchange
    Analitica analizar(@RequestBody Muestra muestra);

    @GetExchange("/{id}")
    Analitica consultar(@PathVariable UUID id);

    record Muestra(UUID referencia) {
    }

    record Analitica(UUID id, UUID referencia, String resultado) {
    }
}
```

Se parece a un controlador, pero al revés: `@PostExchange` no atiende un `POST`, lo envía. Se activa con `@ImportHttpServices`. Los clientes se organizan en **grupos** que comparten dirección y plazos, normalmente uno por servicio. Este se llama `laboratorio`, y ese nombre lo enlaza con la configuración:

```java
@Component
@ImportHttpServices(group = "laboratorio",
        types = LaboratorioCliente.class)
class LaboratorioHttp implements LaboratorioPuerto {
```

```yaml
spring:
  http:
    serviceclient:
      laboratorio:
        base-url: http://localhost:${PUERTO_LABORATORIO:8081}
        connect-timeout: 1s
        read-timeout: 5s   # un análisis tarda 2 s
```

Hace falta la dependencia `spring-boot-starter-restclient`. La dirección va en la configuración, y no en el código, porque en cada entorno es distinta. En el capítulo 04 ni siquiera estará aquí.

<div class="aviso info">
<p class="aviso-titulo">Otras formas de hacerlo</p>

Por debajo trabaja `RestClient`, que también se puede usar directamente. En proyectos anteriores verás OpenFeign, con interfaces parecidas (`@FeignClient`): sus autores lo consideran terminado y recomiendan pasar a estos clientes de Spring.

</div>

### Una copia de la API, no una biblioteca

Los records `Muestra` y `Analitica` son de la clínica, no del laboratorio. Cada servicio tiene los suyos, y lo único que comparten es el JSON.

Así pueden cambiar por separado, con un límite. Si el laboratorio añade un campo, la clínica lo ignora y sigue funcionando. Si le cambia el nombre a `resultado`, la clínica recibe un `null` sin ningún error de compilación que avise. **La API de un servicio es una promesa a quienes lo usan**: se le añaden cosas, pero no se le quitan sin acordarlo antes.

## Cuando no responde

Estas son las tres formas de fallar, medidas en la clínica al pedir un análisis:

| Qué le pasa al laboratorio | Qué ve la clínica | Tarda en saberlo |
|---|---|---:|
| Rechaza la petición (404) | Una respuesta con el motivo | milésimas |
| Está parado | Nadie escucha en ese puerto | 0,005 s |
| Está colgado: acepta la petición y no contesta | Nada | 5 s, el plazo |

La tercera es la peligrosa. Sin los plazos de la configuración, a los **70 segundos la petición seguía esperando**, con un hilo de Tomcat ocupado. Con doscientas así, la clínica entera deja de responder por culpa de un servicio que no es el suyo.

Hay dos plazos: `connect-timeout`, para establecer la conexión, y `read-timeout`, para recibir la respuesta. El segundo tiene que ser mayor que lo que tarda el otro en un día normal: con 1 segundo, aquí fallarían todos los análisis. **Ninguna llamada por la red va sin plazo.**

### Traducir los fallos

El adaptador era la única clase que sabía del laboratorio. Pero la red trae un fallo que antes no existía, y las visitas necesitan una excepción nueva y una respuesta para ella. El adaptador convierte los fallos previsibles en algo que se entienda, sin que el resto tenga que saber de peticiones:

```java
@Override
public AnaliticaVisitaDTO consultar(UUID analiticaId) {
    try {
        return llamar(() -> cliente.consultar(analiticaId));
    } catch (HttpClientErrorException.NotFound e) {
        throw new NoEncontradoExcepcion(
                "No existe la analítica " + analiticaId);
    }
}
```

`llamar` es un método privado de la misma clase: hace la petición, pasa la respuesta a `AnaliticaVisitaDTO` y convierte en una excepción propia los fallos de conexión, los plazos vencidos y los errores 5xx. El resultado:

- Un **404** del laboratorio es un 404 de la clínica: esa analítica no existe.
- Si está **parado o colgado**, o da un error 5xx, la clínica responde **503**, «servicio no disponible», con un texto que se puede enseñar: «El laboratorio no responde: inténtalo más tarde». Sin esa traducción daría un 500, que parece un error de la clínica.
- **Cualquier otro 4xx** se deja pasar y acaba en un 500, a propósito: si el laboratorio rechaza lo que le manda la clínica, el error está en la clínica.

<div class="aviso ojo">
<p class="aviso-titulo">Dejar de esperar no detiene el trabajo</p>

Cuando vence el plazo, la clínica se rinde, pero el laboratorio no se entera. En las pruebas, al recuperarse terminó el análisis y lo guardó, aunque la clínica ya había respondido con un 503. Si alguien lo pide otra vez, habrá dos. Reintentar tiene sus reglas, y se ven en el capítulo 09.

</div>

## Los datos que ya había

Los resultados antiguos están en la base de datos de la clínica. Si no se llevan, consultarlos dará 404. Como la tabla tiene las mismas columnas en los dos sitios, basta con copiarla: `pg_dump` saca las filas de una y `psql` las mete en la otra. Lo harás en la práctica, con la clínica parada un momento.

En un sistema que no puede parar es más delicado: hay que copiar mientras se sigue escribiendo y comprobar que no falta nada. No lo dejes para el final.

La tabla antigua se queda donde está, aunque ya nadie la use. Permite volver atrás, pero no gratis: los análisis hechos desde el cambio solo están en el laboratorio, y habría que copiarlos de vuelta. Se borra en un despliegue posterior, cuando esté claro que no hará falta.

## Qué se ha ganado y qué ha costado

| | Dentro del monolito | En su servicio |
|---|---:|---:|
| Ficha de una mascota, con 100 análisis a la vez | 0,006 s | 0,005 s |
| La misma, con 200 | 1,4 s | 1,4 s |
| Consultar un resultado | 0,002 s | 0,004 s |
| Memoria | 600 MB | 1.150 MB, entre los dos |
| Si el laboratorio se cae | se cae todo | la ficha y la agenda siguen |

*Medido en un portátil, con cada aplicación arrancada con `java -jar` y la memoria mirada después de la carga. En tu equipo saldrán otros números.*

La segunda fila sorprende: con 200 análisis, separar **no ha mejorado nada**. Ya lo avisaba el capítulo 01. La clínica sigue esperando cada respuesta con un hilo ocupado, esté el laboratorio donde esté. Eso se arregla dejando de esperar, y llegará en los capítulos 09 y 10.

Lo que sí se ha ganado es que cada uno va por su lado. El laboratorio se puede parar, actualizar y volver a arrancar con la clínica atendiendo, y puede tener más máquina sin dársela también a la agenda. A cambio, consultar un resultado cuesta el doble, hay casi el doble de memoria ocupada y ha aparecido una forma nueva de fallar.

## Práctica

Vas a conectar la clínica con el servicio Laboratorio y después a tirarlo para ver qué pasa. Necesitas Java 25, Docker, Git y `curl`.

<div class="aviso info">
<p class="aviso-titulo">El proyecto todavía no es público</p>

La práctica se hace sobre `clinica-microservicios`, que se publicará con el curso. Hasta entonces, puedes leer los pasos y la solución.

</div>

- [ ] En la carpeta del proyecto, guarda tu trabajo del capítulo anterior, si lo has hecho, y crea la rama de este:

  ```bash
  cd clinica-microservicios
  ```

  ```bash
  git add -A && git commit -m "Capítulo 02"
  ```

  ```bash
  git switch -c mi-cap03 cap03-inicio
  ```

  <div class="aviso ojo">
  <p class="aviso-titulo">Si algún puerto está ocupado</p>

  Ahora son cuatro. Ejecuta esto en **cada terminal que abras**, antes de las demás órdenes:

  ```bash
  export PUERTO_CLINICA=18080 PUERTO_LABORATORIO=18081 PUERTO_POSTGRES=15432 PUERTO_POSTGRES_LABORATORIO=15433
  ```

  </div>

- [ ] Arranca las dos bases de datos:

  ```bash
  docker compose up -d --wait
  ```

- [ ] En una **segunda terminal**, arranca el laboratorio. Está listo cuando sale `Started LaboratorioApplication`:

  ```bash
  cd clinica-microservicios/laboratorio
  ```

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] En una **tercera**, arranca la clínica:

  ```bash
  cd clinica-microservicios/clinica
  ```

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] Vuelve a la primera terminal y pide un análisis directamente al laboratorio. No sabe nada de visitas, así que vale cualquier referencia:

  ```bash
  curl -i "http://localhost:${PUERTO_LABORATORIO:-8081}/analiticas" -H 'Content-Type: application/json' -d '{"referencia":"11111111-1111-1111-1111-111111111111"}'
  ```

- [ ] Lanza la carga contra la clínica y mira en qué terminal salen las líneas «Analizando la muestra…». Salen en la de la clínica: el servicio nuevo está al lado, pero todavía nadie lo usa.

  ```bash
  ./carga.sh
  ```

- [ ] Para la clínica con `Ctrl+C` y conéctala con el servicio:
  1. Añade al `pom.xml` de la clínica la dependencia `spring-boot-starter-restclient`, del grupo `org.springframework.boot`.
  2. En su `application.yml`, pon la dirección y los plazos que has visto arriba, dentro del bloque `spring` que ya hay. Quita `clinica.laboratorio.tarda`, que ya no es cosa suya.
  3. Junto a `LaboratorioLocal`, crea `LaboratorioCliente` y `LaboratorioHttp`. Borra después `LaboratorioLocal` y la carpeta `clinica/src/main/java/dev/javacadabra/clinica/laboratorio` entera.
  4. Si el laboratorio no responde, la clínica tiene que dar un 503. Crea una excepción y trátala en `ManejadorErroresVisitas`.
  5. En `FronterasTests`, quita los dos tests sobre el código del laboratorio y la constante `LABORATORIO`: vigilaban una carpeta que ya no existe. En `mascotas_no_conoce_a_nadie`, que también la usa, deja solo `VISITAS`. Si se te olvida, la clínica no arranca, porque `spring-boot:run` también compila los tests.

- [ ] Copia los resultados antiguos a la base de datos del laboratorio. Tiene que responder `COPY` y el número de filas:

  ```bash
  docker compose exec -T postgres pg_dump -U clinica -d clinica --data-only --table analiticas | docker compose exec -T postgres-laboratorio psql -U laboratorio -d laboratorio
  ```

- [ ] Arranca otra vez la clínica y repite `./carga.sh`. Ahora los análisis salen en la terminal del laboratorio.
- [ ] Para el laboratorio con `Ctrl+C`, deja la clínica en marcha y pide un solo análisis:

  ```bash
  ./carga.sh 1
  ```

  El análisis falla con un `503`. La ficha de la mascota, en cambio, sigue respondiendo `200`. Vuelve a arrancar el laboratorio: la clínica lo encuentra sin reiniciarla.

- [ ] Comprueba lo que has visto: `./carga.sh` funciona, los análisis salen en la terminal del laboratorio y, con el laboratorio parado, la clínica responde un 503 al pedir un análisis y sigue enseñando las mascotas. Ejecuta también `./mvnw verify` en las dos carpetas: los tests tienen que pasar. Después, compara tu código con la solución.
- [ ] Para los dos servicios con `Ctrl+C` y borra las bases de datos de la práctica:

  ```bash
  docker compose down -v
  ```

<details class="aviso ejemplo">
<summary>Solución</summary>

El adaptador, `LaboratorioHttp`, sin los `import`:

```java
@Component
@ImportHttpServices(group = "laboratorio",
        types = LaboratorioCliente.class)
class LaboratorioHttp implements LaboratorioPuerto {

    private final LaboratorioCliente cliente;

    LaboratorioHttp(LaboratorioCliente cliente) {
        this.cliente = cliente;
    }

    @Override
    public AnaliticaVisitaDTO analizar(UUID visitaId) {
        return llamar(() -> cliente.analizar(new Muestra(visitaId)));
    }

    @Override
    public AnaliticaVisitaDTO consultar(UUID analiticaId) {
        try {
            return llamar(() -> cliente.consultar(analiticaId));
        } catch (HttpClientErrorException.NotFound e) {
            throw new NoEncontradoExcepcion(
                    "No existe la analítica " + analiticaId);
        }
    }

    private static AnaliticaVisitaDTO llamar(
            Supplier<Analitica> peticion) {
        try {
            Analitica analitica = peticion.get();
            return new AnaliticaVisitaDTO(analitica.id(),
                    analitica.referencia(), analitica.resultado());
        } catch (HttpClientErrorException e) {
            throw e;   // un 4xx: el laboratorio está bien
        } catch (RestClientException e) {
            throw new LaboratorioNoDisponibleExcepcion(e);
        }
    }
}
```

El orden de los `catch` importa: un 404 es también una `RestClientException`, y sin el primero acabaría en un 503.

La respuesta, en `ManejadorErroresVisitas`:

```java
@ExceptionHandler
ProblemDetail laboratorioNoDisponible(
        LaboratorioNoDisponibleExcepcion e) {
    return ProblemDetail.forStatusAndDetail(
            HttpStatus.SERVICE_UNAVAILABLE, e.getMessage());
}
```

Para ver todos los cambios, archivo por archivo:

```bash
git diff cap03-inicio cap03-fin
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué es la higuera estranguladora?</summary>

Una forma de sustituir un sistema poco a poco: lo nuevo crece al lado, se le van pasando partes y lo antiguo se borra al final. En cada paso, el sistema funciona.

</details>

<details class="aviso pregunta">
<summary>¿Por qué Laboratorio tiene su propia base de datos?</summary>

Si compartiera la de la clínica, cambiar una tabla podría romper a la otra, y no se podrían desplegar por separado.

</details>

<details class="aviso pregunta">
<summary>¿Por qué la clínica tiene su propia copia de los records del laboratorio?</summary>

Para no depender de su código. Solo comparten el JSON, así que cada uno puede cambiar y desplegarse sin el otro, mientras la API cumpla lo prometido.

</details>

<details class="aviso pregunta">
<summary>¿Qué es peor, un servicio parado o uno colgado?</summary>

El colgado. El parado se nota en milésimas; el colgado te hace esperar hasta que vence el plazo, y sin plazo, puede que para siempre.

</details>

<details class="aviso pregunta">
<summary>La clínica responde 503 porque ha vencido el plazo. ¿Se ha hecho el análisis?</summary>

No se sabe. Puede que el laboratorio lo termine después. Por eso repetir la petición sin más puede duplicarlo.

</details>

<details class="aviso pregunta">
<summary>Con 200 análisis, la ficha tarda lo mismo que antes de separar. ¿Por qué?</summary>

Porque la clínica espera cada respuesta con un hilo ocupado, y se quedan sin hilos igual. Separar no ayuda a quien se queda esperando.

</details>

## Para la chuleta

<img src="/img/cursos/microservicios/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@HttpExchange` | Describe la API de otro servicio |
| `@PostExchange`, `@GetExchange` | Envían un POST o un GET |
| `@ImportHttpServices(group = …)` | Crea el cliente y le da nombre |
| `spring.http.serviceclient.<grupo>.base-url` | Dirección del servicio |
| `….connect-timeout` | Plazo para conectar |
| `….read-timeout` | Plazo para la respuesta |
| `503` | El otro servicio no responde |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés, de Martin Fowler: [Strangler Fig](https://martinfowler.com/bliki/StranglerFigApplication.html), sobre la sustitución gradual.
- En inglés: [clientes HTTP en Spring Boot](https://docs.spring.io/spring-boot/reference/io/rest-client.html), con los grupos y sus propiedades, y [en Spring Framework](https://docs.spring.io/spring-framework/reference/integration/rest-clients.html), con `@HttpExchange` y el tratamiento de errores.
- En inglés: [Spring Cloud OpenFeign](https://docs.spring.io/spring-cloud-openfeign/reference/spring-cloud-openfeign.html), que recomienda los clientes de Spring.
- En inglés: [`pg_dump`](https://www.postgresql.org/docs/18/app-pgdump.html).
- Medido con Java 25, Spring Boot 4.2.1 y PostgreSQL 18.7: los tiempos, los fallos, la memoria y la copia de los datos.

</details>
