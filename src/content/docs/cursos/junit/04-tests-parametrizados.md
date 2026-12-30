---
title: "Tests parametrizados"
description: "Un solo test que se repite con datos distintos: listas de valores, nulos y vacíos, las constantes de un enum y tablas de casos."
sidebar: {"order": 4, "label": "04 · Tests parametrizados", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Repetir un test con varios datos sin copiarlo.
- Probar de una vez el nulo, el vacío y el texto en blanco.
- Pasar por todas las constantes de un enum.
- Escribir los casos en una tabla, con la entrada y lo que esperas.
- Saber qué caso ha fallado.

</div>

## El mismo test, con otros datos

En el capítulo 02 probaste que un propietario necesita nombre, con un texto en blanco. ¿Y si el nombre es `null`, o está vacío? Son tres tests iguales en los que solo cambia un dato.

Un **test parametrizado** se escribe una vez y se ejecuta una vez por cada dato:

```java
@ParameterizedTest
@ValueSource(strings = {" ", "   ", "\t"})
void el_nombre_es_obligatorio(String nombre) {
    assertThrows(IllegalArgumentException.class, () -> new Propietario(nombre, "600000000", null));
}
```

Cambian tres cosas respecto a un test normal:

1. Lleva `@ParameterizedTest` **en lugar de** `@Test`.
2. Lleva una **fuente de argumentos**, la anotación que dice de dónde salen los datos. Aquí, `@ValueSource`.
3. El método tiene un **parámetro**, que recibe un dato cada vez.

Cada dato es un caso, y cada caso cuenta como un test: el de arriba suma tres. Entre un caso y otro pasa lo mismo que entre dos tests, así que cada uno usa un objeto nuevo de la clase de test y ejecuta antes los `@BeforeEach`.

Las anotaciones están en `junit-jupiter-params`. No tienes que añadirlo: viene con `junit-jupiter` y, por tanto, con las dependencias de test (*starters*) de Spring Boot. Se importan de `org.junit.jupiter.params` y de `org.junit.jupiter.params.provider`.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>@Test</code> y un parámetro, el test falla</p>

Si dejas el `@Test` de antes, solo o junto a `@ParameterizedTest`, JUnit ejecuta el método también como un test normal y no sabe qué pasarle:

```text
No ParameterResolver registered for parameter [java.lang.String nombre] in method [void dev.javacadabra.clinica.dominio.modelo.PropietarioTest.el_nombre_es_obligatorio(java.lang.String)].
```

Se arregla quitando `@Test`. Si lo que falta es la fuente, el mensaje es otro:

```text
Configuration error: You must configure at least one arguments source for this @ParameterizedTest
```

</div>

## Una lista de valores: `@ValueSource`

Es la fuente más sencilla: una lista de valores, uno por caso. El atributo dice de qué tipo son:

| Atributo | Ejemplo |
|---|---|
| `strings` | `@ValueSource(strings = {"a", "b"})` |
| `ints` | `@ValueSource(ints = {0, 1, 60})` |
| `doubles` | `@ValueSource(doubles = {0.5, 1.5})` |
| `booleans` | `@ValueSource(booleans = {true, false})` |

También hay `longs`, `floats`, `shorts`, `bytes`, `chars` y `classes`. Solo sirve para **un** parámetro; para varios está `@CsvSource`, más abajo.

### Los valores del límite

Repetir un test con diez datos parecidos no prueba más que con uno. Elige los que están **a los dos lados de una frontera**, que es donde suelen estar los errores.

Una visita no se puede cancelar cuando ya ha empezado. Si es a las 10:00, ¿se puede cancelar a las 10:00 en punto? Confundir «antes» con «antes o a la vez» solo se nota con ese dato. Por eso merece la pena probar los 0 minutos, y no solo los 60.

## Nulos y vacíos

`null` no cabe en `@ValueSource`: Java no lo admite en una anotación. Para eso hay fuentes propias, que se suman a las demás:

| Fuente | Casos que añade |
|---|---|
| `@NullSource` | `null` |
| `@EmptySource` | uno vacío |
| `@NullAndEmptySource` | los dos |

```java
@ParameterizedTest
@NullAndEmptySource
@ValueSource(strings = {" ", "\t"})
void el_nombre_es_obligatorio(String nombre) {
```

Son cuatro casos: `null`, `""`, `" "` y un tabulador. «Vacío» vale para textos, y también para listas, conjuntos, mapas y arrays.

<div class="aviso ojo">
<p class="aviso-titulo"><code>null</code> no cabe en un <code>int</code></p>

Un parámetro de tipo primitivo no puede ser `null`. Si el dato puede faltar, declara el parámetro como `Integer`:

```text
Error converting parameter at index 0: Cannot convert null to primitive value of type int
```

</div>

## Las constantes de un enum: `@EnumSource`

`@EnumSource` pasa por todas las constantes. Sabe cuáles son por el tipo del parámetro:

```java
@ParameterizedTest
@EnumSource
void admite_cualquier_especie(Especie especie) {
```

Con las cinco especies de la clínica son cinco casos. Lo mejor viene después: si mañana alguien añade `HURON` a `Especie`, el test lo prueba **sin que lo toques**.

Para quedarte con algunas, usa `names`. Si añades `mode = Mode.EXCLUDE`, esas mismas se quitan:

```java
@EnumSource(names = {"PERRO", "GATO"})                 // solo esas dos
@EnumSource(mode = Mode.EXCLUDE, names = "REPTIL")     // todas menos esa
```

`Mode` se importa con `import org.junit.jupiter.params.provider.EnumSource.Mode;`. Con `from` y `to` se indica un tramo: `@EnumSource(from = "GATO", to = "CONEJO")` incluye las dos y las que haya entre medias.

<div class="aviso info">
<p class="aviso-titulo">¿Y si escribes mal un nombre?</p>

Los nombres van como texto y el compilador no los revisa, pero JUnit sí: el test falla y dice cuáles valen.

```text
Invalid enum constant name(s) in @org.junit.jupiter.params.provider.EnumSource(mode=INCLUDE, from="", to="", names={"GATO", "PERO"}, …). Valid names include: [AVE, GATO, REPTIL, CONEJO, PERRO]
```

</div>

## Varios datos por caso: `@CsvSource`

Muchas veces cada caso necesita una entrada **y lo que esperas de ella**. `@CsvSource` recibe una línea por caso, con los datos separados por comas:

```java
@ParameterizedTest
@CsvSource({
    "Ana,  3",
    "Luis, 4"
})
void cuenta_las_letras(String nombre, int letras) {
    assertEquals(letras, nombre.length());
}
```

El primer dato va al primer parámetro, el segundo al segundo, y así. Los espacios de alrededor se quitan, por lo que puedes alinear las columnas.

<div class="aviso info">
<p class="aviso-titulo">Qué es CSV</p>

*Comma-separated values*, valores separados por comas: un formato de texto que las hojas de cálculo saben exportar. Cada línea es una fila y cada coma, un cambio de columna. Si tus datos van separados por otro carácter, como `;`, dilo con `delimiter = ';'`.

</div>

### Del texto al tipo

Todo lo que escribes ahí es texto, y JUnit lo convierte al tipo del parámetro: números, `boolean`, constantes de un enum, y también fechas si van en el formato estándar, como `2027-01-16T10:00` para un `LocalDateTime`. Si no puede, el caso falla antes de empezar:

```text
Error converting parameter at index 1: Failed to convert String "x" to type int
```

El índice cuenta desde 0: el 1 es el segundo parámetro. En el capítulo 05 verás cómo convertir a tus propias clases.

### Nulos, vacíos y comas

Tres casos se escriben de una forma especial:

| Quieres pasar… | Se escribe | Ejemplo |
|---|---|---|
| `null` | nada | `"Ana, "` |
| Un texto vacío | `''` | `"Ana, ''"` |
| Un texto con comas | entre comillas simples | `"'Ruiz, Ana', 3"` |

Si lo que falta es el primer dato, la línea empieza por la coma: `", 3"`.

<div class="aviso ojo">
<p class="aviso-titulo">Escribir <code>null</code> pasa el texto «null»</p>

`"Ana, null"` no pasa un nulo, sino una palabra de cuatro letras. El test puede quedar en verde sin probar lo que crees. Deja la columna sin nada, o di qué texto significa nulo: `@CsvSource(value = "Ana, null", nullValues = "null")`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Lo que sobra en una línea se ignora</p>

Si una línea trae más datos que parámetros tiene el método, JUnit descarta los últimos **sin avisar**. Pasa al olvidar las comillas en un texto con comas: a un único parámetro, `"Hola, Ana"` le llega como `Hola`. Para que falle, usa `@ParameterizedTest(argumentCountValidation = ArgumentCountValidationMode.STRICT)`, que se importa de `org.junit.jupiter.params`.

</div>

### Los casos, en una tabla

Con más de dos columnas se lee mejor un **bloque de texto** de Java, el que va entre `"""`:

```java
@ParameterizedTest
@CsvSource(useHeadersInDisplayName = true, textBlock = """
        NOMBRE, LETRAS
        Ana,    3
        # con tilde
        Inés,   4
        """)
void cuenta_las_letras(String nombre, int letras) {
```

- Cada línea es un caso y ya no lleva comillas dobles.
- Con `useHeadersInDisplayName = true`, la primera línea son los títulos de las columnas, que salen en el nombre de cada caso. No es un caso.
- Una línea que empieza por `#` es un comentario.

## Saber qué caso ha fallado

En el IDE, cada caso sale debajo de su test, con sus datos:

```text
el_nombre_es_obligatorio(String)
├─ [1] nombre = null
├─ [2] nombre = ""
├─ [3] nombre = " "
└─ [4] nombre = "\t"
```

Maven solo da el número. Si `Propietario` solo comprobara el `null`, fallarían los otros tres casos y verías tres líneas idénticas:

```text
[ERROR]   PropietarioTest.el_nombre_es_obligatorio:30 Expected java.lang.IllegalArgumentException to be thrown, but nothing was thrown.
[ERROR]   PropietarioTest.el_nombre_es_obligatorio:30 Expected java.lang.IllegalArgumentException to be thrown, but nothing was thrown.
[ERROR]   PropietarioTest.el_nombre_es_obligatorio:30 Expected java.lang.IllegalArgumentException to be thrown, but nothing was thrown.
```

El caso está más arriba, entre corchetes, y **cuenta desde 1**:

```text
[ERROR] dev.javacadabra.clinica.dominio.modelo.PropietarioTest.el_nombre_es_obligatorio(String)[2] -- Time elapsed: 0.006 s <<< FAILURE!
```

El `[2]` es el texto vacío: `null` ha pasado bien. Los casos siguen el orden en que escribes las fuentes.

Para cambiar el nombre de los casos está el atributo `name`, donde `{0}` es el primer dato, `{1}` el segundo e `{index}` el número:

```java
@ParameterizedTest(name = "{0} tiene {1} letras")
```

```text
├─ "Ana" tiene "3" letras
└─ "Luis" tiene "4" letras
```

Las comillas las pone JUnit: enseña cada dato como lo escribiste en la fuente, y en `@CsvSource` todo es texto, también los números.

## Cuándo conviene

Es un consejo de este tutorial, no de la guía:

- **Sí**, cuando el test hace exactamente lo mismo y solo cambian los datos.
- **No**, si necesitas un `if` dentro del test para tratar un caso distinto: son dos tests con dos nombres.
- Un test normal se lee mejor si solo hay un caso. No lo parametrices por si acaso.

## Práctica

Vas a completar reglas que hasta ahora se probaban con un solo dato, o con ninguno. Continúa con lo que hiciste en el capítulo 03. Todas las clases están en `dominio/modelo`.

- [ ] En `PropietarioTest`, convierte `el_nombre_es_obligatorio` en un test parametrizado con cuatro casos: `null`, vacío, un espacio y un tabulador (`"\t"`). Sigue comprobando el mensaje.
- [ ] En `MascotaTest`, añade `admite_cualquier_especie`: crea una mascota de **cada** especie y comprueba que la guarda. El método `mascota(…)` de la clase siempre crea gatos; usa el builder.
- [ ] En `CancelacionTest`, añade `no_se_cancela_una_visita_empezada`, con un parámetro `int minutos`. Intenta cancelar la visita 0, 1 y 60 minutos después de su hora, y comprueba la excepción y su mensaje, que está en `Visita.cancelar`.
- [ ] Crea `ProgramarVisitaTest` con el test `explica_por_que_no_se_programa(String veterinario, LocalDateTime fechaHora, String mensaje)`. Saca los casos de una tabla con títulos. Con `AHORA` a las 10:00 del 15 de enero de 2027, son cinco:

  | Veterinario | Fecha y hora | Qué dice |
  |---|---|---|
  | `null` | mañana a las 10:00 | falta el veterinario |
  | vacío | mañana a las 10:00 | falta el veterinario |
  | Dra. Ruiz | `null` | falta la fecha |
  | Dra. Ruiz | hoy a las 09:59 | ya ha pasado |
  | Dra. Ruiz | hoy a las 10:00 | ya ha pasado |

  Los mensajes exactos están en `Visita.programar`, que lanza dos excepciones distintas. Las dos son `RuntimeException`: espera esa y comprueba el mensaje.
- [ ] Ejecuta `./mvnw test`: 38 en verde.
- [ ] Lanza `ProgramarVisitaTest` desde el IDE y mira cómo salen los títulos de la tabla.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Un test en verde no demuestra que compruebe algo: rompe a propósito lo que mira cada uno (un nombre que sale en mayúsculas, una fecha equivocada…), comprueba que falla y deshaz el cambio. Después, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`PropietarioTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.junit.jupiter.api.Assertions.assertAll;
import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertThrowsExactly;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullAndEmptySource;
import org.junit.jupiter.params.provider.ValueSource;

class PropietarioTest {

    @Test
    void guarda_todos_los_datos() {
        Propietario ana = new Propietario("Ana", "600000000", "ana@example.com");

        assertAll("propietario",
                () -> assertEquals("Ana", ana.nombre()),
                () -> assertEquals("600000000", ana.telefono()),
                () -> assertEquals("ana@example.com", ana.email()));
    }

    @ParameterizedTest
    @NullAndEmptySource
    @ValueSource(strings = {" ", "\t"})
    void el_nombre_es_obligatorio(String nombre) {
        IllegalArgumentException excepcion = assertThrows(IllegalArgumentException.class,
                () -> new Propietario(nombre, "600000000", null));

        assertEquals("El nombre del propietario es obligatorio", excepcion.getMessage());
    }

    @Test
    void el_telefono_es_obligatorio() {
        assertThrowsExactly(IllegalArgumentException.class, () -> new Propietario("Ana", null, null));
    }

    @Test
    void el_email_es_opcional() {
        assertDoesNotThrow(() -> new Propietario("Ana", "600000000", null));
    }
}
```

`MascotaTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

import java.time.LocalDate;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;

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

    @ParameterizedTest
    @EnumSource
    void admite_cualquier_especie(Especie especie) {
        Mascota mascota = Mascota.builder().nombre("Luna").especie(especie).propietario(ANA).build();

        assertEquals(especie, mascota.getEspecie());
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

`CancelacionTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.time.LocalDateTime;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import dev.javacadabra.clinica.dominio.excepcion.VisitaNoPermitidaExcepcion;

class CancelacionTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);

    @Test
    void no_se_cancela_dos_veces() {
        Visita visita = Visita.programar(MascotaId.nuevo(), "Dra. Ruiz", AHORA.plusDays(1), "Vacuna", AHORA);
        visita.cancelar(AHORA);

        VisitaNoPermitidaExcepcion excepcion = assertThrows(VisitaNoPermitidaExcepcion.class,
                () -> visita.cancelar(AHORA));

        assertEquals("La visita ya está cancelada", excepcion.getMessage());
    }

    @ParameterizedTest
    @ValueSource(ints = {0, 1, 60})
    void no_se_cancela_una_visita_empezada(int minutos) {
        LocalDateTime inicio = AHORA.plusDays(1);
        Visita visita = Visita.programar(MascotaId.nuevo(), "Dra. Ruiz", inicio, "Vacuna", AHORA);

        VisitaNoPermitidaExcepcion excepcion = assertThrows(VisitaNoPermitidaExcepcion.class,
                () -> visita.cancelar(inicio.plusMinutes(minutos)));

        assertEquals("No se puede cancelar una visita que ya ha empezado", excepcion.getMessage());
    }
}
```

Y `ProgramarVisitaTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.time.LocalDateTime;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

class ProgramarVisitaTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);

    @ParameterizedTest
    @CsvSource(useHeadersInDisplayName = true, textBlock = """
            VETERINARIO, FECHA Y HORA,     MENSAJE
            ,            2027-01-16T10:00, El veterinario es obligatorio
            '',          2027-01-16T10:00, El veterinario es obligatorio
            Dra. Ruiz,   ,                 La fecha y la hora son obligatorias
            Dra. Ruiz,   2027-01-15T09:59, No se puede programar una visita en el pasado
            # justo ahora tampoco vale
            Dra. Ruiz,   2027-01-15T10:00, No se puede programar una visita en el pasado
            """)
    void explica_por_que_no_se_programa(String veterinario, LocalDateTime fechaHora, String mensaje) {
        RuntimeException excepcion = assertThrows(RuntimeException.class,
                () -> Visita.programar(MascotaId.nuevo(), veterinario, fechaHora, "Vacuna", AHORA));

        assertEquals(mensaje, excepcion.getMessage());
    }
}
```

El primer caso empieza por una coma: es la columna del veterinario, sin nada, y llega como `null`. En el segundo, `''` es un texto vacío.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Un test parametrizado tiene <code>@NullAndEmptySource</code> y <code>@ValueSource(strings = {&quot; &quot;, &quot;\t&quot;})</code>. ¿Cuántos tests cuenta Maven?</summary>

Cuatro: el nulo, el vacío y los dos de la lista. Las fuentes se suman.

</details>

<details class="aviso pregunta">
<summary>Conviertes un <code>@Test</code> en parametrizado y falla con <code>No ParameterResolver registered</code>. ¿Qué miras?</summary>

Que no se haya quedado el `@Test`. Con él, JUnit ejecuta el método también como un test normal, y nadie le da el parámetro.

</details>

<details class="aviso pregunta">
<summary>¿Qué ganas con <code>@EnumSource</code> sin <code>names</code>, en lugar de escribir las constantes una a una?</summary>

Que las constantes nuevas se prueban solas. `names` es para cuando el test solo vale para algunas.

</details>

<details class="aviso pregunta">
<summary>En una línea de <code>@CsvSource</code>, ¿qué diferencia hay entre no poner nada y poner <code>&#x27;&#x27;</code>?</summary>

Sin nada llega `null`; con `''`, un texto vacío. Y si escribes `null`, llega el texto «null».

</details>

<details class="aviso pregunta">
<summary>Maven dice que ha fallado <code>explica_por_que_no_se_programa(…)[3]</code>. ¿Qué línea de la tabla es?</summary>

La tercera sin contar los títulos ni los comentarios. Los casos se numeran desde 1.

</details>

<details class="aviso pregunta">
<summary>Una visita no se puede cancelar una vez empezada. Si solo pudieras probar un dato, ¿cuál sería?</summary>

La hora exacta de la visita. Es la frontera: distingue «antes» de «antes o a la vez».

</details>

## Para la chuleta

<img src="/img/cursos/junit/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@ParameterizedTest` | En lugar de @Test |
| `@ValueSource(ints = …)` | Un valor por caso |
| `@NullAndEmptySource` | Añade nulo y vacío |
| `@EnumSource` | Todas las constantes |
| `@EnumSource(names = …)` | Solo esas constantes |
| `@CsvSource("a, 1")` | Varios datos por caso |
| `textBlock = """…"""` | Casos en una tabla |
| `name = "{0} y {1}"` | Nombre de cada caso |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Clases y tests parametrizados](https://docs.junit.org/6.1.3/writing-tests/parameterized-classes-and-tests.html)
- Comprobado con JUnit 6.1.3 en la clínica, porque la guía no lo dice: los mensajes de los fallos, que `@Test` junto a `@ParameterizedTest` ejecuta el método dos veces, que `null` sin `nullValues` llega como texto, que cada caso usa un objeto nuevo, el orden de los casos, qué enseña Maven de cada uno y que `junit-jupiter-params` llega con `junit-jupiter`.

</details>
