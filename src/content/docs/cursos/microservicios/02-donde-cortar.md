---
title: "Dónde cortar"
description: "Encontrar las fronteras de una aplicación por su vocabulario y sus reglas, dibujar el mapa de servicios de la clínica y hacer el primer corte dentro del monolito, vigilado por un test."
sidebar: {"order": 2, "label": "02 · Dónde cortar", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Reconocer las fronteras de una aplicación por sus palabras y sus reglas, no por sus tablas.
- Dibujar el mapa de servicios de la clínica y decidir cuál sale primero.
- Encontrar las dependencias que se ven en el código y las que no.
- Cortar dentro del monolito, y que un test vigile el corte.

</div>

## Tres formas de cortar mal

La clínica ha crecido y se ha decidido separarla. La primera pregunta no es con qué herramienta, sino por dónde. Estas tres ideas salen siempre en la primera reunión:

| Idea | Qué pasa después |
|---|---|
| Por capas: un servicio para la web, otro para las reglas y otro para los datos | Añadir un campo a la visita obliga a cambiar y desplegar los tres |
| Por tablas: un servicio por cada una | Son almacenes de datos sin reglas; las reglas acaban repartidas entre quienes los llaman |
| Por tamaño: «que ninguno pase de mil líneas» | Se separan cosas que siempre cambian juntas |

Las tres llevan al **monolito distribuido** del capítulo 01: servicios que no pueden cambiar uno sin otro. Un buen corte consigue lo contrario: **que la mayoría de los cambios toquen un solo servicio**.

## Escuchar las palabras

En la clínica, pregunta a tres personas qué es una mascota:

- **En recepción**: un nombre, una especie y el teléfono de su propietario.
- **En la agenda**: con quién es la cita de las diez.
- **En el laboratorio**: nada. Allí llegan tubos con una etiqueta. Si la muestra es de Luna o de una vaca de otra clínica, el análisis es el mismo.

Cada área tiene su propio modelo de la realidad, y los tres son correctos. Intentar que compartan una única clase `Mascota` que sirva para todo acaba en una clase enorme que nadie se atreve a tocar.

En el diseño guiado por el dominio (DDD), cada zona donde las palabras tienen un solo significado se llama **contexto delimitado** (*bounded context*). Dentro, un modelo coherente. Fuera, otro. Y entre ellos, una traducción. Es el mejor candidato a servicio que vas a encontrar.

<div class="aviso info">
<p class="aviso-titulo">Cuatro pistas de que ahí hay una frontera</p>

- **Cambia el vocabulario.** Lo que en la agenda es una visita, en el laboratorio es la referencia de una muestra.
- **Cambian por motivos distintos.** Un tipo nuevo de análisis no afecta a la agenda.
- **Manda gente distinta.** El laboratorio tiene su responsable y sus prioridades.
- **No comparten una regla inmediata.** Lo explica el apartado siguiente.

</div>

### Lo que no se puede separar

Un veterinario no puede tener dos visitas a la misma hora. Para cumplirlo hay que mirar las demás visitas y guardar la nueva sin que nadie se cuele en medio. En la clínica lo garantiza un índice único de PostgreSQL. Si las visitas estuvieran repartidas entre dos bases de datos, ninguna de las dos podría asegurarlo.

La regla práctica: **lo que tiene que ser cierto en todo momento se queda en el mismo servicio**. Entre servicios distintos hay ratos en que los datos no cuadran, como verás en los capítulos 08 y 10.

## El mapa de la clínica

Con esas pistas salen tres áreas, y una cuarta que todavía no existe:

| Área | Sus palabras | Sus datos | Su regla |
|---|---|---|---|
| Mascotas | mascota, propietario | fichas y teléfonos | Toda mascota tiene propietario |
| Visitas | cita, veterinario, agenda | visitas | Un veterinario, una visita a la vez |
| Laboratorio | muestra, referencia, resultado | resultados | Ninguna analítica sin resultado |
| Avisos (capítulo 10) | mensaje, destinatario | envíos | — |

<pre class="mermaid">flowchart LR
  V[&quot;Visitas&quot;] -- &quot;¿existe esta mascota?&lt;br&gt;¿a quién llamo?&quot; --&gt; M[&quot;Mascotas&quot;]
  V -- &quot;analiza esta muestra&quot; --&gt; L[&quot;Laboratorio&quot;]
  V -. &quot;visita programada&quot; .-&gt; A[&quot;Avisos&lt;br&gt;(capítulo 10)&quot;]</pre>

*La flecha va de quien necesita a quien le da servicio. Mascotas y Laboratorio no necesitan a nadie.*

Este dibujo se llama **mapa de contextos**, y lo importante son las flechas. Si dos áreas se señalan la una a la otra, o el corte está mal hecho o son una sola.

### ¿Cuál sale primero?

Dos consejos de quienes ya lo han hecho: empezar por algo sencillo y poco acoplado, para aprender a operar un servicio con poco riesgo; y que **el servicio nuevo no dependa del monolito**. Si depende, cada cambio en el monolito puede romperlo, y lo que se buscaba era que tuvieran vidas separadas.

| Candidato | ¿Quién lo necesita? | ¿A quién necesita? | ¿Compensa sacarlo? |
|---|---|---|---|
| Laboratorio | Visitas | a nadie | Sí: es el que más carga recibe, y quiere trabajar para otras clínicas |
| Mascotas | Visitas | a nadie | Más tarde: la agenda cruza sus datos en cada consulta |
| Visitas | — | a los otros dos | El último |

Empieza Laboratorio. O empezaría, porque el mapa dice que no necesita a nadie y el código dice otra cosa.

## Lo que dice el código

Para este capítulo, el código de la clínica está ordenado de otra manera. En el 01, las carpetas principales eran las capas. Ahora son las áreas, y cada una tiene dentro sus capas:

```text
Capítulo 01             Capítulo 02
clinica/                clinica/
├── dominio/            ├── mascotas/
├── aplicacion/         │   ├── dominio/
└── infraestructura/    │   ├── aplicacion/
                        │   └── infraestructura/
                        ├── visitas/      (igual por dentro)
                        ├── laboratorio/  (igual por dentro)
                        └── compartido/
```

Por fuera la clínica hace lo mismo que antes: solo se han movido clases. Pero ahora se ve qué es de quién, y cada `import` que cruza de una carpeta a otra es una dependencia entre áreas. En el laboratorio aparecen estos:

```java
package dev.javacadabra.clinica.laboratorio.aplicacion.servicio;

import dev.javacadabra.clinica.visitas.dominio.modelo.Visita;
import dev.javacadabra.clinica.visitas.dominio.modelo.VisitaId;
import dev.javacadabra.clinica.visitas.dominio.repositorio.VisitaRepositorio;
```

El laboratorio conoce las visitas, porque antes de analizar comprueba que la visita existe. La flecha va justo al revés que en el mapa. Si saliera así a otro servicio, tendría que preguntar a la clínica por la red, en cada análisis, si la visita existe. Dependería del monolito: con la clínica parada no podría analizar nada, y un cambio en las visitas podría romperlo.

### Que lo vigile un test

Buscar los `import` a mano sirve una vez. Para que la frontera no se vuelva a romper hace falta algo que la mire siempre. **ArchUnit** es una biblioteca que lee las clases compiladas y comprueba reglas sobre ellas dentro de un test normal:

```java
@Test
void laboratorio_no_conoce_a_nadie() {
    noClasses().that().resideInAPackage(LABORATORIO)
            .should().dependOnClassesThat()
            .resideInAnyPackage(VISITAS, MASCOTAS)
            .check(CLASES);
}
```

Se lee casi como una frase: ninguna clase del laboratorio debe depender de clases de visitas o de mascotas. Hoy falla, y encuentra **16 dependencias**.

## Lo que el código no dice

Hay dependencias que ningún `import` enseña, porque pasan por la base de datos. En la clínica hay tres: dos claves foráneas y una consulta.

**Las claves foráneas.** La tabla de analíticas apunta a la de visitas, así que no pueden vivir en bases distintas:

```sql
create table analiticas (
    id        uuid primary key,
    visita_id uuid not null references visitas,
    resultado text not null
);
```

La de visitas apunta igual a la de mascotas, con `mascota_id`.

**La consulta que cruza áreas.** La agenda del día junta las visitas con el nombre y el teléfono de cada mascota:

```sql
from VisitaEntidad v join MascotaEntidad m on m.id = v.mascotaId
```

La consulta es un texto, y ArchUnit no mira dentro de los textos. Para él, las visitas no saben que existe `MascotaEntidad`.

Por eso una base de datos compartida es la forma más silenciosa de seguir unidos: se separan las aplicaciones, pero cambiar una columna sigue rompiendo a las demás. **Al mirar dónde cortar, mira también las tablas.**

La clave foránea de las analíticas la quitarás en la práctica. La de las mascotas y la agenda se quedan como están hasta el capítulo 08, cuando salga Mascotas; por eso Mascotas no va primero.

## Darle la vuelta a la flecha

¿Quién tiene que comprobar que la visita existe? Quien sabe qué es una visita. El laboratorio solo necesita algo con lo que etiquetar la muestra:

| | Antes | Después |
|---|---|---|
| Quién recibe `POST /analiticas` | Laboratorio | Visitas |
| Quién comprueba la visita | Laboratorio | Visitas |
| Qué recibe el laboratorio | un `VisitaId` | un `UUID`, la referencia |
| Quién conoce a quién | Laboratorio a Visitas | Visitas a Laboratorio |

Para pedir el análisis, las visitas definen un **puerto**: una interfaz que dice qué necesitan de un laboratorio, sin decir cuál es ni dónde está.

```java
public interface LaboratorioPuerto {

    AnaliticaVisitaDTO analizar(UUID visitaId);

    AnaliticaVisitaDTO consultar(UUID analiticaId);
}
```

Y un **adaptador** lo cumple. Por ahora, llamando al laboratorio que está en la misma aplicación. Aquí faltan el constructor, que recibe los dos casos de uso del laboratorio, y `consultar`, que es igual:

```java
@Component
class LaboratorioLocal implements LaboratorioPuerto {

    @Override
    public AnaliticaVisitaDTO analizar(UUID visitaId) {
        return traducir(solicitarAnalitica.solicitar(visitaId));
    }

    // lo que para el laboratorio es una referencia,
    // para nosotros es una visita
    private static AnaliticaVisitaDTO traducir(AnaliticaDTO analitica) {
        return new AnaliticaVisitaDTO(analitica.id(),
                analitica.referencia(), analitica.resultado());
    }
}
```

Ese `traducir` es la frontera entre los dos contextos, escrita en Java. En todas las visitas, solo esta clase sabe que hay un laboratorio al otro lado. Cuando Laboratorio se vaya a otro servicio, en el capítulo 03, se cambiará este adaptador y habrá que tratar los fallos de la red, pero las reglas de las visitas y el puerto seguirán igual.

<div class="aviso ojo">
<p class="aviso-titulo">Lo que se pierde al quitar la clave foránea</p>

PostgreSQL ya no impide guardar un resultado con una referencia que no es de nadie: ahora depende de que el código lo compruebe antes. Aquí es asumible, porque las visitas se cancelan pero no se borran. Es un coste real, y aparecerá cada vez que separes datos.

</div>

## ¿Y si nos quedamos aquí?

Después de la práctica tendrás un monolito con fronteras claras y vigiladas. Se suele llamar **monolito modular**, y para muchas aplicaciones es el final del camino: el código está ordenado y no se paga nada de la factura del capítulo 01.

También es la forma barata de equivocarse. Si dentro de un mes la frontera resulta estar mal puesta, moverla son unos cambios en el IDE. Con dos servicios desplegados, son dos bases de datos, una API y quienes la usan. **Corta primero por dentro, y separa solo lo que haga falta.**

## Práctica

Vas a separar Laboratorio de Visitas sin sacarlo de la aplicación. Necesitas Java 25, Docker y Git. No hay que arrancar nada: los tests levantan su propia base de datos.

<div class="aviso info">
<p class="aviso-titulo">El proyecto todavía no es público</p>

La práctica se hace sobre `clinica-microservicios`, que se publicará con el curso. Hasta entonces, puedes leer los pasos y la solución.

</div>

- [ ] Entra en la carpeta del proyecto:

  ```bash
  cd clinica-microservicios
  ```

- [ ] Si has hecho el capítulo 01, para la clínica y guarda tu trabajo antes de cambiar de rama:

  ```bash
  git commit -am "Capítulo 01"
  ```

- [ ] Crea la rama de este capítulo desde su punto de partida:

  ```bash
  git switch -c mi-cap02 cap02-inicio
  ```

- [ ] Antes de mirar el código, dibuja en un papel tu mapa: las áreas, qué datos son de cada una y quién necesita a quién. Compáralo con el del capítulo. Que no coincida no es un error, pero tienes que poder explicar por qué.
- [ ] Pregunta al código qué fronteras se rompen, en la carpeta `clinica`:

  ```bash
  cd clinica
  ```

  ```bash
  ./mvnw test -Dtest=FronterasTests
  ```

  Fallan dos de cuatro tests. El primero dice que sobra la clave foránea `analiticas_visita_id_fkey`. El segundo da la lista de las 16 dependencias, una por línea.

- [ ] Trae hechos los tres archivos que solo son declaraciones: el puerto, el caso de uso y el DTO de las visitas.

  ```bash
  git restore --source cap02-fin -- '*/AnaliticaVisitaDTO.java' '*/AnaliticasVisitaCasoUso.java' '*/LaboratorioPuerto.java'
  ```

- [ ] En `laboratorio`, cambia `VisitaId visitaId` por `UUID referencia` en `Analitica`, `AnaliticaEntidad`, `AnalizadorPuerto` y `AnalizadorLento`, y el nombre `visitaId` por `referencia` en `AnaliticaDTO` y `SolicitarAnaliticaCasoUso`. En `AnaliticaServicio` sobran el repositorio de visitas y la comprobación, y `aDTO` pasa a usar `analitica.referencia()`.
- [ ] En `visitas`, crea `AnaliticaVisitaServicio` (en `aplicacion/servicio`), que implementa `AnaliticasVisitaCasoUso`: `solicitar` comprueba que la visita existe y llama al puerto; `consultar` solo llama al puerto. Crea también `LaboratorioLocal` (en `infraestructura/adaptador/salida/laboratorio`), completando el adaptador que has visto arriba.
- [ ] Mueve `AnaliticaController` y `NuevaAnaliticaDTO` de `laboratorio` a `visitas`, a las mismas subcarpetas, y haz que el controlador use `AnaliticasVisitaCasoUso`. La API no cambia: sigue recibiendo y devolviendo `visitaId`.
- [ ] Quita la clave foránea y cambia el nombre de la columna a `referencia`, en un archivo nuevo de `src/main/resources/db/migration` que se llame `V2__laboratorio_independiente.sql`.

  <div class="aviso ojo">
  <p class="aviso-titulo">No cambies <code>V1__tablas.sql</code></p>

  Flyway guarda la huella de cada migración que aplica y la compara al arrancar. Si cambias una ya aplicada, la clínica no arranca donde ya hubiera datos: `Migration checksum mismatch for migration version 1`. Lo ya aplicado se corrige con otra migración.

  </div>

- [ ] Ejecuta todos los tests. Tienen que pasar los diez:

  ```bash
  ./mvnw test
  ```

- [ ] Comprueba que `./mvnw test` pasa entero en la carpeta `clinica`: los cuatro tests de `FronterasTests` y los seis que ya había. Después, compara tu código con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

El laboratorio ya no pregunta por la visita (`AnaliticaServicio`):

```java
@Override
public AnaliticaDTO solicitar(UUID referencia) {
    Analitica analitica = Analitica.nueva(referencia,
            analizador.analizar(referencia));
    analiticas.guardar(analitica);
    return aDTO(analitica);
}
```

Lo pregunta quien sabe qué es una visita (`AnaliticaVisitaServicio`):

```java
@Override
public AnaliticaVisitaDTO solicitar(UUID visitaId) {
    if (visitas.buscarPorId(new VisitaId(visitaId)).isEmpty()) {
        throw new NoEncontradoExcepcion("No existe la visita " + visitaId);
    }
    return laboratorio.analizar(visitaId);
}
```

Sigue sin llevar `@Transactional`, por lo que viste en el capítulo 01: ocuparía una conexión mientras se espera.

Y la migración, `V2__laboratorio_independiente.sql`:

```sql
alter table analiticas drop constraint analiticas_visita_id_fkey;
alter table analiticas rename column visita_id to referencia;
```

Para ver todos los cambios, archivo por archivo:

```bash
git diff cap02-inicio cap02-fin
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué es un contexto delimitado?</summary>

Una zona de la aplicación donde cada palabra tiene un solo significado y el modelo es coherente. Entre dos contextos hay que traducir.

</details>

<details class="aviso pregunta">
<summary>¿Por qué es mala idea un servicio por tabla?</summary>

Porque las reglas del negocio usan varias tablas. Los servicios quedarían en almacenes de datos sin reglas, y casi cualquier cambio tocaría varios.

</details>

<details class="aviso pregunta">
<summary>¿Por qué comprobar que un veterinario esté libre y guardar la visita van en el mismo servicio?</summary>

Porque la regla tiene que cumplirse siempre, también con dos peticiones a la vez, y eso solo lo garantiza una misma base de datos.

</details>

<details class="aviso pregunta">
<summary>¿Por qué Laboratorio sale antes que Mascotas?</summary>

No necesita a nadie y es el que más carga recibe. La agenda, en cambio, cruza los datos de las mascotas en cada consulta, y separarlas cuesta más.

</details>

<details class="aviso pregunta">
<summary>El test de ArchUnit pasa. ¿Ya no hay dependencias entre las áreas?</summary>

No se puede asegurar: solo ve las que hay entre clases. Las claves foráneas hay que buscarlas en las migraciones, y las consultas que cruzan tablas, dentro de los textos de `@Query`.

</details>

<details class="aviso pregunta">
<summary>¿Para qué sirve el puerto si el laboratorio sigue en la misma aplicación?</summary>

Para que las visitas no sepan dónde está. Cuando se vaya a otro servicio, se cambiará el adaptador, y las reglas de las visitas no se tocarán.

</details>

## Para la chuleta

<img src="/img/cursos/microservicios/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| contexto delimitado | Una palabra, un significado |
| mapa de contextos | Quién necesita a quién |
| `noClasses().that()…` | Vigila una frontera |
| `references` | Dependencia oculta |
| puerto y adaptador | Aísla lo que cambia |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés, de Martin Fowler: [BoundedContext](https://martinfowler.com/bliki/BoundedContext.html) e [IntegrationDatabase](https://martinfowler.com/bliki/IntegrationDatabase.html), sobre por qué evitar una base de datos compartida.
- En inglés, de Zhamak Dehghani: [How to break a Monolith into Microservices](https://martinfowler.com/articles/break-monolith-into-microservices.html), sobre qué separar primero y hacia dónde van las dependencias.
- En inglés: [guía de ArchUnit](https://www.archunit.org/userguide/html/000_Index.html).
- En inglés: [validación de migraciones en Flyway](https://documentation.red-gate.com/flyway/reference/commands/validate).
- Probado con Java 25, Spring Boot 4.2.1, ArchUnit 1.5.1 y PostgreSQL 18.7: las dependencias, los tests y la migración.

</details>
