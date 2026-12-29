---
title: "Aserciones y excepciones"
description: "Agrupar comprobaciones con assertAll, probar que se lanza una excepción y que no se lanza, y escribir mensajes que ayuden."
sidebar: {"order": 2, "label": "02 · Aserciones y excepciones", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Ver todos los fallos de un objeto a la vez con `assertAll`.
- Comprobar que el código lanza la excepción correcta, con su mensaje.
- Elegir entre `assertThrows` y `assertThrowsExactly`.
- Escribir un mensaje propio cuando el de JUnit no basta.
- Evitar el test de excepciones que pasa por el motivo equivocado.

</div>

## Varias comprobaciones a la vez

Un test se para en la **primera** aserción que falla. Si `Propietario` guardara mal dos datos, con tres `assertEquals` seguidos solo verías el primero.

`assertAll` las ejecuta todas y enseña los fallos juntos. Cada comprobación va en su lambda:

```java
assertAll("propietario",
        () -> assertEquals("Ana", ana.nombre()),
        () -> assertEquals("600000000", ana.telefono()),
        () -> assertEquals("ana@example.com", ana.email()));
```

El primer argumento, opcional, es el título del grupo. Con dos datos mal guardados, sale esto:

```text
propietario (2 failures)
	org.opentest4j.AssertionFailedError: expected: <Ana> but was: <ANA>
	org.opentest4j.AssertionFailedError: expected: <ana@example.com> but was: <otro@example.com>
```

Úsalo para comprobar **varios datos de un mismo resultado**. Si son cosas distintas, es mejor escribir varios tests.

Dentro de un grupo, una lambda puede llevar varias líneas. Si una falla, se saltan las siguientes **de esa lambda**, y las demás se ejecutan igual:

```java
assertAll(
        () -> {
            Propietario ana = luna.getPropietario();
            assertNotNull(ana);                  // si falla, la línea siguiente no se ejecuta
            assertEquals("Ana", ana.nombre());
        },
        () -> assertEquals("Luna", luna.getNombre()));   // esta se ejecuta siempre
```

## Mensajes propios

`assertTrue` dice poco cuando falla: `expected: <true> but was: <false>`. El **último** argumento de una aserción puede ser un mensaje, que sale delante:

```java
assertEquals("Lola", mascota.getNombre(), "el nombre de la mascota");
```

```text
el nombre de la mascota ==> expected: <Lola> but was: <Luna>
```

Si construir el mensaje cuesta, pásalo como lambda: `() -> "…" + calculo()`. Así solo se construye cuando la aserción falla.

## Comprobar que se lanza una excepción

Las reglas de negocio de la clínica se notan cuando alguien las incumple: un propietario sin nombre, una visita que se cancela dos veces. Para probarlas, el test tiene que **esperar** la excepción:

```java
IllegalArgumentException excepcion = assertThrows(IllegalArgumentException.class,
        () -> new Propietario(" ", "600000000", null));

assertEquals("El nombre del propietario es obligatorio", excepcion.getMessage());
```

`assertThrows` recibe el tipo esperado y una lambda con el código. Pasa si la lambda lanza esa excepción, y **la devuelve** para que sigas comprobando.

Comprobar el mensaje no es un adorno. `Propietario` lanza `IllegalArgumentException` por el nombre y también por el teléfono: sin mirar el mensaje, no sabes cuál de las dos reglas ha saltado.

Cuando falla, lo hace de dos maneras:

```text
Expected java.lang.IllegalArgumentException to be thrown, but nothing was thrown.
Unexpected exception type thrown, expected: <java.lang.IllegalStateException> but was: <java.lang.IllegalArgumentException>
```

La primera, porque no se lanza nada; la segunda, porque se lanza otra cosa.

<div class="aviso ojo">
<p class="aviso-titulo">En la lambda, solo la llamada que debe fallar</p>

En la lambda va **solo la llamada que debe fallar**. Este test pasa, pero no prueba lo que dice su nombre:

```java
@Test
void no_se_cancela_dos_veces() {
    assertThrows(VisitaNoPermitidaExcepcion.class, () -> {
        visita.cancelar(AHORA);
        visita.cancelar(AHORA);
    });
}
```

Si por un error fallara ya la primera cancelación, seguiría en verde. La primera va fuera de la lambda, como parte de la preparación.

</div>

### La clase exacta

`assertThrows` también acepta las **subclases** del tipo que pides. `assertThrowsExactly`, no:

| La excepción lanzada es… | `assertThrows` | `assertThrowsExactly` |
|---|---|---|
| Del tipo pedido | ✅ | ✅ |
| De una subclase | ✅ | — |
| De otro tipo | — | — |

Por ejemplo, `Integer.parseInt("x")` lanza `NumberFormatException`, que es una `IllegalArgumentException`. Si pides `IllegalArgumentException`, la primera pasa y la segunda falla:

```text
Unexpected exception type thrown, expected: <java.lang.IllegalArgumentException> but was: <java.lang.NumberFormatException>
```

Lo normal es `assertThrows`. Usa la exacta cuando una subclase significaría otro problema.

## Comprobar que no se lanza nada

Si un test lanza una excepción y nadie la captura, falla. No hace falta comprobarlo aparte, pero a veces «no falla» es justo lo que quieres contar. Para eso está `assertDoesNotThrow`:

```java
@Test
void el_email_es_opcional() {
    assertDoesNotThrow(() -> new Propietario("Ana", "600000000", null));
}
```

También cambia el informe: sin ella, el fallo sale en `Errors`; con ella, en `Failures` y con `Unexpected exception thrown`.

<div class="aviso ojo">
<p class="aviso-titulo"><code>throws Exception</code> no significa que esperes una</p>

Poner `throws Exception` en un método de test no significa que esperes una excepción. Solo evita que el compilador te obligue a capturarla: si se lanza, el test falla.

</div>

## Otras aserciones

| Aserción | Pasa si… |
|---|---|
| `assertEquals(0.3, x, 0.001)` | la diferencia no pasa del margen |
| `assertSame(a, b)` | son el mismo objeto |
| `assertIterableEquals(a, b)` | tienen los mismos elementos, en orden |
| `assertInstanceOf(Tipo.class, x)` | es de ese tipo |
| `fail("motivo")` | nunca: hace fallar el test |

El margen hace falta con los decimales: `0.1 + 0.2` da `0.30000000000000004` en Java, así que `assertEquals(0.3, 0.1 + 0.2)` falla.

`assertIterableEquals` dice además en qué posición está la diferencia: `iterable contents differ at index [1], expected: <2> but was: <3>`.

Hay también aserciones de tiempo, como `assertTimeout`: se ven en el capítulo 08, con los demás timeouts.

<div class="aviso info">
<p class="aviso-titulo">¿JUnit o AssertJ?</p>

Las de JUnit bastan para muchos tests. Cuando necesitas más, la propia guía recomienda una biblioteca como AssertJ. Las dos pueden convivir en un proyecto, como en la clínica. Un consejo de este tutorial: no las mezcles en la misma clase.

</div>

## Práctica

Vas a probar las reglas de `Propietario` y una de `Visita`. Continúa con lo que hiciste en el capítulo 01.

- [ ] Crea `PropietarioTest` en el mismo paquete que `MascotaTest`.
- [ ] Test `guarda_todos_los_datos`: crea un propietario con nombre, teléfono y email, y comprueba los tres datos con un solo `assertAll`.
- [ ] Test `el_nombre_es_obligatorio`: con un nombre **en blanco** (`" "`) se lanza `IllegalArgumentException`. Comprueba también el mensaje.
- [ ] Test `el_telefono_es_obligatorio`: sin teléfono se lanza `IllegalArgumentException`, y **no una subclase**.
- [ ] Test `el_email_es_opcional`: con el email a `null` no se lanza nada.
- [ ] Crea `CancelacionTest`, en el mismo paquete, con el test `no_se_cancela_dos_veces`: cancela una visita y comprueba que la **segunda** cancelación lanza `VisitaNoPermitidaExcepcion`, con su mensaje, que está en `Visita.cancelar`. Es un caso que `VisitaTest` ya prueba con AssertJ: míralo para crear la visita con una hora fija, pero escríbelo con las aserciones de JUnit.
- [ ] Ejecuta `./mvnw test`: 15 en verde.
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

class PropietarioTest {

    @Test
    void guarda_todos_los_datos() {
        Propietario ana = new Propietario("Ana", "600000000", "ana@example.com");

        assertAll("propietario",
                () -> assertEquals("Ana", ana.nombre()),
                () -> assertEquals("600000000", ana.telefono()),
                () -> assertEquals("ana@example.com", ana.email()));
    }

    @Test
    void el_nombre_es_obligatorio() {
        IllegalArgumentException excepcion = assertThrows(IllegalArgumentException.class,
                () -> new Propietario(" ", "600000000", null));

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

Y `CancelacionTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.time.LocalDateTime;

import org.junit.jupiter.api.Test;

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
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué ganas con <code>assertAll</code> frente a tres <code>assertEquals</code> seguidos?</summary>

Que se ejecutan las tres aunque falle la primera, y ves todos los fallos a la vez.

</details>

<details class="aviso pregunta">
<summary>¿Para qué sirve lo que devuelve <code>assertThrows</code>?</summary>

Es la excepción lanzada. Permite comprobar su mensaje y saber que ha saltado la regla que querías probar.

</details>

<details class="aviso pregunta">
<summary>Esperas <code>IllegalArgumentException</code> y se lanza <code>NumberFormatException</code>. ¿Qué hace cada aserción?</summary>

`assertThrows` pasa, porque es una subclase. `assertThrowsExactly` falla.

</details>

<details class="aviso pregunta">
<summary>¿Por qué la primera cancelación va fuera de la lambda?</summary>

Porque `assertThrows` no distingue qué línea ha lanzado la excepción. Dentro, el test pasaría también si fallara la primera.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo usas una lambda para el mensaje de una aserción?</summary>

Cuando construirlo cuesta: solo se construye si la aserción falla.

</details>

## Para la chuleta

<img src="/img/cursos/junit/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="387" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `assertAll(() -> …)` | Enseña todos los fallos |
| `assertEquals(a, b, 0.1)` | Con un margen |
| `assertIterableEquals(…)` | Mismos elementos |
| `assertInstanceOf(T, x)` | Es de ese tipo |
| `…, "mensaje")` | Mensaje propio |
| `assertThrows(E.class, …)` | La lanza, o una subclase |
| `assertThrowsExactly(…)` | Lanza esa clase exacta |
| `assertDoesNotThrow(…)` | No lanza nada |
| `ex.getMessage()` | Comprueba el mensaje |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Aserciones](https://docs.junit.org/6.1.3/writing-tests/assertions.html)
- [Manejo de excepciones](https://docs.junit.org/6.1.3/writing-tests/exception-handling.html)
- [Javadoc de `Assertions`](https://docs.junit.org/6.1.3/api/org.junit.jupiter.api/org/junit/jupiter/api/Assertions.html): la lista completa de aserciones.
- Comprobado con JUnit 6.1.3 en la clínica, porque la guía no lo dice: los mensajes de los fallos, el grupo `Errors` o `Failures` de Maven, el margen de los decimales, `assertSame`, `assertIterableEquals`, `assertInstanceOf` y el test que pasa con las dos cancelaciones en la lambda.

</details>
