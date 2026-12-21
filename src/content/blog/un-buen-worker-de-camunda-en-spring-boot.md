---
titulo: "Un buen worker de Camunda en Spring Boot"
descripcion: "Un worker de 329 líneas para reservar un vuelo. Casi ninguna reservaba nada. Qué le quité, qué descubrí por el camino y una lista para revisar los tuyos."
fecha: 2026-12-21
etiquetas: ["camunda", "spring-boot", "java"]
borrador: false
cabecera: "/img/blog/un-buen-worker-de-camunda-en-spring-boot/cabecera-codigo-largo-a-corto.svg"
compartir: "/img/blog/un-buen-worker-de-camunda-en-spring-boot/cabecera-codigo-largo-a-corto.png"
---

En [sistema-reservas-viaje](https://github.com/java-cadabra/sistema-reservas-viaje), el worker que reserva un vuelo tenía 329 líneas. La que reservaba el vuelo era una. Las demás leían variables, las validaban, las convertían y las escribían en el log.

Un buen worker es corto y un poco aburrido: <mark>recibe lo justo, llama a un caso de uso y devuelve lo justo</mark>.

## Pide solo lo que necesitas

Así empezaba:

```java
@JobWorker(type = "reservar-vuelo", autoComplete = true)
public Map<String, Object> reservarVuelo(ActivatedJob job) {
    Map<String, Object> variables = job.getVariablesAsMap();
    log.debug("🔍 Variables recibidas: {}", variables);
    // validar, convertir una a una, llamar al caso de uso…
```

Parece inofensivo, pero al recibir el `ActivatedJob` sin decir qué variables quieres, Camunda te las manda **todas**: las del vuelo, las del hotel, las del coche y las del cliente. De las 23 clases con workers del proyecto, 22 lo hacían así.

La alternativa es un `record` con lo que hace falta:

```java
record SolicitudVuelo(
        String clienteId, String numeroVuelo, String aerolinea,
        String origen, String destino, String clase,
        String fechaSalida, String fechaLlegada,
        BigDecimal precioVuelo, String codigoMoneda, List<Pasajero> pasajeros,
        String observacionesVuelo, String codigoConfirmacionVuelo) {
    // Pasajero y aDto(), que lo convierte en la entrada del caso de uso
}
```

Con `@VariablesAsType`, el SDK pide a Camunda solo las variables que se llaman como los campos. El `record` es, además, la documentación de lo que entra. Y el worker se queda en esto:

```java
@Component
@RequiredArgsConstructor
public class ReservaVueloWorker {

    private final ReservarVueloCasoUso reservarVuelo;

    @JobWorker(type = "reservar-vuelo", retryBackoff = 10_000)
    public VueloReservado reservar(@VariablesAsType SolicitudVuelo solicitud) {
        try {
            var reserva = reservarVuelo.ejecutar(solicitud.aDto());
            return new VueloReservado(reserva.reservaId(), reserva.precio());
        } catch (IllegalArgumentException | DateTimeException | ReservaInvalidaException e) {
            String motivo = "Error de validación en los datos del vuelo: " + e.getMessage();
            throw BpmnError.bpmnError("ERROR_VALIDACION_VUELO", motivo, Map.of("motivoFallo", motivo));
        }
    }

    public record VueloReservado(String reservaVueloId, BigDecimal precioVueloFinal) {}
}
```

Antes de borrar las validaciones, comprueba que alguien más las hace. Yo di por hecho que el dominio las repetía todas y no era así: sin fechas o sin pasajeros saltaba un `NullPointerException`, y sin cliente la reserva se aceptaba. Ahora esas las hace `aDto()`, y el resto, el dominio.

También ha desaparecido un `catch (Exception)` que convertía cualquier fallo en un error de negocio. Ahora, si se cae la base de datos, Camunda reintenta a los 10 segundos: es lo que hace `retryBackoff`. Sin él, los reintentos se gastan uno detrás de otro.

<div class="aviso ojo">
<p class="aviso-titulo">Cuidado con las fechas</p>

Mi primera versión tenía las fechas como `OffsetDateTime` y `LocalDate`, y no funcionaba. En este proyecto, con Spring Boot 4 y el SDK 8.9.6, el conversor de JSON del cliente de Camunda no admite los tipos de `java.time`. Por eso llegan como texto y se convierten en `aDto()`. Si usas fechas, prueba la conversión con el `JsonMapper` de tu aplicación, no con uno creado a mano.

</div>

## Devuelve solo lo nuevo

Lo que devuelve un worker se guarda en el proceso y, si ya había una variable con ese nombre, la pisa. Con el vuelo, el hotel y el coche reservándose en paralelo, un nombre genérico como `estado` o `precio` acaba siendo del último que termina.

El worker antiguo devolvía cinco variables. Dos no las leía nadie, y otra era el código de confirmación que acababa de recibir. Quedan dos, con nombres que dicen de quién son: `reservaVueloId` y `precioVueloFinal`.

## No lo escribas todo en el log

Aquel `log.debug` con todas las variables estaba en diez clases. En una reserva de viaje, eso es el nombre, el documento y la fecha de nacimiento de cada pasajero en un archivo de texto. Basta con el identificador del job o de la reserva para encontrar lo que ha pasado.

## Haz la cuenta del tiempo

Estos son los valores por defecto del SDK:

| Qué | Valor |
|---|---|
| Hilos para ejecutar jobs | 1, para todos los workers de la aplicación |
| Jobs que reserva cada worker | hasta 32 |
| Tiempo para terminar cada job | 5 minutos |

El tiempo cuenta desde que el worker reserva el job, no desde que empieza a ejecutarlo. Si cada uno tarda 10 segundos y solo hay un hilo, 32 jobs necesitan 320 segundos, y el plazo es de 300. Los dos últimos caducan mientras esperan su turno. Camunda los vuelve a entregar, y ya tienes el mismo trabajo hecho dos veces sin que nada haya fallado.

Con trabajos de milisegundos no pasa nada. Con llamadas lentas, reserva menos jobs (`maxJobsActive`) o da más tiempo (`timeout`, en milisegundos):

```java
@JobWorker(type = "reservar-vuelo", maxJobsActive = 5, timeout = 600_000)
```

## Comprueba que la configuración se aplica

En producción, el servicio de clientes tenía esto:

```yaml
camunda:
  client:
    worker:
      threads: 8
      max-jobs-active: 20
```

No hacía nada. Esas propiedades no existen en el starter, y Spring Boot no avisa de una propiedad que no conoce. Lo comprobé arrancando el contexto con ellas: seguía habiendo 1 hilo y 32 jobs. Las buenas son estas:

```yaml
camunda:
  client:
    execution-threads: 8
    worker:
      defaults:
        max-jobs-active: 20
```

Los nombres han cambiado entre versiones, así que un ejemplo copiado de un artículo antiguo puede no servir. Tampoco te fíes de este: mira la documentación de tu versión.

## Que se pueda probar sin Camunda

Un worker así es una clase normal. No hace falta simular un job:

```java
@Test
void unVueloConElMismoOrigenYDestinoEsUnErrorDeNegocio() {
    assertThatThrownBy(() -> worker.reservar(solicitudCon("destino", "Madrid")))
            .isInstanceOfSatisfying(BpmnError.class, error ->
                    assertThat(error.getErrorCode()).isEqualTo("ERROR_VALIDACION_VUELO"));
}
```

Ese test no ve dos cosas: que las variables del proceso se llamen como los campos del `record` y que el JSON se convierta bien. Para la conversión, otro test con el `JsonMapper` real; fue el que me enseñó el problema de las fechas. Para los nombres hace falta ejecutar el proceso, y para eso está [Camunda Process Test](https://docs.camunda.io/docs/apis-tools/testing/getting-started/).

<div class="aviso ojo">
<p class="aviso-titulo">Lo que queda por hacer</p>

Este worker todavía no se puede repetir sin peligro: si Camunda entrega el job dos veces, reserva dos vuelos. Tampoco he probado el proceso completo. Por qué se repiten los jobs, y qué hacer entonces, está en [Un error de negocio no es un fallo técnico](/blog/un-error-de-negocio-no-es-un-fallo-tecnico/).

</div>

## Para revisar en tus workers

1. ¿Pide solo las variables que usa?
2. ¿Devuelve solo datos nuevos, con nombres que no chocan con otros?
3. ¿Hay datos personales en el log?
4. Jobs reservados × lo que tarda cada uno ÷ hilos: ¿cabe en el plazo?
5. ¿La configuración que escribiste es la que se aplica?
6. ¿Puedes probarlo sin simular Camunda?
7. ¿Qué pasa si se ejecuta dos veces?

## Para seguir

El cambio completo, con sus tests, está en la [pull request #93](https://github.com/java-cadabra/sistema-reservas-viaje/pull/93). La referencia es la [configuración del Camunda Spring Boot Starter](https://docs.camunda.io/docs/apis-tools/camunda-spring-boot-starter/configuration/). Y Bernd Ruecker, cofundador de Camunda, tiene un artículo en inglés que va más allá en el rendimiento y la organización del código: [Writing Good Workers For Camunda Cloud](https://berndruecker.io/writing-good-workers-for-camunda-cloud/). Es de 2021: quédate con las ideas más que con los ejemplos.
