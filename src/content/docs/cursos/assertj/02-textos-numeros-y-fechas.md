---
title: "Textos, números y fechas"
description: "Las aserciones de AssertJ para textos, números, fechas y Optional: patrones, comparaciones, márgenes para lo que no puede salir exacto y los despistes que dan un verde falso o un rojo inesperado."
sidebar: {"order": 2, "label": "02 · Textos, números y fechas", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Comprobar la forma de un texto con un patrón, sin conocer el valor exacto.
- Comparar números y elegir si los extremos cuentan.
- Dar un margen a lo que no puede salir exacto: decimales y horas.
- Comparar fechas escribiéndolas como texto.
- Comprobar qué hay dentro de un `Optional`, y no solo que exista.

</div>

En el [capítulo 01](/cursos/assertj/01-primeros-pasos/) viste que `assertThat` ofrece unas aserciones u otras según el tipo del valor. Aquí están las que más se usan de cuatro tipos. No hace falta memorizarlas: el autocompletado las enseña.

## Textos

A las del capítulo 01 (`startsWith`, `contains` y `doesNotContain`) se añaden estas:

| Aserción | Pasa si… |
|---|---|
| `endsWith("a")` | el texto acaba así |
| `containsAnyOf("a", "b")` | contiene **alguno** de esos textos |
| `isEqualToIgnoringCase("luna")` | es igual sin mirar mayúsculas |
| `hasSize(4)` | tiene ese número de caracteres |
| `isNotBlank()` | tiene algo más que espacios |
| `matches("LAB-\\d+")` | **todo** el texto cumple la expresión regular |
| `containsPattern("LAB-\\d+")` | alguna parte la cumple |

Una **expresión regular** es un patrón que describe cómo tiene que ser un texto. `matches` sirve cuando conoces la forma del texto y no su valor: un código, un identificador, una referencia. En `LAB-\d+`, `\d+` significa «uno o más dígitos»; dentro de un texto de Java, la barra se escribe doble. Con una letra de más, falla:

```java
assertThat("LAB-7x").matches("LAB-\\d+");
```

```text
Expecting actual:
  "LAB-7x"
to match pattern:
  "LAB-\d+"
```

<div class="aviso ojo">
<p class="aviso-titulo"><code>isNotEmpty</code> deja pasar un texto con solo espacios</p>

`assertThat("  ").isNotEmpty()` está en verde: dos espacios son dos caracteres. Si quieres que haya algo escrito, usa `isNotBlank()`.

</div>

## Números

| Aserción | Pasa si… |
|---|---|
| `isPositive()` / `isNegative()` / `isZero()` | es mayor que cero / menor que cero / cero |
| `isGreaterThan(3)` / `isLessThan(3)` | es mayor / menor; el 3 no vale |
| `isGreaterThanOrEqualTo(3)` / `isLessThanOrEqualTo(3)` | es mayor / menor; el 3 sí vale |
| `isBetween(1, 5)` | está entre 1 y 5, **con** los extremos |
| `isStrictlyBetween(1, 5)` | está entre 1 y 5, **sin** los extremos |

Úsalas en vez de `assertThat(segunda > primera).isTrue()`: el fallo enseña los dos números y no solo «false».

### Decimales: con margen

Un `double` no guarda todos los decimales exactos. Por eso esto falla:

```java
assertThat(0.1 + 0.2).isEqualTo(0.3);
```

```text
expected: 0.3
 but was: 0.30000000000000004
```

La solución es decir cuánta diferencia aceptas, con `isCloseTo` y `within`:

```java
import static org.assertj.core.api.Assertions.within;

assertThat(0.1 + 0.2).isCloseTo(0.3, within(0.001));
```

Si se pasa del margen, el mensaje hace la resta por ti:

```text
Expecting actual:
  4.6
to be close to:
  4.2
by less than 0.1 but difference was 0.4.
(a difference of exactly 0.1 being considered valid)
```

Con `within`, una diferencia igual al margen también vale. Si no la quieres, `byLessThan(0.1)` la rechaza. Y si el margen depende del tamaño del número, `withinPercentage(5)` acepta un 5 % de diferencia. Las tres se importan de `Assertions`.

### `BigDecimal`: cuidado con los ceros

Para el dinero se usa `BigDecimal`, que sí es exacto. Pero para su `equals`, 3,50 y 3,5 son distintos, porque tienen distinto número de decimales:

```java
assertThat(new BigDecimal("3.50")).isEqualTo("3.5");               // falla
assertThat(new BigDecimal("3.50")).isEqualByComparingTo("3.5");    // pasa: es la misma cantidad
```

Los dos aceptan el número escrito como texto. Si lo que importa es la cantidad, usa `isEqualByComparingTo`.

## Fechas y horas

Una fecha se compara con otra o con su texto, en el formato ISO: `2027-01-16` para una `LocalDate` y `2027-01-16T10:30` para una `LocalDateTime`. El texto se lee mejor que `LocalDateTime.of(2027, 1, 16, 10, 30)`:

```java
assertThat(visita.getFechaHora()).isEqualTo("2027-01-16T10:30");
```

| Aserción | Pasa si… |
|---|---|
| `isBefore("2027-01-16")` / `isAfter("2027-01-16")` | es anterior / posterior; el mismo día no vale |
| `isBetween("2027-01-01", "2027-01-31")` | está entre las dos, con los extremos |
| `hasYear(2027)`, `hasDayOfMonth(16)` | coincide esa parte |
| `isCloseTo(otra, within(5, ChronoUnit.SECONDS))` | la diferencia no llega a 6 segundos (ver el aviso de abajo) |

Los ejemplos de la tabla con texto son para una `LocalDate`. Con una `LocalDateTime`, el texto tiene que llevar también la hora: `isAfter("2027-01-16T10:30")`.

<div class="aviso ojo">
<p class="aviso-titulo">Con otro formato, el test se rompe en vez de fallar</p>

`isEqualTo("16/01/2027")`, o una fecha sin hora para una `LocalDateTime`, no compara nada: lanza una `DateTimeParseException`, «could not be parsed». No es que la fecha esté mal, es que AssertJ no ha podido leer la tuya.

</div>

### La hora actual: con margen

Dos llamadas seguidas a `LocalDateTime.now()` casi nunca dan lo mismo: entre una y otra pasa un instante. Compararlas con `isEqualTo` falla. Con un margen de unos segundos, no:

```java
import static org.assertj.core.api.Assertions.within;

import java.time.temporal.ChronoUnit;

assertThat(LocalDateTime.now(reloj))
        .isCloseTo(LocalDateTime.now(), within(5, ChronoUnit.SECONDS));
```

Con el reloj un minuto adelantado, el fallo dice:

```text
Expecting actual:
  2026-12-30T21:22:59.538284717
to be close to:
  2026-12-30T21:21:59.562793328
within 5 Seconds but difference was 59 Seconds
```

<div class="aviso ojo">
<p class="aviso-titulo">El margen cuenta unidades enteras</p>

Dice 59 y no 60 porque entre las dos lecturas pasa un instante y la fracción se descarta. Por lo mismo, con `within(5, ChronoUnit.SECONDS)` una diferencia de 5,9 segundos pasa y una de 6 falla. Si te importa la fracción, usa una unidad más pequeña: `within(5000, ChronoUnit.MILLIS)`.

</div>

<div class="aviso consejo">
<p class="aviso-titulo">El margen, solo si no puedes fijar la hora</p>

La clínica recibe la hora actual desde fuera (el parámetro `ahora` de `Visita.programar`, el `Clock` de `VisitaServicio`) para que un test pueda elegirla. Con la hora fija, compara con `isEqualTo`: es más exigente.

</div>

## `Optional`

Un `Optional` es una caja que puede tener un valor o estar vacía. Los repositorios de la clínica lo devuelven al buscar.

| Aserción | Pasa si… |
|---|---|
| `isPresent()` | hay algo dentro, **lo que sea** |
| `isEmpty()` | está vacío |
| `contains(luna)` | dentro hay un valor igual a `luna`, según `equals` |
| `hasValueSatisfying(m -> …)` | hay algo, y cumple las aserciones de dentro |

```java
assertThat(mascotas.buscarPorId(luna.getId())).contains(luna);
```

```text
Expecting Optional to contain:
  Mascota(id=MascotaId[valor=5f3c…], nombre=Luna, especie=GATO)
but was empty.
```

`Mascota` compara solo el identificador en su `equals`, así que `contains(luna)` no mira el resto de los datos.

`isPresent()` se queda corto si sabes qué tenía que haber: una búsqueda que devolviera la mascota equivocada también lo pasaría.

<div class="aviso ojo">
<p class="aviso-titulo"><code>isNotNull()</code> en un <code>Optional</code> casi no comprueba nada</p>

`assertThat(Optional.empty()).isNotNull()` está en verde. La caja existe, aunque esté vacía.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Aquí <code>contains</code> no es el de los textos</p>

En un texto, `contains("un")` busca un trozo. En un `Optional` compara el valor entero: `assertThat(Optional.of("Luna")).contains("un")` falla.

</div>

Para mirar solo una parte del valor, `hasValueSatisfying` te lo da ya sacado. Dentro van aserciones, con su `assertThat`:

```java
assertThat(mascotas.buscarPorId(luna.getId()))
        .hasValueSatisfying(m -> assertThat(m.getNombre()).isEqualTo("Luna"));
```

Si escribes solo `m -> m.getNombre().equals("Luna")`, compila y pasa con cualquier mascota que haya dentro, se llame como se llame. Es el despiste del capítulo 01 en otro sitio.

## Práctica

Vas a escribir seis tests, en cuatro clases nuevas. Usa solo aserciones de AssertJ. Ninguno necesita arrancar Spring.

- [ ] Abre tu copia de la clínica, en la rama `tutorial/assertj`, con la práctica del 01 hecha. `./mvnw test` da 10 en verde.

**Textos y números.** `LaboratorioSimulado` devuelve una referencia por cada analítica que se pide: `LAB-1`, `LAB-2`…

- [ ] Crea `LaboratorioSimuladoTest` en `src/test/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/laboratorio/`, con un campo `laboratorio = new LaboratorioSimulado(0)`. El 0 significa que nunca falla. Para pedir una analítica: `laboratorio.solicitarAnalitica(VisitaId.nuevo())`.
- [ ] Test `la_referencia_tiene_el_formato_del_laboratorio`: comprueba que la referencia es `LAB-`, un número y nada más.
- [ ] Copia este método en la clase. Quita todo lo que no es un dígito (`\D`) y se queda con el número:

  ```java
  private int numeroDe(String referencia) {
      return Integer.parseInt(referencia.replaceAll("\\D", ""));
  }
  ```

- [ ] Test `las_referencias_van_creciendo`: pide dos analíticas y comprueba que el primer número es positivo y que el segundo es mayor que el primero.

**`Optional`.** `MascotaRepositorioEnMemoria` guarda las mascotas y las busca por su identificador.

- [ ] Crea `MascotaRepositorioEnMemoriaTest` en `src/test/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/persistencia/`. Lleva dos campos, el repositorio y Luna (los mismos datos del 01), y un `@BeforeEach` que guarda a Luna.
- [ ] Test `encuentra_la_mascota_guardada`: busca por el identificador de Luna y comprueba que sale **Luna**, no solo que sale algo.
- [ ] Test `no_encuentra_un_identificador_desconocido`: busca `MascotaId.nuevo()` y comprueba que no hay nada. Como Luna está guardada, el repositorio no está vacío.

**Una fecha.** `VisitaMapper` copia los datos de una visita a `VisitaDTO`.

- [ ] Crea `VisitaMapperTest`, junto a `MascotaMapperTest`. Test `copia_la_fecha_y_la_hora`: programa una visita para el 16 de enero de 2027 a las **10:30**, conviértela con `aDTO` y comprueba `fechaHora()` con un texto. Los datos de `Visita.programar`, en orden: `MascotaId.nuevo()`, `"Dra. Ruiz"`, la fecha y la hora, `"Vacuna"` y la hora actual, que aquí es el 15 de enero de 2027 a las 10:00.

**La hora, con margen.** `ClinicaApplication` tiene un método `reloj()` que da el reloj de la aplicación.

- [ ] Crea `RelojTest` en `src/test/java/dev/javacadabra/clinica/`, junto a `ClinicaApplicationTests`: el método `reloj()` solo se ve desde ese paquete.
- [ ] Test `el_reloj_da_la_hora_del_equipo`: crea el reloj con `new ClinicaApplication().reloj()` y compara `LocalDateTime.now(reloj)` con `LocalDateTime.now()`. Empieza con `isEqualTo`, lánzalo y compara las dos horas del mensaje: solo cambian los últimos decimales.
- [ ] Cámbialo para que acepte hasta 5 segundos de diferencia.
- [ ] Ejecuta `./mvnw test`: 16 en verde.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Después, rompe a propósito lo que mira cada uno (una referencia con una letra de más, un repositorio que devuelve otra mascota, la hora sin los minutos, un reloj adelantado un minuto…), comprueba que falla, lee el mensaje y deshaz el cambio. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/laboratorio/LaboratorioSimuladoTest.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.laboratorio;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.dominio.modelo.VisitaId;

class LaboratorioSimuladoTest {

    private final LaboratorioSimulado laboratorio = new LaboratorioSimulado(0);

    @Test
    void la_referencia_tiene_el_formato_del_laboratorio() {
        String referencia = laboratorio.solicitarAnalitica(VisitaId.nuevo());

        assertThat(referencia).matches("LAB-\\d+");
    }

    @Test
    void las_referencias_van_creciendo() {
        int primera = numeroDe(laboratorio.solicitarAnalitica(VisitaId.nuevo()));
        int segunda = numeroDe(laboratorio.solicitarAnalitica(VisitaId.nuevo()));

        assertThat(primera).isPositive();
        assertThat(segunda).isGreaterThan(primera);
    }

    private int numeroDe(String referencia) {
        return Integer.parseInt(referencia.replaceAll("\\D", ""));
    }
}
```

`src/test/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/persistencia/MascotaRepositorioEnMemoriaTest.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.dominio.modelo.Especie;
import dev.javacadabra.clinica.dominio.modelo.Mascota;
import dev.javacadabra.clinica.dominio.modelo.MascotaId;
import dev.javacadabra.clinica.dominio.modelo.Propietario;

class MascotaRepositorioEnMemoriaTest {

    private final MascotaRepositorioEnMemoria mascotas = new MascotaRepositorioEnMemoria();

    private final Mascota luna = Mascota.builder()
            .nombre("Luna")
            .especie(Especie.GATO)
            .fechaNacimiento(LocalDate.of(2024, 5, 10))
            .propietario(new Propietario("Ana", "600000000", "ana@example.com"))
            .build();

    @BeforeEach
    void guardarALuna() {
        mascotas.guardar(luna);
    }

    @Test
    void encuentra_la_mascota_guardada() {
        assertThat(mascotas.buscarPorId(luna.getId())).contains(luna);
    }

    @Test
    void no_encuentra_un_identificador_desconocido() {
        assertThat(mascotas.buscarPorId(MascotaId.nuevo())).isEmpty();
    }
}
```

`src/test/java/dev/javacadabra/clinica/aplicacion/mapper/VisitaMapperTest.java`:

```java
package dev.javacadabra.clinica.aplicacion.mapper;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDateTime;

import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.aplicacion.dto.VisitaDTO;
import dev.javacadabra.clinica.dominio.modelo.MascotaId;
import dev.javacadabra.clinica.dominio.modelo.Visita;

class VisitaMapperTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);

    private final VisitaMapper mapper = new VisitaMapper();

    @Test
    void copia_la_fecha_y_la_hora() {
        Visita visita = Visita.programar(MascotaId.nuevo(), "Dra. Ruiz",
                LocalDateTime.of(2027, 1, 16, 10, 30), "Vacuna", AHORA);

        VisitaDTO dto = mapper.aDTO(visita);

        assertThat(dto.fechaHora()).isEqualTo("2027-01-16T10:30");
    }
}
```

`src/test/java/dev/javacadabra/clinica/RelojTest.java`:

```java
package dev.javacadabra.clinica;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.within;

