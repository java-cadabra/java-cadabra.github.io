---
title: "Cuándo se ejecuta un test"
description: "Dejar un test fuera a propósito y con su motivo: porque está pendiente, porque depende del sistema o porque falta algo para poder hacerlo."
sidebar: {"order": 7, "label": "07 · Cuándo se ejecuta un test", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Dejar un test aparcado sin borrarlo ni comentarlo.
- Ejecutar un test solo en un sistema, con una versión de Java o cuando tú lo pidas.
- Parar un test a medias porque falta algo que necesita.
- Leer en Maven los tests omitidos, y no olvidarte de ellos.

</div>

Hasta ahora, un test pasaba o fallaba. Hay un tercer resultado: **omitido** (*skipped*). No se ha comprobado nada, y el build sigue en verde.

## Aparcar un test: `@Disabled`

A veces un test no puede pasar todavía: falta una decisión, o hay un error conocido que se arreglará más tarde. `@Disabled` lo deja fuera, con su motivo:

```java
@Test
@Disabled("Falta decidir el precio de las urgencias")
void cobra_las_urgencias() {
    // …
}
```

También se puede poner en la clase, y entonces se omiten todos sus tests. El motivo es opcional, pero el equipo de JUnit recomienda ponerlo siempre: dentro de tres meses nadie recordará por qué está ahí. Si tienes un gestor de incidencias, pon también el número.

<div class="aviso consejo">
<p class="aviso-titulo">Mejor <code>@Disabled</code> que comentar el test</p>

Un test comentado desaparece del informe y deja de compilarse, así que se estropea sin que nadie lo note. Uno desactivado sigue compilando y sale contado como omitido.

</div>

## Según dónde se ejecute

Las **condiciones** son anotaciones que miran el entorno antes de empezar. Están en el paquete `org.junit.jupiter.api.condition`, y cada `@Enabled…` tiene su `@Disabled…` contraria.

| Condición | Se ejecuta si… |
|---|---|
| `@EnabledOnOs(OS.LINUX)` | el sistema es Linux |
| `@EnabledOnOs(architectures = "aarch64")` | el procesador es ARM |
| `@EnabledForJreRange(min = JRE.JAVA_21)` | es Java 21 o posterior |
| `@EnabledIfSystemProperty(…)` | una propiedad de Java tiene ese valor |
| `@EnabledIfEnvironmentVariable(…)` | una variable de entorno tiene ese valor |
| `@EnabledIf("metodo")` | un método tuyo devuelve `true` |

Las dos que miran un valor llevan `named`, el nombre, y `matches`, una expresión regular. Sirven para que un test lento solo se ejecute **cuando lo pides**:

```java
@Test
@EnabledIfSystemProperty(named = "informes", matches = "true", disabledReason = "Tarda: lánzalo con -Dinformes=true")
void genera_todos_los_informes() {
    // …
}
```

Con `./mvnw test` se omite. Para que se ejecute, se le pasa la propiedad:

```bash
./mvnw test -Dinformes=true
```

`disabledReason` añade tu explicación al motivo que pone JUnit: `System property [informes] does not exist ==> Tarda: lánzalo con -Dinformes=true`. Todas las condiciones lo admiten.

<div class="aviso ojo">
<p class="aviso-titulo">La misma condición dos veces no siempre cuenta</p>

Casi ninguna se puede repetir en un test: si la escribes dos veces, no compila. Y si una llega dentro de otra anotación, JUnit usa solo la primera que encuentra e ignora la otra sin avisar. Las de propiedades y variables de entorno sí se pueden repetir. Combinar dos distintas funciona siempre: basta con que una diga que no para que el test se omita.

</div>

## Cuando falta algo: las suposiciones

Una condición mira cosas generales, como el sistema. Si lo que necesitas saber es más concreto, como si un servidor responde, lo compruebas dentro del test con una **suposición**:

```java
import static org.junit.jupiter.api.Assumptions.assumeTrue;

@Test
void imprime_la_receta() {
    assumeTrue(hayImpresora(), "No hay ninguna impresora conectada");

    // …
}
```

Si se cumple, el test sigue. Si no, se para ahí y sale como omitido, no como fallo.

| | Si no se cumple… | Significa |
|---|---|---|
| `assertTrue` | el test falla | el código está mal |
| `assumeTrue` | el test se omite | aquí no se puede comprobar |

En un `@BeforeEach`, la suposición vale para todos los tests de la clase. Hay otra variante, `assumingThat(condicion, () -> …)`: si no se cumple, se salta **solo ese bloque**, y el resto del test se ejecuta.

<div class="aviso ojo">
<p class="aviso-titulo">No pongas en una suposición lo que quieres comprobar</p>

`assumeTrue(mascota.getNombre() != null)` convierte un error de tu código en un test omitido, y nadie se entera. Las suposiciones son para el entorno, no para el resultado.

</div>

## Que no se te olviden

Maven cuenta los omitidos al final, con el build en verde:

```text
[WARNING] Tests run: 81, Failures: 0, Errors: 0, Skipped: 3
[INFO] BUILD SUCCESS
```

Para ver qué pasa con los tests aparcados, puedes **ignorar los `@Disabled`** durante una ejecución, sin tocar el código:

```bash
./mvnw test '-Djunit.jupiter.conditions.deactivate=org.junit.*DisabledCondition'
```

Los que sigan sin arreglar fallan. Los que pasen ya no necesitan estar aparcados.

## Práctica

Tres tests que no se ejecutan siempre, cada uno por un motivo distinto.

**Una regla sin decidir**, en `CancelacionTest`:

- [ ] La clínica duda si dejar cancelar con menos de 24 horas. Escribe `no_se_cancela_con_menos_de_24_horas`: se programa una visita para dentro de una hora y, al cancelarla, se lanza `VisitaNoPermitidaExcepcion`.
- [ ] Lánzalo: falla, porque hoy se permite. Apárcalo con `@Disabled` y un motivo que hable de las 24 horas.

**Repetir a fondo**, en `LaboratorioConcurrenteTest`:

- [ ] Saca el contenido de `no_repite_numeros` a un método `numerosDistintos()`, que devuelve cuántos números distintos hay. Sigue probando un laboratorio nuevo cada vez.
- [ ] Añade `no_repite_numeros_a_fondo`, que hace lo mismo 500 veces, pero solo con `-Da-fondo=true`. Si se omite, el motivo dice cómo lanzarlo.

**La clínica de verdad**, en una clase nueva:

- [ ] Crea `ClinicaEnMarchaTest` en el paquete `dev.javacadabra.clinica`. Prueba la aplicación arrancada, y se omite si no lo está. Estos dos trozos ya hechos hablan con ella:

  ```java
  private static final int PUERTO = Integer.getInteger("clinica.puerto", 8080);

  private static boolean enMarcha() {
      try (Socket conexion = new Socket("localhost", PUERTO)) {
          return true;
      } catch (IOException e) {
          return false;
      }
  }
  ```

  ```java
  HttpRequest peticion = HttpRequest.newBuilder(URI.create("http://localhost:" + PUERTO + "/mascotas"))
          .header("Content-Type", "application/json")
          .POST(BodyPublishers.ofString("{}"))
          .build();

  HttpResponse<String> respuesta = HttpClient.newHttpClient().send(peticion, BodyHandlers.ofString());
  ```

- [ ] En un `@BeforeEach`, supón que está en marcha. El mensaje dice «La clínica no está en marcha».
- [ ] Test `rechaza_una_mascota_sin_datos`: hace esa petición, sin datos, y comprueba que el código de la respuesta es 400. Declara `throws Exception`.

<div class="aviso info">
<p class="aviso-titulo">Qué hacen esos dos trozos</p>

`Integer.getInteger("clinica.puerto", 8080)` lee la propiedad de Java `clinica.puerto` y, si no está, da 8080. `enMarcha()` intenta conectarse a ese puerto. Las clases de la petición están en el paquete `java.net.http` (`HttpClient`, `HttpRequest`, `HttpResponse`); `BodyPublishers` y `BodyHandlers` van dentro de las dos últimas.

</div>

Para terminar:

- [ ] Ejecuta `./mvnw test`: 81 tests, 3 de ellos omitidos.
- [ ] Lánzalo con `-Da-fondo=true`: quedan 2 omitidos.
- [ ] Arranca la clínica en otra terminal y, cuando esté lista, vuelve a lanzar `ClinicaEnMarchaTest`: ahora se ejecuta. Después, párala con Ctrl+C.

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] Comprueba que se omiten tres tests y por qué: el motivo de cada uno está en los archivos `.xml` de `target/surefire-reports` (busca `skipped`). Quita un momento el `@Disabled`: el test tiene que fallar. Vuelve a ponerlo y compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<div class="aviso consejo">
<p class="aviso-titulo">¿Tienes otra aplicación en el 8080?</p>

