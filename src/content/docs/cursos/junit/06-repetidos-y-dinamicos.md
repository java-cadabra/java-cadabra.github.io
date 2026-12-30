---
title: "Repetidos y dinámicos"
description: "Repetir un test para cazar un fallo que solo sale a veces, y crear los tests mientras se ejecutan, agrupados en ramas."
sidebar: {"order": 6, "label": "06 · Repetidos y dinámicos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Repetir un test para cazar un fallo que solo sale a veces.
- Parar las repeticiones en cuanto falla una.
- Crear los tests mientras se ejecutan y agruparlos en ramas.
- Por qué los tests dinámicos comparten los datos entre ellos.
- Cuándo basta con un test parametrizado.

</div>

## Repetir un test: `@RepeatedTest`

Hay fallos que no salen siempre. El caso típico es el de dos peticiones a la vez: casi siempre va bien, y de vez en cuando se pisan. Un test que unas veces pasa y otras no, con el mismo código, se llama ***flaky*** (inestable). Ejecutarlo una vez dice poco; ejecutarlo 20 dice bastante más.

`@RepeatedTest` va en lugar de `@Test`, con el número de repeticiones:

```java
@RepeatedTest(20)
void no_repite_numeros() {
    // …
}
```

Cada repetición es un test completo: tiene su `@BeforeEach`, su `@AfterEach` y su resultado. Esto es lo que se ve cuando el fallo sale solo a veces:

```text
no_repite_numeros()
├─ repetition 1 of 20 ✔
├─ repetition 2 of 20 ✔
├─ repetition 3 of 20 ✔
├─ repetition 4 of 20 ✔
├─ repetition 5 of 20 ✘ expected: <10> but was: <9>
├─ repetition 6 of 20 ✔
└─ …
```

Con un `@Test` normal, esa ejecución habría salido en verde: la primera pasó.

<div class="aviso ojo">
<p class="aviso-titulo">Veinte veces en verde no demuestran que no falle</p>

Repetir hace más probable encontrar el fallo, pero no lo garantiza. Tampoco es un arreglo: si un test falla a veces, hay un error en el código o en el test, y repetirlo hasta que pase solo lo esconde.

</div>

### Parar al primer fallo

Para saber que un test es inestable basta con que falle una vez. Con `failureThreshold`, el **umbral de fallos**, las repeticiones que quedan se omiten cuando se llega a ese número:

```java
@RepeatedTest(value = 20, failureThreshold = 1)
```

```text
├─ repetition 1 of 20 ✔
├─ repetition 2 of 20 ✔
├─ repetition 3 of 20 ✘ expected: <10> but was: <9>
├─ repetition 4 of 20 ↷ Failure threshold [1] exceeded
└─ … y así hasta la 20
```

El umbral tiene que ser mayor que cero y menor que el número de repeticiones. Si no, el test falla con `Configuration error`. Si las repeticiones se ejecutan en paralelo, la guía avisa de que no se garantiza que el umbral se respete.

### Saber por qué repetición va

Si el test recibe un `RepetitionInfo`, JUnit le da los datos de la repetición: `getCurrentRepetition()`, que empieza en 1, y `getTotalRepetitions()`. También puedes cambiar el nombre:

```java
@RepeatedTest(value = 3, name = "intento {currentRepetition} de {totalRepetitions}")
void responde(RepetitionInfo repeticion) {
    // …
}
```

<div class="aviso info">
<p class="aviso-titulo">¿Quieres datos distintos en cada vuelta?</p>

Entonces no es un test repetido, sino uno parametrizado. `@RepeatedTest` es para repetir **lo mismo**.

</div>

## Crear los tests al vuelo: `@TestFactory`

Hasta ahora, los tests estaban escritos en la clase. Un **test dinámico** se crea mientras se ejecuta: un método con `@TestFactory` no comprueba nada, sino que **devuelve tests**. Cada uno es un `dynamicTest` con un nombre y el código que se ejecuta.

```java
@TestFactory
Stream<DynamicTest> los_nombres_tienen_cuatro_letras() {
    return Stream.of("Luna", "Nala", "Toby")
            .map(nombre -> dynamicTest(nombre, () -> assertEquals(4, nombre.length())));
}
```

```text
los_nombres_tienen_cuatro_letras()
├─ Luna
├─ Nala
└─ Toby
```

`dynamicTest` es un método estático: `import static org.junit.jupiter.api.DynamicTest.dynamicTest;`. La factoría puede devolver un `Stream`, una lista o un array de tests, o uno suelto, y no puede ser `private` ni `static`. En esto último es al revés que el método factoría de `@MethodSource`.

<div class="aviso ojo">
<p class="aviso-titulo">Una factoría puede quedar en verde sin probar nada</p>

- Si devuelve cero tests, no falla. Pasa, por ejemplo, si lee los casos de una carpeta y está vacía.
- Si el método está declarado con otro tipo, como `void` o `List<String>`, no se ejecuta, y solo sale un aviso al principio: `@TestFactory method '…' must return a single org.junit.jupiter.api.DynamicNode or a Stream, […]. It will not be executed.`

Mira en el IDE que salgan los tests que esperas.

</div>

### Agruparlos en ramas

`dynamicContainer` junta varios tests bajo un nombre, y dentro puede haber otros contenedores. Un `@ParameterizedTest` da una lista plana; aquí montas el árbol que quieras:

```java
@TestFactory
Stream<DynamicContainer> nombres_por_especie() {
    return Stream.of(
            dynamicContainer("gatos", Stream.of(cuatroLetras("Luna"), cuatroLetras("Nala"))),
            dynamicContainer("perros", Stream.of(cuatroLetras("Toby"))));
}

private DynamicTest cuatroLetras(String nombre) {
    return dynamicTest(nombre, () -> assertEquals(4, nombre.length()));
}
```

```text
nombres_por_especie()
├─ gatos
│  ├─ Luna
│  └─ Nala
└─ perros
   └─ Toby
```

Se importa igual: `import static org.junit.jupiter.api.DynamicContainer.dynamicContainer;`. Las anotaciones y los tipos de este capítulo están también en `org.junit.jupiter.api`.

<div class="aviso info">
<p class="aviso-titulo">Maven no enseña el nombre de los tests dinámicos</p>

Si no cambias su configuración, en la consola y en el informe salen numerados: `cada_hora_esta_como_debe()[1][3]` es el tercer test del primer grupo. Los nombres se ven en el IDE. Para no tener que contar, pon en la aserción un mensaje que diga qué caso es.

</div>

### Comparten los datos

`@BeforeEach` y `@AfterEach` se ejecutan **una vez para toda la factoría**, no para cada test dinámico. Si un test cambia un campo, el siguiente lo encuentra cambiado:

```java
private final List<String> mascotas = new ArrayList<>();

@BeforeEach
void empezar_con_una() {
    mascotas.add("Luna");
}

@TestFactory
Stream<DynamicTest> al_anadir_otra_hay_dos() {
    return Stream.of("Nala", "Toby").map(nombre -> dynamicTest("añade a " + nombre, () -> {
        mascotas.add(nombre);
        assertEquals(2, mascotas.size());
    }));
}
```

```text
al_anadir_otra_hay_dos()
├─ añade a Nala ✔
└─ añade a Toby ✘ expected: <2> but was: <3>
```

<div class="aviso consejo">
<p class="aviso-titulo">Dos formas de evitarlo</p>

Crea los objetos dentro de cada `dynamicTest`, o haz que los tests solo consulten y no cambien nada. Si necesitas un `@BeforeEach` para cada caso, usa un test parametrizado.

</div>

## Cuál elegir

| Quieres… | Usa |
|---|---|
| Lo mismo varias veces | `@RepeatedTest` |
| El mismo test con otros datos | `@ParameterizedTest` |
| La misma clase con otros datos | `@ParameterizedClass` |
| Tests agrupados en ramas | `@TestFactory` |
| Comprobaciones distintas en cada caso | `@TestFactory` |

La tabla es un consejo de este tutorial, no de la guía. En la duda, empieza por el parametrizado: se lee mejor y prepara cada caso por separado.

## Práctica

Dos clases nuevas, y un error que vas a poner tú.

**Peticiones a la vez**, en `LaboratorioConcurrenteTest`, junto a `LaboratorioSimuladoTest`:

- [ ] Crea la clase con `no_repite_numeros`, que se repite 20 veces. Cada repetición usa un `new LaboratorioSimulado(0)`, que nunca falla.
- [ ] Haz diez peticiones a la vez y cuenta cuántos números distintos devuelve:

  ```java
  long distintos = IntStream.range(0, 10)
          .parallel()
          .mapToObj(i -> laboratorio.solicitarAnalitica(VISITA))
          .distinct()
          .count();
  ```

- [ ] Comprueba que son diez, y lánzalo: 20 en verde.

<div class="aviso info">
<p class="aviso-titulo">Qué hace ese código</p>

`IntStream.range(0, 10)` da los números del 0 al 9, `parallel()` los reparte entre varios hilos y `mapToObj` hace una petición con cada uno. `distinct()` quita los repetidos y `count()` cuenta los que quedan. `VISITA` es una constante con un `VisitaId` nuevo, como en `LaboratorioSimuladoTest`.

</div>

**Ahora, rómpelo.** En `LaboratorioSimulado`, `incrementAndGet()` suma uno y devuelve el resultado en un solo paso, sin que otro hilo pueda meterse en medio.

- [ ] Cambia esa línea por estas dos, que hacen lo mismo en dos pasos:

  ```java
  int numero = peticiones.get() + 1;
  peticiones.set(numero);
  ```

- [ ] Lanza el test varias veces, desde el IDE o con la orden de abajo. Lo normal es que unas repeticiones fallen y otras no, y no siempre las mismas.

  ```bash
  ./mvnw test -Dtest=LaboratorioConcurrenteTest
  ```

- [ ] Añade `failureThreshold = 1` y lánzalo otra vez: tras el primer fallo, el resto se omite. Si esa vez no falla ninguna, repite.
- [ ] Deshaz el error. El test puede quedarse con el umbral o sin él, pero con 20 repeticiones:

  ```bash
  git restore src/main/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/laboratorio/LaboratorioSimulado.java
  ```

<div class="aviso consejo">
<p class="aviso-titulo">¿No falla nunca?</p>

Con pocos núcleos cuesta que dos hilos coincidan, y puede no pasar ni con 500 repeticiones. Pon `Thread.yield();` entre las dos líneas: propone al sistema que siga otro hilo justo en el peor momento.

</div>

**La agenda del día**, en `AgendaTest`, junto a `VisitaRepositorioEnMemoriaTest`:

- [ ] Crea la clase con un campo `VisitaRepositorioEnMemoria`, una constante `DIA` con una fecha (`LocalDate.of(2027, 1, 15)`) y la factoría `cada_hora_esta_como_debe`.
- [ ] Guarda en el repositorio las visitas de un día: la Dra. Ruiz, a las 9 y a las 12; el Dr. Vega, a las 11. La hora es `DIA.atTime(9, 0)`, y `ahora` puede ser el principio de ese día, `DIA.atStartOfDay()`. La mascota y el motivo dan igual: `MascotaId.nuevo()` y «Vacuna».
- [ ] Devuelve una rama por veterinario, primero la Dra. Ruiz, con un test por cada hora en punto de 9 a 13. El nombre dice la hora y cómo debe estar: «9:00 ocupada», «10:00 libre».
- [ ] Cada test compara lo esperado con `estaOcupado`, y su mensaje dice el veterinario y la hora. Es la misma comprobación diez veces, pero con una factoría salen agrupadas por veterinario.

Para terminar:

- [ ] Ejecuta `./mvnw test`: 78 en verde.
- [ ] Lanza `AgendaTest` desde el IDE: dos ramas con cinco tests cada una.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Un test en verde no demuestra que compruebe algo: rompe a propósito lo que mira cada uno (un nombre que sale en mayúsculas, una fecha equivocada…), comprueba que falla y deshaz el cambio. Después, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`LaboratorioConcurrenteTest.java`, en `src/test/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/laboratorio/`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.laboratorio;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.util.stream.IntStream;

import org.junit.jupiter.api.RepeatedTest;

import dev.javacadabra.clinica.dominio.modelo.VisitaId;

class LaboratorioConcurrenteTest {

    private static final VisitaId VISITA = VisitaId.nuevo();

    @RepeatedTest(20)
    void no_repite_numeros() {
        LaboratorioSimulado laboratorio = new LaboratorioSimulado(0);

        long distintos = IntStream.range(0, 10)
                .parallel()
                .mapToObj(i -> laboratorio.solicitarAnalitica(VISITA))
                .distinct()
                .count();

        assertEquals(10, distintos);
    }
}
```

`AgendaTest.java`, en `src/test/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/persistencia/`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.DynamicContainer.dynamicContainer;
import static org.junit.jupiter.api.DynamicTest.dynamicTest;

import java.time.LocalDate;
import java.util.List;
import java.util.stream.IntStream;
import java.util.stream.Stream;

import org.junit.jupiter.api.DynamicContainer;
import org.junit.jupiter.api.DynamicTest;
import org.junit.jupiter.api.TestFactory;

import dev.javacadabra.clinica.dominio.modelo.MascotaId;
import dev.javacadabra.clinica.dominio.modelo.Visita;

class AgendaTest {

    private static final LocalDate DIA = LocalDate.of(2027, 1, 15);

    private final VisitaRepositorioEnMemoria visitas = new VisitaRepositorioEnMemoria();

    @TestFactory
    Stream<DynamicContainer> cada_hora_esta_como_debe() {
        return Stream.of(
                agenda("Dra. Ruiz", List.of(9, 12)),
                agenda("Dr. Vega", List.of(11)));
    }

    private DynamicContainer agenda(String veterinario, List<Integer> ocupadas) {
        ocupadas.forEach(hora -> visitas.guardar(Visita.programar(
                MascotaId.nuevo(), veterinario, DIA.atTime(hora, 0), "Vacuna", DIA.atStartOfDay())));

        return dynamicContainer(veterinario, IntStream.rangeClosed(9, 13)
                .mapToObj(hora -> comprobar(veterinario, hora, ocupadas.contains(hora))));
    }

    private DynamicTest comprobar(String veterinario, int hora, boolean ocupada) {
        return dynamicTest(hora + ":00 " + (ocupada ? "ocupada" : "libre"),
                () -> assertEquals(ocupada, visitas.estaOcupado(veterinario, DIA.atTime(hora, 0)),
                        veterinario + " a las " + hora));
    }
}
```

Los tests de la agenda comparten el repositorio, pero solo lo consultan, así que ninguno estropea al siguiente. Las visitas de los dos se guardan al crear las ramas, antes de que se ejecute el primer test.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Un test repetido 20 veces ha salido en verde. ¿Puedes asegurar que no es inestable?</summary>

No. Es menos probable que lo sea, pero el fallo puede salir en la 21.

</details>

<details class="aviso pregunta">
<summary>Un test falla una de cada diez veces y alguien propone repetirlo hasta que pase. ¿Qué le dices?</summary>

Que eso esconde el error. `@RepeatedTest` sirve para lo contrario: hacer que salga, para encontrarlo.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace un método <code>@TestFactory</code>: comprueba o crea?</summary>

Crea. Devuelve los tests, y JUnit los ejecuta después.

</details>

<details class="aviso pregunta">
<summary>Tu clase tiene un <code>@BeforeEach</code> y una factoría que devuelve cinco tests. ¿Cuántas veces se ejecuta?</summary>

Una, para toda la factoría. Los cinco tests comparten lo que prepare.

</details>

<details class="aviso pregunta">
<summary>Una factoría sale en verde, pero en el IDE no tiene ningún test debajo. ¿Qué ha pasado?</summary>

Que ha devuelto cero tests, y eso no es un fallo.

</details>

<details class="aviso pregunta">
<summary>Quieres el mismo test con ocho entradas distintas. ¿Factoría o parametrizado?</summary>

Parametrizado. La factoría compensa cuando necesitas ramas o comprobaciones distintas en cada caso.

</details>

## Para la chuleta

<img src="/img/cursos/junit/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@RepeatedTest(20)` | Repite el mismo test |
| `failureThreshold = 1` | Para al primer fallo |
| `RepetitionInfo` | Por qué repetición va |
| `@TestFactory` | Devuelve tests |
| `dynamicTest("…", () -> …)` | Un test al vuelo |
| `dynamicContainer("…", tests)` | Una rama de tests |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Tests repetidos](https://docs.junit.org/6.1.3/writing-tests/repeated-tests.html)
- [Tests dinámicos](https://docs.junit.org/6.1.3/writing-tests/dynamic-tests.html)
- Comprobado con JUnit 6.1.3 en la clínica, porque la guía no lo dice: que una factoría sin tests queda en verde, los textos de los avisos y de los fallos, que el fallo del laboratorio sale solo a veces, y que Maven (Surefire 3.6.1), sin configurar nada, numera los tests dinámicos en lugar de enseñar su nombre.

</details>
