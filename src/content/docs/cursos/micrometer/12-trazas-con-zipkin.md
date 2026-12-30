---
title: "Trazas con Zipkin"
description: "Seguir una petición concreta de principio a fin: trazas, spans y Zipkin con Docker, a partir de las observaciones que ya tienes y sin tocar el código Java."
sidebar: {"order": 12, "label": "12 · Trazas con Zipkin", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué pregunta responde una traza que una métrica no puede.
- Qué son un span, su padre y el identificador de traza.
- Enviar las trazas de la clínica a Zipkin sin tocar el código.
- Leer una traza y buscar la de una visita.
- Qué es el muestreo y por qué faltan trazas al principio.

</div>

## Métricas y trazas

La gráfica dice que hoy fallan un tercio de las peticiones al laboratorio. Pero Ana llama porque **su** analítica no ha salido. La métrica no sabe quién es Ana.

| | Métrica | Traza |
|---|---|---|
| Habla de | todas las peticiones | una petición |
| Responde a | ¿cuántas?, ¿cuánto tardan? | ¿qué ha pasado en esta? |
| Lleva identificadores | — | ✅ |

<div class="aviso info">
<p class="aviso-titulo">Las palabras de las trazas</p>

Un ***span*** es un tramo de trabajo con principio y fin: atender una petición HTTP, llamar al laboratorio. Una **traza** es el conjunto de spans de una misma petición, y todos comparten su **identificador de traza** (*trace ID*). Un span hecho dentro de otro es su **hijo**.

</div>

Cuando una petición pasa por varias aplicaciones, la traza las une todas. La clínica es una sola, y aun así sirve: enseña qué parte del tiempo se va en el laboratorio.

## Dos piezas

- **Micrometer Tracing** convierte las observaciones en spans. Es una fachada: por debajo, los crea y los envía una biblioteca, aquí **Brave**. Tu código no cambia: las observaciones de los capítulos 10 y 11 ya lo describen todo.
- **Zipkin** recibe los spans, los guarda y los dibuja.

<div class="aviso info">
<p class="aviso-titulo">Qué es Zipkin</p>

Un programa de código abierto para guardar y consultar trazas. A diferencia de Prometheus, no viene a buscarlas: **es la aplicación quien se las envía**. Existen otros, como Jaeger o Grafana Tempo.

</div>

Una sola dependencia trae lo necesario:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-zipkin</artifactId>
</dependency>
```

Y Zipkin, en `compose.yaml`, al lado de Prometheus y Grafana:

```yaml
  zipkin:
    image: openzipkin/zipkin:3.6.1
    ports:
      - "9411:9411"
```

No hay que decirle a la clínica dónde está: por defecto envía a `http://localhost:9411/api/v2/spans`. Aquí `localhost` sí vale, porque la clínica corre en tu equipo y no en un contenedor. Para otra dirección, `management.tracing.export.zipkin.endpoint`.

<div class="aviso info">
<p class="aviso-titulo">OpenTelemetry</p>

Spring Boot admite también OpenTelemetry, con `spring-boot-starter-opentelemetry`. En lugar de Brave, los spans los crea y envía él; tus observaciones se quedan igual.

</div>

## El muestreo

```yaml
management:
  tracing:
    sampling:
      probability: 1.0
```

<div class="aviso ojo">
<p class="aviso-titulo">Por defecto solo se envía una de cada diez</p>

Guardar todas las trazas de una aplicación con mucho uso cuesta espacio, así que Spring Boot envía el 10 %. Haces tres peticiones, no sale ninguna y parece que está roto. En tu equipo, pon `1.0`.

</div>

Las métricas no se muestrean: cuentan todas las peticiones, tengan traza o no.

## Leer una traza

Abre [localhost:9411](http://localhost:9411) y pulsa *Run Query* (si tu navegador está en español, *Ejecutar Consulta*). Cada línea es una traza; con *Show* la abres.

<a class="ampliar" href="/img/cursos/micrometer/12-trazas-con-zipkin/zipkin.png"><img src="/img/cursos/micrometer/12-trazas-con-zipkin/zipkin.png" alt="Una traza en Zipkin con la petición HTTP y, dentro, la petición al laboratorio" width="700" height="409" loading="lazy" /></a>

*Dos spans: arriba la petición HTTP, abajo la petición al laboratorio, que es su hija y se lleva casi todo el tiempo.*

De dónde sale cada cosa:

| En Zipkin | En tu código |
|---|---|
| Nombre del span | `getContextualName` |
| *Tags* | baja **y** alta cardinalidad |
| El hijo dentro del padre | nadie: Micrometer lo sabe |
| `error` | el mensaje de la excepción |

Aquí aparece por fin `visita`. Con el botón **+**, elige *tagQuery* y escribe `visita=` con el identificador: salen solo las trazas de esa visita.

<div class="aviso ojo">
<p class="aviso-titulo">La petición HTTP que acaba en 503 no sale marcada como error</p>

La clínica convierte la excepción en una respuesta, así que Spring la da por atendida: el span HTTP lleva `status: 503`, sin `error`. El que está marcado es el del laboratorio, donde falló de verdad.

</div>

## Si quien llama ya trae una traza

La cabecera `traceparent` lleva el identificador de una aplicación a otra. Si la petición la trae, la clínica sigue esa traza; si no, empieza una:

```bash
curl -s -X POST $api/visitas/$visita/analitica \
  -H 'traceparent: 00-0af7651916cd43dd8448eb211c80319c-b7ad6b7169203331-01'
```

El segundo trozo es el identificador de la traza y el tercero, el del span que llama. El `01` final pide que se guarde. `api` y `visita` son las del bloque del capítulo 06. Como el identificador está escrito a mano, si repites la orden todas las peticiones caen en la misma traza.

<div class="aviso ojo">
<p class="aviso-titulo">Para llamar a otros, usa el builder de Spring</p>

Si la clínica llamara a un laboratorio de verdad por HTTP, la cabecera se enviaría sola, pero solo con un `RestClient` creado desde el `RestClient.Builder` que da Spring Boot (`spring-boot-starter-restclient`). Con `RestClient.create()` la traza se corta ahí.

</div>

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

El laboratorio es simulado y vive en la misma aplicación. Por eso todas las trazas tienen un solo servicio.

</div>

## Práctica

Vas a ver las peticiones de la clínica una a una. Parte de lo que dejaste en el capítulo 11.

- [ ] Añade `spring-boot-starter-zipkin` al `pom.xml`.
- [ ] Pon la probabilidad de muestreo a `1.0` en `application.yml`.
- [ ] Añade Zipkin al `compose.yaml` y arráncalo con `docker compose up -d`.
- [ ] Arranca la clínica, programa una visita y pide tres analíticas.
- [ ] En [localhost:9411](http://localhost:9411), pulsa *Run Query* y abre la que ha fallado. ¿Qué parte del tiempo se va en el laboratorio? ¿Qué span lleva el error?
- [ ] Busca las trazas de tu visita con *tagQuery*.
- [ ] Pide una analítica con la cabecera `traceparent` del capítulo y pega ese identificador de traza en *Search by trace ID*.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

La dependencia, el servicio de `compose.yaml` y la propiedad son los del capítulo. No hay que tocar ningún archivo Java.

En la traza que falla, casi todo el tiempo es del span «pedir analítica», y es él quien lleva `error: El laboratorio no responde`.

Zipkin guarda las trazas en memoria: `docker compose down` las borra.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué responde una traza que no puede responder una métrica?</summary>

Qué ha pasado en una petición concreta. La métrica junta todas.

</details>

<details class="aviso pregunta">
<summary>¿Qué comparten todos los spans de una traza?</summary>

El identificador de traza. Cada span tiene además el suyo, y el de su padre si lo tiene.

</details>

<details class="aviso pregunta">
<summary>¿Quién envía las trazas a Zipkin?</summary>

La propia aplicación. Con las métricas es al revés: Prometheus viene a buscarlas.

</details>

<details class="aviso pregunta">
<summary>Has hecho tres peticiones y no hay ninguna traza. ¿Qué miras primero?</summary>

El muestreo: por defecto se envía una de cada diez.

</details>

<details class="aviso pregunta">
<summary>¿Qué hay que cambiar en el código Java para tener trazas?</summary>

Nada, si ya usas observaciones: Micrometer Tracing las convierte en spans.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/12-chuleta.svg" alt="Lo que añade el capítulo 12 a la chuleta" width="700" height="223" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `starter-zipkin` | Envía las trazas |
| `sampling.probability` | Cuántas se envían |
| `traceparent` | Sigue la de quien llama |
| `localhost:9411` | Donde se miran |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Compatibilidad con el trazado](https://docs.micrometer.io/tracing/reference/index.html)
- [Glosario de las trazas](https://docs.micrometer.io/tracing/reference/glossary.html)
- [Trazas en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/tracing.html)
- La cabecera `traceparent`, en inglés: [Trace Context, del W3C](https://www.w3.org/TR/trace-context/).
- Comprobado con Micrometer Tracing 1.8.0, Spring Boot 4.2.0 y Zipkin 3.6.1, porque la documentación no lo dice: los nombres y etiquetas de los spans de la clínica, que el span HTTP de un 503 no lleva `error` y que se sigue la traza de `traceparent`.

</details>
