---
title: "Primeros pasos con Mockito"
description: "Qué es un mock, cómo se le prepara una respuesta y se comprueba que lo han llamado, y qué objetos es mejor no simular."
sidebar: {"order": 1, "label": "01 · Primeros pasos con Mockito", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es un mock y para qué sirve.
- Crear uno con `mock` y prepararle una respuesta con `when`.
- Comprobar con `verify` que tu código lo ha llamado.
- Qué responde un mock cuando no le has dicho nada.
- Qué objetos es mejor no simular.

</div>

## El problema

`VisitaServicio` se encarga de las visitas de la clínica. Para pedir una analítica necesita dos cosas de fuera: un repositorio que le dé la visita y un laboratorio que devuelva el número de la muestra.

Quieres probar **el servicio**, no el laboratorio. Con uno de verdad, el test sería lento, fallaría cuando el laboratorio no respondiera y no sabrías qué número esperar.

La solución es darle un laboratorio de mentira que responda lo que tú digas. Eso es un **mock**: un objeto simulado, con los mismos métodos que el real, que hace lo que le has preparado y **recuerda cómo lo han llamado**. Mockito es la biblioteca que los crea.

<pre class="mermaid">flowchart LR
    T[&quot;VisitaServicioTest&quot;] --&gt;|prueba| S[&quot;VisitaServicio&lt;br&gt;de verdad&quot;]
    S --&gt; V[&quot;VisitaRepositorio&lt;br&gt;mock&quot;]
    S --&gt; L[&quot;LaboratorioPuerto&lt;br&gt;mock&quot;]
    S --&gt; M[&quot;VisitaMapper&lt;br&gt;de verdad&quot;]</pre>

*El servicio que se prueba es de verdad. Solo se simula lo que lo conecta con el exterior.*

<div class="aviso info">
<p class="aviso-titulo">Qué es un colaborador</p>

Un objeto que tu clase necesita para hacer su trabajo. En la clínica llegan por el constructor, y por eso es fácil cambiarlos en un test: basta con pasarle otro.

</div>

## La dependencia

En la clínica **no hay que añadir nada**: la dependencia de tests de Spring Boot trae Mockito. Spring Boot 4.2.0 usa la 5.24.0; aquí se sube a la 5.25.0 con una propiedad del `pom.xml`:

```xml
<mockito.version>5.25.0</mockito.version>
```

En un proyecto sin Spring Boot que ya tenga JUnit, se añade así:

<div class="pestanas">

<p class="pestana-titulo">Maven (pom.xml)</p>

```xml
<dependency>
    <groupId>org.mockito</groupId>
    <artifactId>mockito-core</artifactId>
    <version>5.25.0</version>
    <scope>test</scope>
</dependency>
```

<p class="pestana-titulo">Gradle (build.gradle)</p>

```groovy
dependencies {
    testImplementation("org.mockito:mockito-core:5.25.0")
}
```

</div>

<!-- /pestañas -->

Mockito 5.25.0 necesita Java 11 o superior.

<div class="aviso ojo">
<p class="aviso-titulo">El aviso «Mockito is currently self-attaching» no es un fallo</p>

Con un JDK reciente, al lanzar los tests salen unas líneas como estas:

```text
Mockito is currently self-attaching to enable the inline-mock-maker. This will no longer work in future releases of the JDK.
WARNING: A Java agent has been loaded dynamically (…)
```

Para crear los mocks, Mockito se engancha a la máquina virtual de Java mientras funciona, y las versiones futuras de Java no lo permitirán sin configurarlo antes. Hoy los tests pasan igual. Se configura en el capítulo 11.

</div>

## Crear un mock

```java
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

LaboratorioPuerto laboratorio = mock(LaboratorioPuerto.class);
```

Esos tres `import` son los de este capítulo. `laboratorio` ya se puede usar como cualquier `LaboratorioPuerto`. Aquí es una interfaz, pero Mockito también simula clases.

## Preparar una respuesta: `when`

```java
when(laboratorio.solicitarAnalitica(visitaId)).thenReturn("LAB-7");
```

Se lee tal cual: «cuando pidan la analítica de esta visita, devuelve `LAB-7`». A esto se le llama ***stubbing***, y la respuesta preparada es un ***stub***.

- Responde lo mismo **todas las veces** que se llame.
- Vale para **esos argumentos**. Con otra visita, el mock no tiene nada preparado.
- Si preparas dos veces la misma llamada, **cuenta la última**.

Primero se prepara y después se llama a tu código. Al revés, la respuesta llega tarde.

Este test usa dos respuestas para comprobar que no se programan dos visitas a la misma hora:

```java
@Test
void rechaza_una_hora_ocupada() {
    when(mascotas.buscarPorId(luna.getId())).thenReturn(Optional.of(luna));
    when(visitas.estaOcupado("Dra. Ruiz", MANANA)).thenReturn(true);

    NuevaVisitaDTO nueva = new NuevaVisitaDTO(luna.getId().valor(), "Dra. Ruiz", MANANA, "Vacuna");

    assertThrows(VisitaNoPermitidaExcepcion.class, () -> servicio.programar(nueva));
}
```

Para que la hora esté ocupada no hace falta crear otra visita: el repositorio simulado dice que lo está.

## Lo que responde sin preparar

Un mock no falla si lo llaman sin una respuesta preparada. Devuelve un valor «vacío»:

| El método devuelve… | El mock responde… |
|---|---|
| `int`, `Integer`… | `0` |
| `boolean` | `false` |
| `List` y otras colecciones | una colección vacía |
| `Optional` | `Optional.empty()` |
| `String` u otro objeto | `null` |
| `void` | nada: no hace nada |

A veces viene bien: un repositorio recién simulado no encuentra nada, y no hay que prepararlo.

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>null</code> inesperado suele ser una respuesta mal preparada</p>

Si preparas la respuesta para una visita y tu código pregunta por otra, el mock devuelve `null` sin avisar, y el fallo no menciona a Mockito:

```text
expected: <LAB-7> but was: <null>
```

Mira primero si los argumentos de `when` son los mismos con los que llama tu código. El argumento se compara con `equals`.

</div>

## Comprobar una llamada: `verify`

Algunos métodos no devuelven nada que puedas mirar. `guardar` es `void`: lo único que se puede comprobar es que **lo han llamado**. El mock lo recuerda:

```java
verify(visitas).guardar(visita);
```

«Verifica que a `visitas` le han pedido guardar esta visita». Va al final, después de llamar a tu código, y pide **una** llamada con **ese** argumento.

Si nadie lo ha llamado, falla así:

```text
Wanted but not invoked:
visitaRepositorio.guardar(
    Visita(id=VisitaId[valor=6153fa6a-…], fechaHora=2027-01-16T10:00, estado=CANCELADA)
);
…
However, there was exactly 1 interaction with this mock:
visitaRepositorio.buscarPorId(
    VisitaId[valor=6153fa6a-…]
);
```

`Wanted` es la llamada que esperabas. Debajo salen las que sí ha habido: al repositorio le han pedido buscar, pero no guardar.

<div class="aviso ojo">
<p class="aviso-titulo">El paréntesis de <code>verify</code> se cierra antes del punto</p>

Es `verify(laboratorio).solicitarAnalitica(id)`, no `verify(laboratorio.solicitarAnalitica(id))`. Con el segundo, el error habla de otra cosa:

```text
Argument passed to verify() should be a mock but is null!
```

Si esa llamada tiene una respuesta preparada, en lugar de `is null!` dice `is of type String and is not a mock!`. En `when` es al revés: la llamada va **dentro** del paréntesis.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">No verifiques lo que ya has preparado</p>

Si el test comprueba que el servicio devuelve `LAB-7`, ya sabes que ha llamado al laboratorio: el número solo puede venir de ahí. Un `verify(laboratorio)` más no aporta nada, y la documentación lo llama «redundante». Deja `verify` para las llamadas que no se notan en el resultado, como `guardar`.

</div>

## ¿Hace falta un mock?

Simular es tan cómodo que es fácil pasarse. La wiki de Mockito es clara: **no lo simules todo**. Si todo está simulado, ¿qué estás probando?

| Objeto | ¿Mock? | En la clínica |
|---|---|---|
| Lo que sale de la aplicación | ✅ | `LaboratorioPuerto`, los repositorios |
| Los datos | — | `NuevaVisitaDTO`, `Propietario`, `VisitaId` |
| Las reglas de tu dominio | — | `Visita`, `Mascota` |
| El código sencillo, sin nada externo | — | `VisitaMapper` |
| Lo que ya trae Java | — | `List`, `Optional`, `Clock` |

**Los datos** se crean con `new` o con su builder. Si crear uno cuesta mucho, la wiki lo ve como una señal de que ese código necesita un arreglo, no un mock.

**Las reglas del dominio** son lo que quieres probar. Fíjate en este test, que simula la visita:

```java
Visita visita = mock(Visita.class);
when(visita.getId()).thenReturn(id);
when(visita.getMascotaId()).thenReturn(MascotaId.nuevo());
when(visita.getEstado()).thenReturn(EstadoVisita.CANCELADA);
when(visitas.buscarPorId(id)).thenReturn(Optional.of(visita));

assertEquals("CANCELADA", servicio.cancelar(id.valor()).estado());
```

Está en verde, y sigue en verde si borras del servicio la línea que cancela la visita. El estado no lo ha puesto tu código: lo ha puesto el test.

**El reloj** es un caso especial. `VisitaServicio` necesita saber qué hora es, y Java ya trae un reloj parado para los tests:

```java
Clock reloj = Clock.fixed(AHORA.toInstant(ZoneOffset.UTC), ZoneOffset.UTC);
```

Siempre da la misma hora, así que el test da lo mismo hoy que dentro de un año.

<div class="aviso consejo">
<p class="aviso-titulo">La regla de este curso</p>

Empieza con objetos de verdad. Usa un mock cuando el de verdad sea lento, falle por su cuenta, no te deje provocar el caso que quieres o no te deje ver lo que ha pasado.

</div>

La wiki añade otro consejo: no simules tipos que no son tuyos, como los de una biblioteca. En la clínica no hace falta, porque `LaboratorioPuerto` es una interfaz propia. El capítulo 07 vuelve sobre esto.

## Práctica

`VisitaServicio` no tiene tests propios. Vas a escribir los tres primeros.

- [ ] Clona [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales), ábrelo y crea tu rama desde la etiqueta `base-1`: `git switch -c tutorial/mockito base-1`. En el `pom.xml`, añade `<mockito.version>5.25.0</mockito.version>` dentro de `<properties>`.
- [ ] Ejecuta `./mvnw test` antes de tocar nada: 6 tests en verde.
- [ ] Lee `VisitaServicio`, en `src/main/java/dev/javacadabra/clinica/aplicacion/servicio/`. Fíjate en los cinco objetos que recibe el constructor y en `cancelar` y `solicitarAnalitica`.
- [ ] Crea la clase `VisitaServicioTest` en `src/test/java/dev/javacadabra/clinica/aplicacion/servicio/`.
- [ ] Prepara el servicio en campos de la clase: **mocks** para `VisitaRepositorio`, `MascotaRepositorio` y `LaboratorioPuerto`; **de verdad**, un `new VisitaMapper()` y un reloj parado en `LocalDateTime.of(2027, 1, 15, 10, 0)`.
- [ ] Escribe un método `visita()` que cree una visita de verdad para el día siguiente a esa hora, con `Visita.programar(…)`. Ese método recibe la mascota (`MascotaId.nuevo()`), el veterinario, la fecha, el motivo y la hora actual.
- [ ] Test `devuelve_el_numero_del_laboratorio`: el repositorio encuentra la visita y el laboratorio responde `LAB-7`. Comprueba que `solicitarAnalitica` devuelve ese número. El servicio recibe un `UUID`: es `visita.getId().valor()`.
- [ ] Test `avisa_si_la_visita_no_existe`: pide la analítica de un `UUID.randomUUID()` y comprueba que se lanza `NoEncontradoExcepcion`. ¿Hace falta preparar alguna respuesta?
- [ ] Test `guarda_la_visita_cancelada`: cancela una visita y comprueba dos cosas, que el estado del DTO es `CANCELADA` y que se ha guardado en el repositorio.
- [ ] Ejecuta `./mvnw test`: 9 en verde.

**Míralo fallar.** Este paso enseña para qué ha servido el mock:

- [ ] En el método `cancelar` de `VisitaServicio`, borra la línea `visitas.guardar(visita);`.
- [ ] Lanza los tests que recorren la aplicación entera. Siguen en verde, aunque la visita ya no se guarda:

  ```bash
  ./mvnw test -Dtest=ClinicaApplicationTests
  ```

- [ ] Lanza los tuyos. `guarda_la_visita_cancelada` falla: lee el mensaje.

  ```bash
  ./mvnw test -Dtest=VisitaServicioTest
  ```

- [ ] Deshaz el cambio:

  ```bash
  git restore src/main/java/dev/javacadabra/clinica/aplicacion/servicio/VisitaServicio.java
  ```

- [ ] Ejecuta `./mvnw test`: tienen que salir 9 tests en verde. Después, rompe a propósito `VisitaServicio` y comprueba que falla el test que toca: haz que `solicitarAnalitica` pida la analítica de `VisitaId.nuevo()`, cambia el `orElseThrow(…)` de `buscar` por `orElse(null)` o quita la línea que cancela la visita. Deshaz cada cambio antes del siguiente. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<div class="aviso info">
<p class="aviso-titulo">Por qué el otro test no se entera</p>

El repositorio de la clínica guarda las visitas en memoria y devuelve **el mismo objeto** que tiene guardado. Al cancelarlo, cambia también el del repositorio, aunque nadie llame a `guardar`. Con una base de datos de verdad, la cancelación se perdería. Por eso aquí se simula el repositorio, aunque el de verdad sea rápido y no falle: no te deja ver si alguien ha llamado a `guardar`, y el mock sí.

</div>

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/aplicacion/servicio/VisitaServicioTest.java`:

```java
package dev.javacadabra.clinica.aplicacion.servicio;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.Optional;
import java.util.UUID;

import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.aplicacion.dto.VisitaDTO;
import dev.javacadabra.clinica.aplicacion.mapper.VisitaMapper;
import dev.javacadabra.clinica.aplicacion.puerto.salida.LaboratorioPuerto;
import dev.javacadabra.clinica.dominio.excepcion.NoEncontradoExcepcion;
import dev.javacadabra.clinica.dominio.modelo.MascotaId;
import dev.javacadabra.clinica.dominio.modelo.Visita;
import dev.javacadabra.clinica.dominio.repositorio.MascotaRepositorio;
import dev.javacadabra.clinica.dominio.repositorio.VisitaRepositorio;

class VisitaServicioTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);

    private final VisitaRepositorio visitas = mock(VisitaRepositorio.class);
    private final MascotaRepositorio mascotas = mock(MascotaRepositorio.class);
    private final LaboratorioPuerto laboratorio = mock(LaboratorioPuerto.class);
    private final Clock reloj = Clock.fixed(AHORA.toInstant(ZoneOffset.UTC), ZoneOffset.UTC);
    private final VisitaServicio servicio = new VisitaServicio(visitas, mascotas, laboratorio, new VisitaMapper(), reloj);

    @Test
    void devuelve_el_numero_del_laboratorio() {
        Visita visita = visita();
        when(visitas.buscarPorId(visita.getId())).thenReturn(Optional.of(visita));
        when(laboratorio.solicitarAnalitica(visita.getId())).thenReturn("LAB-7");

        assertEquals("LAB-7", servicio.solicitarAnalitica(visita.getId().valor()));
    }

    @Test
    void avisa_si_la_visita_no_existe() {
        assertThrows(NoEncontradoExcepcion.class, () -> servicio.solicitarAnalitica(UUID.randomUUID()));
    }

    @Test
    void guarda_la_visita_cancelada() {
        Visita visita = visita();
        when(visitas.buscarPorId(visita.getId())).thenReturn(Optional.of(visita));

        VisitaDTO cancelada = servicio.cancelar(visita.getId().valor());

        assertEquals("CANCELADA", cancelada.estado());
        verify(visitas).guardar(visita);
    }

    private static Visita visita() {
        return Visita.programar(MascotaId.nuevo(), "Dra. Ruiz", AHORA.plusDays(1), "Vacuna", AHORA);
    }
}
```

- `avisa_si_la_visita_no_existe` no prepara nada: sin respuesta preparada, `buscarPorId` devuelve `Optional.empty()`, que es justo «no existe».
- `mascotas` no se usa en estos tests, pero el constructor lo pide.
- Solo hay un `verify`. En los otros dos tests, el resultado ya lo dice todo.
- JUnit crea un objeto nuevo de la clase para cada test, así que cada uno estrena sus mocks.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué dos cosas hace un mock que no hace un objeto normal?</summary>

Responde lo que le has preparado y recuerda cómo lo han llamado.

</details>

<details class="aviso pregunta">
<summary>¿Qué devuelve <code>visitas.buscarPorId(id)</code> si <code>visitas</code> es un mock sin nada preparado?</summary>

`Optional.empty()`. Con un `String` sería `null`; con un `boolean`, `false`.

</details>

<details class="aviso pregunta">
<summary>¿Dónde va la llamada en <code>when</code>, y dónde en <code>verify</code>?</summary>

En `when`, dentro del paréntesis: `when(m.metodo(x))`. En `verify`, fuera: `verify(m).metodo(x)`.

</details>

<details class="aviso pregunta">
<summary>El test comprueba que el servicio devuelve <code>LAB-7</code>. ¿Añades <code>verify(laboratorio).solicitarAnalitica(…)</code>?</summary>

No. Es redundante: si no lo hubiera llamado, no tendría ese número.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se simula <code>Visita</code>?</summary>

Porque sus reglas son parte de lo que quieres probar. Con una visita simulada, el estado lo decide el test, y el fallo del código no se ve.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo merece la pena un mock?</summary>

Cuando el objeto de verdad es lento, falla por su cuenta, no te deja provocar el caso que buscas o no te deja ver lo que ha pasado. Suele ser lo que conecta con el exterior.

</details>

## Para la chuleta

<img src="/img/cursos/mockito/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `mock(Tipo.class)` | Crea un mock |
| `when(m.f(x))` | Al llamar con x… |
| `.thenReturn(valor)` | …responde esto |
| `verify(m).f(x)` | Lo han llamado una vez |
| `Clock.fixed(inst, zona)` | Reloj parado |
| `Puerto, repositorio` | Sí: sale de la aplicación |
| `DTO, record` | No: créalo |
| `Entidad del dominio` | No: usa la de verdad |
| `List, Optional` | No: usa los de Java |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Primeros pasos](https://javadoc.io/doc/org.mockito/mockito-core/5.25.0/org.mockito/org/mockito/Mockito.html#1): presentación y secciones 1 y 2 del Javadoc
- [Cómo escribir buenos tests](https://github.com/mockito/mockito/wiki/How-to-write-good-tests)
- Comprobado con Mockito 5.25.0, JUnit 6.1.3, Spring Boot 4.2.0 y Java 25 en la clínica, porque las páginas traducidas no lo dicen: los mensajes, `Optional.empty()`, que los argumentos se comparan con `equals`, que `verify` pide exactamente una llamada, el test con la visita simulada, que `ClinicaApplicationTests` no detecta que falta guardar y el recuento de tests. La versión mínima de Java sale de las clases publicadas de Mockito. La tabla de qué simular aplica a la clínica los consejos de la wiki; el del reloj y la regla del curso son propios.

</details>
