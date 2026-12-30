---
title: "Histogramas y percentiles"
description: "Por qué la media engaña, qué es un percentil, publicar el histograma de un temporizador con Spring Boot, calcular percentiles en Prometheus y medir un objetivo de servicio."
sidebar: {"order": 7, "label": "07 · Histogramas y percentiles", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Por qué la media no basta y qué dice un percentil.
- Qué es un histograma y cómo se activa para un temporizador.
- Calcular el percentil 95 en Prometheus.
- Medir qué parte de las peticiones cumple un objetivo.
- Cuánto cuesta un histograma y cómo recortarlo.

</div>

## La media engaña

Diez peticiones al laboratorio: nueve tardan 100 ms y una, 2 segundos. La media es 290 ms, un tiempo que no ha tenido **nadie**. No cuenta que casi todas van bien ni que una va muy mal.

Un **percentil** sí lo cuenta. El percentil 95 (*p95*) es el tiempo que no superan 95 de cada 100 peticiones; las otras 5 tardan más.

| Medida | Qué dice |
|---|---|
| p50 (mediana) | lo que tarda una petición normal |
| p95, p99 | lo que sufren los que peor lo pasan |
| máximo | el peor caso, aunque sea uno solo |

## Dos formas de calcularlo

| | En la aplicación | Con histograma |
|---|---|---|
| Quién calcula | Micrometer | Prometheus |
| Se publica | el percentil ya hecho | cuentas por tramos |
| Sumar etiquetas o copias | — | ✅ |
| Elegir otro percentil después | — | ✅ |

La diferencia importa en cuanto hay dos copias de la clínica: si una tiene un p95 de 100 ms y otra de 900 ms, no hay manera de sacar el p95 de las dos juntas. Con histogramas sí, porque las cuentas se suman. **Con Prometheus, usa el histograma.**

<div class="aviso info">
<p class="aviso-titulo">Qué es un histograma</p>

Una lista de contadores, uno por tramo de tiempo, llamados ***buckets***. Cada uno cuenta las peticiones que han tardado **eso o menos**, así que el último las cuenta todas. Con ellos Prometheus calcula cualquier percentil de forma aproximada.

</div>

## Activarlo

No se toca el código Java. En `application.yml`, por nombre de métrica:

```yaml
management:
  metrics:
    distribution:
      percentiles-histogram:
        clinica.laboratorio.peticiones: true
```

Y en `/actuator/prometheus` aparecen los buckets, con el límite en la etiqueta `le` (*less or equal*, menor o igual), en segundos:

```text
clinica_laboratorio_peticiones_seconds_bucket{resultado="ok",le="0.1"} 5
clinica_laboratorio_peticiones_seconds_bucket{resultado="ok",le="0.2"} 11
clinica_laboratorio_peticiones_seconds_bucket{resultado="ok",le="+Inf"} 24
```

<div class="aviso info">
<p class="aviso-titulo">Ejemplo recortado</p>

Los límites reales no son tan redondos y hay muchos más.

</div>

Once peticiones han tardado 200 ms o menos, y cinco de ellas, 100 ms o menos. `+Inf` es el total.

<div class="aviso ojo">
<p class="aviso-titulo"><code>/actuator/metrics</code> no enseña los buckets</p>

Allí sigue saliendo solo `COUNT`, `TOTAL_TIME` y `MAX`, aunque el histograma esté activado. Míralos en `/actuator/prometheus`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Con el nombre de Prometheus no hace nada</p>

En `application.yml` va el nombre de Micrometer, `clinica.laboratorio.peticiones`. Si escribes `clinica_laboratorio_peticiones_seconds`, no hay error y tampoco histograma.

</div>

Estas propiedades valen para el nombre exacto **y** para los que empiezan por él: `clinica: true` lo activaría en todos los temporizadores de la clínica. `all: true`, en todos los de la aplicación.

## El percentil, en Prometheus

```promql
histogram_quantile(0.95, sum by (le) (rate(clinica_laboratorio_peticiones_seconds_bucket[1m])))
```

Se lee de dentro afuera:

1. `rate(…_bucket[1m])`: cuánto ha crecido cada bucket en el último minuto.
2. `sum by (le)`: junta `ok` y `fallo`, pero conserva los tramos.
3. `histogram_quantile(0.95, …)`: calcula el p95, en segundos.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>le</code> no hay percentil</p>

Si escribes `sum(…)` a secas, los tramos se juntan en uno y el resultado sale vacío. Para separar por otra etiqueta, añádela: `sum by (le, resultado)`.

</div>

## Medir un objetivo

Un percentil responde a «¿cuánto tarda?». Otras veces la pregunta es al revés: «¿cuántas cumplen?». La clínica quiere que el laboratorio conteste en **300 ms o menos**.

<div class="aviso info">
<p class="aviso-titulo">Qué es un SLO</p>

*Service level objective*, objetivo de nivel de servicio: lo que te propones cumplir, con un número. «El 90 % de las peticiones, en 300 ms o menos».

</div>

Para contarlas bien hace falta un bucket **justo** en 300 ms. Se pide con `slo`:

```yaml
management:
  metrics:
    distribution:
      slo:
        clinica.laboratorio.peticiones: 300ms
```

Y la parte que cumple es una división, las de 300 ms o menos entre todas:

```promql
sum(rate(clinica_laboratorio_peticiones_seconds_bucket{le="0.3"}[5m]))
  / sum(rate(clinica_laboratorio_peticiones_seconds_count[5m]))
```

Un 0,75 significa que tres de cada cuatro cumplen. Eso sale aquí, porque el laboratorio simulado tarda entre 0 y 400 ms al azar.

<div class="aviso consejo">
<p class="aviso-titulo"><code>slo</code> vale también sin histograma</p>

Si solo te interesa el objetivo, pon `slo` sin `percentiles-histogram`: se publican el bucket de 300 ms y `+Inf`, y nada más.

</div>

## Lo que cuesta

Cada bucket es una serie más que Prometheus guarda, y se repite por cada combinación de etiquetas. Un temporizador va por defecto de 1 ms a 30 segundos: 69 series por combinación. Si sabes que el laboratorio nunca tarda más de 2 segundos, dilo:

```yaml
management:
  metrics:
    distribution:
      maximum-expected-value:
        clinica.laboratorio.peticiones: 2s
```

Quedan 52 por combinación: 104 entre `ok` y `fallo`. Una petición más lenta no se pierde: cuenta en `+Inf`, pero ya no sabes cuánto tardó.

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

Hasta ahora el laboratorio respondía al instante y todos los percentiles serían casi cero. En la práctica le añades una espera al azar para que haya algo que medir.

</div>

<div class="aviso consejo">
<p class="aviso-titulo">Activa el histograma solo donde lo mires</p>

Uno en `http.server.requests` se multiplica por cada ruta, método y código de respuesta. Empieza por las operaciones que te importan.

</div>

## Práctica

Vas a hacer que el laboratorio tarde y a medir cuánto. Parte de lo que dejaste en el capítulo 06.

- [ ] En `LaboratorioSimulado`, añade al constructor un parámetro `Duration tardanzaMaxima`, antes del `MeterRegistry`, con esta anotación. El `:0ms` es el valor si la propiedad no está:

  ```java
  @Value("${clinica.laboratorio.tardanza-maxima:0ms}") Duration tardanzaMaxima
  ```

- [ ] En `solicitarAnalitica`, después de contar la petición y **antes** de decidir si falla, espera un tiempo al azar entre 0 y `tardanzaMaxima`.
- [ ] En `application.yml`, al lado de `fallar-cada`, pon `tardanza-maxima: 400ms`.
- [ ] Publica el histograma de `clinica.laboratorio.peticiones`, con un bucket en 300 ms y un máximo esperado de 2 segundos.
- [ ] Arranca la clínica y Prometheus, y haz peticiones durante un par de minutos con el bloque del capítulo 06 (la mascota y la visita también, porque la clínica ha arrancado de nuevo), pero con `seq 240` y `sleep 0.5`.
- [ ] Consulta en Prometheus el p50 y el p95: salen cerca de 0,2 y de 0,4 segundos.
- [ ] Consulta qué parte de las peticiones cumple los 300 ms: sale cerca de 0,75.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `LaboratorioSimulado`, con `import java.time.Duration;` e `import java.util.concurrent.ThreadLocalRandom;`, un campo `private final Duration tardanzaMaxima;` que se asigna en el constructor, y:

```java
    @Override
    public String solicitarAnalitica(VisitaId visitaId) {
        int numero = peticiones.incrementAndGet();
        esperar();
        if (fallarCada > 0 && numero % fallarCada == 0) {
            // … igual que antes
        }
        // … igual que antes
    }

    private void esperar() {
        try {
            Thread.sleep(ThreadLocalRandom.current().nextLong(tardanzaMaxima.toMillis() + 1));
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
```

En `application.yml`:

```yaml
clinica:
  laboratorio:
    fallar-cada: 3
    tardanza-maxima: 400ms

management:
  metrics:
    distribution:
      percentiles-histogram:
        clinica.laboratorio.peticiones: true
      slo:
        clinica.laboratorio.peticiones: 300ms
      maximum-expected-value:
        clinica.laboratorio.peticiones: 2s
```

`distribution` va dentro del `metrics` que ya tenías, al lado de `tags`: si repites `metrics:` o `management:` en el mismo archivo, la aplicación no arranca.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué significa que el p95 sea de 400 ms?</summary>

Que 95 de cada 100 peticiones tardan 400 ms o menos, y las otras 5, más.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se pueden combinar los p95 de dos copias de la clínica?</summary>

Porque un percentil ya calculado no guarda cuántas peticiones hay en cada tramo. Los buckets de un histograma sí, y se pueden sumar.

</details>

<details class="aviso pregunta">
<summary>¿Qué cuenta el bucket con <code>le=&quot;0.2&quot;</code>?</summary>

Las peticiones que han tardado 200 ms **o menos**, incluidas las de los buckets anteriores.

</details>

<details class="aviso pregunta">
<summary>¿Para qué sirve <code>slo: 300ms</code> si ya hay histograma?</summary>

Para que haya un bucket justo en 300 ms. Así se cuenta sin aproximar cuántas cumplen.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace <code>maximum-expected-value</code>?</summary>

Quita los buckets por encima de ese valor: menos series que guardar. Las peticiones más lentas cuentan en `+Inf`.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `percentiles-histogram` | Publica los buckets |
| `slo: 300ms` | Bucket justo ahí |
| `maximum-expected-value` | Recorta los buckets |
| `le="0.3"` | Las de 300 ms o menos |
| `histogram_quantile()` | Calcula el percentil |
| `sum by (le)` | Junta sin perder tramos |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Histogramas y percentiles](https://docs.micrometer.io/micrometer/reference/concepts/histogram-quantiles.html)
- [Micrometer Prometheus](https://docs.micrometer.io/micrometer/reference/implementations/prometheus.html)
- [Métricas en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/metrics.html)
- Comprobado con Micrometer 1.18.0 y Spring Boot 4.2.0, porque la documentación no lo dice: el número de buckets, por defecto y con un máximo de 2 segundos (la documentación dice que el límite por defecto es de 1 minuto, con 73 buckets; con Prometheus son 30 segundos y 69), que `/actuator/metrics` no los enseña, que `slo` sin histograma publica solo su bucket y `+Inf`, y que el nombre de Prometheus en las propiedades no activa nada.

</details>
