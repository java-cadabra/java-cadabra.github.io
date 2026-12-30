---
title: "Primeros pasos con AssertJ"
description: "Qué aporta AssertJ a un test de JUnit, cómo se escribe, se encadena y se describe una aserción, y los dos despistes que dejan un test sin comprobar nada o sin explicación."
sidebar: {"order": 1, "label": "01 · Primeros pasos con AssertJ", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué hace AssertJ y qué sigue haciendo JUnit.
- Escribir una aserción con `assertThat` y encontrar la que necesitas con el autocompletado.
- Encadenar varias aserciones sobre el mismo valor.
- Describir una aserción con `as` para que el fallo se entienda.
- Reconocer un test que parece comprobar algo y no comprueba nada.

</div>

## Qué es AssertJ

AssertJ es una **biblioteca de aserciones**: ofrece métodos para comprobar resultados. No sustituye a JUnit. JUnit encuentra los tests y los ejecuta; AssertJ solo se ocupa de la línea que comprueba el resultado.

JUnit ya trae sus propias aserciones. La diferencia se nota cuando el test falla. Este texto tendría que contener `PERRO`, y no lo contiene:

```java
String ficha = "Luna, GATO, 2 años";
```

Con JUnit, `assertTrue(ficha.contains("PERRO"))` dice esto:

```text
expected: <true> but was: <false>
```

Con AssertJ, `assertThat(ficha).contains("PERRO")` dice esto otro:

```text
Expecting actual:
  "Luna, GATO, 2 años"
to contain:
  "PERRO"
```

El primero te obliga a abrir el código para saber qué ha pasado. El segundo enseña el texto que había y lo que se buscaba en él.

## La dependencia

En la clínica **no hay que añadir nada**: la dependencia de tests de Spring Boot trae JUnit y AssertJ, y elige sus versiones. Spring Boot 4.2.0 usa AssertJ 3.27.7.

En un proyecto sin Spring Boot que ya tenga JUnit, se añade así:

<div class="pestanas">

<p class="pestana-titulo">Maven (pom.xml)</p>

```xml
<dependency>
    <groupId>org.assertj</groupId>
    <artifactId>assertj-core</artifactId>
    <version>3.27.7</version>
    <scope>test</scope>
</dependency>
```

<p class="pestana-titulo">Gradle (build.gradle)</p>

```groovy
dependencies {
    testImplementation("org.assertj:assertj-core:3.27.7")
}
```

</div>

<!-- /pestañas -->

AssertJ 3.27.7 necesita Java 8 o superior.

## La primera aserción

```java
import static org.assertj.core.api.Assertions.assertThat;

assertThat(luna.getNombre()).isEqualTo("Luna");
```

Tiene dos partes:

- **`assertThat(…)`** recibe el valor que quieres comprobar, el que ha salido de tu código.
- **La aserción**, `isEqualTo("Luna")`, dice qué tiene que cumplir ese valor.

Se lee de izquierda a derecha: «comprueba que el nombre de Luna es igual a "Luna"». El valor real va siempre dentro de `assertThat`, y el esperado, en la aserción.

<div class="aviso ojo">
<p class="aviso-titulo">El orden es el contrario al de JUnit</p>

En `assertEquals("Luna", luna.getNombre())` lo esperado va primero. En AssertJ va al final. Si los cambias, el test detecta lo mismo, pero el mensaje dice que esperaba el valor equivocado.

</div>

Si el nombre se guardara en mayúsculas, el fallo diría:

```text
expected: "Luna"
 but was: "LUNA"
```

`expected` es lo que esperabas y `but was`, lo que ha salido. Las comillas indican que son textos: un valor de un enum, como `GATO`, sale sin ellas.

<div class="aviso ojo">
<p class="aviso-titulo">Dos clases se llaman <code>Assertions</code></p>

La de AssertJ es `org.assertj.core.api.Assertions`; la de JUnit, `org.junit.jupiter.api.Assertions`. Si el editor no encuentra `assertThat`, mira el `import`.

</div>

## Deja que el editor te ayude

No hace falta aprenderse las aserciones. Escribe `assertThat(`, el valor, `)` y un punto: el autocompletado (normalmente, Ctrl + Espacio) enseña las que hay **para ese tipo**. Con un texto salen `startsWith` o `contains`; con un número, `isPositive` o `isGreaterThan`.

<img src="/img/cursos/assertj/01-primeros-pasos/autocompletado.png" alt="Un editor ofrece las aserciones de texto que contienen «cont» al escribir assertThat(&quot;aaa&quot;).cont" width="952" height="407" loading="lazy" />

*Las aserciones que propone el editor para un texto. Imagen de la guía de AssertJ.*

Una aserción que no es de ese tipo ni siquiera compila. `assertThat("Luna").isPositive()` da este error:

```text
cannot find symbol
  symbol:   method isPositive()
```

Estas sirven para casi cualquier valor:

| Aserción | Pasa si… |
|---|---|
| `isEqualTo(esperado)` | son iguales según `equals` |
| `isNotEqualTo(otro)` | son distintos |
| `isNull()` | es `null` |
| `isNotNull()` | no es `null` |
| `isIn(a, b, c)` | es uno de esos |

Y estas son las de este capítulo para textos y booleanos:

| Aserción | Pasa si… |
|---|---|
| `startsWith("Lu")` | el texto empieza así |
| `contains("a", "b")` | contiene **todos** esos textos |
| `doesNotContain("c")` | no lo contiene |
| `isTrue()` / `isFalse()` | es `true` / es `false` |

## Encadenar aserciones

Las aserciones se pueden escribir una detrás de otra, sin repetir `assertThat`:

```java
assertThat(ficha)
        .startsWith("Luna")
        .contains("GATO", "2 años")
        .doesNotContain("PERRO");
```

Todas miran el mismo valor. Una por línea se leen mejor.

<div class="aviso ojo">
<p class="aviso-titulo">La cadena se para en el primer fallo</p>

Si falla `startsWith`, las siguientes no se ejecutan y no sabes si también fallarían. Arregla la primera y vuelve a lanzar el test.

</div>

## Describir con `as`

Algunos mensajes no bastan. El de un booleano no dice de qué habla:

```java
assertThat(luna.getEspecie() == Especie.GATO).isTrue();
```

```text
Expecting value to be true but was false
```

Lo mejor es comprobar el valor en vez de un booleano: `assertThat(luna.getEspecie()).isEqualTo(Especie.GATO)` ya enseña la especie que hay. Cuando el código solo te da un `true` o un `false`, añade una descripción con `as`:

```java
assertThat(luna.getEspecie() == Especie.GATO)
        .as("%s es una gata", luna.getNombre())
        .isTrue();
```

```text
[Luna es una gata] 
Expecting value to be true but was false
```

La descripción sale entre corchetes, delante del mensaje. Los `%s` se sustituyen, en orden, por los valores que van detrás del texto, como en `String.format`. Escribe lo que **tendría que ser verdad**.

<div class="aviso ojo">
<p class="aviso-titulo"><code>as</code> va antes de la aserción que describe; después no sirve</p>

En `assertThat(…).isTrue().as("…")`, si `isTrue` falla, el test se corta ahí y `as` no llega a ejecutarse. El mensaje sale sin descripción, y nadie te avisa.

</div>

En una cadena, la descripción vale para todas las aserciones que van detrás, hasta el siguiente `as`.

## El test que no comprueba nada

`assertThat` solo recibe el valor. Quien comprueba es la aserción que va detrás. Si te la dejas, el código compila, se ejecuta y el test **pasa siempre**:

```java
assertThat(ficha.contains("PERRO"));    // no comprueba nada
```

Es fácil escribirlo sin querer, porque parece una frase completa. Tiene dos arreglos:

```java
assertThat(ficha).contains("PERRO");              // mejor: el mensaje enseña el texto
assertThat(ficha.contains("PERRO")).isTrue();     // vale, pero el mensaje dice menos
```

<div class="aviso ojo">
<p class="aviso-titulo">Un test en verde no demuestra que compruebe algo</p>

Ni Java ni Maven avisan de una aserción olvidada. La forma segura de saberlo es **ver fallar el test**: rompe el código un momento, comprueba que el test se pone en rojo y deshaz el cambio.

</div>

Hay herramientas que buscan este despiste en el código, como SpotBugs y SonarQube.

## Práctica

Vas a escribir cuatro tests en la clínica. Uno de ellos empieza mal a propósito.

- [ ] Clona [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales), ábrelo y crea tu rama desde la etiqueta `base-1`: `git switch -c tutorial/assertj base-1`.
- [ ] Ejecuta `./mvnw test` antes de tocar nada: 6 tests en verde.

**La copia de los datos.** `MascotaMapper` convierte una `Mascota` en `MascotaDTO`, el objeto con los datos que la aplicación devuelve.

- [ ] Crea la clase `MascotaMapperTest` en `src/test/java/dev/javacadabra/clinica/aplicacion/mapper/`. Usa solo aserciones de AssertJ. No necesitas arrancar Spring.
- [ ] Declara dos campos en la clase, que usarán los dos tests: `mapper`, con `new MascotaMapper()`, y `luna`, una `Mascota` creada con el builder. Es una **gata** llamada Luna, y su propietario es Ana, con teléfono `600000000` y email `ana@example.com`. `Propietario` es un `record` con esos tres datos, en ese orden.
- [ ] Test `copia_el_nombre_y_la_especie`: convierte a Luna con `aDTO` y comprueba el nombre y la especie del DTO. En el DTO, la especie es un texto.
- [ ] Copia este test tal cual:

  ```java
  @Test
  void copia_el_telefono() {
      MascotaDTO dto = mapper.aDTO(luna);

      assertThat(dto.telefono().equals("600000000"));
  }
  ```

- [ ] Míralo **no** fallar: en el método `aDTO` de `MascotaMapper`, cambia `mascota.getPropietario().telefono()` por `mascota.getPropietario().email()` y lanza `./mvnw test -Dtest=MascotaMapperTest`. El teléfono está mal y el test sigue en verde.
- [ ] Arregla el test para que falle y lee el mensaje. Después deshaz el cambio de `MascotaMapper` con `git restore src/main` y comprueba que el test pasa.

**El texto de una mascota.** El `toString()` de `Mascota` puede acabar en un log, así que no debe enseñar los datos del propietario.

- [ ] Crea la clase `MascotaTest` en `src/test/java/dev/javacadabra/clinica/dominio/modelo/`.
- [ ] Test `el_texto_no_ensena_el_telefono`: crea a Luna con los mismos datos y, en una sola cadena sobre `luna.toString()`, comprueba que empieza por `Mascota(`, que contiene `Luna` y `GATO` y que no contiene el teléfono.

**Un booleano que se explica.** `VisitaTest` ya existe, en esa misma carpeta.

- [ ] Test `una_visita_nueva_esta_programada`, en `VisitaTest`: crea una visita con `visitaPara(AHORA.plusDays(1))` y comprueba que `estaProgramada()` es verdadero, con una descripción que incluya el **nombre del veterinario** (`visita.getVeterinario()`). Podrías comparar `getEstado()`, como hace otro test de la clase; aquí se usa el booleano para practicar `as`.
- [ ] Ejecuta `./mvnw test`: 10 en verde.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Después, rompe a propósito lo que mira cada uno (otro nombre, el email en lugar del teléfono, una visita que nace cancelada…), comprueba que falla, lee el mensaje y deshaz el cambio. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/aplicacion/mapper/MascotaMapperTest.java`:

```java
package dev.javacadabra.clinica.aplicacion.mapper;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;

import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.aplicacion.dto.MascotaDTO;
import dev.javacadabra.clinica.dominio.modelo.Especie;
import dev.javacadabra.clinica.dominio.modelo.Mascota;
import dev.javacadabra.clinica.dominio.modelo.Propietario;

class MascotaMapperTest {

    private final MascotaMapper mapper = new MascotaMapper();

    private final Mascota luna = Mascota.builder()
            .nombre("Luna")
            .especie(Especie.GATO)
            .fechaNacimiento(LocalDate.of(2024, 5, 10))
            .propietario(new Propietario("Ana", "600000000", "ana@example.com"))
            .build();

    @Test
    void copia_el_nombre_y_la_especie() {
        MascotaDTO dto = mapper.aDTO(luna);

        assertThat(dto.nombre()).isEqualTo("Luna");
        assertThat(dto.especie()).isEqualTo("GATO");
    }

    @Test
    void copia_el_telefono() {
        MascotaDTO dto = mapper.aDTO(luna);

        assertThat(dto.telefono()).isEqualTo("600000000");
    }
}
```

`src/test/java/dev/javacadabra/clinica/dominio/modelo/MascotaTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;

import org.junit.jupiter.api.Test;

class MascotaTest {

    @Test
    void el_texto_no_ensena_el_telefono() {
        Mascota luna = Mascota.builder()
                .nombre("Luna")
                .especie(Especie.GATO)
                .fechaNacimiento(LocalDate.of(2024, 5, 10))
                .propietario(new Propietario("Ana", "600000000", "ana@example.com"))
                .build();

        assertThat(luna.toString())
                .startsWith("Mascota(")
                .contains("Luna", "GATO")
                .doesNotContain("600000000");
    }
}
```

En `VisitaTest`, el método nuevo:

```java
@Test
void una_visita_nueva_esta_programada() {
    Visita visita = visitaPara(AHORA.plusDays(1));

    assertThat(visita.estaProgramada())
            .as("la visita con %s está programada", visita.getVeterinario())
            .isTrue();
}
```

En `copia_el_telefono` también vale `assertThat(dto.telefono().equals("600000000")).isTrue()`, pero al fallar solo diría que esperaba `true`. Con `isEqualTo` se ve el email que ha llegado en lugar del teléfono.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Si usas AssertJ, ¿sigues necesitando JUnit?</summary>

Sí. JUnit encuentra los tests y los ejecuta. AssertJ solo comprueba los resultados.

</details>

<details class="aviso pregunta">
<summary>¿Dónde va el valor que ha salido de tu código, y dónde el esperado?</summary>

El real va dentro de `assertThat(…)`; el esperado, en la aserción. Es el orden contrario al de `assertEquals`.

</details>

<details class="aviso pregunta">
<summary>¿Qué comprueba <code>assertThat(dto.telefono().equals(&quot;600000000&quot;));</code>?</summary>

Nada. Falta la aserción detrás de `assertThat`, así que el test pasa siempre.

</details>

<details class="aviso pregunta">
<summary>En una cadena de tres aserciones falla la primera. ¿Qué sabes de las otras dos?</summary>

Nada: no se han ejecutado.

</details>

<details class="aviso pregunta">
<summary>Has escrito <code>assertThat(visita.estaProgramada()).isTrue().as(&quot;…&quot;)</code> y el fallo no enseña la descripción. ¿Por qué?</summary>

Porque `as` tiene que ir antes de la aserción. Cuando `isTrue` falla, lo que va detrás no se ejecuta.

</details>

<details class="aviso pregunta">
<summary>¿Cómo compruebas que un test sirve para algo?</summary>

Rompiendo el código a propósito para verlo fallar, y deshaciendo el cambio después.

</details>

## Para la chuleta

<img src="/img/cursos/assertj/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `assertThat(real)` | Recibe el valor real |
| `.isEqualTo(esp)` | Son iguales |
| `.isNotEqualTo(x)` | Son distintos |
| `.isNull()` | Es nulo |
| `.isNotNull()` | No es nulo |
| `.isIn(a, b)` | Es uno de esos |
| `.startsWith("a")` | El texto empieza así |
| `.contains("a", "b")` | Contiene todos |
| `.doesNotContain("a")` | No lo contiene |
| `.isTrue()` | Es verdadero |
| `.isFalse()` | Es falso |
| `.as("…").isTrue()` | Descripción, siempre antes |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [AssertJ Core](https://docs.assertj.dev/assertj-core/3.27/)
- [Inicio rápido](https://docs.assertj.dev/assertj-core/3.27/quickstart/)
- [Guía de las aserciones de AssertJ Core](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/)
- [Aserciones de los tipos compatibles](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/supported-types/)
- [Descripción de la aserción](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/assertion-description/)
- [Evitar usos incorrectos](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/incorrect-usage/)
- [Metadatos de la dependencia](https://docs.assertj.dev/assertj-core/3.27/dependency-metadata/)
- Comprobado con AssertJ 3.27.7, JUnit 6.1.3 y Spring Boot 4.2.0 en la clínica, porque la guía no lo dice: los mensajes de los fallos, el error de compilación, que `contains` pide todos los textos, hasta dónde vale una descripción y el recuento de tests.

</details>
