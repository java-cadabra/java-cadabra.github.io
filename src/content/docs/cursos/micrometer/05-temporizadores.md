---
title: "Temporizadores"
description: "Medir cuánto tarda algo y cuántas veces pasa con Timer: grabar un bloque, Timer.Sample para decidir las etiquetas al final, @Timed y lo que publica un temporizador."
sidebar: {"order": 5, "label": "05 · Temporizadores", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué publica un temporizador y cómo se lee.
- Cronometrar un bloque de código con `record`.
- Usar `Timer.Sample` para decidir las etiquetas cuando ya sabes cómo ha ido.
- Cronometrar también lo que falla.
- Cuándo vale `@Timed` y qué necesita en Spring Boot.

</div>

## Qué mide un temporizador

Un `Timer` mide **latencias cortas y cuántas veces ocurren**: cuánto tarda el laboratorio en responder y cuántas peticiones se le hacen. Como mínimo publica el número de eventos y el tiempo total, y según el sistema de monitorización, también el máximo, percentiles o histogramas. En Actuator salen el número, el total y el máximo.

Lo conoces desde el capítulo 01: `http.server.requests` es un temporizador. Así se ve el que vas a crear, tras tres peticiones al laboratorio:

```json
{
  "name": "clinica.laboratorio.peticiones",
  "description": "Peticiones al laboratorio",
  "baseUnit": "seconds",
  "measurements": [
    { "statistic": "COUNT", "value": 3.0 },
    { "statistic": "TOTAL_TIME", "value": 0.001168816 },
    { "statistic": "MAX", "value": 0.000635158 }
  ],
  "availableTags": [
    { "tag": "resultado", "values": ["ok", "fallo"] }
  ]
}
```

<div class="aviso info">
<p class="aviso-titulo">Recortada</p>

Sin la etiqueta común `aplicacion` del capítulo 03.

</div>

| Estadística | Qué es |
|---|---|
| `COUNT` | cuántas veces ha pasado: el temporizador ya cuenta |
| `TOTAL_TIME` | la suma de todas las duraciones |
| `MAX` | la más larga de un rato reciente (no desde el arranque) |

La media es `TOTAL_TIME / COUNT`. El laboratorio de la clínica es simulado y responde al instante, por eso salen fracciones de milisegundo.

<div class="aviso info">
<p class="aviso-titulo">La unidad</p>

Cada sistema de monitorización quiere el tiempo en una unidad, y Micrometer la convierte por ti. Por eso todos los métodos piden la unidad junto al número (`record(long, TimeUnit)` o `record(Duration)`). En Actuator sale en segundos.

</div>

<div class="aviso consejo">
<p class="aviso-titulo">La regla del capítulo 02, al revés</p>

Si cronometras algo, no lo cuentes aparte: `COUNT` ya lo cuenta. El contador `clinica.laboratorio.fallos` es ahora redundante con `?tag=resultado:fallo`; lo dejamos para que la práctica del 02 siga pasando.

</div>

## Cronometrar un bloque

Se crea como los demás, con el *builder* o con el atajo:

```java
Timer tiempo = Timer.builder("clinica.laboratorio.peticiones")
        .description("Peticiones al laboratorio")
        .register(metricas);
```

Y se graba lo que tarda un trozo de código:

```java
tiempo.record(() -> algoQueNoDevuelveNada());
String peticion = tiempo.record(() -> laboratorio.solicitarAnalitica(id));
```

Si el bloque devuelve algo, `record` lo devuelve. Para un bloque que lanza excepciones comprobadas está `recordCallable`, que declara `throws Exception`. Todas cronometran también cuando el bloque lanza una excepción.

<div class="aviso ojo">
<p class="aviso-titulo">Para medir tiempo, siempre <code>Timer</code></p>

Micrometer tiene también `DistributionSummary`, para distribuciones de otras cosas (tamaños, importes), pero no sabe de unidades de tiempo.

</div>

## Decidir la etiqueta al final

Quieres separar las peticiones que salen bien de las que fallan, con una etiqueta `resultado`. Pero el resultado no se sabe hasta que termina. Para eso está `Timer.Sample`: arranca el reloj ahora y elige el temporizador al pararlo.

```java
Timer.Sample muestra = Timer.start(metricas);
String resultado = "fallo";
try {
    String peticion = laboratorio.solicitarAnalitica(visita.getId());
    resultado = "ok";
    return peticion;
} finally {
    muestra.stop(metricas.timer("clinica.laboratorio.peticiones", "resultado", resultado));
}
```

Tres detalles:

- `resultado` empieza en `fallo` y solo cambia si la llamada vuelve bien.
- La muestra se para en el `finally`, así que también se graban las peticiones que lanzan excepción. Si la paras después de la llamada, sin `finally`, los fallos desaparecen de la métrica: justo los que más interesan.
- Como el temporizador se crea al parar, no existe hasta la primera petición: antes, la consulta da un 404.

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

El temporizador va en `VisitaServicio`, alrededor de la llamada al puerto `LaboratorioPuerto`: mide cuánto espera la clínica al laboratorio. La búsqueda de la visita queda **fuera** del reloj; si la visita no existe, ni se llama al laboratorio ni se cronometra nada.

</div>

## @Timed

Como `@Counted` en el capítulo 02, `@Timed` cronometra un método sin tocar su código:

```java
@Timed("clinica.visitas.cancelacion")
public VisitaDTO cancelar(UUID visitaId) {
```

En Spring Boot necesita lo mismo: la dependencia `spring-boot-starter-aspectj` y la propiedad `management.observations.annotations.enabled: true`. Sin ellas no mide nada y no avisa. Con ellas, añade las etiquetas `class`, `method` y `exception` (`none` cuando no hay excepción).

Mide la llamada entera, desde que empieza hasta que termina bien o con excepción. Si quieres medir solo una parte, o poner etiquetas propias como `resultado`, usa `Timer.Sample`.

## Más variantes

- **`FunctionTimer`**: lee el número de eventos y el tiempo total de otro objeto que ya los lleva, como las estadísticas de una caché. Es al temporizador lo que `FunctionCounter` al contador.
- **`@MeterTag`**: añade a `@Timed` etiquetas sacadas de los parámetros o del valor devuelto. Necesita configurar el aspecto; y la guía avisa: valores de baja cardinalidad (capítulo 03).

<div class="aviso consejo">
<p class="aviso-titulo">Memoria</p>

Los temporizadores son el meter que más memoria gasta: unos 100 bytes el más sencillo, y de 6 a 14 kB con histogramas o percentiles. Con unas decenas no importa; con miles de series etiquetadas, sí. Los percentiles llegan en el capítulo 07.

</div>

## Práctica

Vas a cronometrar las peticiones al laboratorio separando las que salen bien de las que fallan. Parte de lo que dejaste en el capítulo 04.

- [ ] En `VisitaServicio`, guarda el `MeterRegistry` en un campo.
- [ ] En `solicitarAnalitica`, busca primero la visita. Después arranca una `Timer.Sample`, llama al laboratorio y para la muestra en un `finally` con el temporizador `clinica.laboratorio.peticiones` y la etiqueta `resultado`: `ok` si la llamada vuelve bien, `fallo` si no.
- [ ] Ejecuta `./mvnw test`: todo en verde.
- [ ] Arranca la aplicación y pide tres analíticas para una visita: dos responden y una da 503, porque `application.yml` hace fallar una de cada tres (`clinica.laboratorio.fallar-cada: 3`).
- [ ] Mira `/actuator/metrics/clinica.laboratorio.peticiones`: `COUNT` vale 3. Filtra con `?tag=resultado:fallo`: 1.
- [ ] Pide una analítica para una visita que no existe (404) y comprueba que `COUNT` no cambia.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `VisitaServicio`, con `import io.micrometer.core.instrument.Timer;`, un campo `private final MeterRegistry metricas;` que se asigna en el constructor, y:

```java
    @Override
    public String solicitarAnalitica(UUID visitaId) {
        Visita visita = buscar(visitaId);
        Timer.Sample muestra = Timer.start(metricas);
        String resultado = "fallo";
        try {
            String peticion = laboratorio.solicitarAnalitica(visita.getId());
            resultado = "ok";
            return peticion;
        } finally {
            muestra.stop(Timer.builder("clinica.laboratorio.peticiones")
                    .description("Peticiones al laboratorio")
                    .tag("resultado", resultado)
                    .register(metricas));
        }
    }
```

`Timer.builder(…).register(metricas)` devuelve el temporizador que ya existe si se ha creado antes con el mismo nombre y etiquetas, igual que `metricas.timer(…)`. La descripción la fija el primero que lo crea: si otro sitio lo creara antes sin ella, la tuya no aparecería.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué tres estadísticas publica un temporizador en Actuator?</summary>

`COUNT` (cuántas veces), `TOTAL_TIME` (la suma de las duraciones) y `MAX` (la más larga de un rato reciente). La media es el total entre la cuenta.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no hace falta un contador de peticiones al laboratorio?</summary>

Porque el temporizador ya las cuenta en `COUNT`, y con la etiqueta `resultado` separa también los fallos.

</details>

<details class="aviso pregunta">
<summary>¿Para qué sirve <code>Timer.Sample</code>?</summary>

Para arrancar el reloj antes de saber cómo acabará la operación y elegir el temporizador, con sus etiquetas, al pararlo.

</details>

<details class="aviso pregunta">
<summary>¿Qué pasa si paras la muestra después de la llamada y no en un <code>finally</code>?</summary>

Que las peticiones que lanzan excepción no se graban: la métrica solo ve las que salen bien.

</details>

<details class="aviso pregunta">
<summary>¿Por qué la búsqueda de la visita queda fuera del reloj?</summary>

Porque se quiere medir lo que tarda el laboratorio. Una visita que no existe ni llega a él.

</details>

<details class="aviso pregunta">
<summary>¿Qué necesita <code>@Timed</code> en Spring Boot?</summary>

La dependencia `spring-boot-starter-aspectj` y `management.observations.annotations.enabled: true`. Sin ellas no mide nada y no avisa.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `Timer.builder(…)` | Crea uno |
| `record(() -> …)` | Cronometra y devuelve |
| `Timer.start(registry)` | Arranca una muestra |
| `muestra.stop(timer)` | Para y elige el temporizador |
| `COUNT · TOTAL_TIME · MAX` | Lo que publica |
| `@Timed` | Cronometra un método |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Temporizadores](https://docs.micrometer.io/micrometer/reference/concepts/timers.html)
- [Métricas en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/metrics.html)
- Comprobado con Micrometer 1.18.0 y Spring Boot 4.2.0, porque la documentación no lo dice: la respuesta de `/actuator/metrics` de un temporizador, el 404 hasta la primera muestra parada, que parar la muestra fuera de un `finally` pierde las peticiones que fallan, que `record` y `recordCallable` cronometran también cuando el bloque lanza una excepción, que el builder devuelve el temporizador ya creado con la descripción del primero, que `@Timed` necesita la misma dependencia y propiedad que `@Counted` y las etiquetas que le pone.
- Cómo se activa `@Timed`: [Observability](https://docs.spring.io/spring-boot/4.2/reference/actuator/observability.html#actuator.observability.annotations), en inglés.

</details>
