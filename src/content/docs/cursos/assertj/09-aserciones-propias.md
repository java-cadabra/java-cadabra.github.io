---
title: "Aserciones propias"
description: "Ampliar AssertJ con condiciones y con aserciones propias del dominio, para que los tests hablen de visitas y no de campos, y cuándo merece la pena."
sidebar: {"order": 9, "label": "09 · Aserciones propias", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Dar nombre a una condición y usarla con uno o con varios elementos.
- Escribir una clase de aserciones para un objeto de tu dominio.
- Hacer que tu aserción y las de AssertJ convivan en el mismo test.
- Decidir cuándo merece la pena.

</div>

`assertThat(visita.getEstado()).isEqualTo(EstadoVisita.CANCELADA)` funciona, pero habla de campos. En la clínica se dice «está cancelada». Con AssertJ puedes escribirlo así.

## Condiciones

Una `Condition` es una pregunta de sí o no con nombre:

```java
import org.assertj.core.api.Condition;

Condition<Visita> deLaDraRuiz = new Condition<>(
        visita -> visita.getVeterinario().equals("Dra. Ruiz"), "de la Dra. Ruiz");

assertThat(visita).is(deLaDraRuiz);
```

El texto sale en el fallo, detrás de `to be`. Escríbelo para que se lea bien ahí:

```text
Expecting actual:
  Visita de Dr. Gil el 2027-01-18T09:00 (Revisión)
to be de la Dra. Ruiz
```

| Con un objeto | Con una lista |
|---|---|
| `is(c)`: la cumple | `are(c)`: la cumplen todos |
| `isNot(c)`: no la cumple | `areNot(c)`: no la cumple ninguno |
| | `areExactly(2, c)`: la cumplen dos, ni más ni menos |
| | `areAtLeast(1, c)`: la cumple uno o más |
| | `areAtMost(1, c)`: la cumple uno como mucho |

`has` y `have` hacen lo mismo que `is` y `are`; cambia el verbo del mensaje. Varias condiciones se juntan con `allOf(a, b)` y `anyOf(a, b)`, y el fallo marca con ✓ y ✗ cuáles se cumplen.

<div class="aviso ojo">
<p class="aviso-titulo"><code>are</code> con una lista vacía</p>

Pasa, como `allSatisfy`. `areExactly(2, …)` no tiene ese problema: cuenta.

</div>

## Una clase de aserciones

Si preguntas mucho por lo mismo, escribe tus propias aserciones. Es una clase que hereda de `AbstractAssert`:

```java
import org.assertj.core.api.AbstractAssert;

public class VisitaAssert extends AbstractAssert<VisitaAssert, Visita> {

    private VisitaAssert(Visita actual) {
        super(actual, VisitaAssert.class);
    }

    public static VisitaAssert assertThat(Visita actual) {
        return new VisitaAssert(actual);
    }

    public VisitaAssert estaCancelada() {
        isNotNull();
        if (actual.getEstado() != EstadoVisita.CANCELADA) {
            failWithMessage("La visita de %s tendría que estar CANCELADA y está %s",
                    actual.getVeterinario(), actual.getEstado());
        }
        return this;
    }
}
```

Por partes:

- `AbstractAssert<VisitaAssert, Visita>`: primero, tu clase; después, la que comprueba. Te da gratis `as`, `isEqualTo`, `isNotNull` y las demás aserciones básicas.
- `assertThat` es la entrada, como en AssertJ. El constructor queda privado.
- `actual` es el objeto que se está comprobando.
- `isNotNull()` evita un `NullPointerException`: si la visita es `null`, el fallo lo dice.
- `failWithMessage` hace fallar el test con tu texto. Solo se llama si algo no cuadra.
- `return this` permite encadenar.

En el test queda una frase:

```java
assertThat(visita).estaCancelada().esDe("Dra. Ruiz");
```

```text
La visita de Dra. Ruiz tendría que estar CANCELADA y está PROGRAMADA
```

<div class="aviso consejo">
<p class="aviso-titulo">El mensaje es la mitad del trabajo</p>

Di qué esperabas y qué hay. Si pones solo «No está cancelada», has perdido información respecto al `isEqualTo` que tenías.

</div>

## Dos `assertThat` en el mismo test

El tuyo y el de AssertJ se llaman igual, y Java elige por el tipo de lo que le pasas. Pero hay que importar **los dos por su nombre**:

```java
import static dev.javacadabra.clinica.dominio.modelo.VisitaAssert.assertThat;
import static org.assertj.core.api.Assertions.assertThat;
```

<div class="aviso ojo">
<p class="aviso-titulo">«incompatible types» al importar el tuyo</p>

Si el de AssertJ lo traes con asterisco (`Assertions.*`) y el tuyo por su nombre, el tuyo tapa al otro: solo puedes comprobar visitas, y todo lo demás deja de compilar. Escribe los dos imports enteros.

</div>

Cuando hay varias clases de aserciones, se suele hacer una sola con todos los `assertThat` del proyecto, `ClinicaAssertions`, que los reúne como hace `Assertions`.

## Cuándo merece la pena

- **Nada**, si solo se usa en un test. Una aserción normal con `as` basta.
- **Una condición**, para contar elementos o para una pregunta suelta.
- **Una clase**, para los objetos centrales del dominio, los que compruebas en muchos tests. También hay que mantenerla: es código.

## Práctica

Vas a escribir `VisitaAssert` y a contar con una condición.

- [ ] Abre tu copia de la clínica, en la rama `tutorial/assertj`, con la práctica del 08 hecha. `./mvnw test` da 32 en verde.
- [ ] Crea `VisitaAssert` en `src/test/java/dev/javacadabra/clinica/dominio/modelo/`, con dos aserciones, que empiezan las dos con `isNotNull()`:
  - `estaCancelada()`. Si falla, el mensaje dice de quién es la visita y en qué estado está.
  - `esDe(String veterinario)`. Si falla, dice de quién tendría que ser y de quién es.
- [ ] En `VisitaTest`, test `al_cancelarla_no_cambia_de_veterinario`: crea una visita con `visitaPara(AHORA.plusDays(1))`, que es de la Dra. Ruiz, cancélala y comprueba con tu clase, en una sola cadena, que está cancelada y que sigue siendo de la Dra. Ruiz. Los demás tests de la clase tienen que seguir compilando.
- [ ] En `AgendaTest`, test `la_dra_ruiz_tiene_dos_visitas`: con una `Condition`, comprueba que el lunes tiene dos, ni más ni menos. En la descripción de la condición tiene que aparecer «Dra. Ruiz».
- [ ] Ejecuta `./mvnw test`: 34 en verde.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Después, rompe a propósito lo que mira cada uno (una visita que no se cancela o que es de otra persona: tu mensaje tiene que decirlo…), comprueba que falla, lee el mensaje y deshaz el cambio. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/dominio/modelo/VisitaAssert.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import java.util.Objects;

import org.assertj.core.api.AbstractAssert;

public class VisitaAssert extends AbstractAssert<VisitaAssert, Visita> {

    private VisitaAssert(Visita actual) {
        super(actual, VisitaAssert.class);
    }

    public static VisitaAssert assertThat(Visita actual) {
        return new VisitaAssert(actual);
    }

    public VisitaAssert estaCancelada() {
        isNotNull();
        if (actual.getEstado() != EstadoVisita.CANCELADA) {
            failWithMessage("La visita de %s tendría que estar CANCELADA y está %s",
                    actual.getVeterinario(), actual.getEstado());
        }
        return this;
    }

    public VisitaAssert esDe(String veterinario) {
        isNotNull();
        if (!Objects.equals(actual.getVeterinario(), veterinario)) {
            failWithMessage("La visita tendría que ser de %s y es de %s", veterinario, actual.getVeterinario());
        }
        return this;
    }
}
```

`src/test/java/dev/javacadabra/clinica/dominio/modelo/VisitaTest.java`:

```java
// Con este import, además de los que ya estaban
import static dev.javacadabra.clinica.dominio.modelo.VisitaAssert.assertThat;

@Test
void al_cancelarla_no_cambia_de_veterinario() {
    Visita visita = visitaPara(AHORA.plusDays(1));

    visita.cancelar(AHORA);

    assertThat(visita).estaCancelada().esDe("Dra. Ruiz");
}
```

`src/test/java/dev/javacadabra/clinica/dominio/modelo/AgendaTest.java`:

```java
// Con este import, además de los que ya estaban
import org.assertj.core.api.Condition;

@Test
void la_dra_ruiz_tiene_dos_visitas() {
    Condition<Visita> deLaDraRuiz = new Condition<>(
            visita -> visita.getVeterinario().equals("Dra. Ruiz"), "de la Dra. Ruiz");

    assertThat(agenda.delDia(LUNES)).areExactly(2, deLaDraRuiz);
}
```

`Objects.equals` funciona aunque el veterinario sea `null`. Con `equals` a secas también pasa la práctica.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿De qué está hecha una <code>Condition</code>?</summary>

De una pregunta que da `true` o `false` y de un texto, que sale en el fallo.

</details>

<details class="aviso pregunta">
<summary>¿En qué se diferencian <code>areExactly(2, c)</code> y <code>areAtLeast(2, c)</code>?</summary>

La primera falla también si hay tres; la segunda, no.

</details>

<details class="aviso pregunta">
<summary>¿Para qué devuelve <code>this</code> una aserción propia?</summary>

Para poder encadenar otra detrás.

</details>

<details class="aviso pregunta">
<summary>¿Por qué se llama a <code>isNotNull()</code> al principio?</summary>

Para que, si el objeto es `null`, el fallo lo diga en vez de saltar un `NullPointerException`.

</details>

<details class="aviso pregunta">
<summary>Importas <code>VisitaAssert.assertThat</code> y los demás tests de la clase dejan de compilar. ¿Qué pasa?</summary>

Que el `assertThat` de AssertJ venía con asterisco y el tuyo lo tapa. Importa los dos por su nombre.

</details>

<details class="aviso pregunta">
<summary>¿Escribirías una clase de aserciones para un objeto que sale en un solo test?</summary>

No: es código que hay que mantener. Basta con una aserción normal descrita.

</details>

## Para la chuleta

<img src="/img/cursos/assertj/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `new Condition<>(p, "…")` | Pregunta con nombre |
| `.is(c)` | La cumple |
| `.are(c)` | La cumplen todos |
| `.areExactly(2, c)` | La cumplen dos justos |
| `extends AbstractAssert` | Aserciones de tu clase |
| `actual` | El objeto comprobado |
| `failWithMessage("…")` | Falla con tu texto |
| `return this` | Para poder encadenar |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Ampliar las aserciones](https://docs.assertj.dev/assertj-core/3.27/extension/)
- Comprobado con AssertJ 3.27.7, JUnit 6.1.3 y Spring Boot 4.2.0 en la clínica: cada ejemplo, los mensajes, el choque entre los dos `assertThat` y el recuento de tests. Cuándo merece la pena es criterio de este tutorial.

</details>
