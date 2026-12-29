---
title: "Primeros pasos con JUnit"
description: "Qué es JUnit, cómo se escribe y se lanza un test con Maven, las aserciones básicas y cómo se lee un fallo."
sidebar: {"order": 1, "label": "01 · Primeros pasos con JUnit", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es JUnit y qué dependencia necesita un proyecto.
- Escribir un test con `@Test` y comprobar el resultado con una aserción.
- Lanzar todos los tests, una clase o uno solo con Maven.
- Leer un fallo y distinguirlo de un error.
- Reconocer los tests que no se ejecutan, aunque Maven acabe en verde.

</div>

## Qué es un test

Un test es un método que **usa tu código y comprueba el resultado**. Si el resultado no es el esperado, el test falla y te dice qué esperaba y qué ha encontrado.

La clínica ya tiene seis. Uno de ellos crea una visita para mañana y comprueba que queda programada. Si alguien cambia `Visita` y la rompe, ese test te avisa al momento, sin arrancar la aplicación.

## Qué es JUnit

JUnit es el framework que encuentra esos métodos, los ejecuta y cuenta cuántos pasan. La versión 6.1.3 necesita **Java 17 o superior** y se divide en tres partes:

| Parte | Para qué sirve |
|---|---|
| **Jupiter** | Escribir los tests: `@Test`, las aserciones… |
| **Platform** | Lanzarlos desde Maven, Gradle o el IDE |
| **Vintage** | Ejecutar tests de versiones antiguas; está obsoleta |

Tú trabajas con Jupiter: por eso los `import` empiezan por `org.junit.jupiter`. La Platform trabaja por debajo, y Vintage no se usa en este tutorial.

<pre class="mermaid">flowchart LR
    A[&quot;Maven, Gradle o el IDE&quot;] --&gt;|lanza| B[&quot;JUnit Platform&quot;]
    B --&gt;|usa| C[&quot;JUnit Jupiter&quot;]
    C --&gt;|ejecuta| D[&quot;Tus métodos @Test&quot;]</pre>

*Qué pasa al lanzar los tests.*

## La dependencia

En la clínica **no hay que añadir nada**. Spring Boot trae JUnit con su dependencia de tests (`spring-boot-starter-webmvc-test`) y elige la versión: Spring Boot 4.2.0 usa la 6.1.3.

En un proyecto sin Spring Boot se declara así:

<div class="pestanas">

<p class="pestana-titulo">Maven (pom.xml)</p>

```xml
<dependency>
    <groupId>org.junit.jupiter</groupId>
    <artifactId>junit-jupiter</artifactId>
    <version>6.1.3</version>
    <scope>test</scope>
</dependency>
```

Los tests los ejecuta **Surefire**, un plugin de Maven. JUnit 6 necesita la versión 3.0.0 o posterior, así que conviene fijarla en `<build><plugins>`:

```xml
<plugin>
    <artifactId>maven-surefire-plugin</artifactId>
    <version>3.5.5</version>
</plugin>
```

<p class="pestana-titulo">Gradle (build.gradle)</p>

```groovy
dependencies {
    testImplementation("org.junit.jupiter:junit-jupiter:6.1.3")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

test {
    useJUnitPlatform()
}
```

</div>

<!-- /pestañas -->

El ámbito `test` significa que JUnit solo está disponible para los tests: no acaba dentro de la aplicación.

## El primer test

```java
import static org.junit.jupiter.api.Assertions.assertEquals;

import example.util.Calculator;

import org.junit.jupiter.api.Test;

class MyFirstJUnitJupiterTests {

    private final Calculator calculator = new Calculator();

    @Test
    void addition() {
        assertEquals(2, calculator.add(1, 1));
    }
}
```

Es el ejemplo de la guía, y tiene tres piezas:

- **`@Test`** marca el método como test. No hay que llamarlo desde ningún sitio: JUnit lo encuentra.
- **La llamada** a tu código, `calculator.add(1, 1)`.
- **La aserción**, `assertEquals`, que compara lo esperado con lo que ha salido.

Ni la clase ni el método son `public`: no hace falta, y la guía recomienda no ponerlo.

<div class="aviso info">
<p class="aviso-titulo">Qué es una aserción</p>

Una frase que tiene que ser verdad: «1 + 1 da 2». Si no lo es, el método de aserción lanza una excepción (un `AssertionError`) y el test falla. Un test sin aserciones solo demuestra que el código no lanza ninguna excepción.

</div>

Casi todos los tests siguen el mismo orden: **preparar** los datos, **hacer** algo y **comprobar** el resultado. Una línea en blanco entre las partes ayuda a leerlos:

```java
@Test
void una_visita_nueva_esta_programada() {
    LocalDateTime ahora = LocalDateTime.of(2027, 1, 15, 10, 0);

    Visita visita = Visita.programar(MascotaId.nuevo(), "Dra. Ruiz", ahora.plusDays(1), "Vacuna", ahora);

    assertTrue(visita.estaProgramada());
}
```

El nombre del método cuenta qué tiene que pasar. En la clínica van en minúsculas y con guiones bajos, porque se leen mejor en el informe.

## Las aserciones básicas

Son métodos `static` de `org.junit.jupiter.api.Assertions`, y se usan con `import static`:

| Aserción | Pasa si… |
|---|---|
| `assertEquals(esperado, actual)` | son iguales según `equals` |
| `assertNotEquals(noEsperado, actual)` | son distintos |
| `assertTrue(condicion)` | es `true` |
| `assertFalse(condicion)` | es `false` |
| `assertNull(actual)` | es `null` |
| `assertNotNull(actual)` | no es `null` |

<div class="aviso ojo">
<p class="aviso-titulo">Primero lo esperado, después lo actual</p>

Primero va lo **esperado** y después lo **actual**. Al revés, el test detecta lo mismo, pero el mensaje miente: diría que esperaba el valor equivocado.

</div>

<div class="aviso info">
<p class="aviso-titulo">Los otros <code>assert…</code> que verás</p>

Los tests que ya tiene la clínica usan `assertThat(…)`. No es de JUnit, sino de AssertJ, una biblioteca de aserciones que también trae Spring Boot. Aquí se usan las de JUnit; fíjate en el `import` que te propone el editor.

</div>

## Dónde va cada test

Los tests van en `src/test/java`, normalmente en el **mismo paquete** que la clase que prueban. Así `MascotaTest` puede usar `Mascota` sin importarla.

El nombre de la clase importa, porque Maven solo busca estas:

| Patrón | Ejemplo |
|---|---|
| `*Test` | `MascotaTest` |
| `*Tests` | `ClinicaApplicationTests` |
| `Test*` | `TestMascota` |
| `*TestCase` | `MascotaTestCase` |

<div class="aviso ojo">
<p class="aviso-titulo">Una clase con otro nombre no se ejecuta, y nadie avisa</p>

Con otro nombre, como `MascotaPrueba`, `./mvnw test` **no ejecuta la clase ni te avisa**: acaba en `BUILD SUCCESS`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un test no puede ser <code>private</code> ni <code>static</code></p>

Un método de test no puede ser `private` ni `static`, ni devolver un valor. JUnit no lo ejecuta, y Maven también acaba en verde. Esta vez sí hay un aviso, pero es fácil no verlo entre el resto de la salida:

```text
[WARNING] @Test method 'private void dev.javacadabra.clinica.dominio.modelo.MascotaTest.guarda_los_datos()' must not be private. It will not be executed.
```

</div>

Por eso, al escribir un test, mira que **el número de tests ha subido**.

## Lanzar los tests

```bash
./mvnw test                                        # todos
./mvnw test -Dtest=MascotaTest                     # una clase
./mvnw test -Dtest=MascotaTest#guarda_los_datos    # un solo test
```

Al final sale el recuento:

```text
[INFO] Tests run: 6, Failures: 0, Errors: 0, Skipped: 0
[INFO] BUILD SUCCESS
```

También puedes lanzarlos desde el IDE, la clase entera o un solo método.

<div class="aviso ojo">
<p class="aviso-titulo">Un método mal escrito en <code>-Dtest</code> no da error</p>

Si te equivocas en el nombre del **método** de `-Dtest`, Maven no falla: ejecuta 0 tests y acaba en `BUILD SUCCESS`.

</div>

## Leer un fallo

Si `Mascota` guardara el nombre en mayúsculas, el test de la práctica fallaría así:

```text
[ERROR] Tests run: 4, Failures: 1, Errors: 0, Skipped: 0, Time elapsed: 0.059 s <<< FAILURE! -- in dev.javacadabra.clinica.dominio.modelo.MascotaTest
[ERROR] dev.javacadabra.clinica.dominio.modelo.MascotaTest.guarda_los_datos -- Time elapsed: 0.037 s <<< FAILURE!
org.opentest4j.AssertionFailedError: expected: <Luna> but was: <LUNA>
	at org.junit.jupiter.api.Assertions.assertEquals(Assertions.java:1199)
	at dev.javacadabra.clinica.dominio.modelo.MascotaTest.guarda_los_datos(MascotaTest.java:19)
```

- **Qué test** ha fallado: `MascotaTest.guarda_los_datos`.
- **Qué esperaba y qué hay**: `expected: <Luna> but was: <LUNA>`.
- **Dónde**: la línea 19 de `MascotaTest`. Busca la primera línea que sea de una clase tuya.

Maven separa los fallos en dos grupos:

| En el recuento | Qué ha pasado |
|---|---|
| `Failures` | Una aserción no se cumple |
| `Errors` | El código ha lanzado otra excepción |

Para JUnit son lo mismo: el test no pasa.

## Práctica

`Mascota` no tiene tests propios. Vas a escribir los primeros.

- [ ] Clona [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales), ábrelo y crea tu rama desde la etiqueta `base-1`: `git switch -c tutorial/junit base-1`.
- [ ] Ejecuta `./mvnw test` antes de tocar nada: 6 tests en verde.
- [ ] Crea la clase `MascotaTest` en `src/test/java/dev/javacadabra/clinica/dominio/modelo/`. Usa las aserciones de JUnit.
- [ ] Test `guarda_los_datos`: crea con el builder una **gata** llamada Luna y comprueba su nombre y su especie (`Especie.GATO`). El builder también te pide un `Propietario`, que es un `record` con nombre, teléfono y email.
- [ ] Test `recibe_un_identificador`: crea una mascota sin indicar el `id` y comprueba que no es `null`.
- [ ] Test `es_igual_a_otra_con_el_mismo_id`: dos mascotas con el **mismo** `id` y **distinto** nombre son iguales. Un `id` se crea con `MascotaId.nuevo()`.
- [ ] Test `es_distinta_de_otra_con_otro_id`: dos mascotas con los **mismos** datos y **distinto** `id` no lo son.
- [ ] Ejecuta `./mvnw test`: 10 en verde.
- [ ] Míralo fallar: en el constructor de `Mascota`, cambia `builder.nombre` por `builder.nombre.toUpperCase()` en la línea que guarda el nombre, lanza solo `MascotaTest` y lee el mensaje. Después deshaz el cambio.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Un test en verde no demuestra que compruebe algo: rompe a propósito lo que mira cada uno (un nombre que sale en mayúsculas, una fecha equivocada…), comprueba que falla y deshaz el cambio. Después, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/dominio/modelo/MascotaTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

import java.time.LocalDate;

import org.junit.jupiter.api.Test;

class MascotaTest {

    private static final Propietario ANA = new Propietario("Ana", "600000000", "ana@example.com");

    @Test
    void guarda_los_datos() {
        Mascota luna = mascota(MascotaId.nuevo(), "Luna");

        assertEquals("Luna", luna.getNombre());
        assertEquals(Especie.GATO, luna.getEspecie());
    }

    @Test
    void recibe_un_identificador() {
        Mascota luna = mascota(null, "Luna");

        assertNotNull(luna.getId());
    }

    @Test
    void es_igual_a_otra_con_el_mismo_id() {
        MascotaId id = MascotaId.nuevo();

        assertEquals(mascota(id, "Luna"), mascota(id, "Lunita"));
    }

    @Test
    void es_distinta_de_otra_con_otro_id() {
        assertNotEquals(mascota(MascotaId.nuevo(), "Luna"), mascota(MascotaId.nuevo(), "Luna"));
    }

    private static Mascota mascota(MascotaId id, String nombre) {
        return Mascota.builder()
                .id(id)
                .nombre(nombre)
                .especie(Especie.GATO)
                .fechaNacimiento(LocalDate.of(2024, 5, 10))
                .propietario(ANA)
                .build();
    }
}
```

Los datos que dan igual para cada test van en el método `mascota(…)`, y en el test queda a la vista lo que importa: el `id` y el nombre.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué parte de JUnit usas al escribir tests, y cuál usa Maven para lanzarlos?</summary>

Jupiter para escribirlos y la Platform para lanzarlos.

</details>

<details class="aviso pregunta">
<summary>¿Por qué el <code>pom.xml</code> de la clínica no nombra JUnit?</summary>

Porque lo trae la dependencia de tests de Spring Boot, que también elige la versión.

</details>

<details class="aviso pregunta">
<summary>En <code>assertEquals(a, b)</code>, ¿cuál es el valor esperado?</summary>

El primero. Si los cambias de orden, el mensaje del fallo engaña.

</details>

<details class="aviso pregunta">
<summary>Has escrito un test, Maven acaba en verde y el número de tests no ha subido. ¿Qué miras?</summary>

Que el método lleve `@Test`, que no sea `private` ni `static`, que no devuelva un valor, y que el nombre de la clase termine en `Test` o siga otro de los patrones de Maven.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>Failures</code> y <code>Errors</code>?</summary>

En `Failures`, una aserción no se cumple. En `Errors`, se ha lanzado otra excepción. En los dos casos el test no pasa.

</details>

<details class="aviso pregunta">
<summary>¿Por qué el test de la especie usa una gata y no un perro?</summary>

Porque un dato distinto del más habitual descubre más errores. Si el código pusiera siempre `PERRO`, un test con un perro seguiría en verde.

</details>

## Para la chuleta

<img src="/img/cursos/junit/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@Test` | Marca un test |
| `src/test/java` | Dónde van los tests |
| `*Test` | Nombre que Maven encuentra |
| `./mvnw test` | Lanza todos |
| `-Dtest=Clase#metodo` | Lanza uno solo |
| `assertEquals(esp, act)` | Son iguales |
| `assertNotEquals(a, b)` | Son distintos |
| `assertTrue(cond)` | Es verdadero |
| `assertFalse(cond)` | Es falso |
| `assertNull(x)` | Es nulo |
| `assertNotNull(x)` | No es nulo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Introducción](https://docs.junit.org/6.1.3/overview.html)
- [Escribir tests](https://docs.junit.org/6.1.3/writing-tests/intro.html)
- [Definiciones](https://docs.junit.org/6.1.3/writing-tests/definitions.html)
- [Clases y métodos de test](https://docs.junit.org/6.1.3/writing-tests/test-classes-and-methods.html)
- [Aserciones](https://docs.junit.org/6.1.3/writing-tests/assertions.html)
- [Manejo de excepciones](https://docs.junit.org/6.1.3/writing-tests/exception-handling.html)
- Compatibilidad con herramientas de construcción (dependencias, versión de Surefire y nombres de las clases), aún sin traducir · [oficial](https://docs.junit.org/6.1.3/running-tests/build-support.html)
- Comprobado con JUnit 6.1.3 y Spring Boot 4.2.0 en la clínica, porque la guía no lo dice: los mensajes, el recuento de Maven, el reparto entre `Failures` y `Errors`, las opciones de `-Dtest`, la clase con otro nombre, los métodos `static` y el aviso del método `private`. El orden «preparar, hacer, comprobar» es una costumbre general, no de la guía.

</details>
