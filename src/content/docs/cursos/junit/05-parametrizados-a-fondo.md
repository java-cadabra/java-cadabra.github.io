---
title: "Parametrizados a fondo"
description: "Casos escritos en Java con un método, textos convertidos a tus propios tipos y clases enteras que se repiten con otros datos."
sidebar: {"order": 5, "label": "05 · Parametrizados a fondo", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Preparar los casos en un método, cuando no caben en una tabla.
- Ponerle nombre a cada caso.
- Convertir un texto a tus propios tipos.
- Repetir una clase de test entera con otros datos.
- Elegir la fuente que conviene.

</div>

## Casos escritos en Java: `@MethodSource`

En una anotación solo caben textos, números y poco más. Si el caso necesita un objeto, como una mascota a medio construir, lo prepara un **método factoría**: un método de la clase de test que devuelve los casos.

```java
@ParameterizedTest
@MethodSource("nombres_en_blanco")
void el_nombre_es_obligatorio(String nombre) {
    // …
}

static Stream<String> nombres_en_blanco() {
    return Stream.of("", " ", "\t");
}
```

El método puede devolver un `Stream`, una lista o un array. Si se llama igual que el test, puedes escribir `@MethodSource` sin nada más.

<div class="aviso info">
<p class="aviso-titulo">Qué es un <code>Stream</code></p>

Una serie de elementos que se recorre una vez. Aquí basta con `Stream.of(…)`, que la crea a partir de lo que le pases. Si te resulta más cómodo, también vale `List.of(…)`, con un método que devuelva `List<…>`.

</div>

Con **varios parámetros**, cada caso va en un `arguments(…)`:

```java
@ParameterizedTest
@MethodSource("mascotas_incompletas")
void rechaza_una_mascota_incompleta(Mascota.Builder incompleta, String mensaje) {
    // …
}

static Stream<Arguments> mascotas_incompletas() {
    return Stream.of(
            arguments(completa().nombre(null), "El nombre de la mascota es obligatorio"),
            arguments(completa().especie(null), "La especie es obligatoria"));
}
```

`arguments` es un método estático: `import static org.junit.jupiter.params.provider.Arguments.arguments;`. Aquí, `completa()` devuelve un builder con los datos obligatorios, y cada caso le quita uno. Así se ve de un vistazo qué falta.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>static</code>, el método factoría no vale</p>

Tiene que ser `static`, salvo que la clase use un solo objeto para todos los tests, el `PER_CLASS` del capítulo 03:

```text
Method 'java.util.stream.Stream<java.lang.String> dev.javacadabra.clinica.dominio.modelo.PropietarioTest.nombres_en_blanco()' must be static: local factory methods must be static unless the PER_CLASS @TestInstance lifecycle mode is used; external factory methods must always be static.
```

Si lo que falla es el nombre, dice `Could not find factory method [nombres_en_blanc] in class […]`.

</div>

### Un nombre para cada caso

Un builder no tiene un texto que lo describa, así que en el informe saldría algo como `…Mascota$Builder@25e2ab5a`. Con `argumentSet` en lugar de `arguments`, el primer dato es el **nombre del caso** y no llega al test:

```java
argumentSet("sin nombre", completa().nombre(null), "El nombre de la mascota es obligatorio")
```

Se importa igual: `import static org.junit.jupiter.params.provider.Arguments.argumentSet;`. En el IDE se ve así:

```text
rechaza_una_mascota_incompleta(Builder, String)
├─ [1] sin nombre
├─ [2] con el nombre en blanco
├─ [3] sin especie
└─ [4] sin propietario
```

Si solo quieres nombrar un dato, está `named("Ana", propietario)`, de `org.junit.jupiter.api.Named`.

### Casos en otra clase, en un campo o en un archivo

El método puede estar en otra clase, y así lo comparten varias. Se escribe el nombre completo, una `#` y el método:

```java
@MethodSource("dev.javacadabra.clinica.Datos#nombres")
```

Hay dos fuentes parecidas. `@FieldSource("NOMBRES")` lee los casos de un campo `static`, por ejemplo una lista. `@CsvFileSource(resources = "/letras.csv", numLinesToSkip = 1)` los lee de un archivo de `src/test/resources` y se salta la línea de los títulos; en el archivo, los textos con comas van entre comillas **dobles**, no simples.

## Del texto a tus tipos

En el capítulo 04 viste que JUnit convierte los textos de una tabla en números, enums y fechas. También en `Duration` (`PT1H30M`, una hora y media), `UUID`, `BigDecimal` y otros tipos de Java.

Las fechas van en el formato estándar, salvo que indiques otro con `@JavaTimeConversionPattern`. Así las escribes como se leen aquí:

```java
@ParameterizedTest
@CsvSource("Luna, 15/1/2027 9:30")
void programa(String mascota, @JavaTimeConversionPattern("d/M/yyyy H:mm") LocalDateTime fechaHora) {
```

Con tus propios tipos hay dos caminos.

**No hacer nada.** Si tu clase tiene un método `static` o un constructor que recibe solo un texto y crea el objeto, JUnit lo usa. No puede ser privado, y si hay de los dos, gana el método:

```java
record Telefono(String numero) { }

@ParameterizedTest
@ValueSource(strings = "600000000")
void acepta_un_movil(Telefono telefono) {
```

Si no encuentra cómo, lo dice: `No built-in converter for source type java.lang.String and target type …Propietario`.

**Escribir un conversor.** Es una clase que recibe el texto y devuelve tu tipo. Extiende `TypedArgumentConverter`, y en `super` dices de qué tipo a qué tipo va:

```java
static class AMascotaId extends TypedArgumentConverter<String, MascotaId> {

    AMascotaId() {
        super(String.class, MascotaId.class);
    }

    @Override
    protected MascotaId convert(String texto) {
        return texto == null ? null : new MascotaId(UUID.fromString(texto));
    }
}
```

Se usa delante del parámetro, con `@ConvertWith`:

```java
void encuentra_la_mascota(@ConvertWith(AMascotaId.class) MascotaId id) {
```

Un conversor merece la pena cuando hace la tabla **más fácil de leer**. En `2027-01-15T09:59` hay que recordar qué hora es «ahora»; «hoy 09:59» se entiende solo.

<div class="aviso ojo">
<p class="aviso-titulo">El conversor también recibe los nulos</p>

Si un dato es `null`, llega a `convert`. Sin comprobarlo, `AMascotaId` falla con un mensaje que no habla de tu test:

```text
Error converting parameter at index 0: Cannot invoke "String.length()" because "name" is null
```

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un conversor que no entiende el texto debe fallar</p>

Si ante «manana», sin la eñe, tu conversor devuelve hoy, el test prueba otra cosa y quizá en verde. Ante un texto que no entienda, lanza una excepción que lo cite. El conversor es código de test, pero también puede tener errores.

</div>

## Repetir la clase entera

A veces no es un test lo que quieres repetir, sino **todos los de una clase**. El laboratorio simulado falla una de cada tantas peticiones, y tiene que cumplir lo mismo si falla una de cada dos o una de cada cinco. `@ParameterizedClass` va en la clase y admite las mismas fuentes. Con `@MethodSource`, aquí el nombre del método es obligatorio.

```java
@ParameterizedClass
@CsvSource({"Ana, 3", "Luis, 4"})
class NombresTest {

    @Parameter(0)
    String nombre;

    @Parameter(1)
    int letras;

    @Test
    void cuenta_las_letras() {
        assertEquals(letras, nombre.length());
    }

    @Test
    void no_esta_vacio() {
        assertFalse(nombre.isEmpty());
    }
}
```

Los datos llegan a los campos con `@Parameter` y el número de columna, desde 0. Si solo hay uno, el número sobra. Los tests son `@Test` normales, y se ejecutan todos con cada dato:

```text
NombresTest
├─ [1] nombre = "Ana", letras = "3"
│  ├─ cuenta_las_letras()
│  └─ no_esta_vacio()
└─ [2] nombre = "Luis", letras = "4"
   ├─ cuenta_las_letras()
   └─ no_esta_vacio()
```

Los campos ya tienen su valor cuando se ejecuta `@BeforeEach`, así que puedes usarlos en la preparación. `@BeforeAll` se ejecuta una sola vez, no una por dato.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>@Parameter</code>, el campo se queda a cero</p>

Si no lo pones en ningún campo, o falta el de la última columna, JUnit no avisa: un `int` vale 0 en todas las repeticiones. Solo falla si queda un hueco, como el `1` sin el `0`. Y si olvidas `@ParameterizedClass`, la clase se ejecuta una sola vez, también con 0. En los dos casos el test puede quedar en verde. Mira en el IDE que salga una rama por dato, con su valor.

</div>

<div class="aviso info">
<p class="aviso-titulo">Con un <code>record</code>, sin campos ni <code>@Parameter</code></p>

También puedes recibir los datos en el constructor, y un `record` ya lo trae hecho: `record NombresTest(String nombre, int letras) { … }`.

</div>

<div class="aviso info">
<p class="aviso-titulo">Todavía es experimental</p>

En JUnit 6.1.3, la guía marca las clases parametrizadas como *experimentales*: funcionan, pero podrían cambiar en otra versión. Los tests parametrizados no lo son.

</div>

## Qué fuente elegir

Es un consejo de este tutorial, no de la guía:

| Los casos son… | Fuente |
|---|---|
| Una lista de valores | `@ValueSource` |
| Las constantes de un enum | `@EnumSource` |
| Entrada y resultado, en texto | `@CsvSource` |
| Muchas filas, o las mantiene otra persona | `@CsvFileSource` |
| Objetos, o hay que calcularlos | `@MethodSource` |

Empieza por la más sencilla que sirva: con `@CsvSource` los datos se leen junto al test, y con `@MethodSource` hay que ir a buscarlos.

## Práctica

Tres mejoras, sobre lo que hiciste en el capítulo 04.

**Mascotas incompletas**, en `MascotaTest`:

- [ ] Escribe el método `completa()`, que devuelve un `Mascota.Builder` con nombre, especie y propietario.
- [ ] Añade `rechaza_una_mascota_incompleta(Mascota.Builder incompleta, String mensaje)`: al llamar a `build()` se lanza `IllegalArgumentException` con ese mensaje.
- [ ] Prepara sus casos en `mascotas_incompletas`, cada uno con su nombre: sin nombre, con el nombre en blanco, sin especie y sin propietario. Los mensajes están en el constructor de `Mascota`.

**Una tabla que se lee sola**, en `ProgramarVisitaTest`:

- [ ] Escribe el conversor `Cuando`, de `String` a `LocalDateTime`, como clase `static` dentro del test. Entiende «hoy 09:59» y «mañana 10:00», contando desde el día de `AHORA`, que puedes sacar a una constante `HOY`; devuelve `null` si recibe `null`, y lanza una excepción con cualquier otro día.
- [ ] Úsalo en `explica_por_que_no_se_programa` y cambia las fechas de la tabla y su título, que ahora es «CUÁNDO». Siguen siendo los mismos cinco casos.

**El laboratorio**, en una clase nueva:

- [ ] Lee `LaboratorioSimulado`, en `infraestructura/adaptador/salida/laboratorio`: `fallarCada` dice cada cuántas peticiones falla.
- [ ] Crea `LaboratorioSimuladoTest` en el mismo paquete, dentro de `src/test/java`. Es una clase parametrizada que recibe `fallarCada` con los valores 2, 3 y 5.
- [ ] En un `@BeforeEach`, crea el laboratorio y haz las peticiones que responden bien: una menos que `fallarCada`. Cada petición necesita un `VisitaId`; vale uno nuevo.
- [ ] Test `falla_cuando_toca`: la siguiente petición lanza `LaboratorioNoDisponibleExcepcion`.
- [ ] Test `despues_vuelve_a_responder`: tras ese fallo, la siguiente devuelve `LAB-` y su número. Con `fallarCada` 3, es `LAB-4`.

Para terminar:

- [ ] Ejecuta `./mvnw test`: 48 en verde.
- [ ] Lanza `LaboratorioSimuladoTest` desde el IDE: tienen que salir tres ramas con dos tests cada una.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Un test en verde no demuestra que compruebe algo: rompe a propósito lo que mira cada uno (un nombre que sale en mayúsculas, una fecha equivocada…), comprueba que falla y deshaz el cambio. Después, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`MascotaTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.params.provider.Arguments.argumentSet;

import java.time.LocalDate;
import java.util.stream.Stream;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.Arguments;
import org.junit.jupiter.params.provider.EnumSource;
import org.junit.jupiter.params.provider.MethodSource;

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

    @ParameterizedTest
    @MethodSource("mascotas_incompletas")
    void rechaza_una_mascota_incompleta(Mascota.Builder incompleta, String mensaje) {
        IllegalArgumentException excepcion = assertThrows(IllegalArgumentException.class, incompleta::build);

        assertEquals(mensaje, excepcion.getMessage());
    }

    static Stream<Arguments> mascotas_incompletas() {
        return Stream.of(
                argumentSet("sin nombre", completa().nombre(null), "El nombre de la mascota es obligatorio"),
                argumentSet("con el nombre en blanco", completa().nombre(" "), "El nombre de la mascota es obligatorio"),
                argumentSet("sin especie", completa().especie(null), "La especie es obligatoria"),
                argumentSet("sin propietario", completa().propietario(null), "El propietario es obligatorio"));
    }

    private static Mascota.Builder completa() {
        return Mascota.builder().nombre("Luna").especie(Especie.GATO).propietario(ANA);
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

`ProgramarVisitaTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.converter.ConvertWith;
import org.junit.jupiter.params.converter.TypedArgumentConverter;
import org.junit.jupiter.params.provider.CsvSource;

class ProgramarVisitaTest {

    private static final LocalDate HOY = LocalDate.of(2027, 1, 15);
    private static final LocalDateTime AHORA = HOY.atTime(10, 0);

    @ParameterizedTest
    @CsvSource(useHeadersInDisplayName = true, textBlock = """
            VETERINARIO, CUÁNDO,       MENSAJE
            ,            mañana 10:00, El veterinario es obligatorio
            '',          mañana 10:00, El veterinario es obligatorio
            Dra. Ruiz,   ,             La fecha y la hora son obligatorias
            Dra. Ruiz,   hoy 09:59,    No se puede programar una visita en el pasado
            Dra. Ruiz,   hoy 10:00,    No se puede programar una visita en el pasado
            """)
    void explica_por_que_no_se_programa(String veterinario, @ConvertWith(Cuando.class) LocalDateTime fechaHora,
                                        String mensaje) {
        RuntimeException excepcion = assertThrows(RuntimeException.class,
                () -> Visita.programar(MascotaId.nuevo(), veterinario, fechaHora, "Vacuna", AHORA));

        assertEquals(mensaje, excepcion.getMessage());
    }

    static class Cuando extends TypedArgumentConverter<String, LocalDateTime> {

        Cuando() {
            super(String.class, LocalDateTime.class);
        }

        @Override
        protected LocalDateTime convert(String texto) {
            if (texto == null) {
                return null;
            }
            String[] partes = texto.split(" ");
            LocalDate dia = switch (partes[0]) {
                case "hoy" -> HOY;
                case "mañana" -> HOY.plusDays(1);
                default -> throw new IllegalArgumentException("Día desconocido: " + partes[0]);
            };
            return dia.atTime(LocalTime.parse(partes[1]));
        }
    }
}
```

Y `LaboratorioSimuladoTest.java`, en `src/test/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/laboratorio/`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.laboratorio;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.Parameter;
import org.junit.jupiter.params.ParameterizedClass;
import org.junit.jupiter.params.provider.ValueSource;

import dev.javacadabra.clinica.aplicacion.puerto.salida.LaboratorioNoDisponibleExcepcion;
import dev.javacadabra.clinica.dominio.modelo.VisitaId;

@ParameterizedClass
@ValueSource(ints = {2, 3, 5})
class LaboratorioSimuladoTest {

    private static final VisitaId VISITA = VisitaId.nuevo();

    @Parameter
    int fallarCada;

    private LaboratorioSimulado laboratorio;

    @BeforeEach
    void dejarlo_a_punto_de_fallar() {
        laboratorio = new LaboratorioSimulado(fallarCada);
        for (int i = 1; i < fallarCada; i++) {
            laboratorio.solicitarAnalitica(VISITA);
        }
    }

    @Test
    void falla_cuando_toca() {
        assertThrows(LaboratorioNoDisponibleExcepcion.class, () -> laboratorio.solicitarAnalitica(VISITA));
    }

    @Test
    void despues_vuelve_a_responder() {
        assertThrows(LaboratorioNoDisponibleExcepcion.class, () -> laboratorio.solicitarAnalitica(VISITA));

        assertEquals("LAB-" + (fallarCada + 1), laboratorio.solicitarAnalitica(VISITA));
    }
}
```

Con `fallarCada` 2 bastaría para ver un fallo, pero no para distinguir «una de cada dos» de «una de cada tantas como le digas». Por eso hay tres valores.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué los casos de las mascotas incompletas no van en un <code>@CsvSource</code>?</summary>

Porque el caso es un objeto, un builder a medio rellenar. En una tabla solo hay textos, y lo que se quiere probar es qué falta.

</details>

<details class="aviso pregunta">
<summary>¿Qué cambia entre <code>arguments(…)</code> y <code>argumentSet(&quot;sin especie&quot;, …)</code>?</summary>

El segundo le pone nombre al caso. Ese nombre sale en el informe y no se le pasa al test.

</details>

<details class="aviso pregunta">
<summary>Un test con conversor falla con <code>Cannot invoke … because … is null</code>. ¿Dónde miras?</summary>

En el conversor: ha recibido un `null` y no lo ha comprobado.

</details>

<details class="aviso pregunta">
<summary>Tu clase parametrizada tiene un campo <code>int</code> y todos los tests lo ven a 0. ¿Qué falta?</summary>

`@Parameter` en el campo. Si además no salen varias ramas en el IDE, falta `@ParameterizedClass`.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo usas <code>@ParameterizedClass</code> y cuándo <code>@ParameterizedTest</code>?</summary>

La clase, cuando varios tests se repiten con los mismos datos. Si solo se repite uno, basta con parametrizar ese test.

</details>

## Para la chuleta

<img src="/img/cursos/junit/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@MethodSource("m")` | Casos de un método static |
| `arguments(a, b)` | Un caso, varios datos |
| `argumentSet("…", a, b)` | Un caso con nombre |
| `@FieldSource("CAMPO")` | Casos de un campo |
| `@CsvFileSource(…)` | Casos de un archivo |
| `@ConvertWith(C.class)` | Conversor propio |
| `@ParameterizedClass` | Repite toda la clase |
| `@Parameter(0)` | Dato en un campo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Clases y tests parametrizados](https://docs.junit.org/6.1.3/writing-tests/parameterized-classes-and-tests.html)
- Comprobado con JUnit 6.1.3 en la clínica, porque la guía no lo dice: los mensajes de los fallos, que el conversor recibe los nulos, cuándo falla y cuándo no un `@Parameter` olvidado, que sin `@ParameterizedClass` el campo se queda a 0, cómo sale un builder en el nombre del caso, y que los campos ya tienen su valor en `@BeforeEach`.

</details>
