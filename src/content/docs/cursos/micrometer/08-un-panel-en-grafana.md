---
title: "Un panel en Grafana"
description: "Arrancar Grafana ya conectado a Prometheus, montar un panel con las cuatro gráficas de la clínica y guardarlo en un archivo del proyecto para no perderlo."
sidebar: {"order": 8, "label": "08 · Un panel en Grafana", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué hace Grafana y en qué se diferencia de Prometheus.
- Arrancarlo ya conectado a Prometheus, sin pasar por formularios.
- Elegir la gráfica según lo que preguntas.
- Montar un panel y guardarlo como un archivo más del proyecto.

</div>

## Qué añade Grafana

Prometheus guarda y calcula, pero su página enseña una consulta suelta cada vez. **Grafana** junta varias en una pantalla que se actualiza sola.

<div class="aviso info">
<p class="aviso-titulo">Qué es Grafana</p>

Un programa de código abierto que dibuja datos de muchos sitios. No guarda las métricas: cada vez que abres un panel, se las pide a Prometheus.

</div>

Dos palabras que en español se confunden:

| En Grafana | Aquí | Qué es |
|---|---|---|
| *dashboard* | panel | la pantalla entera |
| *panel* | gráfica | cada recuadro |

## Arrancarlo ya conectado

Se podría configurar todo a golpe de ratón, pero habría que repetirlo en cada equipo. Grafana lee al arrancar unos archivos con la configuración: se llama ***provisioning***.

El primero dice dónde está Prometheus. Es `grafana/datasource.yml`:

```yaml
apiVersion: 1

datasources:
  - name: Prometheus
    uid: prometheus
    type: prometheus
    url: http://prometheus:9090
    isDefault: true
    jsonData:
      timeInterval: 5s   # lo mismo que scrape_interval en prometheus.yml
```

<div class="aviso ojo">
<p class="aviso-titulo">Aquí tampoco vale <code>localhost:9090</code></p>

Quien se conecta es Grafana, desde su contenedor. Los servicios de un mismo `compose.yaml` se llaman por su nombre: `http://prometheus:9090`.

</div>

El segundo dice en qué carpeta están los paneles. Es `grafana/paneles.yml`:

```yaml
apiVersion: 1

providers:
  - name: clinica
    folder: Clínica
    options:
      path: /var/lib/grafana/dashboards
```

Y en `compose.yaml`, debajo de `prometheus`, el servicio nuevo con las tres cosas montadas en su sitio:

```yaml
  grafana:
    image: grafana/grafana:13.4.1
    ports:
      - "3000:3000"
    environment:
      GF_AUTH_ANONYMOUS_ENABLED: "true"   # sin contraseña: solo para probar en tu equipo
      GF_AUTH_ANONYMOUS_ORG_ROLE: Admin
    volumes:
      - ./grafana/datasource.yml:/etc/grafana/provisioning/datasources/datasource.yml:ro
      - ./grafana/paneles.yml:/etc/grafana/provisioning/dashboards/paneles.yml:ro
      - ./grafana/paneles:/var/lib/grafana/dashboards:ro
```

<div class="aviso ojo">
<p class="aviso-titulo">Cualquiera que llegue al puerto 3000 es administrador</p>

Las dos variables `GF_AUTH_ANONYMOUS_…` quitan la contraseña. En tu equipo es cómodo; en un servidor, no las pongas.

</div>

## Una gráfica para cada pregunta

| Pregunta | Gráfica | Consulta |
|---|---|---|
| ¿Cuánto hay ahora? | *Stat*, un número | un gauge |
| ¿Cuál tiene más? | *Bar gauge*, barras | `increase` por etiqueta |
| ¿Cómo evoluciona? | *Time series*, líneas | `rate` o un percentil |

Las cuatro de la clínica:

```promql
clinica_visitas_pendientes_visitas
```

```promql
sum by (especie) (increase(clinica_visitas_programadas_total[1h]))
```

```promql
sum by (resultado) (rate(clinica_laboratorio_peticiones_seconds_count[1m]))
```

```promql
histogram_quantile(0.95, sum by (le) (rate(clinica_laboratorio_peticiones_seconds_bucket[1m])))
```

<a class="ampliar" href="/img/cursos/micrometer/08-un-panel-en-grafana/panel.png"><img src="/img/cursos/micrometer/08-un-panel-en-grafana/panel.png" alt="Panel de Grafana con las visitas pendientes, las programadas por especie, las peticiones al laboratorio por segundo y lo que tarda" width="700" height="409" loading="lazy" /></a>

*El panel de la clínica después de unos minutos de uso. La última gráfica lleva dos consultas: el p95 y el p50, que es la misma con `0.5`.*

## Crear una gráfica, paso a paso

En [localhost:3000/dashboards](http://localhost:3000/dashboards), la primera vez:

1. *New* → *New dashboard*.
2. En la barra de la derecha, *Add* → *Panel*, y en la gráfica nueva, *Configure visualization*.
3. Abajo, en la consulta `A`, cambia *Builder* por **Code**, pega la consulta y pulsa *Run queries*.
4. Si la gráfica lleva otra consulta, *Add*, al lado de *Queries & Expressions*.
5. A la derecha, en *All visualizations*, elige el tipo. Para cambiarlo después, *Change*.
6. Más abajo, en *Panel options*, el título (*Title*). En *Standard options*, la unidad (*Unit*): *Time / seconds (s)* para los tiempos, *Throughput / requests/sec (rps)* para las peticiones.
7. *Back* vuelve al panel, y ahí añades la siguiente.
8. Cuando estén todas, *Save*, y ponle de título «Clínica veterinaria».

<div class="aviso consejo">
<p class="aviso-titulo">Poner nombre a las líneas</p>

Debajo de la consulta, abre *Options* → *Legend* → *Custom* y escribe `{{resultado}}`: cada línea se llama como su etiqueta. También vale un texto fijo, como `p95`.

</div>

<div class="aviso consejo">
<p class="aviso-titulo">Por qué sale en rojo</p>

Grafana pinta de rojo los números a partir de 80 si no le dices otra cosa. Se cambia o se quita en *Thresholds*, en las opciones de la derecha.

</div>

<div class="aviso consejo">
<p class="aviso-titulo">Si no sale nada</p>

Mira primero el intervalo de arriba a la derecha: por defecto son las últimas 6 horas, y dos minutos de datos son una raya en el borde. Pon *Last 15 minutes*. Después, prueba la misma consulta en Prometheus.

</div>

## Guardarlo en el proyecto

El panel que acabas de guardar vive **dentro del contenedor**: `docker compose down` lo borra. Para conservarlo, expórtalo:

1. Con el panel abierto, en la barra de la derecha, el primer icono: *Export* → *Export as code* → *Download file*.
2. Guarda el archivo como `grafana/paneles/clinica.json`.

En menos de un minuto Grafana lo encuentra, y el panel pasa a la carpeta «Clínica». Desde entonces manda el archivo: lo ven todos los que descargan el proyecto y sus cambios quedan en Git.

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

Desde ese momento, *Save* ya no vale: Grafana no guarda cambios en un panel que viene de un archivo. Para cambiarlo, expórtalo otra vez y sustituye el archivo.

</div>

## Práctica

Vas a montar el panel de la clínica. Parte de lo que dejaste en el capítulo 07.

- [ ] Crea `grafana/datasource.yml`, `grafana/paneles.yml` y la carpeta vacía `grafana/paneles`. Si no existe la carpeta, Docker la crea a nombre de *root* y no podrás escribir en ella.
- [ ] Añade Grafana al `compose.yaml` y arranca todo:

  ```bash
  docker compose up -d
  ```

- [ ] Arranca la clínica y haz peticiones durante unos minutos con el bloque del capítulo 06. Repítelo con otra `especie` (`GATO`, `AVE`…) y otra `fechaHora`, para que haya varias barras.
- [ ] Crea en Grafana un panel con las cuatro gráficas: visitas pendientes, visitas programadas en la última hora por especie, peticiones al laboratorio por segundo según su resultado, y el p95 de lo que tarda el laboratorio.
- [ ] Expórtalo a `grafana/paneles/clinica.json`.
- [ ] Comprueba que no se pierde: bórralo todo y vuelve a arrancar. El panel sigue en la carpeta «Clínica», aunque sin los datos de antes, que se han ido con el contenedor de Prometheus.

  ```bash
  docker compose down
  docker compose up -d
  ```

- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

Los tres archivos de configuración son los del capítulo y las consultas, las cuatro de «Una gráfica para cada pregunta».

No hace falta que tu archivo sea igual a otro: basta con que lleve las cuatro consultas y que Grafana lo cargue. Compara el resultado con la imagen del capítulo.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Dónde se guardan las métricas que dibuja Grafana?</summary>

En Prometheus. Grafana solo pregunta y dibuja.

</details>

<details class="aviso pregunta">
<summary>¿Por qué la dirección es <code>http://prometheus:9090</code>?</summary>

Porque la usa Grafana desde su contenedor, y los servicios de un mismo `compose.yaml` se llaman por su nombre.

</details>

<details class="aviso pregunta">
<summary>¿Qué gráfica usarías para las visitas pendientes de ahora mismo?</summary>

Un número (*Stat*). Para ver cómo han ido cambiando, líneas (*Time series*).

</details>

<details class="aviso pregunta">
<summary>¿Qué pasa con un panel que no has exportado si haces <code>docker compose down</code>?</summary>

Que se pierde: estaba dentro del contenedor.

</details>

<details class="aviso pregunta">
<summary>El panel sale vacío. ¿Qué miras primero?</summary>

El intervalo de tiempo. Después, la misma consulta en Prometheus, para saber si falla la consulta o el panel.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `datasource.yml` | Dónde está Prometheus |
| `paneles.yml` | Carpeta de los paneles |
| `http://prometheus:9090` | Entre contenedores |
| `Stat` | Un número, para gauges |
| `Time series` | Líneas en el tiempo |
| `{{resultado}}` | Nombre de cada línea |
| `Export as code` | Lleva el panel a Git |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Micrometer Prometheus](https://docs.micrometer.io/micrometer/reference/implementations/prometheus.html)
- [Histogramas y percentiles](https://docs.micrometer.io/micrometer/reference/concepts/histogram-quantiles.html)
- Grafana, en inglés: [provisioning](https://grafana.com/docs/grafana/latest/administration/provisioning/) y [tipos de gráfica](https://grafana.com/docs/grafana/latest/panels-visualizations/visualizations/).
- Comprobado con Grafana 13.4.1 y Prometheus 3.17.0, porque cambia de una versión a otra: los nombres de los menús, el formato del archivo exportado y que Grafana lo carga desde la carpeta.

</details>
