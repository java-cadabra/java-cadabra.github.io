---
title: "Contadores"
description: "Contar lo que pasa en la clínica con Counter: crearlo, dónde sumar, qué no se debe contar y por qué interesa la tasa y no el total."
sidebar: {"order": 2, "label": "02 · Contadores", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Crear un contador y sumar desde tu código.
- Elegir la línea exacta donde se suma.
- Añadirle descripción y unidad.
- Cuándo no hace falta un contador.
- Por qué en las gráficas se mira la tasa y no el total.

</div>

## Qué cuenta un contador

Spring Boot ya mide las peticiones HTTP, pero no sabe nada de tu negocio. ¿Cuántas visitas se han programado? Eso lo tienes que contar tú.

Un `Counter` guarda **una sola cifra que solo sube**: visitas programadas, correos enviados, errores. Si el valor también puede bajar, como las visitas pendientes, no es un contador sino un *gauge* (capítulo 04).

## Crear uno

Los meters se crean en el registro. En Spring, se pide `MeterRegistry` en el constructor, como cualquier otra dependencia:

```java
@Service
public class VisitaServicio implements ProgramarVisitaCasoUso {

    private final Counter programadas;

    public VisitaServicio(VisitaRepositorio visitas, MeterRegistry metricas) {
        this.visitas = visitas;
        this.programadas = metricas.counter("clinica.visitas.programadas");
    }
```

Y se suma con `increment()`:

```java
programadas.increment();      // uno más
programadas.increment(3);     // tres de golpe
```

Las dos clases están en `io.micrometer.core.instrument`. El nombre va en minúsculas y separado por puntos; el porqué se ve en el capítulo 03.

<div class="aviso consejo">
<p class="aviso-titulo">Créalo una vez y guárdalo en un campo</p>

Pedir dos veces el mismo contador no crea dos: el registro devuelve el que ya tenía. Pero lo busca por su nombre en cada llamada, y la guía recomienda ahorrárselo guardándolo en un campo. Además, así la métrica existe desde el arranque, con valor 0, y no da un 404 hasta la primera visita.

</div>

## Con descripción y unidad

`metricas.counter(…)` es el atajo. Para añadir más datos está el *builder*, que encadena un método por dato:

```java
this.fallos = Counter.builder("clinica.laboratorio.fallos")
        .description("Peticiones al laboratorio sin respuesta")
        .baseUnit("peticiones")
        .register(metricas);
```

Aparecen al consultarlo:

```json
{
  "name": "clinica.laboratorio.fallos",
  "description": "Peticiones al laboratorio sin respuesta",
  "baseUnit": "peticiones",
  "measurements": [
    { "statistic": "COUNT", "value": 1.0 }
  ],
  "availableTags": []
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>register</code>, no hay contador</p>

El último paso es `register(metricas)`. Es el que crea el contador: hasta ahí solo tienes un builder.

</div>

## Dónde se suma

Es la decisión importante: **se suma cuando el hecho ya ha ocurrido**. Mira estas dos versiones:

```java
public VisitaDTO programar(NuevaVisitaDTO nueva) {
    programadas.increment();              // ❌ aún no se ha programado nada
    …
    if (visitas.estaOcupado(…)) {
        throw new VisitaNoPermitidaExcepcion(…);
    }
    visitas.guardar(visita);
    programadas.increment();              // ✅ ahora sí
    return mapper.aDTO(visita);
}
```

Con la primera, una visita rechazada porque el veterinario está ocupado cuenta como programada. El código funciona, los tests pasan y la cifra es mentira. Nadie avisa de eso.

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

Los contadores van en la capa de **aplicación** (`VisitaServicio`) y en los **adaptadores** (`LaboratorioSimulado`). El dominio no sabe que lo miden: `Visita` sigue siendo Java sin nada de Micrometer.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un contador no avisa si le restas</p>

Un contador solo se incrementa con cantidades **positivas**. Si te equivocas, no esperes un error: con el registro en memoria, `increment(-2)` sobre un contador que vale 4 lo deja en 2 sin protestar.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Dos meters de distinto tipo no pueden llamarse igual</p>

Un nombre pertenece a un solo tipo de meter. Si ya hay un contador y pides un temporizador con el mismo nombre, la aplicación falla:

```text
java.lang.IllegalArgumentException: There is already a registered meter of a different type
(CumulativeCounter vs. Timer) with the same name: clinica.visitas.programadas
```

</div>

## Cuándo no hace falta

<div class="aviso consejo">
<p class="aviso-titulo">La regla de la guía</p>

Nunca cuentes algo que puedas **cronometrar** con un `Timer` (capítulo 05). El temporizador ya lleva la cuenta, además del tiempo.

</div>

Lo has visto en el capítulo 01: `http.server.requests` mide tiempos y trae su `COUNT`. Un contador de peticiones HTTP sobraría.

| Qué quieres saber | Qué usas |
|---|---|
| Visitas programadas | `Counter` |
| Peticiones al laboratorio y cuánto tardan | `Timer` |
| Visitas pendientes ahora mismo | `Gauge` |

## El total engaña

«Se han programado 12.000 visitas» dice poco: depende de cuántas entran **y** de cuánto lleva encendida la aplicación. Al reiniciar, vuelve a cero.

Lo que interesa es la **tasa**: cuántas por minuto o por hora. Con ella se ve que hoy se programan la mitad de visitas que ayer. No la calculas tú: cuentas, y el sistema de monitorización saca la tasa. Lo harás con Prometheus en el capítulo 06.

## @Counted

Micrometer tiene también la anotación `@Counted`, que cuenta las llamadas a un método sin tocar su código:

```java
@Counted("clinica.visitas.programadas")
public VisitaDTO programar(NuevaVisitaDTO nueva) {
```

En Spring Boot hacen falta dos cosas: la dependencia `spring-boot-starter-aspectj` y esta propiedad:

```yaml
management:
  observations:
    annotations:
      enabled: true
```

<div class="aviso ojo">
<p class="aviso-titulo">Si falta una de las dos, no cuenta nada ni avisa</p>

Si falta cualquiera de las dos, la aplicación arranca igual y la anotación **no cuenta nada**, sin avisar.

</div>

Es cómoda, pero mide **llamadas al método**, también las que acaban en una excepción (las separa con la etiqueta `result`). Una visita rechazada sumaría. Cuando el matiz importa, el contador a mano es más claro.

## Contar algo que ya se cuenta solo

A veces otra clase ya lleva la cuenta, como las estadísticas de una caché. En lugar de duplicarla, `FunctionCounter` lee ese número cuando hace falta:

```java
FunctionCounter.builder("cache.expulsiones", cache, c -> c.stats().evictionCount())
        .register(metricas);
```

La función tiene que devolver un valor que nunca baje. Micrometer se fía de ti: no lo comprueba.

## Práctica

Vas a contar las visitas programadas, las canceladas y los fallos del laboratorio. Parte de lo que dejaste en el capítulo 01.

- [ ] En `VisitaServicio`, pide un `MeterRegistry` en el constructor y crea dos contadores: `clinica.visitas.programadas` y `clinica.visitas.canceladas`.
- [ ] Suma uno en `programar` y otro en `cancelar`, solo cuando la visita ya está guardada.
- [ ] En `LaboratorioSimulado`, crea `clinica.laboratorio.fallos` con el builder, con una descripción y la unidad `peticiones`. Suma uno cada vez que el laboratorio no responde.
- [ ] Ejecuta `./mvnw test`: 6 tests en verde.
- [ ] Arranca la aplicación y, antes de usarla, mira `/actuator/metrics/clinica.visitas.programadas`: vale 0.
- [ ] Repite las peticiones del capítulo 01 y cancela la visita **dos veces**. La segunda da un 409:

  ```bash
  curl -s -X POST $api/visitas/$visita/cancelacion
  ```

- [ ] Comprueba que `clinica.visitas.canceladas` vale 1 y `clinica.laboratorio.fallos`, también.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `VisitaServicio`, con `import io.micrometer.core.instrument.Counter;` e `import io.micrometer.core.instrument.MeterRegistry;`:

```java
    private final Clock reloj;
    private final Counter programadas;
    private final Counter canceladas;

    public VisitaServicio(VisitaRepositorio visitas, MascotaRepositorio mascotas, LaboratorioPuerto laboratorio,
                          VisitaMapper mapper, Clock reloj, MeterRegistry metricas) {
        this.visitas = visitas;
        this.mascotas = mascotas;
        this.laboratorio = laboratorio;
        this.mapper = mapper;
        this.reloj = reloj;
        this.programadas = metricas.counter("clinica.visitas.programadas");
        this.canceladas = metricas.counter("clinica.visitas.canceladas");
    }

    // en programar, justo después de guardar
        visitas.guardar(visita);
        programadas.increment();

    // en cancelar, justo después de guardar
        visitas.guardar(visita);
        canceladas.increment();
```

Y en `LaboratorioSimulado`, con los mismos dos `import`:

```java
    private final Counter fallos;

    public LaboratorioSimulado(@Value("${clinica.laboratorio.fallar-cada}") int fallarCada,
                               MeterRegistry metricas) {
        this.fallarCada = fallarCada;
        this.fallos = Counter.builder("clinica.laboratorio.fallos")
                .description("Peticiones al laboratorio sin respuesta")
                .baseUnit("peticiones")
                .register(metricas);
    }

    @Override
    public String solicitarAnalitica(VisitaId visitaId) {
        int numero = peticiones.incrementAndGet();
        if (fallarCada > 0 && numero % fallarCada == 0) {
            fallos.increment();
            log.warn("El laboratorio no responde (petición {})", numero);
            throw new LaboratorioNoDisponibleExcepcion("El laboratorio no responde");
        }
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuándo usas un contador y cuándo no?</summary>

Cuando quieres saber cuántas veces ocurre algo y la cifra solo sube. Si también importa cuánto tarda, un `Timer`, que ya cuenta; si el valor puede bajar, un `Gauge`.

</details>

<details class="aviso pregunta">
<summary>¿En qué línea se suma una visita programada?</summary>

Después de guardarla. Si se suma al principio, también cuentan las rechazadas.

</details>

<details class="aviso pregunta">
<summary>¿Por qué crear el contador en el constructor y no en cada llamada?</summary>

Para no buscarlo por su nombre cada vez, y para que la métrica exista desde el arranque con valor 0.

</details>

<details class="aviso pregunta">
<summary>¿Qué pasa si llamas a <code>increment(-1)</code>?</summary>

Es un uso incorrecto: la cantidad tiene que ser positiva. El registro en memoria no da error y el contador baja, así que el fallo pasa desapercibido.

</details>

<details class="aviso pregunta">
<summary>¿Por qué interesa más la tasa que el total?</summary>

Porque el total depende de cuánto lleva encendida la aplicación y vuelve a cero al reiniciar.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `registry.counter(…)` | Crea o recupera uno |
| `increment()` | Suma uno |
| `Counter.builder(…)` | Con más datos |
| `.baseUnit(…)` | Unidad de medida |
| `.register(registry)` | Lo crea de verdad |
| `@Counted` | Cuenta las llamadas |
| `FunctionCounter` | Lee otra cuenta |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Contadores](https://docs.micrometer.io/micrometer/reference/concepts/counters.html)
- [Registro](https://docs.micrometer.io/micrometer/reference/concepts/registry.html)
- [Métricas en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/metrics.html)
- Comprobado con Micrometer 1.18.0, porque la documentación no lo dice: que `increment(-2)` no da error en el registro en memoria, que pedir dos veces un contador devuelve el mismo, el mensaje al repetir un nombre con otro tipo, que el contador vale 0 desde el arranque, que `@Counted` cuenta también las llamadas que fallan y que no cuenta nada si falta la propiedad o la dependencia.
- Cómo se activa `@Counted`: [Observability](https://docs.spring.io/spring-boot/4.2/reference/actuator/observability.html#actuator.observability.annotations), en inglés.

</details>
