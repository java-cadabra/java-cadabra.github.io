---
title: "Primeros pasos con Micrometer"
description: "Qué es una métrica, qué hacen Micrometer y Actuator, y cómo ver las métricas que Spring Boot ya recoge de la clínica."
sidebar: {"order": 1, "label": "01 · Primeros pasos con Micrometer", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es una métrica y en qué se diferencia de un log.
- Qué parte hace Micrometer y cuál hace Spring Boot.
- Ver cuántas peticiones recibe tu aplicación y cuánto tardan, sin escribir código.
- Filtrar una métrica por sus etiquetas.
- Publicar solo los endpoints que necesitas.

</div>

## Qué es una métrica

Una métrica es **un número sobre tu aplicación que cambia con el tiempo**: peticiones recibidas, memoria usada, segundos que tarda el laboratorio.

Un log cuenta un hecho concreto. Una métrica resume muchos:

| Pregunta | Dónde se responde |
|---|---|
| ¿Qué pasó con la visita de Luna? | Log |
| ¿Cuántas visitas se han programado? | Métrica |
| ¿Por dónde pasó una petición que tardó mucho? | Traza |

Los logs, las métricas y las trazas son las tres fuentes habituales de la **observabilidad**: saber qué le pasa a una aplicación mirándola desde fuera. Aquí empezamos por las métricas; las trazas llegan en el capítulo 12.

## Quién hace qué

**Micrometer** es la biblioteca con la que se mide. Es una **fachada**: tu código usa siempre la misma API y, por debajo, los datos van al sistema de monitorización que elijas. Es la misma idea que SLF4J con los logs: escribes `log.info(…)` y no te importa si detrás está Logback.

**Spring Boot Actuator** lo conecta todo: configura Micrometer, mide por su cuenta lo habitual y publica los resultados por HTTP.

<pre class="mermaid">flowchart LR
  A[&quot;Tu código&lt;br&gt;y Spring&quot;] --&gt; B[&quot;Micrometer&lt;br&gt;MeterRegistry&quot;]
  B --&gt; C[&quot;En memoria&lt;br&gt;/actuator/metrics&quot;]
  B -. &quot;capítulo 06&quot; .-&gt; D[&quot;Prometheus&quot;]</pre>

*Tu código mide contra Micrometer; a dónde van los datos se decide aparte.*

Dos nombres que salen en todas partes:

- **Meter**: el objeto que mide. Hay varios tipos: `Counter` cuenta, `Gauge` da un valor actual y `Timer` mide cuántas veces ocurre algo y cuánto tarda.
- **Registro** (`MeterRegistry`): donde se crean y se guardan los meters. Cada sistema de monitorización tiene el suyo.

<div class="aviso info">
<p class="aviso-titulo">Dónde se guardan ahora</p>

Si no hay ningún otro registro configurado, Spring Boot usa uno sencillo, **en memoria**. Guarda el último valor y no lo envía a ningún sitio: al reiniciar, todo vuelve a cero. Es suficiente para aprender.

</div>

## Instalarlo

Basta con el starter de Actuator, que ya trae Micrometer. La versión la pone Spring Boot.

<div class="pestanas">

<p class="pestana-titulo">Maven (pom.xml)</p>

En `<dependencies>`:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-actuator</artifactId>
</dependency>
```

<p class="pestana-titulo">Gradle (build.gradle)</p>

```groovy
dependencies {
    implementation 'org.springframework.boot:spring-boot-starter-actuator'
}
```

</div>

<!-- /pestañas -->

## Publicar las métricas

Actuator ofrece varios **endpoints**, direcciones que cuentan algo de la aplicación. Por defecto solo publica por HTTP `/actuator/health`, que dice si está viva. El de métricas hay que pedirlo en `application.yml`:

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,metrics
```

<div class="aviso ojo">
<p class="aviso-titulo">Un 404 en <code>/actuator/metrics</code>: falta publicarlo</p>

Si falta esa propiedad, la aplicación arranca sin avisar de nada y las métricas dan un 404:

```json
{"status":404,"error":"Not Found","path":"/actuator/metrics"}
```

Ante un 404 en `/actuator/…`, mira primero `exposure.include`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">La lista sustituye a la anterior, no se suma</p>

La lista **sustituye** a la que había, no se suma. Con `include: metrics` a secas desaparece `/actuator/health`, y quien lo use para saber si la aplicación está viva dejará de verla.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">No publiques todos los endpoints con <code>&quot;*&quot;</code></p>

Verás muchos ejemplos con `include: "*"`, que lo publica todo. Los endpoints pueden enseñar información delicada: `env`, por ejemplo, cuenta la configuración de la aplicación. Publica solo los que uses.

</div>

## La lista de métricas

Con la aplicación en marcha, `/actuator/metrics` da los nombres. En la clínica son más de cincuenta, y no has escrito ni una línea para medirlas:

```json
{
  "names": [
    "application.started.time",
    "disk.free",
    "http.server.requests",
    "jvm.memory.used",
    "jvm.threads.live",
    "logback.events",
    "process.uptime",
    "tomcat.sessions.active.current"
  ]
}
```

*Recortada: hay más de la JVM, de Tomcat, de los hilos y del sistema.*

Para ver una, añade su nombre:

```bash
curl -s localhost:8080/actuator/metrics/jvm.memory.used | jq
```

## Las peticiones HTTP

La más útil para empezar es `http.server.requests`: Spring Boot mide **todas las peticiones** que atienden tus controladores. Después de usar un poco la clínica:

```json
{
  "name": "http.server.requests",
  "baseUnit": "seconds",
  "measurements": [
    { "statistic": "COUNT", "value": 10.0 },
    { "statistic": "TOTAL_TIME", "value": 0.117 },
    { "statistic": "MAX", "value": 0.063 }
  ],
  "availableTags": [
    { "tag": "method", "values": ["POST", "GET"] },
    { "tag": "uri", "values": ["/mascotas", "/visitas", "/visitas/{id}/analitica"] },
    { "tag": "status", "values": ["200", "201", "409", "503"] },
    { "tag": "outcome", "values": ["SUCCESS", "CLIENT_ERROR", "SERVER_ERROR"] }
  ]
}
```

*Con los números redondeados y sin todas las etiquetas.*

- `COUNT`: cuántas peticiones ha habido.
- `TOTAL_TIME`: los segundos que suman entre todas. La media es `TOTAL_TIME / COUNT`: aquí, unos 12 milisegundos.
- `MAX`: la más lenta de un rato reciente, no la de toda la vida de la aplicación.

Fíjate en la `uri`: pone `/visitas/{id}/analitica`, con el hueco, y no una dirección por cada visita. Si no, habría una métrica distinta por cada identificador.

## Filtrar por etiquetas

Las **etiquetas** (*tags*) parten una métrica en trozos. Se filtra con `?tag=CLAVE:VALOR`. ¿Cuántas peticiones han acabado en un 503?

```bash
curl -s 'localhost:8080/actuator/metrics/http.server.requests?tag=status:503' | jq
```

```json
{
  "name": "http.server.requests",
  "measurements": [
    { "statistic": "COUNT", "value": 1.0 }
  ],
  "availableTags": [
    { "tag": "uri", "values": ["/visitas/{id}/analitica"] }
  ]
}
```

*Recortada: salen también `method`, `outcome` y otras etiquetas.*

Una, y la `uri` dice cuál: la del laboratorio. Para poner más filtros se repite el parámetro: `?tag=status:503&tag=method:POST`. Las comillas de la orden hacen falta porque `?` y `&` significan algo en el terminal.

<div class="aviso ojo">
<p class="aviso-titulo">Sin peticiones, la métrica todavía no existe</p>

Una métrica de peticiones no existe hasta que llega la primera. Nada más arrancar, `/actuator/metrics/http.server.requests` da un 404 aunque todo esté bien. Haz una petición y vuelve a mirar.

</div>

<div class="aviso info">
<p class="aviso-titulo">Esto no es un sistema de monitorización</p>

`/actuator/metrics` sirve para mirar y diagnosticar. La guía dice que no se use como backend de métricas en producción: no guarda la historia, solo el valor de ahora. De eso se encarga Prometheus, en el capítulo 06.

</div>

## Práctica

Vas a añadir Actuator a la clínica y a buscar en las métricas el fallo del laboratorio.

- [ ] Clona [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales), ábrelo y crea tu rama desde la etiqueta `base-1`: `git switch -c tutorial/micrometer base-1`.
- [ ] Ejecuta `./mvnw test` antes de tocar nada: 6 tests en verde.
- [ ] Añade al `pom.xml` la dependencia `spring-boot-starter-actuator`, sin versión.
- [ ] Arranca con `./mvnw spring-boot:run` y abre `http://localhost:8080/actuator/metrics`: da un 404.
- [ ] Publica `health` y `metrics` en `src/main/resources/application.yml`. Reinicia y vuelve a abrirla.
- [ ] En otro terminal, registra una mascota, prográmale una visita y pide tres analíticas. La tercera falla:

  ```bash
  api=http://localhost:8080
  json='Content-Type: application/json'

  mascota=$(curl -s $api/mascotas -H "$json" -d '{"nombre": "Luna", "especie": "PERRO",
    "fechaNacimiento": "2024-05-10", "nombrePropietario": "Ana", "telefono": "600000000"}' | jq -r .id)

  visita=$(curl -s $api/visitas -H "$json" -d '{"mascotaId": "'$mascota'", "veterinario": "Dra. Ruiz",
    "fechaHora": "2027-06-01T10:00:00", "motivo": "Vacuna"}' | jq -r .id)

  for i in 1 2 3; do curl -s -X POST $api/visitas/$visita/analitica; echo; done
  ```

- [ ] Busca en `http.server.requests` cuántas peticiones han terminado en 503 y de qué `uri` son.
- [ ] Para la aplicación, arráncala otra vez y mira la misma métrica: da un 404, porque los datos estaban en memoria. Si repites la consulta ya responde, pero solo con la petición que acabas de hacer.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En el `pom.xml`, dentro de `<dependencies>`:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-actuator</artifactId>
</dependency>
```

Y al final de `application.yml`:

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,metrics
```

La consulta es `/actuator/metrics/http.server.requests?tag=status:503`: una petición, de `/visitas/{id}/analitica`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿En qué se diferencia una métrica de un log?</summary>

El log cuenta un hecho concreto; la métrica es un número que resume muchos.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace Micrometer y qué hace Actuator?</summary>

Micrometer es la API con la que se mide, igual sea cual sea el destino. Actuator la configura, mide lo habitual y publica los datos por HTTP.

</details>

<details class="aviso pregunta">
<summary>Has añadido Actuator y <code>/actuator/metrics</code> da un 404. ¿Por qué?</summary>

Porque por defecto solo se publica `health`. Falta `metrics` en `management.endpoints.web.exposure.include`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no conviene <code>include: &quot;*&quot;</code>?</summary>

Porque publica también endpoints con información delicada, como `env`.

</details>

<details class="aviso pregunta">
<summary>¿Cómo sacas el tiempo medio de una petición con <code>/actuator/metrics</code>?</summary>

Dividiendo `TOTAL_TIME` entre `COUNT`.

</details>

<details class="aviso pregunta">
<summary>Reinicias la aplicación y las cifras vuelven a cero. ¿Es un error?</summary>

No. El registro que se usa por defecto guarda los datos en memoria.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="223" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `starter-actuator` | Trae Micrometer |
| `exposure.include` | Endpoints que se publican |
| `health,metrics` | Solo lo necesario |
| `/actuator/metrics` | Lista de nombres |
| `/metrics/{nombre}` | Valor y etiquetas |
| `?tag=status:503` | Filtra por etiqueta |
| `http.server.requests` | Peticiones recibidas |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Conceptos](https://docs.micrometer.io/micrometer/reference/concepts.html)
- [Meters](https://docs.micrometer.io/micrometer/reference/concepts/meters.html)
- [Registro](https://docs.micrometer.io/micrometer/reference/concepts/registry.html)
- [Activación de Actuator](https://docs.spring.io/spring-boot/4.2/reference/actuator/enabling.html)
- [Métricas en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/metrics.html)
- [El endpoint metrics](https://docs.spring.io/spring-boot/4.2/api/rest/actuator/metrics.html)
- Qué se publica por defecto: [Endpoints](https://docs.spring.io/spring-boot/4.2/reference/actuator/endpoints.html), en inglés.
- Comprobado con Spring Boot 4.2.0 en la clínica: las respuestas de los endpoints, los 404, que `include` sustituye a la lista cuántas métricas hay y que `http.server.requests` no existe hasta la primera petición.

</details>