El test creerá que es la clínica y puede fallar. Arranca la clínica en otro puerto con `-Dspring-boot.run.arguments=--server.port=8090` y lanza el test con `-Dclinica.puerto=8090`.

</div>

<details class="aviso ejemplo">
<summary>Solución</summary>

En `CancelacionTest.java`, con `import org.junit.jupiter.api.Disabled;`:

```java
@Test
@Disabled("La clínica tiene que decidir si se puede cancelar con menos de 24 horas")
void no_se_cancela_con_menos_de_24_horas() {
    LocalDateTime inicio = AHORA.plusHours(1);
    Visita visita = Visita.programar(MascotaId.nuevo(), "Dra. Ruiz", inicio, "Vacuna", AHORA);

    assertThrows(VisitaNoPermitidaExcepcion.class, () -> visita.cancelar(AHORA));
}
```

`LaboratorioConcurrenteTest.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.laboratorio;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.util.stream.IntStream;

import org.junit.jupiter.api.RepeatedTest;
import org.junit.jupiter.api.condition.EnabledIfSystemProperty;

import dev.javacadabra.clinica.dominio.modelo.VisitaId;

class LaboratorioConcurrenteTest {

    private static final VisitaId VISITA = VisitaId.nuevo();

    @RepeatedTest(20)
    void no_repite_numeros() {
        assertEquals(10, numerosDistintos());
    }

    @RepeatedTest(500)
    @EnabledIfSystemProperty(named = "a-fondo", matches = "true", disabledReason = "Tarda: lánzalo con -Da-fondo=true")
    void no_repite_numeros_a_fondo() {
        assertEquals(10, numerosDistintos());
    }

    private static long numerosDistintos() {
        LaboratorioSimulado laboratorio = new LaboratorioSimulado(0);

        return IntStream.range(0, 10)
                .parallel()
                .mapToObj(i -> laboratorio.solicitarAnalitica(VISITA))
                .distinct()
                .count();
    }
}
```

