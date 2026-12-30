---
title: "Ejecución en paralelo"
description: "Ejecutar varios tests a la vez, qué se rompe al hacerlo y cómo proteger lo que comparten. Capítulo opcional."
sidebar: {"order": 12, "label": "12 · Ejecución en paralelo", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Activar la ejecución en paralelo.
- Decidir qué va en paralelo: las clases, los métodos o las dos cosas.
- Reconocer un test que se rompe al ejecutarse con otros.
- Proteger lo que varios tests comparten.

</div>

<div class="aviso info">
<p class="aviso-titulo">Es un capítulo opcional</p>

Merece la pena cuando tus tests tardan minutos. Con unos segundos, como en la clínica, la ganancia es pequeña y aparecen problemas nuevos.

</div>

## Activarlo

JUnit ejecuta los tests de uno en uno. Para ejecutarlos a la vez hacen falta **dos** propiedades en `src/test/resources/junit-platform.properties`:

```properties
junit.jupiter.execution.parallel.enabled = true
junit.jupiter.execution.parallel.mode.default = concurrent
```

La primera lo permite y la segunda lo pide. Solo con la primera, todo sigue de uno en uno.

Hay dos modos: `concurrent`, a la vez que otros, y `same_thread`, uno detrás de otro en el mismo hilo. Las clases pueden llevar el suyo, con `junit.jupiter.execution.parallel.mode.classes.default`:

| Clases | Métodos (`mode.default`) | Qué pasa |
|---|---|---|
| `concurrent` | `concurrent` | Todo a la vez |
| `concurrent` | `same_thread` | Varias clases a la vez; dentro de cada una, en orden |
| `same_thread` | `concurrent` | Clase a clase; dentro, todo a la vez |

La segunda fila es un buen comienzo: suele haber menos cosas compartidas entre clases que dentro de una.

Por defecto se usan tantos hilos como procesadores vea Java en la máquina. Para fijarlos, `junit.jupiter.execution.parallel.config.strategy = fixed` y `junit.jupiter.execution.parallel.config.fixed.parallelism = 4`.

### Para una clase o un test

`@Execution` lo decide en el código, y gana al archivo:

```java
@Execution(ExecutionMode.SAME_THREAD)
class RecetasTest {
```

<div class="aviso ojo">
<p class="aviso-titulo">Con un orden elegido, los métodos no van a la vez</p>

Si una clase tiene un orden para sus métodos, el modo por defecto no se le aplica: sus métodos siguen de uno en uno. Ocurre también cuando el orden está en `junit-platform.properties`, como el aleatorio del capítulo 08. Lo mismo pasa con `@TestInstance(PER_CLASS)`. Para que vayan a la vez, hay que pedirlo en la clase con `@Execution(ExecutionMode.CONCURRENT)`.

</div>

## Qué se rompe

Dos tests a la vez se estorban si **comparten algo que uno de ellos cambia**:

- un campo `static`;
- una propiedad de Java, el idioma o la zona horaria, que son únicos para todo el programa;
- el mismo archivo, el mismo puerto o la misma tabla.

El síntoma es el del capítulo 06: un test *flaky*, que falla a veces y nunca cuando lo lanzas solo.

Lo primero es **dejar de compartir**: un objeto nuevo por test, `@TempDir` para los archivos y un puerto libre. Así lo tienes en casi todos los tests de la clínica, y por eso pueden ir en paralelo sin tocarlos.

## Proteger lo compartido: `@ResourceLock`

A veces no se puede evitar: la zona horaria del programa es una. `@ResourceLock` dice qué usa un test, y JUnit no ejecuta a la vez dos que usen lo mismo:

```java
@Test
@ResourceLock(Resources.LOCALE)
void escribe_la_fecha_en_ingles() {
    Locale.setDefault(Locale.ENGLISH);
    // …
}
```

El nombre es un texto cualquiera, como `"tabla-visitas"`. En `Resources` están los más comunes: `SYSTEM_PROPERTIES`, `SYSTEM_OUT`, `SYSTEM_ERR`, `LOCALE` y `TIME_ZONE`. En la clase vale para todos sus tests. El candado cubre también `@BeforeEach` y `@AfterEach`, así que puedes dejarlo todo como estaba antes de que entre otro.

Si un test solo lee, dilo: con `mode = ResourceAccessMode.READ`, varios que leen van a la vez, y esperan al que escribe.

<div class="aviso ojo">
<p class="aviso-titulo">El candado solo lo respetan quienes lo llevan</p>

Si otro test usa la zona horaria y no lleva `@ResourceLock`, se ejecuta igual. Hay que ponerlo en todos los que la usen.

</div>

Cuando una clase cambia demasiadas cosas, `@Isolated` la ejecuta sola, sin ningún otro test a la vez.

## ¿Compensa?

Mídelo. En la máquina donde se ha escrito este capítulo, con 8 núcleos y 16 hilos, la clínica entera tardó entre 5 y 6 segundos en paralelo, y entre 7 y 16 de uno en uno. Son solo dos medidas de cada y varían mucho, porque gran parte del tiempo se va en Maven y en arrancar Spring.

Antes de repartir los tests, mira si hay uno que tarde mucho más que los demás. Arreglar ese suele dar más.

## Práctica

- [ ] En `dev.javacadabra.clinica`, crea `ZonaHorariaTest`. Comprueba que el reloj de la aplicación usa la zona horaria del sistema:

  - Un `@AfterEach` deja la zona como estaba: guárdala antes en un campo, con `TimeZone.getDefault()`.
  - `el_reloj_va_con_la_hora_de_canarias` cambia la zona a `Atlantic/Canary` con `TimeZone.setDefault(TimeZone.getTimeZone(…))`, y comprueba que `new ClinicaApplication().reloj().getZone().getId()` da esa misma.
  - `el_reloj_va_con_la_hora_de_madrid`, igual con `Europe/Madrid`.
  - Los dos se repiten 50 veces, para que haya ocasión de que coincidan.

- [ ] Lánzala: 100 en verde.
- [ ] Activa el paralelo para todo en `junit-platform.properties`. Lánzala otra vez: sigue en verde, porque el orden aleatorio impide que sus métodos vayan a la vez.
- [ ] Ponle `@Execution(ExecutionMode.CONCURRENT)` a la clase y lánzala varias veces. Lo normal es que fallen unas cuantas: esperaban una zona y han encontrado la otra. Con pocos núcleos cuesta más verlo.
- [ ] Protégela con `@ResourceLock` y el recurso de la zona horaria, en la clase, para que valga para los dos tests. Vuelve a estar en verde.
- [ ] Ejecuta `./mvnw test`: 691 tests, 2 omitidos.
- [ ] Quita un momento el `@ResourceLock` y lanza la clase varias veces: tiene que volver a fallar alguna. Ponlo otra vez y compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`ZonaHorariaTest.java`:

```java
package dev.javacadabra.clinica;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.util.TimeZone;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.RepeatedTest;
import org.junit.jupiter.api.parallel.Execution;
import org.junit.jupiter.api.parallel.ExecutionMode;
import org.junit.jupiter.api.parallel.ResourceLock;
import org.junit.jupiter.api.parallel.Resources;

@Execution(ExecutionMode.CONCURRENT)
@ResourceLock(Resources.TIME_ZONE)
class ZonaHorariaTest {

    private final TimeZone original = TimeZone.getDefault();

    @AfterEach
    void dejar_la_zona_como_estaba() {
        TimeZone.setDefault(original);
    }

    @RepeatedTest(50)
    void el_reloj_va_con_la_hora_de_canarias() {
        comprobar("Atlantic/Canary");
    }

    @RepeatedTest(50)
    void el_reloj_va_con_la_hora_de_madrid() {
        comprobar("Europe/Madrid");
    }

    private static void comprobar(String zona) {
        TimeZone.setDefault(TimeZone.getTimeZone(zona));

        assertEquals(zona, new ClinicaApplication().reloj().getZone().getId());
    }
}
```

`junit-platform.properties`:

```properties
junit.jupiter.testmethod.order.default = org.junit.jupiter.api.MethodOrderer$Random
junit.jupiter.testclass.order.default = org.junit.jupiter.api.ClassOrderer$Random
junit.jupiter.execution.timeout.default = 5 s
junit.jupiter.execution.timeout.mode = disabled_on_debug
junit.jupiter.execution.parallel.enabled = true
junit.jupiter.execution.parallel.mode.default = concurrent
```

Con el candado en la clase, sus cien repeticiones van de una en una, pero a la vez que las demás clases.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Has puesto <code>parallel.enabled = true</code> y tarda lo mismo. ¿Qué falta?</summary>

El modo: `parallel.mode.default = concurrent`, o `@Execution` en las clases que quieras.

</details>

<details class="aviso pregunta">
<summary>Un test falla de vez en cuando desde que activaste el paralelo. ¿Qué buscas?</summary>

Algo que comparta con otro test: un campo `static`, una propiedad, un archivo o un puerto.

</details>

<details class="aviso pregunta">
<summary>¿Dejar de compartir o <code>@ResourceLock</code>?</summary>

Dejar de compartir, siempre que se pueda. El candado hace esperar a los tests y es fácil olvidarlo en uno.

</details>

<details class="aviso pregunta">
<summary>Dos tests solo leen una propiedad de Java y otro la cambia. ¿Qué pones?</summary>

`@ResourceLock(Resources.SYSTEM_PROPERTIES)` en el que la cambia, y lo mismo con `mode = ResourceAccessMode.READ` en los otros dos.

</details>

## Para la chuleta

<img src="/img/cursos/junit/comunes/12-chuleta.svg" alt="Lo que añade el capítulo 12 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `parallel.enabled = true` | Permite el paralelo |
| `mode.default = concurrent` | Lo pide para todo |
| `@Execution(CONCURRENT)` | Solo esa clase |
| `@ResourceLock("…")` | Protege lo compartido |
| `mode = READ` | Solo lee |
| `@Isolated` | Sin otros tests a la vez |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Oficial y en inglés: [ejecución en paralelo](https://docs.junit.org/6.1.3/writing-tests/parallel-execution.html).
- [Orden de ejecución de los tests](https://docs.junit.org/6.1.3/writing-tests/test-execution-order.html)
- Comprobado con JUnit 6.1.3 en la clínica: que un orden puesto en el archivo también impide el paralelo dentro de la clase, los fallos sin candado y los tiempos.

</details>
