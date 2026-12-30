---
title: "Convenciones y tests"
description: "Sacar nombres y etiquetas de la lógica con ObservationConvention, dejar sin observar lo que no interesa con ObservationPredicate y comprobar con TestObservationRegistry que se mide lo que crees."
sidebar: {"order": 11, "label": "11 · Convenciones y tests", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Separar **qué se observa** de **cómo se llama** con una convención.
- Pasar datos a la observación con un contexto propio.
- Dejar de observar lo que solo hace ruido.
- Comprobar en un test que la observación lleva lo que esperas.

</div>

## Los nombres estorban

En el capítulo 10, `solicitarAnalitica` tiene más líneas de nombres y etiquetas que de trabajo. Si mañana otra clase pide analíticas, las copiará, y con una letra distinta ya serían dos métricas.

Una **convención** se lleva todo eso a una clase aparte. Son dos piezas:

| Pieza | Qué es |
|---|---|
| Contexto | los datos de esta petición |
| Convención | cómo se llaman y a dónde va cada uno |

## El contexto

Es un objeto que acompaña a la observación desde que empieza hasta que acaba. Heredas de `Observation.Context` y pones los campos que necesites:

```java
public class PeticionLaboratorioContexto extends Observation.Context {

    private final UUID visitaId;
    private String peticion;   // null hasta que el laboratorio responde

    // constructor con visitaId, getters y setPeticion
}
```

## La convención

Lee el contexto y decide los nombres:

```java
public class PeticionLaboratorioConvencion implements ObservationConvention<PeticionLaboratorioContexto> {

    @Override
    public String getName() {
        return "clinica.laboratorio.peticiones";
    }

    @Override
    public String getContextualName(PeticionLaboratorioContexto contexto) {
        return "pedir analítica";
    }

    @Override
    public KeyValues getLowCardinalityKeyValues(PeticionLaboratorioContexto contexto) {
        return KeyValues.of("resultado", contexto.getPeticion() == null ? "fallo" : "ok");
    }

    @Override
    public KeyValues getHighCardinalityKeyValues(PeticionLaboratorioContexto contexto) {
        KeyValues valores = KeyValues.of("visita", contexto.getVisitaId().toString());
        return contexto.getPeticion() == null ? valores : valores.and("peticion", contexto.getPeticion());
    }

    @Override
    public boolean supportsContext(Observation.Context contexto) {
        return contexto instanceof PeticionLaboratorioContexto;
    }
}
```

La lógica queda limpia: crea el contexto y guarda en él lo que va sabiendo.

```java
private static final PeticionLaboratorioConvencion CONVENCION = new PeticionLaboratorioConvencion();
```

```java
PeticionLaboratorioContexto contexto = new PeticionLaboratorioContexto(visitaId);
return Observation.createNotStarted(CONVENCION, () -> contexto, observaciones).observe(() -> {
    String peticion = laboratorio.solicitarAnalitica(visita.getId());
    contexto.setPeticion(peticion);
    return peticion;
});
```

Ya no hay que poner `resultado` a mano: si al acabar hay número de petición, salió bien.

<div class="aviso info">
<p class="aviso-titulo">Se pregunta dos veces</p>

Micrometer llama a la convención al empezar y otra vez al terminar. Por eso ve el número que has guardado por el camino.

</div>

<div class="aviso consejo">
<p class="aviso-titulo">Cambiar la convención de Spring</p>

Las observaciones que ya vienen hechas tienen su convención. Para las peticiones HTTP, un `@Bean` que herede de `DefaultServerRequestObservationConvention` cambia nombres y etiquetas sin tocar ningún controlador.

</div>

## No observar lo que hace ruido

Prometheus pide `/actuator/prometheus` cada 5 segundos, y cada petición es una observación HTTP: 17.280 al día que no son trabajo de la clínica. Un `ObservationPredicate` decide si una observación se hace o no:

```java
@Bean
ObservationPredicate sinActuator() {
    return (nombre, contexto) -> !(contexto instanceof ServerRequestObservationContext peticion
            && peticion.getCarrier().getRequestURI().startsWith("/actuator"));
}
```

`true`, se observa; `false`, no. Si hay varios, tienen que decir todos que sí.

| | `MeterFilter` | `ObservationPredicate` |
|---|---|---|
| Quita | la métrica | la métrica y la traza |
| Decide con | nombre y etiquetas | el contexto entero |

Para quitar todas las que empiezan por un prefijo no hace falta código: `management.observations.enable.<prefijo>: false`.

<div class="aviso ojo">
<p class="aviso-titulo">Hay dos <code>ServerRequestObservationContext</code></p>

El de Spring MVC está en `org.springframework.http.server.observation`. El otro, en `…server.reactive.observation`, es para WebFlux: si el IDE importa ese, el código no compila o no filtra nada.

</div>

## Comprobarlo en un test

Una métrica rota no se nota hasta que la necesitas. `micrometer-observation-test` trae un registro que guarda las observaciones para mirarlas después:

```xml
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-observation-test</artifactId>
    <scope>test</scope>
</dependency>
```

No hace falta arrancar Spring. Se le pasa al servicio en el constructor, se usa y se pregunta:

```java
TestObservationRegistry observaciones = TestObservationRegistry.create();
// … crear el servicio con ese registro y pedir la analítica

assertThat(observaciones).hasSingleObservationThat()
        .hasNameEqualTo("clinica.laboratorio.peticiones")
        .hasLowCardinalityKeyValue("resultado", "ok")
        .hasHighCardinalityKeyValue("peticion", "LAB-7")
        .hasBeenStopped()
        .doesNotHaveError();
```

<div class="aviso ojo">
<p class="aviso-titulo">Es otro <code>assertThat</code></p>

El de AssertJ no conoce estos métodos. Importa `io.micrometer.observation.tck.TestObservationRegistryAssert.assertThat`.

</div>

Este registro, además, vigila el orden: si paras una observación que no ha empezado, o la paras dos veces, el test falla con `InvalidObservationException`.

<div class="aviso consejo">
<p class="aviso-titulo">Prueba sobre todo el fallo</p>

Es el camino que menos se usa y el que más se va a mirar. Comprueba que `resultado` es `fallo` y que la observación ha terminado.

</div>

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

El contexto y la convención van en `aplicacion.observacion`, al lado del servicio que los usa. El predicado, en `infraestructura.metricas`, porque habla de HTTP.

</div>

## Práctica

Vas a sacar los nombres de `VisitaServicio` y a probar lo que se mide. Parte de lo que dejaste en el capítulo 10.

- [ ] Crea `PeticionLaboratorioContexto` y `PeticionLaboratorioConvencion` en el paquete `aplicacion.observacion`. La convención pone `resultado` en baja cardinalidad y `visita` y `peticion` en alta; `peticion`, solo si el laboratorio ha respondido.
- [ ] Úsalas en `solicitarAnalitica`, en lugar de los nombres escritos a mano.
- [ ] Añade a `MetricasConfiguracion` un `ObservationPredicate` que no observe las peticiones a `/actuator`.
- [ ] Añade `micrometer-observation-test` al `pom.xml`, con `scope` `test`.
- [ ] En `src/test/java`, paquete `aplicacion.servicio`, crea `VisitaServicioObservacionTest` con dos tests: una petición que sale bien y otra en la que el laboratorio lanza `LaboratorioNoDisponibleExcepcion` y la observación termina con error (`hasError()`). El laboratorio puede ser una lambda: `id -> "LAB-7"`.
- [ ] Ejecuta `./mvnw test`. Después rompe la convención a propósito (cambia `resultado` por `estado`), mira cómo falla tu test y déjala como estaba.
- [ ] Arranca la clínica, pide una analítica y mira `/actuator/metrics/http.server.requests`: en `uri` ya no sale ninguna de `/actuator`.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

La convención es la del capítulo, con esta cabecera:

```java
package dev.javacadabra.clinica.aplicacion.observacion;

import io.micrometer.common.KeyValues;
import io.micrometer.observation.Observation;
import io.micrometer.observation.ObservationConvention;
```

El contexto:

```java
package dev.javacadabra.clinica.aplicacion.observacion;

import java.util.UUID;

import io.micrometer.observation.Observation;

public class PeticionLaboratorioContexto extends Observation.Context {

    private final UUID visitaId;
    private String peticion;

    public PeticionLaboratorioContexto(UUID visitaId) {
        this.visitaId = visitaId;
    }

    public UUID getVisitaId() {
        return visitaId;
    }

    public String getPeticion() {
        return peticion;
    }

    public void setPeticion(String peticion) {
        this.peticion = peticion;
    }
}
```

En `VisitaServicio`, la constante `private static final PeticionLaboratorioConvencion CONVENCION = new PeticionLaboratorioConvencion();` y el código de «La convención». El predicado es el del capítulo.

El test:

```java
package dev.javacadabra.clinica.aplicacion.servicio;

import static io.micrometer.observation.tck.TestObservationRegistryAssert.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.aplicacion.mapper.VisitaMapper;
import dev.javacadabra.clinica.aplicacion.puerto.salida.LaboratorioNoDisponibleExcepcion;
import dev.javacadabra.clinica.aplicacion.puerto.salida.LaboratorioPuerto;
import dev.javacadabra.clinica.dominio.modelo.MascotaId;
import dev.javacadabra.clinica.dominio.modelo.Visita;
import dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.MascotaRepositorioEnMemoria;
import dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.VisitaRepositorioEnMemoria;
import io.micrometer.core.instrument.simple.SimpleMeterRegistry;
import io.micrometer.observation.tck.TestObservationRegistry;

class VisitaServicioObservacionTest {

    private final TestObservationRegistry observaciones = TestObservationRegistry.create();
    private final VisitaRepositorioEnMemoria visitas = new VisitaRepositorioEnMemoria();
    private UUID visitaId;

    @BeforeEach
    void programar_una_visita() {
        LocalDateTime ahora = LocalDateTime.of(2027, 1, 15, 10, 0);
        Visita visita = Visita.programar(MascotaId.nuevo(), "Dra. Ruiz", ahora.plusDays(1), "Vacuna", ahora);
        visitas.guardar(visita);
        visitaId = visita.getId().valor();
    }

    @Test
    void una_peticion_que_sale_bien() {
        servicio(id -> "LAB-7").solicitarAnalitica(visitaId);

        assertThat(observaciones).hasSingleObservationThat()
                .hasNameEqualTo("clinica.laboratorio.peticiones")
                .hasLowCardinalityKeyValue("resultado", "ok")
                .hasHighCardinalityKeyValue("visita", visitaId.toString())
                .hasHighCardinalityKeyValue("peticion", "LAB-7")
                .hasBeenStopped()
                .doesNotHaveError();
    }

    @Test
    void una_peticion_que_falla() {
        VisitaServicio servicio = servicio(id -> {
            throw new LaboratorioNoDisponibleExcepcion("El laboratorio no responde");
        });

        assertThatThrownBy(() -> servicio.solicitarAnalitica(visitaId))
                .isInstanceOf(LaboratorioNoDisponibleExcepcion.class);

        assertThat(observaciones).hasSingleObservationThat()
                .hasLowCardinalityKeyValue("resultado", "fallo")
                .doesNotHaveHighCardinalityKeyValueWithKey("peticion")
                .hasBeenStopped()
                .hasError();
    }

    private VisitaServicio servicio(LaboratorioPuerto laboratorio) {
        return new VisitaServicio(visitas, new MascotaRepositorioEnMemoria(), laboratorio, new VisitaMapper(),
                Clock.systemDefaultZone(), new SimpleMeterRegistry(), observaciones);
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué va en el contexto y qué en la convención?</summary>

En el contexto, los datos de esta petición. En la convención, cómo se llaman y si van en baja o en alta cardinalidad.

</details>

<details class="aviso pregunta">
<summary>¿Por qué la convención sabe si la petición ha salido bien?</summary>

Porque Micrometer la llama también al terminar, y entonces el contexto ya tiene el número de petición, o no.

</details>

<details class="aviso pregunta">
<summary>¿En qué se diferencia un <code>ObservationPredicate</code> de un <code>MeterFilter</code>?</summary>

El predicado impide la observación entera: ni métrica ni traza. El filtro solo actúa sobre la métrica.

</details>

<details class="aviso pregunta">
<summary>¿Hace falta arrancar Spring para probar una observación?</summary>

No. Basta con pasarle al servicio un `TestObservationRegistry`.

</details>

<details class="aviso pregunta">
<summary>¿Qué comprueba ese registro sin que se lo pidas?</summary>

El orden: que nadie pare una observación sin empezar ni la pare dos veces.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/11-chuleta.svg" alt="Lo que añade el capítulo 11 a la chuleta" width="700" height="223" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `Observation.Context` | Los datos de una |
| `ObservationConvention` | Nombres y etiquetas |
| `ObservationPredicate` | Decide si se observa |
| `TestObservationRegistry` | Para los tests |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Tests de observaciones](https://docs.micrometer.io/micrometer/reference/observation/testing.html)
- [Componentes de Observation](https://docs.micrometer.io/micrometer/reference/observation/components.html)
- [Observabilidad en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/observability.html)
- Comprobado con Micrometer 1.18.0 y Spring Boot 4.2.0, porque la documentación no lo dice: que la convención se vuelve a leer al terminar y que el predicado quita `/actuator` de `http.server.requests`.

</details>
