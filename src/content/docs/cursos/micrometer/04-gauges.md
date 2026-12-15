---
title: "Gauges"
description: "Medir valores que suben y bajan con Gauge: leer el valor cuando se observa en lugar de llevar la cuenta, y las trampas de los números inmutables, las referencias débiles y los gauges registrados dos veces."
sidebar: {"order": 4, "label": "04 · Gauges", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Cuándo una cifra es un gauge y cuándo un contador.
- Crear un gauge que lee el valor de tu código cuando lo consultan.
- Por qué es mejor leer el valor que llevar la cuenta a mano.
- Las tres trampas: números que no cambian, objetos que se recogen y gauges registrados dos veces.

</div>

## Un valor que sube y baja

¿Cuántas visitas hay pendientes ahora mismo? Sube al programar una y baja al cancelarla. Un contador no sirve, porque solo sube. Para esto está el **gauge** (*indicador*): da el **valor actual** de algo. Los ejemplos de la guía son el tamaño de una colección o de un mapa, o los hilos en ejecución.

<div class="aviso consejo">
<p class="aviso-titulo">La regla de la guía</p>

Nunca midas con un gauge algo que puedas contar con un `Counter`. Y no lo uses para cosas que crecen sin límite mientras la aplicación vive, como el número de peticiones: un gauge es para cosas con un techo natural.

</div>

| Qué quieres saber | Qué usas |
|---|---|
| Visitas programadas desde el arranque | `Counter` |
| Visitas pendientes ahora mismo | `Gauge` |
| Memoria usada, hilos activos | `Gauge` (Spring Boot ya los trae) |

## Se lee, no se apunta

Un contador acumula todo lo que pasa hasta que alguien lo consulta. Un gauge no guarda nada: cuando alguien lo consulta, **pregunta** el valor en ese momento. La guía lo llama «heisen-gauge», por el principio de Heisenberg: un meter que solo tiene valor cuando alguien lo mira.

La consecuencia es que lo que pase entre dos consultas se pierde. Si las visitas pendientes pasan de 3 a 40 y vuelven a 3 en un minuto, y la consulta llega antes y después, el pico no se ve nunca. Por eso Micrometer parte de que los gauges se **muestrean**: mejor que lea el valor con una función a que tú se lo vayas poniendo.

## Crear uno que lee

Se le pasa el objeto que tiene el dato y la función que lo saca:

```java
Gauge.builder("clinica.visitas.pendientes", visitas, VisitaRepositorio::contarProgramadas)
        .description("Visitas programadas que no se han cancelado")
        .baseUnit("visitas")
        .register(metricas);
```

Cada vez que alguien consulta la métrica, Micrometer llama a `visitas.contarProgramadas()`. No hay que tocar `programar` ni `cancelar`: el gauge lee la verdad del repositorio.

```json
{
  "name": "clinica.visitas.pendientes",
  "description": "Visitas programadas que no se han cancelado",
  "baseUnit": "visitas",
  "measurements": [
    { "statistic": "VALUE", "value": 0.0 }
  ],
  "availableTags": [
    { "tag": "aplicacion", "values": ["clinica-veterinaria"] }
  ]
}
```

Fíjate en la estadística: un contador da `COUNT`; un gauge, `VALUE`.

<div class="aviso consejo">
<p class="aviso-titulo">El objeto devuelto casi no se usa</p>

`register` devuelve el `Gauge`, pero no hace falta guardarlo: una vez registrado, se actualiza solo. La guía dice que solo es útil en los tests.

</div>

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

`contarProgramadas()` es un método más del puerto `VisitaRepositorio`: devuelve un `long` y no sabe nada de Micrometer. El gauge se registra en `VisitaServicio`, como los contadores.

</div>

Para colecciones y mapas hay atajos: `registry.gaugeCollectionSize(nombre, etiquetas, lista)` y `registry.gaugeMapSize(nombre, etiquetas, mapa)`.

## Llevar la cuenta a mano

La otra forma es darle un número que cambias tú:

```java
AtomicInteger pendientes = metricas.gauge("clinica.visitas.pendientes", new AtomicInteger(0));

pendientes.incrementAndGet();   // al programar
pendientes.decrementAndGet();   // al cancelar
```

Fíjate en lo que devuelve: no el `Gauge`, sino el `AtomicInteger` que observa. Funciona, pero ahora la cifra la llevas tú, aparte de los datos, y basta con sumar en la línea equivocada (el error del capítulo 02) para que se descuadre para siempre: una visita rechazada sube el gauge y nunca baja. Leer del repositorio no puede descuadrarse. La guía también la considera la forma menos habitual.

## Tres trampas

<div class="aviso ojo">
<p class="aviso-titulo">Un número que no cambia</p>

`metricas.gauge("x", 5)` o con un `Integer` siempre da 5: esos números son inmutables, y cambiar después la variable no cambia lo que mira el gauge. Hace falta algo mutable, como `AtomicInteger` o `AtomicLong`, o una función.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">El valor NaN</p>

Micrometer guarda solo una **referencia débil** al objeto que observa, para no impedir que el recolector de basura lo elimine. Si nadie más lo guarda, el gauge funciona un rato y después da `NaN`:

```java
metricas.gauge("x", new AtomicInteger(3));   // 3.0… y tras el recolector, NaN
```

Guárdalo en un campo. Los beans de Spring, como el repositorio de la clínica, ya los guarda el contexto.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Registrarlo dos veces</p>

Hay un solo gauge por nombre y etiquetas. El segundo registro se **ignora**, y lo avisa una sola vez en el log:

```text
WARNING: This Gauge has been already registered (MeterId{name='x', tags=[]}), the registration will be ignored.
```

Lo peligroso: `metricas.gauge("x", new AtomicInteger(7))` te devuelve ese `AtomicInteger` nuevo, pero el gauge sigue mirando el primero. Cambias el tuyo y la métrica no se mueve.

</div>

Si el objeto puede ser `null`, la guía da varias salidas; una es envolverlo en un `AtomicReference` y que la función devuelva `Double.NaN` cuando esté vacío.

## Dos variantes

- **`TimeGauge`**: un gauge de tiempo. Le dices la unidad en que mides (`TimeUnit.MILLISECONDS`) y cada registro lo convierte a la suya; Prometheus, a segundos.
- **`MultiGauge`**: varias filas con etiquetas que pueden aparecer y desaparecer, como el resultado de un `GROUP BY`. Cada vez que vuelves a lanzar la consulta registras las filas nuevas; las que ya no están se quitan.

## Práctica

Vas a medir las visitas pendientes leyendo el repositorio. Parte de lo que dejaste en el capítulo 03.

- [ ] En el puerto `VisitaRepositorio` (dominio), añade `long contarProgramadas();`.
- [ ] Impleméntalo en `VisitaRepositorioEnMemoria`: cuenta las visitas con `estaProgramada()`.
- [ ] En el constructor de `VisitaServicio`, registra el gauge `clinica.visitas.pendientes` con `Gauge.builder`, que lea `contarProgramadas`, con una descripción y la unidad `visitas`.
- [ ] Ejecuta `./mvnw test`: todo en verde.
- [ ] Arranca la aplicación: `/actuator/metrics/clinica.visitas.pendientes` vale 0 y su estadística es `VALUE`.
- [ ] Programa dos visitas y cancela una: vale 1. Intenta programar otra a la misma hora con el mismo veterinario y cancelar otra vez la cancelada: las dos dan 409 (*Conflict*) y el gauge sigue en 1.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `VisitaRepositorio`:

```java
    /** Visitas programadas que no se han cancelado. */
    long contarProgramadas();
```

En `VisitaRepositorioEnMemoria`:

```java
    @Override
    public long contarProgramadas() {
        return visitas.values().stream().filter(Visita::estaProgramada).count();
    }
```

Y en el constructor de `VisitaServicio`, con `import io.micrometer.core.instrument.Gauge;`:

```java
        Gauge.builder("clinica.visitas.pendientes", visitas, VisitaRepositorio::contarProgramadas)
                .description("Visitas programadas que no se han cancelado")
                .baseUnit("visitas")
                .register(metricas);
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Contador o gauge para las visitas pendientes? ¿Y para las programadas?</summary>

Las pendientes suben y bajan: gauge. Las programadas solo suben: contador.

</details>

<details class="aviso pregunta">
<summary>¿Por qué un gauge puede no ver un pico?</summary>

Porque solo da el valor en el momento en que lo consultan; lo que pasa entre dos consultas se pierde.

</details>

<details class="aviso pregunta">
<summary>¿Qué tiene de malo llevar las pendientes con un <code>AtomicInteger</code>?</summary>

Que la cifra va aparte de los datos: un incremento en la línea equivocada la descuadra y no se recupera. Leerla del repositorio siempre da la verdad.

</details>

<details class="aviso pregunta">
<summary>Tu gauge funciona unos minutos y luego da NaN. ¿Qué ha pasado?</summary>

El recolector de basura ha eliminado el objeto observado, porque Micrometer solo guarda una referencia débil. Hay que guardarlo en un campo.

</details>

<details class="aviso pregunta">
<summary>¿Qué pasa si registras dos veces un gauge con el mismo nombre?</summary>

El segundo se ignora con un aviso en el log, y el objeto que te devuelve no lo mira nadie.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `Gauge.builder(n, obj, fn)` | Lee el valor al consultar |
| `registry.gauge(n, atomic)` | Observa un número mutable |
| `gaugeCollectionSize(…)` | Tamaño de una colección |
| `statistic: VALUE` | Así se ve un gauge |
| `NaN` | Objeto recogido por el GC |
| `MultiGauge` | Filas que van y vienen |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Gauges](https://docs.micrometer.io/micrometer/reference/concepts/gauges.html)
- [Métricas en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/metrics.html)
- Comprobado con Micrometer 1.18.0 y Spring Boot 4.2.0, porque la documentación no lo dice: la respuesta de `/actuator/metrics` con la estadística `VALUE`, que un gauge sobre un `Integer` no cambia, el `NaN` tras el recolector de basura cuando nadie guarda el objeto y que, al registrar dos veces, el objeto devuelto no es el que se observa. El aviso del registro repetido es el que trae la guía, y también salió igual.

</details>