import java.time.Clock;
import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;

import org.junit.jupiter.api.Test;

class RelojTest {

    @Test
    void el_reloj_da_la_hora_del_equipo() {
        Clock reloj = new ClinicaApplication().reloj();

        assertThat(LocalDateTime.now(reloj))
                .isCloseTo(LocalDateTime.now(), within(5, ChronoUnit.SECONDS));
    }
}
```

En `encuentra_la_mascota_guardada` también vale `hasValueSatisfying` con una aserción sobre el nombre. `isPresent()` no basta: pasaría con cualquier otra mascota.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿En qué se diferencian <code>matches</code> y <code>containsPattern</code>?</summary>

`matches` pide que todo el texto cumpla la expresión regular; `containsPattern`, que la cumpla alguna parte.

</details>

<details class="aviso pregunta">
<summary>¿Pasa <code>assertThat(5).isBetween(1, 5)</code>?</summary>

Sí: los extremos cuentan. Con `isStrictlyBetween` fallaría.

</details>

<details class="aviso pregunta">
<summary>Un cálculo da 0.30000000000000004 y esperabas 0.3. ¿Cómo lo compruebas?</summary>

Con un margen: `isCloseTo(0.3, within(0.001))`.

</details>

<details class="aviso pregunta">
<summary><code>assertThat(new BigDecimal(&quot;10.00&quot;)).isEqualTo(&quot;10&quot;)</code> falla. ¿Por qué, y qué usas?</summary>

Porque `equals` de `BigDecimal` tiene en cuenta el número de decimales. Con `isEqualByComparingTo("10")` se compara solo la cantidad.

</details>

<details class="aviso pregunta">
<summary>Un test lanza <code>DateTimeParseException</code> en <code>isEqualTo(&quot;16/01/2027&quot;)</code>. ¿Está mal la fecha del código?</summary>

No se sabe: no ha llegado a compararse. El texto tiene que ir en formato ISO, `2027-01-16`.

</details>

<details class="aviso pregunta">
<summary>¿Qué comprueba <code>assertThat(repositorio.buscarPorId(id)).isNotNull()</code>?</summary>

Solo que el método no devuelve `null`. Un `Optional` vacío también lo pasa. Usa `contains(…)` o `isEmpty()`.

</details>

## Para la chuleta

<img src="/img/cursos/assertj/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="454" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `.matches("\\d+")` | Todo cumple el patrón |
| `.isNotBlank()` | No solo espacios |
| `.isPositive()` | Mayor que cero |
| `.isGreaterThan(n)` | Mayor, sin el límite |
| `.isBetween(a, b)` | Entre los dos, incluidos |
| `.isCloseTo(n, within(m))` | Con margen |
| `within(5, SECONDS)` | Margen de tiempo |
| `.isEqualByComparingTo(n)` | BigDecimal, solo la cantidad |
| `.isEqualTo("2027-01-16")` | Fecha como texto |
| `.isBefore(f)` | Anterior a la fecha |
| `.contains(x)` | Valor del Optional |
| `.isEmpty()` | Optional vacío |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Aserciones de los tipos compatibles](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/supported-types/). Solo enumera los tipos y remite al Javadoc.
- Javadoc de 3.27.7, por tipo: [textos](https://docs.assertj.dev/assertj-core/3.27/api/org/assertj/core/api/AbstractCharSequenceAssert.html) · [`double`](https://docs.assertj.dev/assertj-core/3.27/api/org/assertj/core/api/AbstractDoubleAssert.html) · [`BigDecimal`](https://docs.assertj.dev/assertj-core/3.27/api/org/assertj/core/api/AbstractBigDecimalAssert.html) · [`LocalDateTime`](https://docs.assertj.dev/assertj-core/3.27/api/org/assertj/core/api/AbstractLocalDateTimeAssert.html) · [`Optional`](https://docs.assertj.dev/assertj-core/3.27/api/org/assertj/core/api/AbstractOptionalAssert.html) · [márgenes](https://docs.assertj.dev/assertj-core/3.27/api/org/assertj/core/api/Assertions.html).
- Comprobado con AssertJ 3.27.7, JUnit 6.1.3 y Spring Boot 4.2.0 en la clínica: cada aserción de las tablas, los mensajes de los fallos y el recuento de tests.

</details>
