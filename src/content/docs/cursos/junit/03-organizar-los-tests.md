---
title: "Organizar los tests"
description: "Preparar los datos antes de cada test, por qué cada test estrena objeto, nombres que se leen como frases y grupos con @Nested."
sidebar: {"order": 3, "label": "03 · Organizar los tests", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Escribir la preparación una sola vez, con `@BeforeEach`.
- Por qué un test no estropea a otro, y cuándo sí puede.
- Hacer que el informe se lea como una lista de frases.
- Agrupar los tests por situación con `@Nested`.
- Reconocer los grupos que no se ejecutan.

</div>

## Preparar antes de cada test

Cuando varios tests empiezan igual, la preparación se saca a un método con `@BeforeEach`. JUnit lo ejecuta **antes de cada test** de la clase:

```java
class VisitaRepositorioEnMemoriaTest {

    private VisitaRepositorioEnMemoria visitas;

    @BeforeEach
    void crear_el_repositorio() {
        visitas = new VisitaRepositorioEnMemoria();
    }

    // aquí, los tests, que usan el campo visitas
}
```

Hay cuatro anotaciones como esta:

| Anotación | Cuándo se ejecuta | `static` |
|---|---|---|
| `@BeforeAll` | Una vez, antes de todos | ✅ |
| `@BeforeEach` | Antes de cada test | — |
| `@AfterEach` | Después de cada test | — |
| `@AfterAll` | Una vez, después de todos | ✅ |

Con dos tests, `uno` y `dos`, el orden es este:

```text
@BeforeAll
    @BeforeEach · uno · @AfterEach
    @BeforeEach · dos · @AfterEach
@AfterAll
```

`@AfterEach` se ejecuta **aunque el test falle**, así que es el sitio para cerrar o borrar lo que el test haya abierto. La que más usarás es `@BeforeEach`; `@BeforeAll` conviene cuando preparar algo cuesta mucho, como arrancar una base de datos.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>static</code> en <code>@BeforeAll</code>, no se ejecuta ningún test</p>

Si se te olvida el `static` en `@BeforeAll` o `@AfterAll`, Maven falla y **no se ejecuta ningún test**, tampoco los de otras clases:

```text
[ERROR] @BeforeAll method 'void dev.javacadabra.clinica.CicloTest.antesDeTodos()' must be static unless the test class is annotated with @TestInstance(Lifecycle.PER_CLASS).
```

</div>

## Cada test estrena objeto

JUnit crea **un objeto nuevo de la clase de test para cada método**. Por eso los campos vuelven a empezar y lo que hace un test no llega al siguiente:

```java
class CicloTest {

    int veces = 0;

    @Test
    void uno() {
        veces++;   // vale 1
    }

    @Test
    void dos() {
        veces++;   // también vale 1
    }
}
```

Así los tests se pueden lanzar sueltos y en cualquier orden. JUnit los ejecuta siempre en el mismo, pero **no es el orden en que los escribes**: no cuentes con él. Cuando de verdad haga falta uno concreto, por ejemplo en un test de integración, se puede fijar; se ve en el capítulo 08.

<div class="aviso info">
<p class="aviso-titulo">¿Campo o <code>@BeforeEach</code>?</p>

Como el objeto es nuevo, `private final VisitaRepositorioEnMemoria visitas = new VisitaRepositorioEnMemoria();` hace lo mismo que el `@BeforeEach` de arriba. El campo basta para crear un objeto; el método hace falta cuando la preparación tiene varios pasos, como crear una visita y guardarla.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un campo <code>static</code> lo comparten todos los tests</p>

No se estrena en cada test. Déjalo para constantes, como la fecha fija `AHORA`, y no para objetos que cambian.

</div>

Se puede pedir un solo objeto para toda la clase con `@TestInstance(Lifecycle.PER_CLASS)`. Entonces `@BeforeAll` ya no necesita `static`, pero los campos conservan lo que dejó el test anterior: en el ejemplo, en el segundo test `veces` acabaría valiendo 2. Si no tienes un motivo para cambiarlo, deja el modo predeterminado, un objeto por método.

## Nombres que se leen

En el informe sale el nombre del método. `@DisplayName` pone el texto que quieras, con espacios y tildes:

```java
@DisplayName("El repositorio de visitas")
class VisitaRepositorioEnMemoriaTest {
```

Escribirlo en cada método cansa, y acaba diciendo una cosa el nombre y otra el texto. Como los métodos de la clínica ya son frases con guiones bajos, basta con pedirle a JUnit que los quite:

```java
@DisplayName("El repositorio de visitas")
@DisplayNameGeneration(ReplaceUnderscores.class)
class VisitaRepositorioEnMemoriaTest {

    @Test
    void tiene_libre_cualquier_hora() {   // se ve «tiene libre cualquier hora»
```

Se importa con `import org.junit.jupiter.api.DisplayNameGenerator.ReplaceUnderscores;`. Es uno de los cuatro generadores que trae JUnit:

| Generador | `void guarda_una_visita()` se ve… |
|---|---|
| `Standard` | `guarda_una_visita()` |
| `Simple` | `guarda_una_visita` |
| `ReplaceUnderscores` | `guarda una visita` |
| `IndicativeSentences` | con los nombres de las clases delante |

`Standard` es el que se usa si no dices nada. Si un método lleva `@DisplayName`, gana siempre sobre el generador.

El generador **se hereda**: lo pones en la clase de fuera y vale también para los grupos que verás ahora. `@DisplayName` no se hereda, así que cada grupo lleva el suyo.

<div class="aviso info">
<p class="aviso-titulo">Dónde se ven</p>

En el árbol de tests del IDE salen todos. Maven, en cambio, solo usa el de la clase (`Running El repositorio de visitas`); para los métodos sigue enseñando el nombre de Java.

</div>

## Agrupar con `@Nested`

Muchas clases se comportan distinto según la situación. Una hora está libre si no hay visitas, ocupada si hay una, y libre otra vez si se cancela. `@Nested` convierte cada situación en un grupo: **una clase dentro de la clase de test, con su propia preparación**. La guía los llama *tests anidados*.

La guía lo enseña con una pila. Esta es una versión corta:

```java
@DisplayName("A stack")
class TestingAStackDemo {

    @Nested
    @DisplayName("when new")
    class WhenNew {

        Stack<Object> stack;

        @BeforeEach
        void createNewStack() {
            stack = new Stack<>();
        }

        @Test
        @DisplayName("is empty")
        void isEmpty() {
            assertTrue(stack.isEmpty());
        }

        @Nested
        @DisplayName("after pushing an element")
        class AfterPushing {

            @BeforeEach
            void pushAnElement() {
                stack.push("an element");
            }

            @Test
            @DisplayName("it is no longer empty")
            void isNotEmpty() {
                assertFalse(stack.isEmpty());
            }
        }
    }
}
```

En el IDE, el ejemplo completo se ve así:

<a class="ampliar" href="/img/cursos/junit/03-organizar-los-tests/oficial-nested-test-ide.png"><img src="/img/cursos/junit/03-organizar-los-tests/oficial-nested-test-ide.png" alt="Árbol de tests de una pila en un IDE, con grupos dentro de grupos" width="560" height="325" loading="lazy" /></a>

*Captura de la guía: cada grupo es una situación y cada test, una frase.*

Las preparaciones **se suman de fuera adentro**. Antes de `isNotEmpty` se ejecutan dos métodos:

<pre class="mermaid">flowchart LR
    A[&quot;createNewStack()&lt;br/&gt;la pila nueva&quot;] --&gt; B[&quot;pushAnElement()&lt;br/&gt;mete un elemento&quot;] --&gt; C[&quot;isNotEmpty()&lt;br/&gt;el test&quot;]</pre>

*Primero el `@BeforeEach` de fuera y después el de dentro.*

Los `@AfterEach` van al revés: primero el de dentro. Y como la preparación de fuera se ejecuta siempre, puedes lanzar un grupo suelto.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>@Nested</code>, la clase interna no se ejecuta</p>

Una clase interna sin `@Nested` no se ejecuta. Y si lleva `@Nested` pero es `static`, JUnit no la trata como un grupo y tampoco se ejecuta con los demás. En los dos casos hay un aviso, pero Maven acaba en verde:

```text
[WARNING] Inner class 'dev.javacadabra.clinica.CicloTest$SinAnotar' looks like it was intended to be a test class but will not be executed. It must be static or annotated with @Nested.
[WARNING] @Nested class 'dev.javacadabra.clinica.CicloTest$Estatica' must not be static. It will only be executed if discovered as a standalone test class. You should remove the annotation or make it non-static to resolve this warning.
```

</div>

### Leer un fallo de un grupo

En el resumen de Maven no sale el grupo, solo la clase de fuera y el método:

```text
[ERROR]   VisitaRepositorioEnMemoriaTest.deja_libre_su_hora expected: <false> but was: <true>
```

El grupo está más arriba, en la línea del fallo. Cada `$` es una clase más adentro:

```text
	at dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.VisitaRepositorioEnMemoriaTest$ConUnaVisita$Cancelada.deja_libre_su_hora(VisitaRepositorioEnMemoriaTest.java:93)
```

Por eso ayuda que los nombres de los métodos se entiendan solos.

### Cuándo agrupar

Es un consejo de este tutorial, no de la guía:

- Agrupa cuando cambie **la situación de partida**. Si todos los tests empiezan igual, una clase normal se lee mejor.
- Dos niveles de grupos suelen bastar. Con más, hay que subir y bajar por el archivo para saber de dónde sale cada dato.
- Deja en el test lo que importa para entenderlo, y en la preparación, lo demás.

## Práctica

`VisitaRepositorioEnMemoria` guarda las visitas y sabe si un veterinario tiene una hora ocupada. Nadie la prueba directamente. Vas a hacerlo, agrupando los tests por situación.

- [ ] Lee `VisitaRepositorioEnMemoria`, en `infraestructura/adaptador/salida/persistencia`: son tres métodos.
- [ ] Crea `VisitaRepositorioEnMemoriaTest` en el mismo paquete, dentro de `src/test/java`.
- [ ] Ponle el nombre visible «El repositorio de visitas» y haz que los métodos se lean sin guiones bajos.
- [ ] Crea el repositorio en un método `@BeforeEach`. Aquí bastaría un campo, pero así practicas el método.
- [ ] Grupo `Vacio`, con el nombre visible «vacío» y un test:
  - `tiene_libre_cualquier_hora`
- [ ] Grupo `ConUnaVisita`, «con una visita». Su `@BeforeEach` programa una visita, la deja en un campo del grupo y la guarda en el repositorio. Cinco tests:
  - `la_encuentra_por_su_id`
  - `no_encuentra_otra`: al buscar un `VisitaId` nuevo, no sale nada
  - `tiene_ocupada_su_hora`
  - `tiene_libre_esa_hora_con_otro_veterinario`
  - `tiene_libre_otra_hora`
- [ ] Grupo `Cancelada`, «cancelada», **dentro** de `ConUnaVisita`. Su `@BeforeEach` cancela la visita del grupo de fuera, que se puede usar desde dentro, y la vuelve a guardar. Un test:
  - `deja_libre_su_hora`
- [ ] Ejecuta `./mvnw test`: 22 en verde.
- [ ] Lanza la clase desde el IDE y mira el árbol: se tiene que leer como una descripción del repositorio.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Un test en verde no demuestra que compruebe algo: rompe a propósito lo que mira cada uno (un nombre que sale en mayúsculas, una fecha equivocada…), comprueba que falla y deshaz el cambio. Después, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/persistencia/VisitaRepositorioEnMemoriaTest.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.time.LocalDateTime;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.DisplayNameGeneration;
import org.junit.jupiter.api.DisplayNameGenerator.ReplaceUnderscores;
import org.junit.jupiter.api.Nested;
import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.dominio.modelo.MascotaId;
import dev.javacadabra.clinica.dominio.modelo.Visita;
import dev.javacadabra.clinica.dominio.modelo.VisitaId;

@DisplayName("El repositorio de visitas")
@DisplayNameGeneration(ReplaceUnderscores.class)
class VisitaRepositorioEnMemoriaTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);
    private static final LocalDateTime MANANA = AHORA.plusDays(1);

    private VisitaRepositorioEnMemoria visitas;

    @BeforeEach
    void crear_el_repositorio() {
        visitas = new VisitaRepositorioEnMemoria();
    }

    @Nested
    @DisplayName("vacío")
    class Vacio {

        @Test
        void tiene_libre_cualquier_hora() {
            assertFalse(visitas.estaOcupado("Dra. Ruiz", MANANA));
        }
    }

    @Nested
    @DisplayName("con una visita")
    class ConUnaVisita {

        private Visita visita;

        @BeforeEach
        void guardar_la_visita() {
            visita = Visita.programar(MascotaId.nuevo(), "Dra. Ruiz", MANANA, "Vacuna", AHORA);
            visitas.guardar(visita);
        }

        @Test
        void la_encuentra_por_su_id() {
            assertSame(visita, visitas.buscarPorId(visita.getId()).orElseThrow());
        }

        @Test
        void no_encuentra_otra() {
            assertTrue(visitas.buscarPorId(VisitaId.nuevo()).isEmpty());
        }

        @Test
        void tiene_ocupada_su_hora() {
            assertTrue(visitas.estaOcupado("Dra. Ruiz", MANANA));
        }

        @Test
        void tiene_libre_esa_hora_con_otro_veterinario() {
            assertFalse(visitas.estaOcupado("Dr. Vega", MANANA));
        }

        @Test
        void tiene_libre_otra_hora() {
            assertFalse(visitas.estaOcupado("Dra. Ruiz", MANANA.plusHours(1)));
        }

        @Nested
        @DisplayName("cancelada")
        class Cancelada {

            @BeforeEach
            void cancelar_la_visita() {
                visita.cancelar(AHORA);
                visitas.guardar(visita);
            }

            @Test
            void deja_libre_su_hora() {
                assertFalse(visitas.estaOcupado("Dra. Ruiz", MANANA));
            }
        }
    }
}
```

El test de `Cancelada` no crea ninguna visita: usa la que ya ha guardado el grupo de fuera.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Un test añade una visita al repositorio. ¿La ve el siguiente?</summary>

No, si el repositorio está en un campo normal: cada test estrena objeto, y con él, sus campos. Con un campo `static`, sí la vería.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>@BeforeAll</code> tiene que ser <code>static</code>?</summary>

Porque se ejecuta una sola vez, y cada test tiene su propio objeto: no hay uno común al que llamarlo. Con `PER_CLASS` sí lo hay, y el `static` sobra.

</details>

<details class="aviso pregunta">
<summary>Un test de un grupo de dentro falla en la preparación. ¿Qué métodos se han ejecutado antes?</summary>

Los `@BeforeEach` de fuera y después los de su grupo, en ese orden.

</details>

<details class="aviso pregunta">
<summary>Una clase lleva <code>ReplaceUnderscores</code> y uno de sus métodos, <code>@DisplayName</code>. ¿Qué nombre sale?</summary>

El de `@DisplayName`: siempre gana sobre el generador.

</details>

<details class="aviso pregunta">
<summary>Has creado un grupo y el número de tests no sube. ¿Qué miras?</summary>

Que la clase lleve `@Nested` y no sea `static`. JUnit lo avisa, pero Maven acaba en verde.

</details>

## Para la chuleta

<img src="/img/cursos/junit/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@BeforeEach` | Antes de cada test |
| `@AfterEach` | Después, aunque falle |
| `@BeforeAll static` | Una vez, al empezar |
| `@AfterAll static` | Una vez, al acabar |
| `@DisplayName("…")` | Nombre en el informe |
| `ReplaceUnderscores` | Quita los guiones bajos |
| `@Nested class …` | Grupo de tests |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Ciclo de vida de la instancia de test](https://docs.junit.org/6.1.3/writing-tests/test-instance-lifecycle.html)
- [Anotaciones](https://docs.junit.org/6.1.3/writing-tests/annotations.html)
- [Clases y métodos de test](https://docs.junit.org/6.1.3/writing-tests/test-classes-and-methods.html)
- [Nombres visibles](https://docs.junit.org/6.1.3/writing-tests/display-names.html)
- [Tests anidados](https://docs.junit.org/6.1.3/writing-tests/nested-tests.html)
- Comprobado con JUnit 6.1.3 en la clínica, porque la guía no lo dice: `@AfterEach` después de un fallo, el orden de los `@AfterEach` anidados, los avisos, que un `@BeforeAll` sin `static` impide ejecutar todos los tests, y qué nombres enseña Maven.

</details>
