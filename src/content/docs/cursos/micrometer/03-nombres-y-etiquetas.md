---
title: "Nombres y etiquetas"
description: "Nombrar las métricas para que valgan en cualquier sistema de monitorización, separar una métrica en series con etiquetas, consultarlas por etiqueta y añadir etiquetas comunes a toda la aplicación sin disparar la cardinalidad."
sidebar: {"order": 3, "label": "03 · Nombres y etiquetas", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Poner nombres que valen en cualquier sistema de monitorización.
- Separar una métrica en series con etiquetas y consultarlas una a una.
- Decidir qué va en el nombre y qué en una etiqueta.
- Qué valores no deben ir nunca en una etiqueta.
- Añadir una etiqueta común a todas las métricas de la aplicación.

</div>

## El nombre

Micrometer usa **minúsculas separadas por puntos**: `clinica.visitas.programadas`, `http.server.requests`. No es una manía: cada sistema de monitorización tiene su propia convención, y cada registro de Micrometer traduce el nombre a la suya al publicarlo. El mismo temporizador `http.server.requests` sale así:

| Sistema | Nombre publicado |
|---|---|
| Prometheus | `http_server_requests_duration_seconds` |
| Atlas | `httpServerRequests` |
| Graphite | `http.server.requests` |
| InfluxDB | `http_server_requests` |

Las convenciones de cada registro parten de ese formato: si escribes `clinica_visitas` o `clinicaVisitas`, nada garantiza que el nombre se traduzca bien. Con puntos, el nombre es **portable**: lo cambias de sistema y sigue quedando bien. La traducción también quita los caracteres que el sistema no admite.

<div class="aviso consejo">
<p class="aviso-titulo">Un prefijo para lo tuyo</p>

Empieza las métricas propias por `clinica.`. Así no se mezclan con las de Spring Boot (`http.`, `jvm.`, `tomcat.`…) y se encuentran todas juntas en la lista de `/actuator/metrics`.

</div>

## Una métrica, varias series

¿Cuántas visitas se programan **para perros** y cuántas **para gatos**? Podrías crear `clinica.visitas.programadas.perro`, `clinica.visitas.programadas.gato`… y perderías el total. La solución es una **etiqueta** (*tag*): una pareja clave-valor que acompaña a la métrica.

```java
Counter.builder("clinica.visitas.programadas")
        .tag("especie", "PERRO")
        .register(metricas);
```

Cada combinación de nombre y etiquetas es un contador distinto, una **serie**. Con una etiqueta `especie` de cinco valores, `clinica.visitas.programadas` son cinco contadores con el mismo nombre.

El nombre de la etiqueta sigue la misma convención que el de la métrica: minúsculas y, si hace falta, puntos.

## Consultar por etiqueta

Sin filtrar, Actuator **suma** todas las series del nombre. Con tres visitas programadas, dos de perros y una de un gato:

```bash
curl -s localhost:8080/actuator/metrics/clinica.visitas.programadas
```

```json
{
  "name": "clinica.visitas.programadas",
  "measurements": [
    { "statistic": "COUNT", "value": 3.0 }
  ],
  "availableTags": [
    { "tag": "especie", "values": ["AVE", "CONEJO", "GATO", "REPTIL", "PERRO"] }
  ]
}
```

<div class="aviso info">
<p class="aviso-titulo">Recortada</p>

Sin la etiqueta común `aplicacion`, que se explica más abajo.

</div>

`availableTags` dice por qué puedes filtrar. Se filtra añadiendo `?tag=clave:valor`:

```bash
curl -s 'localhost:8080/actuator/metrics/clinica.visitas.programadas?tag=especie:PERRO'
```

```json
{
  "name": "clinica.visitas.programadas",
  "measurements": [
    { "statistic": "COUNT", "value": 2.0 }
  ],
  "availableTags": []
}
```

La etiqueta por la que has filtrado desaparece de `availableTags`: ya está fijada. Se pueden encadenar varias, con la URL entre comillas por el `&`: `'…/clinica.visitas.programadas?tag=especie:PERRO&tag=aplicacion:clinica-veterinaria'`.

<div class="aviso ojo">
<p class="aviso-titulo">Un 404 no significa que falte la métrica</p>

El valor distingue mayúsculas: `?tag=especie:perro` da un **404**, igual que un valor o una etiqueta que no existen. Un 404 aquí no significa que la métrica falte.

</div>

## ¿Nombre o etiqueta?

El criterio de la guía: **si miras solo el nombre, sin filtrar, ¿la cifra significa algo?** (el código es el de la guía):

```java
// ✅ el total de llamadas a bases de datos tiene sentido; db lo desglosa
registry.counter("database.calls", "db", "users");
registry.counter("http.requests", "uri", "/api/users");

// ❌ "calls" suma llamadas a la base de datos y peticiones HTTP: no significa nada
registry.counter("calls", "class", "database", "db", "users");
registry.counter("calls", "class", "http", "uri", "/api/users");
```

En la clínica, el total de visitas programadas tiene sentido, y la especie lo desglosa: es una etiqueta. Pero `clinica.visitas` con una etiqueta `accion` de valores `programada` y `cancelada` no: sumar programadas y canceladas no mide nada. Por eso son dos nombres.

## Un contador por valor

Con etiquetas ya no basta un campo `Counter`: hace falta uno por valor. Cuando los valores se conocen de antemano, como los de un `enum`, lo más claro es crearlos todos en el constructor:

```java
private final Map<Especie, Counter> programadas = new EnumMap<>(Especie.class);

// en el constructor
for (Especie especie : Especie.values()) {
    programadas.put(especie, Counter.builder("clinica.visitas.programadas")
            .tag("especie", especie.name())
            .register(metricas));
}

// al programar
programadas.get(mascota.getEspecie()).increment();
```

Así las cinco series existen desde el arranque, con valor 0. Si no hay ninguna visita de reptiles, la gráfica lo dice con un 0, no con un hueco.

La otra forma es pedirlo al registro en cada llamada: `metricas.counter("clinica.visitas.programadas", "especie", especie.name())`. Funciona, y si la serie ya existe devuelve la misma; pero cada serie solo aparece la primera vez que ocurre.

## Lo que no va en una etiqueta

Cada valor distinto es una serie más, que el sistema de monitorización tiene que guardar y consultar. El número de series de una métrica se llama **cardinalidad**, y es lo que hay que vigilar.

| Etiqueta | Valores | ¿Sirve? |
|---|---|---|
| `especie` | 5 | ✅ |
| `estado` de la visita | 2 | ✅ |
| `veterinario` | lo que escriba quien programa | ❌ |
| identificador de la mascota | uno por mascota | ❌ |

Un valor que llega de fuera (lo que teclea un usuario, una URL, un identificador) no tiene límite: una etiqueta con él puede crear una serie nueva en cada petición. La guía pone de ejemplo la URI de las peticiones HTTP: si cada URL que da 404 fuera un valor, cada URL inventada sería una serie. Spring Boot lo evita guardando el patrón de la ruta y no la URL: pide `/no/existe/1` y `/no/existe/2` y en `http.server.requests` solo aparece `uri` con el valor `/**`.

<div class="aviso ojo">
<p class="aviso-titulo">Una etiqueta no puede valer <code>null</code></p>

Un valor de etiqueta nunca puede ser `null`. `.tag("especie", null)` lanza un `NullPointerException` al crear el contador.

</div>

La cardinalidad vuelve en el capítulo 09, con los filtros que la cortan.

## Etiquetas comunes

Hay etiquetas que interesan en **todas** las métricas: qué aplicación, en qué entorno, en qué región. Cuando varias aplicaciones publican en el mismo sistema de monitorización, ayudan a separarlas. En Spring Boot se ponen en la configuración, sin código:

```yaml
management:
  metrics:
    tags:
      aplicacion: ${spring.application.name}
```

Cada propiedad bajo `management.metrics.tags` es una etiqueta: la clave es el nombre y el valor, el de la etiqueta. Aquí, `aplicacion=clinica-veterinaria` en todas: las tuyas y las de Spring Boot.

```bash
curl -s 'localhost:8080/actuator/metrics/jvm.memory.used?tag=aplicacion:clinica-veterinaria'
```

Si necesitas calcularlas en código, Spring Boot admite un bean `MeterRegistryCustomizer` (un método `@Bean` que recibe el registro y lo configura), y fuera de Spring se llama directamente al registro:

```java
registry.config().commonTags("stack", "prod", "region", "us-east-1");
```

<div class="aviso ojo">
<p class="aviso-titulo">Las etiquetas comunes van antes de crear los meters</p>

Las etiquetas comunes tienen que estar puestas **antes** de crear ningún meter. Las que añades después solo llegan a los meters nuevos, y Micrometer avisa en el log: `A MeterFilter is being configured after a Meter has been registered to this registry`. Con la propiedad de Spring Boot no hay que preocuparse: se aplica a tiempo.

</div>

## Práctica

Vas a separar las visitas programadas por especie y a etiquetar todas las métricas con el nombre de la aplicación. Parte de lo que dejaste en el capítulo 02.

- [ ] En `VisitaServicio`, cambia el campo `programadas` por un `EnumMap<Especie, Counter>` y crea en el constructor un contador por especie, todos con el nombre `clinica.visitas.programadas` y la etiqueta `especie` con el valor de `especie.name()`.
- [ ] En `programar`, guarda la `Mascota` que ya buscas y suma en el contador de su especie, en la misma línea que en el capítulo 02.
- [ ] En `application.yml`, añade la etiqueta común `aplicacion` con el valor de `spring.application.name`.
- [ ] Ejecuta `./mvnw test`: todo en verde.
- [ ] Arranca la aplicación y mira `/actuator/metrics/clinica.visitas.programadas`: las cinco especies en `availableTags`, y `aplicacion` también.
- [ ] Registra un perro y un gato, prográmales una visita a cada uno y consulta con `?tag=especie:PERRO`, `?tag=especie:GATO` y sin filtro.
- [ ] Prueba `?tag=especie:perro`: 404.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `VisitaServicio`, con `import java.util.EnumMap;`, `import java.util.Map;`, `import dev.javacadabra.clinica.dominio.modelo.Especie;` e `import dev.javacadabra.clinica.dominio.modelo.Mascota;`:

```java
    private final Map<Especie, Counter> programadas = new EnumMap<>(Especie.class);
    private final Counter canceladas;

    // en el constructor, en lugar del contador de programadas
        for (Especie especie : Especie.values()) {
            programadas.put(especie, Counter.builder("clinica.visitas.programadas")
                    .tag("especie", especie.name())
                    .register(metricas));
        }

    @Override
    public VisitaDTO programar(NuevaVisitaDTO nueva) {
        MascotaId mascotaId = new MascotaId(nueva.mascotaId());
        Mascota mascota = mascotas.buscarPorId(mascotaId)
                .orElseThrow(() -> new NoEncontradoExcepcion("No existe la mascota " + nueva.mascotaId()));
        …
        visitas.guardar(visita);
        programadas.get(mascota.getEspecie()).increment();
        return mapper.aDTO(visita);
    }
```

Y en `application.yml`, dentro de `management`:

```yaml
  metrics:
    tags:
      aplicacion: ${spring.application.name}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué minúsculas con puntos?</summary>

Porque cada registro traduce ese formato a la convención de su sistema (`http_server_requests` en Prometheus, `httpServerRequests` en Atlas). Con otro formato, nada garantiza que el nombre se traduzca bien.

</details>

<details class="aviso pregunta">
<summary>¿Qué devuelve <code>/actuator/metrics/clinica.visitas.programadas</code> sin filtrar?</summary>

La suma de todas las series con ese nombre, sean de la especie que sean.

</details>

<details class="aviso pregunta">
<summary>¿Por qué programadas y canceladas son dos nombres y no uno con una etiqueta <code>accion</code>?</summary>

Porque su suma no significa nada. Una etiqueta desglosa un total que tiene sentido por sí solo.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se etiqueta por veterinario?</summary>

Porque es texto libre: cada nombre distinto, o mal escrito, sería una serie nueva. Una etiqueta necesita pocos valores y conocidos de antemano.

</details>

<details class="aviso pregunta">
<summary>¿Qué ganas creando las cinco series en el constructor?</summary>

Que existen desde el arranque con valor 0, y una especie sin visitas se ve como 0 y no como un hueco.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo hay que poner las etiquetas comunes?</summary>

Antes de crear ningún meter: las que llegan tarde solo se aplican a los nuevos. La propiedad `management.metrics.tags` de Spring Boot ya lo hace a tiempo.

</details>

## Para la chuleta

<img src="/img/cursos/micrometer/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `minúsculas.con.puntos` | Nombre portable |
| `.tag(clave, valor)` | Añade una etiqueta |
| `?tag=clave:valor` | Filtra la consulta |
| `EnumMap` de contadores | Uno por valor |
| `management.metrics.tags.*` | Etiqueta común |
| `commonTags(…)` | Común, en código |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Nombrar los meters](https://docs.micrometer.io/micrometer/reference/concepts/naming.html)
- [Contadores](https://docs.micrometer.io/micrometer/reference/concepts/counters.html)
- [Métricas en Spring Boot](https://docs.spring.io/spring-boot/4.2/reference/actuator/metrics.html) (etiquetas comunes y consulta con `tag=`)
- Comprobado con Micrometer 1.18.0 y Spring Boot 4.2.0, porque la documentación no lo dice: las respuestas de `/actuator/metrics` con y sin filtro, que la etiqueta filtrada desaparece de `availableTags`, el 404 con un valor en minúsculas o inexistente, que pedir dos veces el mismo contador con las mismas etiquetas devuelve el mismo, el `NullPointerException` con un valor `null`, que las etiquetas comunes añadidas tarde solo llegan a los meters nuevos (y el aviso del log), que `management.metrics.tags` llega también a las métricas de la JVM y que las URL que dan 404 quedan en `uri` como `/**`.

</details>
