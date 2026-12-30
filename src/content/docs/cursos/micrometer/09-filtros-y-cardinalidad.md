---
title: "Filtros y cardinalidad"
description: "Decidir qué se mide y con cuántas etiquetas: apagar métricas por propiedad, MeterFilter para negar, transformar y limitar, y el detector que avisa cuando una etiqueta se desborda."
sidebar: {"order": 9, "label": "09 · Filtros y cardinalidad", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Apagar las métricas que nadie mira.
- Qué puede hacer un `MeterFilter` y cómo se añade en Spring Boot.
- Poner un tope a los valores de una etiqueta.
- Activar un detector que avisa cuando una métrica se desborda.

</div>

## El problema

Cada combinación de nombre y etiquetas es una serie, y Prometheus guarda todas. Una etiqueta con cinco especies da cinco series. Una con el identificador de la visita da una por visita, para siempre, y ocupa memoria en la clínica y en Prometheus.

<div class="aviso info">
<p class="aviso-titulo">Qué es la cardinalidad</p>

Cuántos valores distintos puede tener una etiqueta. *Baja*: pocos y conocidos, como la especie o el código HTTP. *Alta*: sin límite, como un identificador, un correo o cualquier texto que escriba una persona.

</div>

La mejor solución es no poner esas etiquetas. Pero a veces la métrica es de una biblioteca, o alguien la necesita de verdad. Para eso están los filtros.

## Apagar lo que no miras

Para quitar métricas enteras basta una propiedad con el principio del nombre:

```yaml
management:
  metrics:
    enable:
      jvm.classes: false
```

`jvm.classes.loaded` y las demás que empiezan por `jvm.classes` dejan de existir: `/actuator/metrics/jvm.classes.loaded` da un 404. El resto de la JVM sigue igual.

## MeterFilter

Un `MeterFilter` mira cada métrica **cuando se crea** y puede hacer tres cosas:

| Qué hace | Ejemplo |
|---|---|
| Negar o aceptar | `MeterFilter.denyNameStartsWith("jvm")` |
| Transformar | `MeterFilter.ignoreTags("sala")` |
| Configurar histogramas | `MeterFilter.maxExpected(…)` |

En Spring Boot se declara un `@Bean` y se aplica a todas las métricas:

```java
@Bean
MeterFilter sinSala() {
    return MeterFilter.ignoreTags("sala");
}
```

<div class="aviso info">
<p class="aviso-titulo">Dos que ya has usado sin verlos</p>

Las etiquetas comunes del capítulo 03 y las propiedades de histogramas del 07 son filtros que Spring Boot crea por ti.

</div>

Otros que conviene conocer:

- **`replaceTagValues`**: cambia los valores de una etiqueta. Sirve para juntar muchos en pocos, como convertir cada código postal en su provincia.
- **`renameTag`**: cambia el nombre de una etiqueta en las métricas que empiezan por un prefijo.
- **`denyUnless`**: niega todo menos lo que cumpla una condición. Para sistemas de pago en los que cada serie cuesta dinero.

<div class="aviso info">
<p class="aviso-titulo">Negar no rompe el código</p>

Si un filtro niega un contador, `metricas.counter(…)` devuelve uno que no hace nada. `increment()` sigue funcionando y no cuenta.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">El orden importa</p>

Los filtros se aplican uno detrás de otro, y el primero que acepta o niega decide. Si tienes varios, ordénalos con `@Order`.

</div>

## Un tope para una etiqueta

En el capítulo 03 el veterinario se quedó fuera de las etiquetas, porque su nombre lo escribe quien programa la visita: «Dra. Ruiz», «Dra Ruiz» y «ruiz» serían tres series. Pero ahora la clínica pide las visitas de cada uno. Son cuatro o cinco personas, así que se puede hacer **con un tope**, por si alguien escribe otra cosa:

```java
@Bean
MeterFilter limiteDeVeterinarios() {
    return MeterFilter.maximumAllowableTags("clinica.visitas.veterinario", "veterinario", 10,
            MeterFilter.deny());
}
```

Los cuatro argumentos: el principio del nombre de la métrica, la etiqueta, cuántos valores distintos se admiten y qué hacer con los siguientes. Los diez primeros desde que arranca la clínica se cuentan siempre; el undécimo se niega.

<div class="aviso info">
<p class="aviso-titulo">El tope no arregla los nombres</p>

«Dra. Ruiz» y «Dra Ruiz» siguen siendo dos valores y ocupan dos huecos de los diez. Lo que de verdad lo arregla es que el veterinario se elija de una lista, o unificar el nombre antes de contar.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">El undécimo desaparece sin avisar</p>

No hay error ni línea en el log: sus visitas faltan en esta métrica. Es un cinturón de seguridad para que un error no llene Prometheus, no una forma de elegir a quién se mide. Por eso la métrica lleva **otro nombre**: `clinica.visitas.programadas` sigue contándolas todas.

</div>

## Un detector que avisa

El tope protege una métrica que ya conoces. Para las que no, `HighCardinalityTagsDetector` cuenta cada poco cuántas series comparten nombre y escribe un aviso en el log si pasan de un umbral.

Se activa sobre el registro. En Spring Boot, con un `MeterRegistryCustomizer`, que configura el registro antes de que se use:

```java
@Bean
MeterRegistryCustomizer<MeterRegistry> detectorDeCardinalidad() {
    return registro -> registro.config().withHighCardinalityTagsDetector(
            r -> new HighCardinalityTagsDetector.Builder(r)
                    .threshold(100)
                    .delay(Duration.ofMinutes(1))
                    .build());
}
```

Al arrancar, el log dice que está en marcha:

```text
Starting HighCardinalityTagsDetector with threshold: 100 and delay: PT1M
```

Y si una métrica pasa de cien series, sale un aviso. Este es el de nuestro contador **sin** el tope, con 150 nombres distintos:

```text
WARN … clinica.visitas.veterinario has 150 meters, which seems to have high cardinality tags (threshold: 100 meters).
```

<div class="aviso ojo">
<p class="aviso-titulo">Solo avisa la primera vez</p>

Escribe **un** aviso desde que arranca la clínica. Si después se desborda otra métrica, sale en nivel DEBUG, que normalmente no se ve. Y solo avisa: no quita nada.

</div>

| | Tope | Detector |
|---|---|---|
| Vigila | una métrica | todas |
| Al pasarse | deja de medir | escribe en el log |
| Avisa | — | ✅ |

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

Los dos van en una clase de configuración de `infraestructura`. Ni el dominio ni `VisitaServicio` saben que hay límites.

</div>

## Práctica

Vas a contar las visitas por veterinario sin que se desborden. Parte de lo que dejaste en el capítulo 08.

- [ ] En `VisitaServicio.programar`, justo después de sumar en `programadas`, suma uno al contador `clinica.visitas.veterinario` con la etiqueta `veterinario`.
- [ ] Crea la clase `MetricasConfiguracion` en el paquete `infraestructura.metricas`, con `@Configuration`.
- [ ] Añade un `MeterFilter` que admita como mucho 10 veterinarios en esa métrica y niegue los demás.
- [ ] Añade el detector, con un umbral de 100 y una comprobación cada minuto.
- [ ] En `application.yml`, apaga las métricas que empiezan por `jvm.classes`.
- [ ] Arranca la clínica y programa una visita con cada uno de estos quince veterinarios. Antes registra la mascota con las tres primeras órdenes del bloque del capítulo 06, porque la clínica ha arrancado de nuevo:

  ```bash
  for i in $(seq 15); do curl -s $api/visitas -H "$json" -d '{"mascotaId": "'$mascota'",
    "veterinario": "Vet '$i'", "fechaHora": "2027-06-02T10:00:00", "motivo": "Vacuna"}'; echo; done
  ```

- [ ] Mira `/actuator/metrics/clinica.visitas.veterinario`: la etiqueta tiene 10 valores y `COUNT` vale 10. `clinica.visitas.programadas` ha sumado las 15.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `VisitaServicio.programar`:

```java
        programadas.get(mascota.getEspecie()).increment();
        metricas.counter("clinica.visitas.veterinario", "veterinario", visita.getVeterinario()).increment();
```

La clase nueva:

```java
package dev.javacadabra.clinica.infraestructura.metricas;

import java.time.Duration;

import org.springframework.boot.micrometer.metrics.autoconfigure.MeterRegistryCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import io.micrometer.core.instrument.HighCardinalityTagsDetector;
import io.micrometer.core.instrument.MeterRegistry;
import io.micrometer.core.instrument.config.MeterFilter;

@Configuration
class MetricasConfiguracion {

    private static final int MAX_VETERINARIOS = 10;

    @Bean
    MeterFilter limiteDeVeterinarios() {
        return MeterFilter.maximumAllowableTags("clinica.visitas.veterinario", "veterinario", MAX_VETERINARIOS,
                MeterFilter.deny());
    }

    @Bean
    MeterRegistryCustomizer<MeterRegistry> detectorDeCardinalidad() {
        return registro -> registro.config().withHighCardinalityTagsDetector(
                r -> new HighCardinalityTagsDetector.Builder(r).threshold(100).delay(Duration.ofMinutes(1)).build());
    }
}
```

Y en `application.yml`, dentro de `management.metrics`:

```yaml
    enable:
      jvm.classes: false
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué es una etiqueta de alta cardinalidad?</summary>

La que puede tener un número de valores sin límite, como un identificador o un texto libre. Cada valor crea una serie nueva.

</details>

<details class="aviso pregunta">
<summary>¿Cómo quitas todas las métricas que empiezan por <code>jvm.classes</code>?</summary>

Con `management.metrics.enable.jvm.classes: false`.

</details>

<details class="aviso pregunta">
<summary>¿Qué pasa en tu código si un filtro niega un contador?</summary>

Nada: recibe un contador que no hace nada, e `increment()` no falla.

</details>

<details class="aviso pregunta">
<summary>Con el tope de 10, ¿qué ocurre con las visitas del undécimo veterinario?</summary>

Que no se cuentan en `clinica.visitas.veterinario`, y nadie avisa. En `clinica.visitas.programadas` sí están.

</details>

<details class="aviso pregunta">
<summary>¿El detector impide que una métrica se desborde?</summary>

No. Escribe un aviso en el log la primera vez que alguna se pasa, y ya está.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `metrics.enable.x: false` | Apaga por prefijo |
| `@Bean MeterFilter` | Se aplica a todas |
| `deny… · accept…` | Quita o deja |
| `ignoreTags("sala")` | Quita una etiqueta |
| `maximumAllowableTags` | Tope de valores |
| `…TagsDetector` | Avisa en el log |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Filtros de meters](https://docs.micrometer.io/micrometer/reference/concepts/meter-filters.html)
- [Detector de etiquetas de alta cardinalidad](https://docs.micrometer.io/micrometer/reference/concepts/high-cardinality-tags-detector.html)
- [Métricas en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/metrics.html)
- Comprobado con Micrometer 1.18.0 y Spring Boot 4.2.0, porque la documentación no lo dice: que los diez primeros valores siguen contando después del tope, que el undécimo no deja aviso, los mensajes del detector y que solo escribe uno en WARN aunque se desborden varias métricas.

</details>
