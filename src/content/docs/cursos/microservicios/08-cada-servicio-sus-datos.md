---
title: "Cada servicio, sus datos"
description: "Sacar las mascotas a su propio servicio con su base de datos: copiar los datos, sustituir el join y la clave foránea, y pedir varias a la vez."
sidebar: {"order": 8, "label": "08 · Cada servicio, sus datos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Por qué cada servicio tiene su propia base de datos.
- Llevarte una tabla a otro servicio sin perder nada.
- Juntar datos de dos servicios sin un `join`.
- Qué dejas de tener cuando desaparece la clave foránea.

</div>

## Dos áreas y una sola base de datos

Las mascotas y las visitas siguen en el mismo programa. El código está separado desde el capítulo 02, pero las tablas no: la agenda las cruza con un `join`, y cada visita apunta a su mascota con una clave foránea.

¿Y si sacamos el código y dejamos la base de datos compartida? Es la tentación, porque no hay que cambiar ninguna consulta. Pero entonces los dos servicios siguen atados: si uno cambia una columna, rompe al otro sin enterarse.

Por eso cada servicio tiene **sus datos**, y nadie más los toca. Quien los necesite, los pide por su API. Aquí, cada uno tiene su PostgreSQL. También valdría un esquema propio en el mismo servidor, si los demás no pueden entrar.

<pre class="mermaid">flowchart LR
  G[&quot;Gateway&quot;] -- &quot;/mascotas&quot; --&gt; M[&quot;Mascotas&quot;]
  G -- &quot;/visitas&lt;br&gt;/analiticas&quot; --&gt; V[&quot;Visitas&quot;]
  V -- &quot;¿cómo se llama&lt;br&gt;esta mascota?&quot; --&gt; M
  V --&gt; L[&quot;Laboratorio&quot;]
  M --&gt; DM[(&quot;mascotas&quot;)]
  V --&gt; DV[(&quot;visitas&quot;)]
  L --&gt; DL[(&quot;laboratorio&quot;)]</pre>

*Al sacar las mascotas, en la clínica solo quedan las visitas. Por eso ese servicio pasa a llamarse `visitas`.*

Quien usa la clínica no nota nada: las direcciones son las mismas, y el gateway manda cada una a su sitio.

## El código se muda entero

Como `mascotas` no conocía a las otras áreas, su carpeta se lleva tal cual al otro servicio. Es lo que ganaste al cortar bien en el capítulo 02.

En `visitas` queda un hueco: usaba dos clases que ya no están.

- **`MascotaId`**: una visita necesita saber de qué mascota es. Se hace su propia clase, con el identificador y nada más.
- **`MascotaRepositorio`**: con él miraba si la mascota existe. Ahora tiene que preguntar.

<div class="aviso info">
<p class="aviso-titulo">¿No es repetir código?</p>

Sí, unas líneas. También se repiten `Seguridad` y el manejador de errores. Si lo pusieras en una biblioteca común, cambiarla obligaría a actualizar todos los servicios. Para algo tan pequeño, sale mejor repetir.

</div>

## Sin `join`: preguntar y juntar

La agenda necesita la hora, que está en `visitas`, y el nombre y el teléfono, que están en `mascotas`. Se hace en dos pasos: leer las visitas del día y pedir sus mascotas al otro servicio. Se llama **composición de API**.

Lo primero que sale es un bucle que pide una mascota por visita. Funciona, pero hace tantas peticiones como visitas. Es mejor pedirlas **todas de una vez**:

```java
@GetMapping
public List<MascotaDTO> consultarVarias(@RequestParam Set<UUID> ids) {
    return consultarMascota.consultarVarias(ids);
}
```

| Pedir 60 mascotas | Tiempo medido |
|---|---|
| De una en una | 258 ms |
| Todas a la vez | 7 ms |

*Medido con un programa de prueba, en un solo equipo y sin red por medio. Entre máquinas, cada petición cuesta más, y la diferencia crece.*

Y en `visitas`, se junta en memoria:

```java
@Override
public List<CitaDTO> agenda(LocalDate dia) {
    List<Visita> delDia = visitas.programadasEl(dia);
    if (delDia.isEmpty()) {
        return List.of();
    }
    Set<UUID> ids = delDia.stream().map(visita -> visita.getMascotaId().valor()).collect(Collectors.toSet());
    Map<UUID, DatosMascotaDTO> datos = mascotas.buscar(ids).stream()   // todas de una vez
            .collect(Collectors.toMap(DatosMascotaDTO::id, Function.identity()));
    return delDia.stream()
            .map(visita -> mapper.aCita(visita, datosDe(visita.getMascotaId(), datos)))
            .toList();
}

/** Ya no hay clave foránea: puede faltar, y la agenda tiene que salir igual. */
private static DatosMascotaDTO datosDe(MascotaId mascota, Map<UUID, DatosMascotaDTO> datos) {
    return datos.getOrDefault(mascota.valor(),
            new DatosMascotaDTO(mascota.valor(), "(no encontrada)", null, null));
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Una dirección no puede ser infinita</p>

Los identificadores van en la URL, y Tomcat limita el tamaño de lo que va antes del cuerpo. La agenda funcionó con 170 mascotas distintas y falló con 180: un 503, aunque Mascotas estaba bien. A una clínica le sobra. Si pudieras tener más, pídelas por tandas.

</div>

## Sin clave foránea: puede faltar

La base de datos te garantizaba que cada visita tenía una mascota de verdad. Entre dos bases de datos no se puede. Hay que asumirlo en dos sitios:

- **Al programar**, visitas pregunta si la mascota existe. Es una comprobación de ese momento: si alguien la borra después, nadie avisa.
- **Al leer**, puede no aparecer. La agenda pone «(no encontrada)» y sigue: por una mascota que falta no se quedan las demás sin ver.

Tampoco hay ya una transacción que abarque las dos cosas. Si una operación tuviera que guardar en los dos servicios, y el segundo fallara, el primero no se desharía solo.

<div class="aviso ojo">
<p class="aviso-titulo">No preguntes a otro servicio con una transacción abierta</p>

`programar` llevaba `@Transactional`. Con ella, una conexión con la base de datos se queda ocupada mientras responde el otro servicio, y las conexiones son pocas. Aquí se quita: solo guarda una cosa, y dos visitas del mismo veterinario a la misma hora las sigue parando el índice único de la tabla.

</div>

## Llevarse los datos

El programa nuevo empieza con la tabla vacía. El orden importa, porque el último paso no tiene vuelta atrás:

1. Mascotas arranca y **crea** su tabla.
2. Se **copian** los datos.
3. Visitas empieza a **preguntar**, y pierde la clave foránea.
4. Se comprueba que todo va bien.
5. Se **borra** la tabla vieja.

Cada cambio de las tablas es una migración de Flyway, y el borrado va en una aparte, que se crea al final.

<div class="aviso info">
<p class="aviso-titulo">¿Y sin parar?</p>

En la práctica paramos la clínica un momento, para que nadie registre una mascota a mitad de la copia. Si no se puede parar, los dos sitios conviven un tiempo: se escribe en ambos, se copia lo antiguo, se pasa a leer del nuevo y, al final, se quita el viejo. Se llama **cambio en paralelo** (*expand and contract*), y cada paso es un despliegue distinto.

</div>

## Lo que has pagado

Antes, la agenda era una consulta. Ahora depende de que otro servicio responda. Con Mascotas parado, esto es lo que pasó:

| Petición | Respuesta |
|---|---|
| Ver la agenda | 503 |
| Programar una visita | 503 |
| Cancelar una visita | Funciona |
| Registrar una mascota | 503, del gateway |

Cancelar funciona porque solo usa datos propios. Cuanto menos pregunte un servicio, menos le afectan los demás.

¿Tiene sentido quedarse sin agenda porque falta el nombre de la mascota? Es lo que arregla el capítulo 09. Otra salida es que visitas guarde una copia del nombre y se entere de los cambios, con lo que verás en el 10.

<div class="aviso consejo">
<p class="aviso-titulo">Si dos servicios se preguntan todo el rato</p>

Quizá eran uno. Aquí se separan para aprender: en una clínica tan pequeña, seguramente no compensaría.

</div>

## Práctica

Vas a sacar las mascotas con sus datos dentro, sin perder ninguna. Necesitas Java 25, Docker, Git y `curl`.

<div class="aviso info">
<p class="aviso-titulo">El proyecto todavía no es público</p>

La práctica se hace sobre `clinica-microservicios`, que se publicará con el curso. Hasta entonces, puedes leer los pasos y la solución.

</div>

El punto de partida trae `clinica` con su nombre nuevo, `visitas`, y una carpeta `mascotas` casi vacía, con su base de datos en `compose.yaml`, su contraseña en Vault y su `Seguridad`. También el permiso para que visitas le pregunte, en `config/visitas.yml`.

### Con datos dentro

- [ ] En la carpeta del proyecto, guarda tu trabajo del capítulo anterior, si lo has hecho, y crea la rama de este:

  ```bash
  cd clinica-microservicios
  ```

  ```bash
  git add -A && git commit -m "Capítulo 07"
  ```

  ```bash
  git switch -c mi-cap08 cap08-inicio
  ```

  <div class="aviso ojo">
  <p class="aviso-titulo">Si algún puerto está ocupado</p>

  Ejecuta esto en **cada terminal que abras**, antes de las demás órdenes:

  ```bash
  export PUERTO_VISITAS=18080 PUERTO_LABORATORIO=18081 PUERTO_MASCOTAS=18082 PUERTO_REGISTRO=18761 PUERTO_GATEWAY=19000 PUERTO_CONFIGURACION=18888 PUERTO_IDENTIDAD=19100 PUERTO_VAULT=18200 PUERTO_POSTGRES_VISITAS=15432 PUERTO_POSTGRES_LABORATORIO=15433 PUERTO_POSTGRES_MASCOTAS=15434
  ```

  </div>

- [ ] Arranca las bases de datos y Vault:

  ```bash
  docker compose up -d --wait
  ```

- [ ] Abre cinco terminales y arranca un servicio en cada una, en este orden: `registro`, `configuracion`, `identidad`, `visitas` y `gateway`. Espera a que cada uno termine de arrancar. Es la misma orden, dentro de cada carpeta:

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] En otra terminal, mete tres mascotas con su visita. Si sale un error 503, espera un minuto y repite:

  ```bash
  ./datos.sh
  ```

- [ ] Para `visitas` y `gateway` con `Ctrl+C`. Los otros tres pueden seguir.

### El servicio Mascotas

- [ ] Muda el código. Con `git mv`, Git lo ve como un cambio de sitio:

  ```bash
  git mv visitas/src/main/java/dev/javacadabra/clinica/mascotas mascotas/src/main/java/dev/javacadabra/clinica/
  ```

- [ ] Crea `mascotas/src/main/resources/db/migration/V1__mascotas.sql` con la tabla. Las columnas son las de `V1__tablas.sql`, en visitas.

- [ ] Añade `GET /mascotas?ids=` en las cuatro piezas por las que pasa: el controlador, el caso de uso, el servicio y el repositorio. En este último, Spring Data ya trae `findAllById`.

### Visitas, sin las mascotas

- [ ] Crea su propio `MascotaId` en `visitas/dominio/modelo` y arregla los `import`.

- [ ] Crea el puerto `MascotasPuerto` y su adaptador, en `infraestructura/adaptador/salida/mascotas`. Se parece al del laboratorio: un cliente con `@ClientRegistrationId("mascotas")` y una clase que traduce todos los fallos a un 503, con su excepción y su método en `ManejadorErroresVisitas`. `LaboratorioToken` ya sirve para los dos.

- [ ] Cambia `VisitaServicio`: que pregunte al puerto al programar y que junte los datos en la agenda. Necesitas `programadasEl` en el repositorio y `aCita` en `VisitaMapper`, que crea cada línea de la agenda. `AgendaPuerto` y `AgendaJpa` sobran.

- [ ] Crea `V3__mascotas_en_otro_servicio.sql`, que quita la clave foránea. **No borres todavía la tabla.**

- [ ] En `config/visitas.yml`, pon los plazos del cliente `mascotas`: 1 segundo para conectar y 2 para responder.

- [ ] En el gateway, separa la ruta en dos.

- [ ] Trae los tests ya adaptados:

  ```bash
  git rm -rq visitas/src/test && git checkout cap08-fin -- visitas/src/test mascotas/src/test
  ```

### La mudanza

- [ ] Arranca `mascotas` en una terminal, para que cree su tabla.

- [ ] Copia los datos de una base a la otra. Con `-1` y `ON_ERROR_STOP`, o entran todos o ninguno. Entre las líneas `SET` tiene que salir `COPY 3`:

  ```bash
  docker compose exec -T postgres-visitas pg_dump -U visitas --data-only -t mascotas visitas | docker compose exec -T postgres-mascotas psql -U mascotas -v ON_ERROR_STOP=1 -1 mascotas
  ```

- [ ] Cuenta las filas de los dos lados. Tienen que ser las mismas:

  ```bash
  for s in visitas mascotas; do docker compose exec -T postgres-$s psql -U $s -tc "select count(*) from mascotas" $s; done
  ```

- [ ] Arranca `laboratorio`, `visitas` y `gateway`, cada uno en su terminal. Espera un minuto y pide la agenda. Tiene que salir como antes, con los nombres:

  ```bash
  curl "http://localhost:${PUERTO_GATEWAY:-9000}/visitas?dia=2099-01-15" -H "Authorization: Bearer $(./token.sh recepcion clinica)"
  ```

- [ ] Ahora sí: crea `V4__borra_mascotas.sql` en visitas, reinicia ese servicio y repite la petición.

- [ ] Para `mascotas` y pide la agenda otra vez. Da un 503: es lo que has pagado.

- [ ] Comprueba lo que has visto: la agenda sale por el gateway con los nombres de las mascotas, que ahora están en otra base de datos. Con `mascotas` parado, la agenda da un 503, pero se puede cancelar una visita. Ejecuta `./mvnw verify` en las carpetas `mascotas` y `visitas`: los tests tienen que pasar, y uno de ellos cuenta que la agenda haga una sola petición. Después, compara tu código con la solución.
- [ ] Para los servicios con `Ctrl+C` y borra las bases de datos de la práctica:

  ```bash
  docker compose down -v
  ```

<details class="aviso ejemplo">
<summary>Solución</summary>

En `mascotas`, la tabla:

```sql
create table mascotas (
    id                 uuid primary key,
    nombre             text not null,
    especie            text not null,
    fecha_nacimiento   date,
    nombre_propietario text not null,
    telefono           text not null,
    email              text
);
```

El repositorio, `MascotaRepositorioJpa`. El método se declara también en `MascotaRepositorio`:

```java
@Override
public List<Mascota> buscarVarias(Set<MascotaId> ids) {
    return jpa.findAllById(ids.stream().map(MascotaId::valor).toList()).stream()
            .map(MascotaEntidad::aDominio)
            .toList();
}
```

El servicio, `MascotaServicio`. El método se declara también en `ConsultarMascotaCasoUso`:

```java
@Override
public List<MascotaDTO> consultarVarias(Set<UUID> mascotaIds) {
    Set<MascotaId> ids = mascotaIds.stream().map(MascotaId::new).collect(Collectors.toSet());
    return mascotas.buscarVarias(ids).stream().map(mapper::aDTO).toList();
}
```

En `visitas`, el puerto y lo que devuelve:

```java
public interface MascotasPuerto {

    List<DatosMascotaDTO> buscar(Set<UUID> ids);
}

public record DatosMascotaDTO(UUID id, String nombre, String propietario, String telefono) {
}
```

`MascotasCliente.java`:

```java
import java.util.List;
import java.util.Set;
import java.util.UUID;

import org.springframework.security.oauth2.client.annotation.ClientRegistrationId;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.service.annotation.GetExchange;
import org.springframework.web.service.annotation.HttpExchange;

/** La API del servicio Mascotas, tal como la usan las visitas. */
@HttpExchange("/mascotas")
@ClientRegistrationId("mascotas")
interface MascotasCliente {

    @GetExchange
    List<Mascota> consultarVarias(@RequestParam Set<UUID> ids);

    /** Solo lo que se usa: el resto de la respuesta se ignora. */
    record Mascota(UUID id, String nombre, String nombrePropietario, String telefono) {
    }
}
```

`MascotasHttp.java`:

```java
import java.util.List;
import java.util.Set;
import java.util.UUID;

import org.springframework.security.oauth2.core.OAuth2AuthorizationException;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClientException;
import org.springframework.web.service.registry.ImportHttpServices;

import dev.javacadabra.clinica.visitas.aplicacion.dto.DatosMascotaDTO;
import dev.javacadabra.clinica.visitas.aplicacion.puerto.salida.MascotasPuerto;
import dev.javacadabra.clinica.visitas.dominio.excepcion.MascotasNoDisponibleExcepcion;

/** Las mascotas, que están en otro servicio. */
@Component
@ImportHttpServices(group = "mascotas", types = MascotasCliente.class)
class MascotasHttp implements MascotasPuerto {

    private final MascotasCliente cliente;

    MascotasHttp(MascotasCliente cliente) {
        this.cliente = cliente;
    }

    @Override
    public List<DatosMascotaDTO> buscar(Set<UUID> ids) {
        try {
            return cliente.consultarVarias(ids).stream()
                    .map(m -> new DatosMascotaDTO(m.id(), m.nombre(), m.nombrePropietario(), m.telefono()))
                    .toList();
        } catch (RestClientException | IllegalStateException | OAuth2AuthorizationException e) {
            throw new MascotasNoDisponibleExcepcion(e);
        }
    }
}
```

La excepción, en `dominio/excepcion`, y su método en `ManejadorErroresVisitas`:

```java
public class MascotasNoDisponibleExcepcion extends RuntimeException {

    public MascotasNoDisponibleExcepcion(Throwable causa) {
        super("El servicio de mascotas no responde: inténtalo más tarde", causa);
    }
}
@ExceptionHandler
ProblemDetail mascotasNoDisponible(MascotasNoDisponibleExcepcion e) {
    return ProblemDetail.forStatusAndDetail(HttpStatus.SERVICE_UNAVAILABLE, e.getMessage());
}
```

En `VisitaServicio`, al programar:

```java
/** Sin transacción: preguntar a otro servicio no debe retener una conexión con la base de datos. */
@Override
public VisitaDTO programar(NuevaVisitaDTO nueva) {
    MascotaId mascotaId = new MascotaId(nueva.mascotaId());
    if (mascotas.buscar(Set.of(nueva.mascotaId())).isEmpty()) {
        throw new NoEncontradoExcepcion("No existe la mascota " + nueva.mascotaId());
    }
    Visita visita = Visita.programar(mascotaId, nueva.veterinario(), nueva.fechaHora(), nueva.motivo(),
            LocalDateTime.now(reloj));
    if (visitas.estaOcupado(visita.getVeterinario(), visita.getFechaHora())) {
        throw new VisitaNoPermitidaExcepcion(visita.getVeterinario() + " ya tiene una visita a esa hora");
    }
    visitas.guardar(visita);
    return mapper.aDTO(visita);
}
```

La agenda es la del capítulo. `aCita` va en `VisitaMapper`:

```java
public CitaDTO aCita(Visita visita, DatosMascotaDTO mascota) {
    return new CitaDTO(
            visita.getFechaHora(),
            visita.getVeterinario(),
            visita.getMotivo(),
            mascota.nombre(),
            mascota.propietario(),
            mascota.telefono());
}
```

`programadasEl` se declara en `VisitaRepositorio` y se escribe en `VisitaRepositorioJpa`:

```java
@Override
public List<Visita> programadasEl(LocalDate dia) {
    return jpa.entre(dia.atStartOfDay(), dia.plusDays(1).atStartOfDay(), EstadoVisita.PROGRAMADA).stream()
            .map(VisitaEntidad::aDominio)
            .toList();
}
```

Usa esta consulta de `VisitaJpa`:

```java
@Query("""
        select v from VisitaEntidad v
        where v.fechaHora >= :desde and v.fechaHora < :hasta and v.estado = :estado
        order by v.fechaHora""")
List<VisitaEntidad> entre(LocalDateTime desde, LocalDateTime hasta, EstadoVisita estado);
```

La migración `V3`, antes de la mudanza:

```sql
-- las mascotas se van a otra base de datos: la visita guarda cuál es, sin comprobar que existe
alter table visitas drop constraint visitas_mascota_id_fkey;
```

Y la `V4`, solo después de comprobarla:

```sql
-- solo después de copiarlas al otro servicio
drop table mascotas;
```

En `config/visitas.yml`, dentro de `spring.http.serviceclient`:

```yaml
mascotas:
  connect-timeout: 1s
  read-timeout: 2s
```

En el gateway:

```yaml
routes:
  - id: mascotas
    uri: lb://mascotas
    predicates:
      - Path=/mascotas/**
  - id: visitas
    uri: lb://visitas
    predicates:
      - Path=/visitas/**,/analiticas/**
```

Para ver todos los cambios, archivo por archivo:

```bash
git diff -M cap08-inicio cap08-fin
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué no basta con separar el código y compartir la base de datos?</summary>

Porque siguen atados por las tablas: un cambio de uno puede romper al otro.

</details>

<details class="aviso pregunta">
<summary>La agenda tiene 60 visitas. ¿Cuántas peticiones hace a Mascotas?</summary>

Una, con todos los identificadores. Si pidiera una por visita, serían 60.

</details>

<details class="aviso pregunta">
<summary>¿Qué garantizaba la clave foránea que ahora no garantiza nadie?</summary>

Que la mascota de cada visita existe. Se comprueba al programar, pero después puede desaparecer.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>programar</code> ya no lleva <code>@Transactional</code>?</summary>

Porque tendría ocupada una conexión con la base de datos mientras espera a otro servicio.

</details>

<details class="aviso pregunta">
<summary>¿Por qué el borrado de la tabla vieja va en otra migración?</summary>

Porque no tiene vuelta atrás. Primero se copia, se cambia y se comprueba.

</details>

<details class="aviso pregunta">
<summary>Mascotas está parado. ¿Por qué se puede cancelar una visita?</summary>

Porque cancelar solo usa datos de visitas.

</details>

## Para la chuleta

<img src="/img/cursos/microservicios/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `una base por servicio` | Nadie toca la de otro |
| `composición de API` | Pedir y juntar, sin join |
| `?ids=a,b,c` | Varias en una petición |
| `pg_dump --data-only -t x` | Copia las filas de x |
| `crear, copiar, borrar` | El borrado, al final |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: Chris Richardson, [una base de datos por servicio](https://microservices.io/patterns/data/database-per-service.html) y [composición de API](https://microservices.io/patterns/data/api-composition.html).
- En inglés: Danilo Sato, [cambio en paralelo](https://martinfowler.com/bliki/ParallelChange.html).
- En inglés: Spring Boot, [migraciones con Flyway](https://docs.spring.io/spring-boot/how-to/data-initialization.html), y PostgreSQL, [`pg_dump`](https://www.postgresql.org/docs/18/app-pgdump.html).
- Probado con Java 25, Spring Boot 4.2.1, Spring Cloud 2026.0.1 y PostgreSQL 18.7: la mudanza con datos, el tiempo de pedir 60 mascotas, el límite de la URL y la caída de Mascotas. Sin probar: la mudanza sin parar.

</details>
