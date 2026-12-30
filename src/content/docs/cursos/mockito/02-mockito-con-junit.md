---
title: "Mockito con JUnit"
description: "Crear los mocks con @Mock y la extensión de JUnit, qué hace @InjectMocks y cuándo no conviene, y cómo el modo estricto avisa de las respuestas que sobran o no encajan."
sidebar: {"order": 2, "label": "02 · Mockito con JUnit", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Crear los mocks con `@Mock` y la extensión de Mockito para JUnit.
- Por qué el objeto que pruebas se crea en `@BeforeEach`.
- Qué hace `@InjectMocks` y qué se calla.
- Leer los dos avisos del modo estricto: una respuesta que sobra y una que no encaja.

</div>

En el [capítulo 01](/cursos/mockito/01-primeros-pasos/) creaste cada mock con `mock(…)`. Funciona, y no está mal. Mockito trae además una **extensión de JUnit** que los crea por ti y vigila que las respuestas que preparas se usen.

<div class="aviso info">
<p class="aviso-titulo">Qué es una extensión de JUnit</p>

Una clase que JUnit ejecuta alrededor de tus tests: antes, después o las dos cosas. Se activa con `@ExtendWith` encima de la clase de test.

</div>

## La dependencia

La extensión va en otro artefacto, `mockito-junit-jupiter`. En la clínica ya está: la trae Spring Boot. Sin Spring Boot, se añade así, y ya incluye `mockito-core`:

<div class="pestanas">

<p class="pestana-titulo">Maven (pom.xml)</p>

```xml
<dependency>
    <groupId>org.mockito</groupId>
    <artifactId>mockito-junit-jupiter</artifactId>
    <version>5.25.0</version>
    <scope>test</scope>
</dependency>
```

<p class="pestana-titulo">Gradle (build.gradle)</p>

```groovy
dependencies {
    testImplementation("org.mockito:mockito-junit-jupiter:5.25.0")
}
```

</div>

<!-- /pestañas -->

## Los mocks, con `@Mock`

```java
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class VisitaServicioTest {

    @Mock
    private VisitaRepositorio visitas;
    @Mock
    private LaboratorioPuerto laboratorio;
```

Antes de cada test, la extensión crea un mock para cada campo con `@Mock`. `when` y `verify` se usan igual que antes.

Además, los fallos usan el **nombre del campo**. En el capítulo 01 ponía `visitaRepositorio.guardar(…)`; ahora, `visitas.guardar(…)`. Se nota cuando hay dos mocks del mismo tipo.

<div class="aviso ojo">
<p class="aviso-titulo">Sin la extensión, <code>@Mock</code> no hace nada</p>

Si olvidas `@ExtendWith`, todo compila, pero los campos se quedan en `null`:

```text
NullPointerException: Cannot invoke "…VisitaRepositorio.buscarPorId(…)" because "this.visitas" is null
```

</div>

<div class="aviso info">
<p class="aviso-titulo">En proyectos más antiguos</p>

Verás `MockitoAnnotations.openMocks(this)` en un método que se ejecuta antes de cada test, o `MockitoJUnitRunner`, que es de JUnit 4. También dan vida a las anotaciones, pero `openMocks` no activa el modo estricto que verás más abajo.

</div>

### Un mock para un solo test

Si solo lo necesita un test, pídelo como parámetro:

```java
@Test
void un_test(@Mock LaboratorioPuerto laboratorio) {
```

También puedes crearlo dentro con `mock()`, sin repetir la clase. Mockito la deduce del tipo de la variable:

```java
LaboratorioPuerto laboratorio = mock();
```

Con `var` no hay tipo del que deducirla, y obtendrías un mock de `Object`. Ahí sí hay que escribir `mock(LaboratorioPuerto.class)`.

## El objeto que pruebas, en `@BeforeEach`

Los mocks existen cuando empieza el test, pero **todavía no** cuando JUnit crea el objeto de la clase de test. Por eso el servicio ya no puede crearse en su campo, como en el 01:

```java
@Mock
private VisitaRepositorio visitas;

// mal: aquí «visitas» aún es null
private VisitaServicio servicio = new VisitaServicio(visitas, …);
```

El orden es este:

<pre class="mermaid">flowchart LR
    A[&quot;JUnit crea el&lt;br&gt;objeto de test&quot;] --&gt; B[&quot;La extensión&lt;br&gt;crea los @Mock&quot;] --&gt; C[&quot;@BeforeEach&quot;] --&gt; D[&quot;@Test&quot;] --&gt; E[&quot;La extensión mira&lt;br&gt;si sobran respuestas&quot;]</pre>

*Los mocks ya están listos en `@BeforeEach`: ahí se crea el servicio.*

```java
@BeforeEach
void crearServicio() {
    Clock reloj = Clock.fixed(AHORA.toInstant(ZoneOffset.UTC), ZoneOffset.UTC);
    servicio = new VisitaServicio(visitas, mascotas, laboratorio, new VisitaMapper(), reloj);
}
```

## `@InjectMocks`: lo mismo, sin escribirlo

`@InjectMocks` crea el objeto por ti y le pasa los mocks de la clase:

```java
@InjectMocks
private VisitaServicio servicio;
```

Lo verás en muchos proyectos. Para crearlo, Mockito busca el constructor con más parámetros y rellena cada uno con el mock de su tipo. Si la clase no tiene un constructor con parámetros, prueba con los *setters* y después con los campos.

El problema es lo que hace cuando le falta uno: **pasa `null` y no avisa**. `VisitaServicio` recibe cinco objetos y en el test solo hay tres mocks, así que el mapper y el reloj llegan vacíos. Los tests que no los usan pasan. Al cancelar una visita, en cambio, sale esto:

```text
java.lang.NullPointerException: clock
	at …VisitaServicio.cancelar(VisitaServicio.java:60)
```

El error señala a `VisitaServicio`, que está bien. Lo mismo pasará el día que alguien añada un parámetro al constructor: con `new`, el test **deja de compilar** y te dice qué falta; con `@InjectMocks`, compila.

<div class="aviso consejo">
<p class="aviso-titulo">La regla de este curso</p>

Crea el objeto con `new` en `@BeforeEach`. Es una línea más y se ve qué recibe. `@InjectMocks` ahorra algo cuando **todos** los colaboradores son mocks, y en la clínica no hay ningún servicio así.

</div>

## El modo estricto

Con la extensión, Mockito revisa las respuestas que preparas. Es lo que más ayuda de este capítulo, y viene activado. Da dos avisos, y los dos hacen fallar el test.

### Una respuesta que sobra

Si preparas una respuesta y nadie la pide, el test falla **al terminar**, aunque sus comprobaciones pasen:

```text
UnnecessaryStubbingException:

Unnecessary stubbings detected.
Clean & maintainable test code requires zero unnecessary code.
Following stubbings are unnecessary (click to navigate to relevant line of code):
  1. -> at …VisitaServicioTest.avisa_si_la_visita_no_existe(VisitaServicioTest.java:67)
```

La línea numerada dice cuál sobra. Suele ser un resto de copiar y pegar, y se arregla **borrándola**. Pero antes piensa si tenía que usarse: quizá tu código ya no hace una llamada que debería hacer.

<div class="aviso ojo">
<p class="aviso-titulo">No prepares respuestas en <code>@BeforeEach</code> «por si acaso»</p>

La extensión lo revisa test a test. Una respuesta común hace fallar a todos los tests que no la usan. En `@BeforeEach` va lo que necesitan todos; las respuestas, en cada test o en un método de ayuda.

</div>

### Una respuesta que no encaja

En el capítulo 01, si preparabas la respuesta para una visita y el servicio preguntaba por otra, recibías un `null` sin explicación. Ahora el test se para en ese punto y enseña las dos llamadas:

```text
PotentialStubbingProblem:
Strict stubbing argument mismatch. Please check:
 - this invocation of 'solicitarAnalitica' method:
    laboratorio.solicitarAnalitica(
    VisitaId[valor=bfce3f92-…]
);
    -> at …VisitaServicio.solicitarAnalitica(VisitaServicio.java:67)
 - has following stubbing(s) with different arguments:
    1. laboratorio.solicitarAnalitica(
    VisitaId[valor=d9a70c9b-…]
); stubbed with: [Returns: LAB-7]
      -> at …VisitaServicioTest.devuelve_el_numero_del_laboratorio(VisitaServicioTest.java:59)
…
```

Arriba está **lo que ha pedido tu código**; debajo, **lo que has preparado tú**. Uno de los dos se equivoca: el test o el código.

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>mock(…)</code> en un campo se libra de la revisión</p>

Si añades la extensión pero dejas `private final VisitaRepositorio visitas = mock(…);`, ese mock se crea antes de que la extensión empiece a mirar, y sus respuestas sobrantes no se detectan. Pásalo a `@Mock`. Los que se crean dentro de un test sí se revisan.

</div>

El modo estricto se puede desactivar con `lenient`, y el mensaje de error lo propone. Casi nunca hace falta: el capítulo 10 cuenta cuándo.

## ¿Hace falta un mock?

Las anotaciones hacen que simular cueste una sola línea, y eso empuja a simular de más. La trampa típica es esta: `@InjectMocks` deja el mapper y el reloj en `null`, los tests fallan y la salida más rápida es ponerles `@Mock`.

Pero un mapper simulado devuelve `null`, así que hay que prepararle una respuesta. Y ya no pruebas que el DTO lleve el estado de la visita: lo has escrito tú en el test. Has simulado un objeto sencillo **para contentar a una anotación**.

Mejor la pregunta del capítulo 01, colaborador a colaborador:

| Colaborador | ¿Mock? | Por qué |
|---|---|---|
| `VisitaRepositorio`, `MascotaRepositorio` | ✅ | salen de la aplicación |
| `LaboratorioPuerto` | ✅ | es lento y falla por su cuenta |
| `VisitaMapper` | — | no depende de nada externo |
| `Clock` | — | Java ya trae uno parado |

Y si un test necesita muchas respuestas preparadas para empezar, no busques cómo escribirlas más cortas: puede que la clase haga demasiadas cosas.

## Práctica

Vas a pasar `VisitaServicioTest` a la extensión y a añadir dos tests de `programar`.

- [ ] Abre tu copia de la clínica, en la rama `tutorial/mockito`, con la práctica del 01 hecha. `./mvnw test` da 9 en verde.

**Cambia la forma de crear los objetos.** Los tres tests que ya tienes no se tocan.

- [ ] Pon `@ExtendWith(MockitoExtension.class)` encima de la clase.
- [ ] Cambia los tres `mock(…)` por campos con `@Mock`. Tienen que dejar de ser `final`.
- [ ] Crea el servicio en un método `crearServicio()` con `@BeforeEach`, con un `VisitaMapper` y un reloj parado de verdad.
- [ ] Ejecuta `./mvnw test`: siguen los 9 en verde.

**Añade dos tests.** `programar` recibe un `NuevaVisitaDTO` con el `UUID` de la mascota, el veterinario, la fecha y el motivo.

- [ ] Test `rechaza_una_hora_ocupada`: la mascota existe y el repositorio de visitas dice que esa hora está ocupada. Comprueba que se lanza `VisitaNoPermitidaExcepcion`. Crea la mascota de verdad con `Mascota.builder()`: el nombre, la especie y el propietario son obligatorios. Pide la visita para el día siguiente a `AHORA`: con una fecha pasada salta la misma excepción, y el test pasaría sin mirar si la hora está ocupada.
- [ ] Test `avisa_si_la_mascota_no_existe`: pide una visita para `MascotaId.nuevo()` y comprueba que se lanza `NoEncontradoExcepcion`.
- [ ] Ejecuta `./mvnw test`: 11 en verde.

**Míralo fallar.** Provoca los dos problemas de este capítulo:

- [ ] En `avisa_si_la_visita_no_existe`, añade al principio una respuesta que no hace falta, `when(laboratorio.solicitarAnalitica(VisitaId.nuevo())).thenReturn("LAB-7");`. Lanza el test, busca en el mensaje la línea que sobra y bórrala:

  ```bash
  ./mvnw test -Dtest=VisitaServicioTest
  ```

- [ ] Comenta el método `crearServicio()`, con su `@BeforeEach`, y pon `@InjectMocks` en el campo `servicio`. Lanza la misma orden: tres tests pasan y dos fallan. ¿Qué tienen en común esos dos?
- [ ] Quita `@InjectMocks`, recupera `crearServicio()` y comprueba que vuelven los 11 en verde.
- [ ] Ejecuta `./mvnw test`: tienen que salir 11 tests en verde. Después, rompe a propósito `VisitaServicio` y comprueba que falla el test que toca: haz que `solicitarAnalitica` pida la analítica de `VisitaId.nuevo()`, cambia por `false` la condición que mira si la hora está ocupada y, luego, la que mira si existe la mascota. Deshaz cada cambio antes del siguiente. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/aplicacion/servicio/VisitaServicioTest.java`:

```java
package dev.javacadabra.clinica.aplicacion.servicio;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.Optional;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import dev.javacadabra.clinica.aplicacion.dto.NuevaVisitaDTO;
import dev.javacadabra.clinica.aplicacion.dto.VisitaDTO;
import dev.javacadabra.clinica.aplicacion.mapper.VisitaMapper;
import dev.javacadabra.clinica.aplicacion.puerto.salida.LaboratorioPuerto;
import dev.javacadabra.clinica.dominio.excepcion.NoEncontradoExcepcion;
import dev.javacadabra.clinica.dominio.excepcion.VisitaNoPermitidaExcepcion;
import dev.javacadabra.clinica.dominio.modelo.Especie;
import dev.javacadabra.clinica.dominio.modelo.Mascota;
import dev.javacadabra.clinica.dominio.modelo.MascotaId;
import dev.javacadabra.clinica.dominio.modelo.Propietario;
import dev.javacadabra.clinica.dominio.modelo.Visita;
import dev.javacadabra.clinica.dominio.repositorio.MascotaRepositorio;
import dev.javacadabra.clinica.dominio.repositorio.VisitaRepositorio;

@ExtendWith(MockitoExtension.class)
class VisitaServicioTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);
    private static final LocalDateTime MANANA = AHORA.plusDays(1);

    @Mock
    private VisitaRepositorio visitas;
    @Mock
    private MascotaRepositorio mascotas;
    @Mock
    private LaboratorioPuerto laboratorio;

    private VisitaServicio servicio;

    @BeforeEach
    void crearServicio() {
        Clock reloj = Clock.fixed(AHORA.toInstant(ZoneOffset.UTC), ZoneOffset.UTC);
        servicio = new VisitaServicio(visitas, mascotas, laboratorio, new VisitaMapper(), reloj);
    }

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

    @Test
    void rechaza_una_hora_ocupada() {
        Mascota luna = luna();
        when(mascotas.buscarPorId(luna.getId())).thenReturn(Optional.of(luna));
        when(visitas.estaOcupado("Dra. Ruiz", MANANA)).thenReturn(true);
        NuevaVisitaDTO nueva = nuevaVisita(luna.getId());

        assertThrows(VisitaNoPermitidaExcepcion.class, () -> servicio.programar(nueva));
    }

    @Test
    void avisa_si_la_mascota_no_existe() {
        NuevaVisitaDTO nueva = nuevaVisita(MascotaId.nuevo());

        assertThrows(NoEncontradoExcepcion.class, () -> servicio.programar(nueva));
    }

    private static Visita visita() {
        return Visita.programar(MascotaId.nuevo(), "Dra. Ruiz", MANANA, "Vacuna", AHORA);
    }

    private static NuevaVisitaDTO nuevaVisita(MascotaId mascota) {
        return new NuevaVisitaDTO(mascota.valor(), "Dra. Ruiz", MANANA, "Vacuna");
    }

    private static Mascota luna() {
        return Mascota.builder()
                .nombre("Luna")
                .especie(Especie.GATO)
                .propietario(new Propietario("Ana", "600000000", "ana@example.com"))
                .build();
    }
}
```

- Los dos tests que fallaban con `@InjectMocks` son los que usan el reloj: cancelar y programar una visita necesitan saber qué hora es.
- `avisa_si_la_mascota_no_existe` no prepara nada: un `Optional` sin preparar está vacío.
- En `rechaza_una_hora_ocupada`, si el servicio preguntara por otro veterinario, el modo estricto lo diría.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué pasa si pones <code>@Mock</code> y olvidas <code>@ExtendWith(MockitoExtension.class)</code>?</summary>

Compila, pero los campos son `null` y el test acaba en `NullPointerException`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se puede crear el servicio al declarar su campo?</summary>

Porque los campos se rellenan al crear el objeto de la clase de test, antes de que la extensión cree los mocks. En `@BeforeEach` ya existen.

</details>

<details class="aviso pregunta">
<summary><code>@InjectMocks</code> no encuentra un mock para un parámetro del constructor. ¿Qué hace?</summary>

Pasa `null` y no avisa. Lo descubres más tarde, con un `NullPointerException` dentro del código que pruebas.

</details>

<details class="aviso pregunta">
<summary>Un test falla con <code>UnnecessaryStubbingException</code>. ¿Qué haces?</summary>

Mirar qué respuesta sobra. Si no hace falta, borrarla. Si tenía que usarse, el fallo está en el código, que no hace esa llamada.

</details>

<details class="aviso pregunta">
<summary>¿En qué se diferencia de <code>PotentialStubbingProblem</code>?</summary>

En el segundo, tu código sí llama al método, pero con argumentos distintos de los que preparaste.

</details>

<details class="aviso pregunta">
<summary>¿Añadirías <code>@Mock VisitaMapper</code> para que funcione <code>@InjectMocks</code>?</summary>

No. El mapper es sencillo y no sale de la aplicación. Se usa el de verdad, y el servicio se crea con `new`.

</details>

## Para la chuleta

<img src="/img/cursos/mockito/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `MockitoExtension` | Crea los mocks y vigila |
| `@Mock` | Mock en campo o parámetro |
| `Tipo m = mock()` | Deduce la clase |
| `@BeforeEach` | Crea aquí lo que pruebas |
| `@InjectMocks` | Si falta un mock, null |
| `UnnecessaryStubbing…` | Sobra una respuesta |
| `PotentialStubbingProblem` | Otros argumentos |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Anotaciones y modo estricto](https://javadoc.io/doc/org.mockito/mockito-core/5.25.0/org.mockito/org/mockito/Mockito.html#9): secciones 9, 21, 23, 40, 45 y 54 del Javadoc
- [MockitoExtension](https://javadoc.io/doc/org.mockito/mockito-junit-jupiter/latest/org.mockito.junit.jupiter/org/mockito/junit/jupiter/MockitoExtension.html)
- Javadoc de 5.25.0, sin traducir: [`InjectMocks`](https://javadoc.io/doc/org.mockito/mockito-core/5.25.0/org.mockito/org/mockito/InjectMocks.html), de donde sale cómo crea el objeto y que pasa `null` sin avisar, y [`Strictness`](https://javadoc.io/doc/org.mockito/mockito-core/5.25.0/org.mockito/org/mockito/quality/Strictness.html), con los dos avisos del modo estricto.
- Comprobado con Mockito 5.25.0, JUnit 6.1.3, Spring Boot 4.2.0 y Java 25 en la clínica: los mensajes, el orden de creación, que la extensión revisa test a test, que un `mock(…)` en un campo no se revisa, `mock()` con `var` y el recuento de tests. La regla de crear el objeto con `new` es de este curso, no de Mockito.

</details>
