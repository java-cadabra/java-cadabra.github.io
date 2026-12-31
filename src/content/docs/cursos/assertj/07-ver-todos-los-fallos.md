---
title: "Ver todos los fallos"
description: "Las soft assertions de AssertJ: comprobar varias cosas y ver todos los fallos de una vez, las tres formas de usarlas y los despistes que dejan el test en verde o esconden fallos."
sidebar: {"order": 7, "label": "07 · Ver todos los fallos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Ver todos los fallos de un test de una vez.
- Usar `assertSoftly` y la extensión para JUnit.
- Reconocer el test que reúne fallos y no los enseña.
- Saber cuándo conviene que el test se pare en el primer fallo.

</div>

Un test se para en la primera aserción que falla. Si hay tres datos mal, arreglas el primero, lanzas, ves el segundo, lanzas…

Una **soft assertion** («aserción blanda») no para el test: apunta el fallo y sigue. Al final salen todos juntos.

## `assertSoftly`

```java
import static org.assertj.core.api.SoftAssertions.assertSoftly;

assertSoftly(softly -> {
    softly.assertThat(dto.veterinario()).as("veterinario").isEqualTo("Dra. Ruiz");
    softly.assertThat(dto.motivo()).as("motivo").isEqualTo("Vacuna");
    softly.assertThat(dto.estado()).as("estado").isEqualTo("PROGRAMADA");
});
```

Son las mismas aserciones, pero con `softly.` delante. Si el mapper cruza dos datos, se ve a la primera:

```text
Multiple Failures (2 failures)
-- failure 1 --
[veterinario] 
expected: "Dra. Ruiz"
 but was: "Vacuna"
at VisitaMapperTest.lambda$copia_todos_los_datos$0(VisitaMapperTest.java:46)
-- failure 2 --
[motivo] 
expected: "Vacuna"
 but was: "Dra. Ruiz"
at VisitaMapperTest.lambda$copia_todos_los_datos$0(VisitaMapperTest.java:47)
```

Aquí `as` ayuda mucho: con varios fallos seguidos, dice de qué dato es cada uno.

En una cadena también se siguen comprobando las demás: con `softly.assertThat("Luna").startsWith("X").endsWith("Y")` salen los dos fallos.

## Por dentro: `SoftAssertions` y `assertAll`

`assertSoftly` es la forma corta de esto:

```java
SoftAssertions softly = new SoftAssertions();
softly.assertThat(dto.veterinario()).isEqualTo("Dra. Ruiz");
softly.assertThat(dto.motivo()).isEqualTo("Vacuna");
softly.assertAll();
```

Quien hace fallar el test es `assertAll()`.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>assertAll()</code>, el test pasa siempre</p>

Los fallos se apuntan y nadie los lee. Es otra versión del test que no comprueba nada, y no hay ningún aviso. Con `assertSoftly` no puede pasar, porque lo llama él.

</div>

## Con la extensión de JUnit

Si varios tests de una clase las usan, la extensión de AssertJ te da el objeto y llama a `assertAll()` al terminar cada test:

```java
import org.assertj.core.api.SoftAssertions;
import org.assertj.core.api.junit.jupiter.SoftAssertionsExtension;
import org.junit.jupiter.api.extension.ExtendWith;

@ExtendWith(SoftAssertionsExtension.class)
class MascotaServicioTest {

    @Test
    void devuelve_los_datos_de_contacto(SoftAssertions softly) {
        MascotaDTO registrada = servicio.registrar(nueva);

        softly.assertThat(registrada.telefono()).isEqualTo("600000000");
        softly.assertThat(registrada.email()).isEqualTo("ana@example.com");
    }
}
```

El objeto llega como parámetro del test. En un test parametrizado, va el último. También puede ser un campo de la clase, anotado con `@InjectSoftAssertions`.

<div class="aviso info">
<p class="aviso-titulo">«No ParameterResolver registered for parameter»</p>

Es el error que sale si pides el parámetro y te falta `@ExtendWith`. Al menos aquí te enteras.

</div>

## Lo que se cuela y lo que se pierde

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>assertThat</code> sin <code>softly.</code> para el test</p>

Dentro de `assertSoftly`, si se te olvida el `softly.` en una línea y esa falla, el test se corta ahí. Y no solo te quedas sin las siguientes: **los fallos ya apuntados tampoco salen**. Lo mismo pasa si salta una excepción en medio. Con la extensión no se pierden: aparecen debajo, como `Suppressed`.

</div>

## Cuándo no usarlas

Van bien cuando las comprobaciones son **independientes**: los datos de un DTO, una respuesta entera, un test largo que tarda en arrancar.

No ayudan si una depende de otra. Si la lista está vacía, no tiene sentido seguir con su primer elemento: tendrás un fallo de verdad y otros que solo son consecuencia, o una excepción. Ahí, una aserción normal primero.

<div class="aviso consejo">
<p class="aviso-titulo">¿Todos los datos de un objeto?</p>

La comparación recursiva del [capítulo 06](/cursos/assertj/06-comparar-objetos/) también enseña todas las diferencias, sin escribir una línea por dato. Las soft assertions son para mirar solo algunos, o para juntar cosas distintas.

</div>

## Práctica

Dos tests, y el primero viene mal a propósito.

- [ ] Abre tu copia de la clínica, en la rama `tutorial/assertj`, con la práctica del 06 hecha. `./mvnw test` da 29 en verde.

**El que no enseña nada.**

- [ ] Copia este test en `VisitaMapperTest` tal cual, con `import org.assertj.core.api.SoftAssertions;`:

  ```java
  @Test
  void copia_todos_los_datos() {
      Visita visita = Visita.programar(MascotaId.nuevo(), "Dra. Ruiz",
              LocalDateTime.of(2027, 1, 16, 10, 30), "Vacuna", AHORA);

      VisitaDTO dto = mapper.aDTO(visita);

      SoftAssertions softly = new SoftAssertions();
      softly.assertThat(dto.veterinario()).as("veterinario").isEqualTo("Dra. Ruiz");
      softly.assertThat(dto.motivo()).as("motivo").isEqualTo("Vacuna");
      softly.assertThat(dto.estado()).as("estado").isEqualTo("PROGRAMADA");
  }
  ```

- [ ] Míralo **no** fallar: en `VisitaMapper`, intercambia `visita.getVeterinario()` y `visita.getMotivo()`, y lanza `./mvnw test -Dtest=VisitaMapperTest`. Todo en verde.
- [ ] Arréglalo, con `assertAll()` o pasándolo a `assertSoftly`. Lánzalo y comprueba que salen **los dos** fallos.
- [ ] Deshaz el cambio con `git restore src/main/java/dev/javacadabra/clinica/aplicacion/mapper/VisitaMapper.java`.

**Con la extensión.**

- [ ] En `MascotaServicioTest`, añade `@ExtendWith(SoftAssertionsExtension.class)` a la clase.
- [ ] Test `devuelve_los_datos_de_contacto`, con un parámetro `SoftAssertions softly`: registra `nueva` y comprueba con soft assertions el nombre del propietario, el teléfono y el email. Descríbelas con `as`: cuando fallan varias, se agradece.
- [ ] Ejecuta `./mvnw test`: 31 en verde.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Después, rompe a propósito lo que mira cada uno (el veterinario y el motivo cruzados, o el teléfono y el email: tienen que salir los dos fallos…), comprueba que falla, lee el mensaje y deshaz el cambio. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/aplicacion/mapper/VisitaMapperTest.java`:

```java
// Con este import, además de los que ya estaban
import static org.assertj.core.api.SoftAssertions.assertSoftly;

@Test
void copia_todos_los_datos() {
    Visita visita = Visita.programar(MascotaId.nuevo(), "Dra. Ruiz",
            LocalDateTime.of(2027, 1, 16, 10, 30), "Vacuna", AHORA);

    VisitaDTO dto = mapper.aDTO(visita);

    assertSoftly(softly -> {
        softly.assertThat(dto.veterinario()).as("veterinario").isEqualTo("Dra. Ruiz");
        softly.assertThat(dto.motivo()).as("motivo").isEqualTo("Vacuna");
        softly.assertThat(dto.estado()).as("estado").isEqualTo("PROGRAMADA");
    });
}
```

`src/test/java/dev/javacadabra/clinica/aplicacion/servicio/MascotaServicioTest.java`:

```java
package dev.javacadabra.clinica.aplicacion.servicio;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;

import org.assertj.core.api.SoftAssertions;
import org.assertj.core.api.junit.jupiter.SoftAssertionsExtension;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;

import dev.javacadabra.clinica.aplicacion.dto.MascotaDTO;
import dev.javacadabra.clinica.aplicacion.dto.NuevaMascotaDTO;
import dev.javacadabra.clinica.aplicacion.mapper.MascotaMapper;
import dev.javacadabra.clinica.dominio.modelo.Especie;
import dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.MascotaRepositorioEnMemoria;

@ExtendWith(SoftAssertionsExtension.class)
class MascotaServicioTest {

    private final MascotaServicio servicio = new MascotaServicio(new MascotaRepositorioEnMemoria(), new MascotaMapper());

    private final NuevaMascotaDTO nueva = new NuevaMascotaDTO("Luna", Especie.GATO, LocalDate.of(2024, 5, 10),
            "Ana", "600000000", "ana@example.com");

    @Test
    void devuelve_los_datos_enviados() {
        MascotaDTO registrada = servicio.registrar(nueva);

        assertThat(nueva)
                .usingRecursiveComparison()
                .ignoringFields("especie")
                .isEqualTo(registrada);
        assertThat(registrada.especie()).isEqualTo("GATO");
    }

    @Test
    void devuelve_los_datos_de_contacto(SoftAssertions softly) {
        MascotaDTO registrada = servicio.registrar(nueva);

        softly.assertThat(registrada.nombrePropietario()).as("propietario").isEqualTo("Ana");
        softly.assertThat(registrada.telefono()).as("teléfono").isEqualTo("600000000");
        softly.assertThat(registrada.email()).as("email").isEqualTo("ana@example.com");
    }
}
```

En el primero vale igual dejar `new SoftAssertions()` y añadir `softly.assertAll();` al final.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué aporta una soft assertion?</summary>

No para el test al fallar: apunta el fallo, sigue, y al final salen todos juntos.

</details>

<details class="aviso pregunta">
<summary>Un test con <code>new SoftAssertions()</code> lleva meses en verde y el código está mal. ¿Qué miras primero?</summary>

Si llama a `assertAll()` al final. Sin eso, no falla nunca.

</details>

<details class="aviso pregunta">
<summary>Dentro de <code>assertSoftly</code> falla un <code>assertThat</code> sin <code>softly.</code> ¿Qué ves?</summary>

Solo ese fallo. El test se corta, y los que ya estaban apuntados se pierden.

</details>

<details class="aviso pregunta">
<summary>¿Quién llama a <code>assertAll()</code> si usas la extensión?</summary>

La extensión, al acabar cada test.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo es mejor una aserción normal?</summary>

Cuando lo siguiente depende de ella: si falla, seguir solo da fallos que son consecuencia.

</details>

## Para la chuleta

<img src="/img/cursos/assertj/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `assertSoftly(s -> { … })` | Todos los fallos juntos |
| `s.assertThat(real)` | Siempre con el s. delante |
| `new SoftAssertions()` | La forma manual |
| `.assertAll()` | Sin esto, nunca falla |
| `SoftAssertionsExtension` | Con @ExtendWith en JUnit |
| `@InjectSoftAssertions` | En un campo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Soft assertions](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/soft-assertions/)
- Comprobado con AssertJ 3.27.7, JUnit 6.1.3 y Spring Boot 4.2.0 en la clínica: cada ejemplo, los mensajes, los fallos que se pierden y el recuento de tests. La guía no cuenta qué pasa con un `assertThat` normal dentro de `assertSoftly`.

</details>
