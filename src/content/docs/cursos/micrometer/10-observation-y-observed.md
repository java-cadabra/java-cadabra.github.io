---
title: "Observation y @Observed"
description: "Describir una operación una sola vez y sacar de ahí la métrica y, más adelante, la traza: Observation, etiquetas de baja y alta cardinalidad y la anotación @Observed."
sidebar: {"order": 10, "label": "10 · Observation y @Observed", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es una observación y qué gana frente a un temporizador.
- Crear una con `Observation` y rodear con ella un trozo de código.
- Repartir los datos entre baja y alta cardinalidad.
- Observar un método entero con `@Observed`.

</div>

## Medir una vez

En el capítulo 05 cronometraste el laboratorio con `Timer.Sample`. Eso da una métrica: cuántas peticiones y cuánto tardan **entre todas**. Si quieres seguir **una** petición concreta hace falta una traza, y habría que rodear el mismo código otra vez.

Una **observación** evita ese doble trabajo. Describes la operación una vez (cómo se llama, qué datos lleva, cuándo empieza y acaba) y otros deciden qué hacer con ella:

| Quién la recibe | Qué saca |
|---|---|
| Métricas | un temporizador |
| Trazas (capítulo 12) | un tramo con su duración |
| Lo que tú registres | logs, auditoría… |

<div class="aviso info">
<p class="aviso-titulo">Qué es un <em>handler</em></p>

El objeto que recibe los avisos de una observación: ha empezado, ha fallado, ha terminado. El de métricas arranca un temporizador al empezar y lo para al terminar. Spring Boot registra los suyos solo.

</div>

<div class="aviso info">
<p class="aviso-titulo">Ya las estás usando</p>

`http.server.requests`, del capítulo 01, no lleva un `Timer` escrito a mano dentro de Spring: es una observación.

</div>

## Crear una observación

Spring Boot tiene ya un `ObservationRegistry` que puedes pedir en el constructor, igual que el `MeterRegistry`:

```java
Observation observacion = Observation.createNotStarted("clinica.laboratorio.peticiones", observaciones)
        .contextualName("pedir analítica")
        .lowCardinalityKeyValue("resultado", "fallo")
        .highCardinalityKeyValue("visita", visitaId.toString());
```

| Método | Para qué |
|---|---|
| nombre | el de la métrica |
| `contextualName` | el de la traza, para que lo lea una persona |
| `lowCardinalityKeyValue` | datos con pocos valores |
| `highCardinalityKeyValue` | datos con muchos valores |

Hasta aquí está **sin empezar**. La pone en marcha `observe`, con el código dentro:

```java
return observacion.observe(() -> {
    String peticion = laboratorio.solicitarAnalitica(visita.getId());
    observacion.lowCardinalityKeyValue("resultado", "ok");
    return peticion;
});
```

`observe` hace todo lo que antes hacías a mano con `try` y `finally`: empieza, ejecuta, anota la excepción si la hay, termina siempre y deja pasar la excepción. Mientras dura, es además la observación **actual** del hilo: otra que empiece dentro será su hija. Eso dará forma a las trazas del capítulo 12.

El resultado sigue el mismo truco que en el capítulo 05: empieza en `fallo` y solo cambia si el laboratorio responde. Poner otra vez la misma clave sustituye el valor.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>observe</code> no pasa nada</p>

`createNotStarted` solo la prepara. Si olvidas `observe`, el código funciona, no hay ningún error y la métrica no aparece.

</div>

## Baja o alta

En las métricas, un dato con muchos valores es un problema (capítulo 09). En una traza es lo que buscas: quieres saber **qué visita** ha fallado. Por eso hay dos métodos:

| | Baja | Alta |
|---|---|---|
| Ejemplo | `resultado` | el identificador de la visita |
| Llega a las métricas | ✅ | — |
| Llega a las trazas | ✅ | ✅ |

<div class="aviso ojo">
<p class="aviso-titulo">Si dudas, alta</p>

Un identificador puesto en baja cardinalidad acaba como etiqueta en Prometheus, una serie por visita. Al revés solo pierdes una etiqueta en la métrica.

</div>

Hasta el capítulo 12 no hay trazas, así que `visita` todavía no se ve en ningún sitio.

<div class="aviso consejo">
<p class="aviso-titulo">Verlas mientras programas</p>

Un `@Bean` que devuelva `new ObservationTextPublisher(System.out::println)` escribe en la consola cada paso de todas las observaciones, con sus datos. Quítalo después: escribe mucho.

</div>

## Lo que cambia en la métrica

El temporizador conserva el nombre, `resultado` y el histograma del capítulo 07: el panel de Grafana no se entera. Hay dos diferencias:

- Tiene una etiqueta más, `error`: el nombre de la clase de la excepción (`LaboratorioNoDisponibleExcepcion`) o `none`.
- Pierde la descripción, porque una observación no tiene dónde ponerla.

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

`resultado` y `error` dicen casi lo mismo. Con observaciones te bastaría `error`; dejamos `resultado` porque el panel lo usa.

</div>

## @Observed

Para observar un método entero, sin tocar su código:

```java
@Observed(name = "clinica.visitas.cancelacion", contextualName = "cancelar visita")
public VisitaDTO cancelar(UUID visitaId) {
```

Necesita lo mismo que `@Timed` y `@Counted`. La dependencia:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-aspectj</artifactId>
</dependency>
```

Y la propiedad:

```yaml
management:
  observations:
    annotations:
      enabled: true
```

La métrica lleva las etiquetas `class`, `method` y `error`.

<div class="aviso ojo">
<p class="aviso-titulo">Llamar al método desde la misma clase no lo observa</p>

La anotación funciona porque Spring envuelve el objeto y mide al entrar. Una llamada a `this.cancelar(…)` no pasa por ese envoltorio y no se mide.

</div>

| | `Observation` | `@Observed` |
|---|---|---|
| Mide | el trozo que elijas | el método entero |
| Datos propios | ✅ | fijos o de los parámetros |
| Toca el código | ✅ | — |

<div class="aviso consejo">
<p class="aviso-titulo">Datos en <code>@Observed</code></p>

Los fijos van en `lowCardinalityKeyValues`, dentro de la anotación. Los que salen de un parámetro, con `@ObservationKeyValue` delante de él; como `@MeterTag` en el capítulo 05, necesita configurar el aspecto.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">No anotes los controladores</p>

Spring ya observa las peticiones HTTP. Con `@Observed` en un controlador tendrías dos observaciones de lo mismo.

</div>

## Práctica

Vas a cambiar el temporizador del laboratorio por una observación. Parte de lo que dejaste en el capítulo 09.

- [ ] En `VisitaServicio`, pide un `ObservationRegistry` en el constructor, como último parámetro.
- [ ] En `solicitarAnalitica`, sustituye `Timer.Sample` por una observación con el mismo nombre. Lleva `resultado` (`ok` o `fallo`) en baja cardinalidad y `visita`, el identificador, en alta. Buscar la visita sigue quedando fuera.
- [ ] Añade `spring-boot-starter-aspectj` y la propiedad que activa las anotaciones.
- [ ] Observa `cancelar` con `@Observed` y el nombre `clinica.visitas.cancelacion`.
- [ ] Ejecuta `./mvnw test`: todo en verde.
- [ ] Arranca la clínica, pide tres analíticas y cancela la visita. En `/actuator/metrics/clinica.laboratorio.peticiones` salen `resultado` y `error`, pero no `visita`. `clinica.visitas.cancelacion` existe y vale 1.
- [ ] Abre el panel de Grafana: sigue funcionando sin cambiar nada.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `VisitaServicio`, quita el `import` de `Timer` y añade:

```java
import io.micrometer.observation.Observation;
import io.micrometer.observation.ObservationRegistry;
import io.micrometer.observation.annotation.Observed;
```

Un campo `private final ObservationRegistry observaciones;` que se asigna en el constructor, y:

```java
    @Override
    @Observed(name = "clinica.visitas.cancelacion", contextualName = "cancelar visita")
    public VisitaDTO cancelar(UUID visitaId) {
        // … igual que antes
    }

    @Override
    public String solicitarAnalitica(UUID visitaId) {
        Visita visita = buscar(visitaId);
        Observation observacion = Observation.createNotStarted("clinica.laboratorio.peticiones", observaciones)
                .contextualName("pedir analítica")
                .lowCardinalityKeyValue("resultado", "fallo")
                .highCardinalityKeyValue("visita", visitaId.toString());
        return observacion.observe(() -> {
            String peticion = laboratorio.solicitarAnalitica(visita.getId());
            observacion.lowCardinalityKeyValue("resultado", "ok");
            return peticion;
        });
    }
```

La dependencia y la propiedad son las del capítulo. `observations` va dentro de `management`, a la altura de `metrics`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué gana una observación frente a un temporizador?</summary>

Describes la operación una vez y de ahí salen la métrica, la traza y lo que registres. El temporizador solo da la métrica.

</details>

<details class="aviso pregunta">
<summary>¿Dónde pones el identificador de la visita, y por qué?</summary>

En alta cardinalidad: llega a las trazas y no a las métricas, donde crearía una serie por visita.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace <code>observe</code>?</summary>

Empieza la observación, ejecuta el código, anota la excepción si la hay y termina siempre. Sin `observe`, la observación no empieza.

</details>

<details class="aviso pregunta">
<summary>¿Qué etiqueta añade sola una observación a su métrica?</summary>

`error`: la clase de la excepción, o `none`.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo no vale <code>@Observed</code>?</summary>

Cuando quieres medir solo una parte del método o poner datos que se saben a mitad de camino, y cuando el método se llama desde su misma clase.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `createNotStarted(…)` | La prepara, sin empezar |
| `observe(() -> …)` | Empieza, ejecuta y termina |
| `lowCardinality…` | A métricas y trazas |
| `highCardinality…` | Solo a las trazas |
| `@Observed` | Observa un método |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Introducción a Micrometer Observation](https://docs.micrometer.io/micrometer/reference/observation/introduction.html)
- [Componentes de Observation](https://docs.micrometer.io/micrometer/reference/observation/components.html)
- [Observabilidad en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/observability.html)
- Comprobado con Micrometer 1.18.0 y Spring Boot 4.2.0, porque la documentación no lo dice: que repetir una clave sustituye su valor, que el histograma del capítulo 07 se conserva, que la descripción se pierde y que `visita` no llega a la métrica.

</details>
