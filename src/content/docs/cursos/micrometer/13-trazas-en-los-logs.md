---
title: "Trazas en los logs"
description: "Unir métricas, trazas y logs: el identificador de traza en cada línea, cómo devolverlo en los errores para poder buscarlo y qué hacer cuando se pierde en otro hilo."
sidebar: {"order": 13, "label": "13 · Trazas en los logs", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Leer el identificador de traza en cada línea del log.
- Ir de una línea a su traza y de una traza a sus líneas.
- Devolver ese identificador en los errores de la API.
- Por qué se pierde al cambiar de hilo y cómo conservarlo.

</div>

## Ya están ahí

Con el capítulo 12 hecho, mira la consola de la clínica después de pedir una analítica:

```text
WARN 1274271 --- [clinica-veterinaria] [io-8080-exec-10] [6b34e3a5e82ae52fdebbbcfcfca7034a-6121315ef20f1bd3] d.j.c.i.a.s.l.LaboratorioSimulado : El laboratorio no responde (petición 3)
```

El bloque nuevo es el **ID de correlación**: el identificador de la traza, un guion y el del span. Spring Boot lo añade solo en cuanto hay trazas. Las líneas que no son de ninguna petición, como las del arranque, llevan el hueco en blanco.

<div class="aviso info">
<p class="aviso-titulo">De dónde sale</p>

Micrometer guarda los dos identificadores en el **MDC**, un pequeño almacén de datos por hilo que tienen las bibliotecas de logs. Todo lo que se escriba en ese hilo los lleva, aunque lo escriba una biblioteca que no sabe nada de trazas.

</div>

<div class="aviso consejo">
<p class="aviso-titulo">Hay identificador aunque no se envíe la traza</p>

El muestreo decide qué trazas llegan a Zipkin, no qué líneas llevan identificador. Con el 10 % por defecto, las líneas de una petición se siguen encontrando entre sí, pero su traza seguramente no estará en Zipkin.

</div>

## Las tres vistas, juntas

| Vista | Responde a | En la clínica |
|---|---|---|
| Métrica | ¿va mal algo? | Grafana |
| Traza | ¿dónde, en esta petición? | Zipkin |
| Log | ¿qué pasó exactamente? | la consola |

El identificador de traza une las dos últimas:

- **Del log a la traza**: copia los 32 primeros caracteres y pégalos en *Search by trace ID*, en Zipkin.
- **De la traza al log**: copia el *Trace ID* de Zipkin y búscalo en la consola. Si guardas el log en un archivo (`logging.file.name: clinica.log`), con `grep`.

## Dárselo a quien llama

Ana dice que «ha dado un error a las diez». Con miles de líneas a las diez, no ayuda. Si la respuesta de error lleva el identificador, basta con que lo copie:

```json
{
  "detail": "El laboratorio no responde",
  "status": 503,
  "title": "Service Unavailable",
  "traza": "6b34e42c01160b0f4614f3698e794601"
}
```

La traza actual se le pide a `Tracer`, que Spring inyecta como cualquier otro bean:

```java
Span span = trazador.currentSpan();
if (span != null) {
    problema.setProperty("traza", span.context().traceId());
}
```

<div class="aviso ojo">
<p class="aviso-titulo"><code>currentSpan()</code> puede ser <code>null</code></p>

Fuera de una petición, o en una que el `ObservationPredicate` ha dejado sin observar, no hay span. Sin la comprobación, un error normal se convierte en un `NullPointerException`.

</div>

<div class="aviso consejo">
<p class="aviso-titulo">El identificador no es un secreto</p>

No lleva datos de la petición ni de quien llama: solo la hora en que empezó, en sus ocho primeros caracteres, y una parte al azar. Lo que **no** debe salir en un error es la traza de la excepción de Java, que enseña el código por dentro.

</div>

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

`ManejadorErrores` ya convertía las excepciones en `ProblemDetail`, el formato estándar de errores HTTP. `setProperty` añade campos propios. Ni el dominio ni la aplicación saben que existe.

</div>

## Cuando se cambia de hilo

El MDC y el span actual van **pegados al hilo**. Si la petición deja trabajo a otro, ese otro no sabe de qué traza viene:

| Quién ejecuta | ¿Lleva la traza? |
|---|---|
| El hilo de la petición | ✅ |
| Un método con `@Async` | — |
| `@Async` con la propiedad | ✅ |
| `new Thread(…)` | — |

La propiedad hace que Spring copie el contexto al ejecutor de tareas que configura él:

```yaml
spring:
  task:
    execution:
      propagate-context: true
```

<div class="aviso ojo">
<p class="aviso-titulo">Falla en silencio</p>

Sin ella todo funciona, pero las líneas de los métodos `@Async` salen con el hueco en blanco y sus spans van a otra traza. Si creas tú el ejecutor, la propiedad no lo toca: añádele un `ContextPropagatingTaskDecorator`.

</div>

La clínica no tiene nada asíncrono, así que no la necesita.

<div class="aviso consejo">
<p class="aviso-titulo">De la gráfica a la traza</p>

Con las trazas activas, Micrometer adjunta a los buckets del histograma el identificador de una petición de ejemplo. Se llaman *exemplars* y salen cuando se piden las métricas en el formato OpenMetrics. Son el siguiente paso si quieres saltar desde un pico de Grafana a una petición concreta.

</div>

## Práctica

Vas a poner el identificador de la traza en los errores. Parte de lo que dejaste en el capítulo 12.

- [ ] Pide analíticas hasta que una falle y busca su línea en la consola. Pega el identificador en Zipkin y abre la traza.
- [ ] En `ManejadorErrores`, pide un `Tracer` en el constructor (`io.micrometer.tracing.Tracer`).
- [ ] Haz que **todos** los errores que trata `ManejadorErrores` lleven un campo `traza` con el identificador de la traza actual, si la hay. El resto de la respuesta no cambia.
- [ ] Ejecuta `./mvnw test`: todo en verde.
- [ ] Arranca la clínica y comprueba que el identificador es el mismo en tres sitios: la respuesta del error, la línea del log y Zipkin.
- [ ] Pide una analítica para una visita que no existe: el 404 también lleva `traza`.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `ManejadorErrores`, con `import io.micrometer.tracing.Span;` e `import io.micrometer.tracing.Tracer;`:

```java
@RestControllerAdvice
public class ManejadorErrores {

    private final Tracer trazador;

    public ManejadorErrores(Tracer trazador) {
        this.trazador = trazador;
    }

    @ExceptionHandler
    ProblemDetail datosIncorrectos(IllegalArgumentException e) {
        return problema(HttpStatus.BAD_REQUEST, e);
    }

    @ExceptionHandler
    ProblemDetail noEncontrado(NoEncontradoExcepcion e) {
        return problema(HttpStatus.NOT_FOUND, e);
    }

    @ExceptionHandler
    ProblemDetail noPermitida(VisitaNoPermitidaExcepcion e) {
        return problema(HttpStatus.CONFLICT, e);
    }

    @ExceptionHandler
    ProblemDetail laboratorioNoDisponible(LaboratorioNoDisponibleExcepcion e) {
        return problema(HttpStatus.SERVICE_UNAVAILABLE, e);
    }

    private ProblemDetail problema(HttpStatus estado, Exception e) {
        ProblemDetail problema = ProblemDetail.forStatusAndDetail(estado, e.getMessage());
        Span span = trazador.currentSpan();
        if (span != null) {
            problema.setProperty("traza", span.context().traceId());
        }
        return problema;
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>En <code>[6b34…034a-6121…1bd3]</code>, ¿qué es cada parte?</summary>

La primera, el identificador de la traza. La segunda, el del span que estaba en marcha al escribir la línea.

</details>

<details class="aviso pregunta">
<summary>¿Qué tienes que configurar para que salga en los logs?</summary>

Nada: Spring Boot lo añade en cuanto hay trazas.

</details>

<details class="aviso pregunta">
<summary>¿Por qué conviene devolver el identificador en los errores?</summary>

Porque quien llama puede copiarlo, y con él encuentras sus líneas del log sin buscar por la hora, y su traza si esa petición se envió a Zipkin.

</details>

<details class="aviso pregunta">
<summary>¿Por qué se comprueba si <code>currentSpan()</code> es <code>null</code>?</summary>

Porque fuera de una petición observada no hay span, y el manejador de errores no debe fallar por eso.

</details>

<details class="aviso pregunta">
<summary>Un método <code>@Async</code> escribe líneas sin identificador. ¿Qué falta?</summary>

`spring.task.execution.propagate-context: true`, para que el contexto pase al otro hilo.

</details>

<details class="aviso pregunta">
<summary>Grafana enseña un pico de fallos. ¿Cómo sigues?</summary>

La métrica dice que pasa algo y cuándo. En Zipkin buscas una petición que falló a esa hora y ves dónde. Con su identificador, el log te dice por qué.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/13-chuleta.svg" alt="Lo que añade el capítulo 13 a la chuleta" width="700" height="223" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `[traceId-spanId]` | En cada línea del log |
| `tracer.currentSpan()` | El actual, o null |
| `context().traceId()` | Identificador de la traza |
| `propagate-context` | La conserva en @Async |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Trazas en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/tracing.html)
- [Observabilidad en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/observability.html)
- [Compatibilidad con el trazado](https://docs.micrometer.io/tracing/reference/index.html)
- Comprobado con Micrometer Tracing 1.8.0 y Spring Boot 4.2.0, porque la documentación no lo dice: la línea del log de la clínica, que `@Async` pierde el identificador sin la propiedad y lo conserva con ella, que `new Thread` lo pierde siempre y que los *exemplars* aparecen en el formato OpenMetrics.

</details>