`ClinicaEnMarchaTest.java`, en `src/test/java/dev/javacadabra/clinica/`:

```java
package dev.javacadabra.clinica;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assumptions.assumeTrue;

import java.io.IOException;
import java.net.Socket;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpRequest.BodyPublishers;
import java.net.http.HttpResponse;
import java.net.http.HttpResponse.BodyHandlers;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class ClinicaEnMarchaTest {

    private static final int PUERTO = Integer.getInteger("clinica.puerto", 8080);

    @BeforeEach
    void comprobar_que_esta_en_marcha() {
        assumeTrue(enMarcha(), "La clínica no está en marcha en el puerto " + PUERTO);
    }

    @Test
    void rechaza_una_mascota_sin_datos() throws Exception {
        HttpRequest peticion = HttpRequest.newBuilder(URI.create("http://localhost:" + PUERTO + "/mascotas"))
                .header("Content-Type", "application/json")
                .POST(BodyPublishers.ofString("{}"))
                .build();

        HttpResponse<String> respuesta = HttpClient.newHttpClient().send(peticion, BodyHandlers.ofString());

        assertEquals(400, respuesta.statusCode());
    }

    private static boolean enMarcha() {
        try (Socket conexion = new Socket("localhost", PUERTO)) {
            return true;
        } catch (IOException e) {
            return false;
        }
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>El build está en verde con 12 omitidos. ¿Está todo bien?</summary>

No se sabe. Esos 12 no han comprobado nada: mira sus motivos.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>@Disabled</code> es mejor que comentar el test?</summary>

Porque el test sigue compilando y sale en el informe, con su motivo.

</details>

<details class="aviso pregunta">
<summary>Un test necesita una base de datos que no siempre está. ¿<code>assertTrue</code> o <code>assumeTrue</code>?</summary>

`assumeTrue`: que no esté no es un error de tu código. Con `assertTrue`, el test fallaría.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo usas una condición y cuándo una suposición?</summary>

La condición, para lo que se sabe de antemano, como el sistema, la versión de Java o una propiedad. La suposición, para lo que hay que averiguar ejecutando código.

</details>

<details class="aviso pregunta">
<summary>¿Qué cambia entre <code>assumeTrue</code> y <code>assumingThat</code>?</summary>

`assumeTrue` para el test entero. `assumingThat` se salta solo su bloque.

</details>

## Para la chuleta

<img src="/img/cursos/junit/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@Disabled("motivo")` | Aparca un test |
| `@EnabledOnOs(OS.LINUX)` | Solo en ese sistema |
| `@EnabledForJreRange(…)` | Solo con ese Java |
| `@EnabledIfSystemProperty(…)` | Solo si lo pides con -D |
| `assumeTrue(cond, "…")` | Si no, se omite |
| `assumingThat(cond, …)` | Salta solo un bloque |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Suposiciones](https://docs.junit.org/6.1.3/writing-tests/assumptions.html)
- [Desactivar tests](https://docs.junit.org/6.1.3/writing-tests/disabling-tests.html)
- [Ejecución condicional de tests](https://docs.junit.org/6.1.3/writing-tests/conditional-test-execution.html)
- [Desactivar condiciones](https://docs.junit.org/6.1.3/extensions/conditional-test-execution.html), oficial y en inglés.
- Comprobado con JUnit 6.1.3 y Maven en la clínica: el texto de los motivos, el resumen de Maven y que `-D` llega a los tests.

</details>
