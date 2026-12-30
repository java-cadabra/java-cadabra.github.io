---
title: "Prometheus"
description: "Publicar las métricas de la clínica en el formato de Prometheus, recogerlas con Prometheus en Docker y hacer las primeras consultas: rate, increase y sum by."
sidebar: {"order": 6, "label": "06 · Prometheus", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué añade Prometheus a lo que ya da Actuator.
- Publicar las métricas en su formato y qué cambia en los nombres.
- Arrancar Prometheus con Docker y comprobar que recoge la clínica.
- Consultar un contador con `rate` y `increase`, y sumar por etiqueta.

</div>

## Por qué hace falta

Actuator dice cuánto vale una métrica **ahora**. No recuerda cuánto valía hace una hora, y al reiniciar la clínica todo vuelve a cero. Para ver una evolución hace falta alguien que pregunte cada poco y guarde las respuestas.

<div class="aviso info">
<p class="aviso-titulo">Qué es Prometheus</p>

Un programa de código abierto que pide las métricas a tus aplicaciones cada pocos segundos, las guarda con su hora y permite consultarlas con un lenguaje propio, **PromQL**. Es él quien va a buscarlas; la aplicación no le envía nada.

</div>

Cada recogida se llama ***scrape***. Si la clínica está parada, esa recogida falla y en la gráfica queda un hueco; al volver, Prometheus sigue solo.

## Publicar en su formato

Basta una dependencia. Spring Boot la encuentra y crea un registro de Prometheus con las mismas métricas que ya tienes:

```xml
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-prometheus</artifactId>
</dependency>
```

Y hay que publicar su endpoint, igual que hiciste con `metrics`:

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,metrics,prometheus
```

`/actuator/prometheus` devuelve texto, con todas las métricas de golpe. Un trozo, después de usar un poco la clínica:

```text
# HELP clinica_laboratorio_peticiones_seconds Peticiones al laboratorio
# TYPE clinica_laboratorio_peticiones_seconds summary
clinica_laboratorio_peticiones_seconds_count{aplicacion="clinica-veterinaria",resultado="fallo"} 1
clinica_laboratorio_peticiones_seconds_count{aplicacion="clinica-veterinaria",resultado="ok"} 2
```

Cada línea es una **serie**: un nombre, sus etiquetas entre llaves y un valor. `# HELP` es la descripción que pusiste y `# TYPE`, el tipo.

## Los nombres cambian

Tu código no se toca. Micrometer traduce los nombres a la costumbre de Prometheus: guiones bajos en lugar de puntos, y la unidad al final.

| En tu código | Tipo | En Prometheus |
|---|---|---|
| `clinica.visitas.programadas` | contador | `clinica_visitas_programadas_total` |
| `clinica.laboratorio.fallos` | contador | `clinica_laboratorio_fallos_peticiones_total` |
| `clinica.visitas.pendientes` | gauge | `clinica_visitas_pendientes_visitas` |
| `clinica.laboratorio.peticiones` | temporizador | `clinica_laboratorio_peticiones_seconds_count`, `_sum` y `_max` |

Los contadores acaban en `_total`. Los dos nombres con una palabra de más llevan la unidad que pusiste con `baseUnit`. Y un temporizador son varias series: cuántas veces, tiempo total y máximo.

<div class="aviso ojo">
<p class="aviso-titulo">Buscar el nombre con puntos no encuentra nada</p>

En Prometheus no existe `clinica.visitas.programadas`, y un nombre que no existe no da error: da un resultado vacío. Si una consulta sale vacía, copia el nombre desde `/actuator/prometheus`.

</div>

## Arrancar Prometheus

Prometheus necesita saber a quién preguntar. Se lo dice `prometheus.yml`, en la raíz del proyecto:

```yaml
global:
  scrape_interval: 5s   # cada cuánto recoge las métricas; en producción, 15s o más

scrape_configs:
  - job_name: clinica
    metrics_path: "/actuator/prometheus"
    static_configs:
      - targets: ["host.docker.internal:8080"]
```

Y `compose.yaml`, al lado, lo arranca en un contenedor:

```yaml
services:
  prometheus:
    image: prom/prometheus:v3.17.0
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml:ro
    extra_hosts:
      - "host.docker.internal:host-gateway"
```

<div class="aviso info">
<p class="aviso-titulo">Qué es Docker Compose</p>

Una forma de arrancar uno o varios programas en contenedores, descritos en un archivo. `docker compose up -d` los arranca y `docker compose down` los para y los borra. Si no tienes Docker, se instala desde [docs.docker.com/get-started/get-docker](https://docs.docker.com/get-started/get-docker/).

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Dentro del contenedor, <code>localhost</code> no es tu equipo</p>

Con `targets: ["localhost:8080"]` Prometheus se busca a sí mismo y la recogida falla. `host.docker.internal` es el nombre de tu equipo visto desde un contenedor; en Linux solo existe si añades la línea de `extra_hosts`.

</div>

Con la clínica y Prometheus en marcha, abre [localhost:9090/targets](http://localhost:9090/targets) (en el menú, *Status* → *Target health*). El destino `clinica` tiene que estar en **UP**. Si está en *DOWN*, al lado sale el motivo.

## Las primeras consultas

En [localhost:9090](http://localhost:9090) escribe la consulta, pulsa *Execute* y elige la pestaña *Table* (el valor de ahora) o *Graph* (la evolución).

Un **gauge** se consulta por su nombre, porque su valor de ahora ya dice algo:

```promql
clinica_visitas_pendientes_visitas
```

Un **contador** no: solo sube, y que valga 1.532 no dice nada. Interesa cuánto ha subido en un rato:

| Función | Responde a |
|---|---|
| `rate(x[1m])` | cuántas por segundo, de media en el último minuto |
| `increase(x[1h])` | cuántas en la última hora |

```promql
increase(clinica_visitas_programadas_total[1h])
```

Sale una línea por especie. Las dos funciones entienden los reinicios: si el contador vuelve a cero, no restan.

<div class="aviso ojo">
<p class="aviso-titulo"><code>increase</code> da decimales</p>

Con tres visitas puede salir 4,33. Prometheus solo tiene una muestra cada 5 segundos y calcula lo que falta en los extremos del intervalo. Sirve para ver tendencias, no para llevar las cuentas.

</div>

Para juntar series, `sum`. Con `by` dices qué etiquetas se conservan:

```promql
sum by (resultado) (rate(clinica_laboratorio_peticiones_seconds_count[1m]))
```

<a class="ampliar" href="/img/cursos/micrometer/06-prometheus/prometheus.png"><img src="/img/cursos/micrometer/06-prometheus/prometheus.png" alt="Prometheus con las peticiones al laboratorio por segundo, una línea por resultado" width="700" height="409" loading="lazy" /></a>

*La consulta anterior en la pestaña Graph: arriba las peticiones que salen bien y abajo las que fallan, la mitad.*

<div class="aviso consejo">
<p class="aviso-titulo">Primero <code>rate</code>, después <code>sum</code></p>

Al revés no funciona bien: si sumas antes, el reinicio de una sola aplicación parece una bajada del total y `rate` se confunde.

</div>

## Práctica

Vas a publicar las métricas para Prometheus y a recogerlas. Parte de lo que dejaste en el capítulo 05 y ten Docker en marcha.

- [ ] Añade `micrometer-registry-prometheus` al `pom.xml`.
- [ ] Publica el endpoint `prometheus`, además de `health` y `metrics`, y nada más.
- [ ] Crea `prometheus.yml` y `compose.yaml` en la raíz del proyecto, como en el capítulo.
- [ ] Arranca la clínica (`./mvnw spring-boot:run`) y, en otro terminal, Prometheus:

  ```bash
  docker compose up -d
  ```

- [ ] Comprueba en [localhost:9090/targets](http://localhost:9090/targets) que `clinica` está en UP.
- [ ] Registra una mascota, programa una visita y pide analíticas durante un par de minutos. Los datos están en memoria: cada vez que reinicies la clínica hay que repetir el bloque entero, también en los capítulos siguientes.

  ```bash
  api=http://localhost:8080
  json='Content-Type: application/json'

  mascota=$(curl -s $api/mascotas -H "$json" -d '{"nombre": "Luna", "especie": "PERRO",
    "fechaNacimiento": "2024-05-10", "nombrePropietario": "Ana", "telefono": "600000000"}' | jq -r .id)

  visita=$(curl -s $api/visitas -H "$json" -d '{"mascotaId": "'$mascota'", "veterinario": "Dra. Ruiz",
    "fechaHora": "2027-06-01T10:00:00", "motivo": "Vacuna"}' | jq -r .id)

  for i in $(seq 60); do curl -s -X POST $api/visitas/$visita/analitica; echo; sleep 2; done
  ```

- [ ] Consulta en Prometheus las peticiones por segundo, separadas por `resultado`, y mira la gráfica.
- [ ] Para la clínica, espera unos segundos y mira *Target health*: `clinica` está en DOWN. Arráncala otra vez y vuelve a UP sin tocar Prometheus.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

La dependencia, `prometheus.yml` y `compose.yaml` son los del capítulo, sin cambios. En `application.yml`:

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health,metrics,prometheus
```

La consulta es `sum by (resultado) (rate(clinica_laboratorio_peticiones_seconds_count[1m]))`. El laboratorio falla una de cada tres, así que la línea de `fallo` va a la mitad de la de `ok`.

Al acabar, `docker compose down` para Prometheus y borra lo recogido.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Quién llama a quién, la clínica a Prometheus o al revés?</summary>

Prometheus a la clínica: cada 5 segundos pide `/actuator/prometheus` y guarda lo que recibe.

</details>

<details class="aviso pregunta">
<summary>¿Cómo se llama <code>clinica.visitas.programadas</code> en Prometheus?</summary>

`clinica_visitas_programadas_total`: guiones bajos y `_total`, porque es un contador.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>targets: [&quot;localhost:8080&quot;]</code> no funciona?</summary>

Porque Prometheus corre en un contenedor, y allí `localhost` es el propio contenedor. Se usa `host.docker.internal`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué un contador se consulta con <code>rate</code> o <code>increase</code>?</summary>

Porque solo sube: su valor de ahora no dice nada. Interesa cuánto ha subido en un rato.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace <code>sum by (resultado)</code>?</summary>

Suma las series y deja una por cada valor de `resultado`.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `registry-prometheus` | Publica en su formato |
| `/actuator/prometheus` | Todas las métricas |
| `scrape_interval` | Cada cuánto recoge |
| `rate(x[1m])` | Por segundo |
| `increase(x[1h])` | En la última hora |
| `sum by (etiqueta)` | Suma por etiqueta |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Micrometer Prometheus](https://docs.micrometer.io/micrometer/reference/implementations/prometheus.html)
- [Métricas en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/metrics.html)
- Prometheus, en inglés: [configuración](https://prometheus.io/docs/prometheus/latest/configuration/configuration/) y [funciones de PromQL](https://prometheus.io/docs/prometheus/latest/querying/functions/).
- Comprobado con Micrometer 1.18.0, Spring Boot 4.2.0 y Prometheus 3.17.0, porque la documentación no lo dice: los nombres de las métricas de la clínica en Prometheus, que un nombre que no existe da un resultado vacío y los decimales de `increase`.

</details>
