---
title: "Extensiones"
description: "Carpetas temporales, parámetros en los tests y una extensión tuya para no repetir la misma preparación."
sidebar: {"order": 9, "label": "09 · Extensiones", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Probar código que escribe archivos sin dejar rastro.
- Recibir datos en los parámetros de un test.
- Escribir y registrar una extensión.
- Guardar datos entre el antes y el después de un test.

</div>

## Archivos de usar y tirar: `@TempDir`

Si tu código escribe un archivo, el test necesita una carpeta donde hacerlo, y borrarla al acabar. `@TempDir` hace las dos cosas:

```java
@TempDir
Path carpeta;

@Test
void guarda_la_receta() throws IOException {
    Path archivo = carpeta.resolve("receta.txt");

    Files.writeString(archivo, "Una pastilla al día");

    assertEquals("Una pastilla al día", Files.readString(archivo));
}
```

`Path` es la ruta de un archivo o una carpeta en Java, y `resolve` añade un nombre a la ruta. El campo no puede ser `final`: lo rellena JUnit. También vale como parámetro, `void guarda_la_receta(@TempDir Path carpeta)`, y puedes pedir varias.

Cada test recibe una carpeta nueva. Si el campo es `static`, la comparten todos los de la clase.

<div class="aviso consejo">
<p class="aviso-titulo">Ver los archivos cuando algo falla</p>

La carpeta se borra siempre. Con `@TempDir(cleanup = CleanupMode.ON_SUCCESS)` se queda si el test falla, y puedes mirar lo que ha escrito.

</div>

## Los parámetros de un test

Un `@Test` puede tener parámetros, y también el constructor y los métodos de preparación. Alguien tiene que darles valor. JUnit ya sabe hacerlo con tres tipos:

| Parámetro | Para qué |
|---|---|
| `TestInfo` | nombre, clase y etiquetas del test |
| `RepetitionInfo` | por qué repetición va |
| `TestReporter` | añadir datos al informe |

Con cualquier otro, falla:

```text
No ParameterResolver registered for parameter [java.time.Clock reloj] in method […]
```

Lo que falta es un **`ParameterResolver`**, una clase que da valor a los parámetros. Es un tipo de **extensión**.

## Qué es una extensión

Una clase que se engancha a JUnit para hacer algo alrededor de los tests. Así, Spring y Mockito se integran con JUnit sin que JUnit los conozca. Cada extensión implementa una o varias interfaces, según dónde quiera engancharse:

| Interfaz | Cuándo actúa |
|---|---|
| `ParameterResolver` | al dar valor a un parámetro |
| `BeforeAllCallback`, `AfterAllCallback` | antes y después de la clase |
| `BeforeEachCallback`, `AfterEachCallback` | antes y después de cada test, con su preparación |
| `BeforeTestExecutionCallback`, `AfterTestExecutionCallback` | justo antes y justo después del test |
| `ExecutionCondition` | al decidir si se ejecuta |

Están en `org.junit.jupiter.api.extension`.

### Dar valor a un parámetro

Un `ParameterResolver` responde a dos preguntas: si sabe dar valor a ese parámetro, y cuál es.

```java
public class MascotaDePrueba implements ParameterResolver {

    @Override
    public boolean supportsParameter(ParameterContext parametro, ExtensionContext contexto) {
        return parametro.getParameter().getType() == Mascota.class;
    }

    @Override
    public Object resolveParameter(ParameterContext parametro, ExtensionContext contexto) {
        return Mascota.builder().nombre("Luna").especie(Especie.GATO).propietario(ANA).build();
    }
}
```

Para usarla hay que **registrarla** con `@ExtendWith`, en la clase o en un test:

```java
@ExtendWith(MascotaDePrueba.class)
class VacunasTest {

    @Test
    void le_toca_la_rabia(Mascota mascota) {
        // …
    }
}
```

Si la extensión necesita datos, se registra con un campo: `@RegisterExtension static MascotaDePrueba mascota = new MascotaDePrueba("Nala");`. Eso sí, con un constructor que los reciba.

<div class="aviso ojo">
<p class="aviso-titulo">Dos extensiones para el mismo parámetro</p>

Si dos extensiones registradas dicen que sí al mismo parámetro, el test falla. Pasa cuando `supportsParameter` es demasiado general, por ejemplo si acepta cualquier `String`. Para distinguirlos, crea una anotación y compruébala con `parametro.isAnnotated(…)`.

</div>

### Antes y después

Esta extensión mide lo que tarda cada test:

```java
class Cronometro implements BeforeTestExecutionCallback, AfterTestExecutionCallback {

    private static final Namespace AQUI = Namespace.create(Cronometro.class);

    @Override
    public void beforeTestExecution(ExtensionContext contexto) {
        contexto.getStore(AQUI).put("inicio", System.nanoTime());
    }

    @Override
    public void afterTestExecution(ExtensionContext contexto) {
        long inicio = contexto.getStore(AQUI).remove("inicio", long.class);
        System.out.println(contexto.getDisplayName() + ": " + (System.nanoTime() - inicio) / 1_000_000 + " ms");
    }
}
```

El dato de antes se guarda en el **`Store`**, un almacén que da JUnit, y no en un campo. El motivo: normalmente hay un solo objeto de la extensión para todos los tests, y si se ejecutan a la vez se pisarían. El `Namespace` evita que dos extensiones usen la misma clave. Es una clase interna: `import org.junit.jupiter.api.extension.ExtensionContext.Namespace;`.

## ¿Extensión, `@BeforeEach` o un método?

De menos a más, y es un consejo de este tutorial:

- **Un método `private`**, como `mascota(…)` en `MascotaTest`, si solo lo usa una clase y se entiende al leerlo.
- **`@BeforeEach`**, si todos los tests de la clase empiezan igual.
- **Una extensión**, si se repite en varias clases o hay que hacer algo antes y después.

Una extensión esconde cosas. Quien lea el test verá que recibe un reloj, pero no qué hora marca.

## Práctica

**Un archivo**. La clínica quiere sacar su agenda para abrirla con una hoja de cálculo. Copia esta clase en `src/main/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/archivo/AgendaCsv.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.archivo;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Comparator;
import java.util.List;

import dev.javacadabra.clinica.dominio.modelo.Visita;

/** Guarda las visitas en un archivo que se abre con una hoja de cálculo. */
public class AgendaCsv {

    public void escribir(List<Visita> visitas, Path archivo) throws IOException {
        List<String> filas = visitas.stream()
                .sorted(Comparator.comparing(Visita::getFechaHora))
                .map(v -> v.getFechaHora() + ";" + v.getVeterinario() + ";" + v.getMotivo())
                .toList();
        Files.createDirectories(archivo.getParent());
        Files.write(archivo, filas);
    }
}
```

- [ ] Crea `AgendaCsvTest` en el mismo paquete, dentro de `src/test/java`, con una carpeta temporal.
- [ ] Test `escribe_las_visitas_por_orden_de_hora`: le das dos visitas desordenadas, la de las 12 y la de las 11, y compruebas las líneas del archivo con `Files.readAllLines(…)`. Pide el archivo `agendas/hoy.csv`, dentro de tu carpeta: `agendas` no existe todavía, y la tiene que crear `AgendaCsv`.

**Un reloj parado**. `VisitaServicio` recibe un `Clock` para saber qué hora es. Con el de verdad, un test no puede probar «ahora mismo».

- [ ] Crea la extensión `RelojParado` en `dev.javacadabra.clinica`, dentro de `src/test/java`. Da valor a los parámetros de tipo `Clock`: siempre el 15 de enero de 2027 a las 10:00, que guardas en una constante pública `AHORA`. El reloj se crea así:

  ```java
  ZoneId zona = ZoneId.systemDefault();
  return Clock.fixed(AHORA.atZone(zona).toInstant(), zona);
  ```

- [ ] Crea `VisitaServicioTest` en `dev.javacadabra.clinica.aplicacion.servicio` y registra la extensión.
- [ ] En un `@BeforeEach` que recibe el reloj, crea el servicio con los repositorios en memoria y un `new VisitaMapper()`, después de guardar una mascota. El laboratorio puede ser `visitaId -> "LAB-1"`: su interfaz tiene un solo método y basta una lambda.
- [ ] Escribe cuatro tests:
  - `programa_una_visita_un_minuto_despues` de `AHORA`: queda `PROGRAMADA`.
  - `no_programa_una_visita_para_ahora_mismo`: `VisitaNoPermitidaExcepcion`.
  - `no_programa_dos_visitas_a_la_misma_hora`: la segunda lanza esa excepción, con el mensaje «Dra. Ruiz ya tiene una visita a esa hora».
  - `no_programa_una_visita_de_una_mascota_que_no_existe`: `NoEncontradoExcepcion`.

Para terminar:

- [ ] Ejecuta `./mvnw test -DexcludedGroups=lento`: 86 tests, 2 omitidos.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Un test en verde no demuestra que compruebe algo: rompe a propósito lo que mira cada uno (un nombre que sale en mayúsculas, una fecha equivocada…), comprueba que falla y deshaz el cambio. Después, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`AgendaCsvTest.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.archivo;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.LocalDateTime;
import java.util.List;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

import dev.javacadabra.clinica.dominio.modelo.MascotaId;
import dev.javacadabra.clinica.dominio.modelo.Visita;

class AgendaCsvTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);

    @TempDir
    Path carpeta;

    @Test
    void escribe_las_visitas_por_orden_de_hora() throws IOException {
        Path archivo = carpeta.resolve("agendas/hoy.csv");

        new AgendaCsv().escribir(List.of(visita("Dr. Vega", 12), visita("Dra. Ruiz", 11)), archivo);

        assertEquals(List.of("2027-01-15T11:00;Dra. Ruiz;Vacuna", "2027-01-15T12:00;Dr. Vega;Vacuna"),
                Files.readAllLines(archivo));
    }

    private static Visita visita(String veterinario, int hora) {
        return Visita.programar(MascotaId.nuevo(), veterinario, AHORA.withHour(hora), "Vacuna", AHORA);
    }
}
```

`RelojParado.java`:

```java
package dev.javacadabra.clinica;

import java.time.Clock;
import java.time.LocalDateTime;
import java.time.ZoneId;

import org.junit.jupiter.api.extension.ExtensionContext;
import org.junit.jupiter.api.extension.ParameterContext;
import org.junit.jupiter.api.extension.ParameterResolver;

/** Da a los tests que lo pidan un reloj parado en una hora conocida. */
public class RelojParado implements ParameterResolver {

    public static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);

    @Override
    public boolean supportsParameter(ParameterContext parametro, ExtensionContext contexto) {
        return parametro.getParameter().getType() == Clock.class;
    }

    @Override
    public Object resolveParameter(ParameterContext parametro, ExtensionContext contexto) {
        ZoneId zona = ZoneId.systemDefault();
        return Clock.fixed(AHORA.atZone(zona).toInstant(), zona);
    }
}
```

`VisitaServicioTest.java`:

```java
package dev.javacadabra.clinica.aplicacion.servicio;

import static dev.javacadabra.clinica.RelojParado.AHORA;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;

import dev.javacadabra.clinica.RelojParado;
import dev.javacadabra.clinica.aplicacion.dto.NuevaVisitaDTO;
import dev.javacadabra.clinica.aplicacion.dto.VisitaDTO;
import dev.javacadabra.clinica.aplicacion.mapper.VisitaMapper;
import dev.javacadabra.clinica.dominio.excepcion.NoEncontradoExcepcion;
import dev.javacadabra.clinica.dominio.excepcion.VisitaNoPermitidaExcepcion;
import dev.javacadabra.clinica.dominio.modelo.Especie;
import dev.javacadabra.clinica.dominio.modelo.Mascota;
import dev.javacadabra.clinica.dominio.modelo.Propietario;
import dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.MascotaRepositorioEnMemoria;
import dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.VisitaRepositorioEnMemoria;

@ExtendWith(RelojParado.class)
class VisitaServicioTest {

    private final Mascota luna = Mascota.builder()
            .nombre("Luna")
            .especie(Especie.GATO)
            .propietario(new Propietario("Ana", "600000000", null))
            .build();

    private VisitaServicio servicio;

    @BeforeEach
    void crear_el_servicio(Clock reloj) {
        MascotaRepositorioEnMemoria mascotas = new MascotaRepositorioEnMemoria();
        mascotas.guardar(luna);
        servicio = new VisitaServicio(new VisitaRepositorioEnMemoria(), mascotas, visitaId -> "LAB-1",
                new VisitaMapper(), reloj);
    }

    @Test
    void programa_una_visita_un_minuto_despues() {
        VisitaDTO visita = servicio.programar(visita(luna.getId().valor(), AHORA.plusMinutes(1)));

        assertEquals("PROGRAMADA", visita.estado());
    }

    @Test
    void no_programa_una_visita_para_ahora_mismo() {
        assertThrows(VisitaNoPermitidaExcepcion.class,
                () -> servicio.programar(visita(luna.getId().valor(), AHORA)));
    }

    @Test
    void no_programa_dos_visitas_a_la_misma_hora() {
        NuevaVisitaDTO nueva = visita(luna.getId().valor(), AHORA.plusHours(1));
        servicio.programar(nueva);

        VisitaNoPermitidaExcepcion excepcion = assertThrows(VisitaNoPermitidaExcepcion.class,
                () -> servicio.programar(nueva));

        assertEquals("Dra. Ruiz ya tiene una visita a esa hora", excepcion.getMessage());
    }

    @Test
    void no_programa_una_visita_de_una_mascota_que_no_existe() {
        assertThrows(NoEncontradoExcepcion.class,
                () -> servicio.programar(visita(UUID.randomUUID(), AHORA.plusHours(1))));
    }

    private static NuevaVisitaDTO visita(UUID mascotaId, LocalDateTime fechaHora) {
        return new NuevaVisitaDTO(mascotaId, "Dra. Ruiz", fechaHora, "Vacuna");
    }
}
```

`VisitaServicioTest` prueba el servicio con sus repositorios en memoria y sin Spring. En el capítulo 10 verás cuándo hace falta arrancarlo.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué no escribir los archivos del test en <code>/tmp/prueba.txt</code>?</summary>

Porque queda ahí para la próxima vez, y dos tests a la vez usarían el mismo. `@TempDir` da una carpeta nueva a cada test y la borra.

</details>

<details class="aviso pregunta">
<summary>Un test falla con <code>No ParameterResolver registered</code>. ¿Qué falta?</summary>

Registrar la extensión que da valor a ese parámetro, con `@ExtendWith`. O que `supportsParameter` diga que sí a ese tipo.

</details>

<details class="aviso pregunta">
<summary>¿Dónde guarda una extensión el dato que necesita después del test?</summary>

En el `Store` del contexto, no en un campo, porque la misma extensión sirve a varios tests.

</details>

<details class="aviso pregunta">
<summary>Tres clases de test preparan lo mismo antes y lo limpian después. ¿Qué usas?</summary>

Una extensión. Con `@BeforeEach` tendrías que copiarlo en las tres.

</details>

## Para la chuleta

<img src="/img/cursos/junit/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@TempDir Path carpeta` | Carpeta temporal |
| `TestInfo` | Datos del test |
| `@ExtendWith(X.class)` | Registra una extensión |
| `@RegisterExtension` | Registrarla con datos |
| `ParameterResolver` | Da valor a parámetros |
| `BeforeEachCallback` | Antes de cada test |
| `contexto.getStore(…)` | Guarda datos |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Inyección de dependencias](https://docs.junit.org/6.1.3/writing-tests/dependency-injection-for-constructors-and-methods.html)
- Oficiales y en inglés: [`@TempDir`](https://docs.junit.org/6.1.3/writing-tests/built-in-extensions.html), [registrar extensiones](https://docs.junit.org/6.1.3/extensions/registering-extensions.html), [parámetros](https://docs.junit.org/6.1.3/extensions/parameter-resolution.html), [antes y después](https://docs.junit.org/6.1.3/extensions/test-lifecycle-callbacks.html) y [el `Store`](https://docs.junit.org/6.1.3/extensions/keeping-state-in-extensions.html).
- Comprobado con JUnit 6.1.3: los mensajes, que cada test recibe otra carpeta y la salida de `Cronometro`.

</details>
