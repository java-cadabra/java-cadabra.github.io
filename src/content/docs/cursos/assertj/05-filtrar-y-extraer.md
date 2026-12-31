---
title: "Filtrar y extraer"
description: "Cómo mirar dentro de los elementos de una lista con AssertJ: extraer campos, filtrar, quedarse con un solo elemento y comprobarlos todos, sin que una lista vacía dé un verde falso."
sidebar: {"order": 5, "label": "05 · Filtrar y extraer", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Comprobar un dato de cada elemento con `extracting`, o varios a la vez con `tuple`.
- Quedarte con parte de la lista con `filteredOn`.
- Comprobar que hay un único elemento y seguir con él.
- Exigir algo a todos los elementos sin que una lista vacía cuele.

</div>

En el [capítulo 04](/cursos/assertj/04-listas/) comprobaste qué visitas hay. Para mirar sus datos podrías recorrer la lista con un bucle, pero AssertJ lo hace dentro de la misma cadena.

## Extraer un dato

```java
assertThat(agenda.delDia(LUNES))
        .extracting(Visita::getMotivo)
        .containsExactly("Vacuna", "Cura", "Revisión");
```

`extracting` cambia la lista de visitas por la lista de sus motivos. Detrás vale todo lo del capítulo 04, y el fallo se lee mucho mejor, porque solo salen los motivos:

```text
Expecting actual:
  ["Vacuna", "Revisión", "Cura"]
to contain exactly (and in same order):
  ["Vacuna", "Cura", "Revisión"]
but there were differences at these indexes:
  - element at index 1: expected "Cura" but was "Revisión"
  - element at index 2: expected "Revisión" but was "Cura"
```

<div class="aviso consejo">
<p class="aviso-titulo">Con <code>Visita::getMotivo</code>, mejor que con <code>&quot;motivo&quot;</code></p>

`extracting("motivo")` también funciona, e incluso llega a campos privados y a datos de dentro (`"mascotaId.valor"`). Pero el nombre es un texto: si alguien lo cambia en la clase, el test compila y se rompe al ejecutarlo. Con la referencia al método, avisa el compilador.

</div>

## Varios datos a la vez

Con dos o más, cada elemento se convierte en una **tupla**: un grupo de valores que van juntos.

```java
import static org.assertj.core.api.Assertions.tuple;

assertThat(agenda.delDia(LUNES))
        .extracting(Visita::getVeterinario, Visita::getMotivo)
        .containsExactly(
                tuple("Dra. Ruiz", "Vacuna"),
                tuple("Dr. Gil", "Cura"),
                tuple("Dra. Ruiz", "Revisión"));
```

Los valores de cada `tuple` van en el mismo orden que en `extracting`. Si uno no cuadra, el fallo enseña la tupla entera:

```text
but some elements were not found:
  [("Dr. Gil", "Cura")]
and others were not expected:
  [("Dr. Gil", "Revisión")]
```

<div class="aviso info">
<p class="aviso-titulo">También con un solo objeto</p>

`assertThat(visita).extracting(Visita::getVeterinario, Visita::getMotivo).containsExactly("Dra. Ruiz", "Vacuna")` comprueba dos datos de una visita. Aquí no hacen falta tuplas.

</div>

Si cada elemento tiene dentro otra lista, `flatExtracting` las junta todas en una sola.

## Filtrar

`filteredOn` se queda con los elementos que te interesan:

```java
assertThat(agenda.delDia(LUNES))
        .filteredOn(Visita::getVeterinario, "Dra. Ruiz")
        .extracting(Visita::getMotivo)
        .containsExactly("Vacuna", "Revisión");
```

El primer dato es qué se mira y el segundo, cuánto tiene que valer. Si la condición es otra, pásale una lambda que dé `true` o `false`: `filteredOn(v -> v.getMotivo().startsWith("Re"))`.

## Un único elemento

`singleElement()` comprueba que hay uno, y solo uno, y pasa a él:

```java
assertThat(agenda.delDia(LUNES))
        .filteredOn(Visita::getMotivo, "Cura")
        .singleElement()
        .extracting(Visita::getVeterinario)
        .isEqualTo("Dr. Gil");
```

```text
[List check single element] 
expected: "Dr. Gil"
 but was: "Dra. Ruiz"
```

`first()`, `last()` y `element(1)` también pasan a un elemento, pero no miran cuántos hay. Si tiene que haber uno solo, usa `singleElement()`: `first()` no se entera de que hay dos.

## Todos, alguno o ninguno

| Aserción | Pasa si… |
|---|---|
| `allSatisfy(v -> …)` | todos cumplen las aserciones de dentro |
| `anySatisfy(v -> …)` | las cumple alguno |
| `noneSatisfy(v -> …)` | no las cumple ninguno |
| `allMatch(v -> …)` | la condición da `true` en todos |

```java
assertThat(agenda.delDia(LUNES))
        .allSatisfy(v -> assertThat(v.getVeterinario()).isEqualTo("Dra. Ruiz"));
```

El fallo de `allSatisfy` escribe la lista entera y, al final, qué elemento no cumple y por qué:

```text
to satisfy given requirements, but these elements did not:

Visita(id=VisitaId[valor=11a9…], fechaHora=2027-01-18T11:00, estado=PROGRAMADA)
error: org.opentest4j.AssertionFailedError: 
expected: "Dra. Ruiz"
 but was: "Dr. Gil"
```

`allMatch` es más corto, pero solo dice qué elemento falla, no el motivo.

<div class="aviso ojo">
<p class="aviso-titulo">Con una lista vacía, «todos cumplen» es verdad</p>

`allSatisfy`, `allMatch` y `noneSatisfy` están en verde si no hay ningún elemento. Pasa cuando el método deja de devolver nada, y también cuando un `filteredOn` mal escrito (`"Dra Ruiz"`, sin el punto) lo descarta todo. Pon delante `isNotEmpty()` o, mejor, `hasSize(3)`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Dentro de <code>allSatisfy</code> van aserciones</p>

`allSatisfy(v -> v.getMotivo().equals("Cura"))` compila y pasa siempre: calcula un `true` o un `false` y nadie lo mira. Para una condición está `allMatch`.

</div>

## Práctica

Tres tests más en `AgendaTest`. Uno viene mal a propósito.

- [ ] Abre tu copia de la clínica, en la rama `tutorial/assertj`, con la práctica del 04 hecha. `./mvnw test` da 24 en verde.
- [ ] Test `quien_atiende_y_por_que`: comprueba en una sola cadena el veterinario y el motivo de las visitas del lunes, por orden: vacuna con la Dra. Ruiz, cura con el Dr. Gil y revisión con la Dra. Ruiz.
- [ ] Test `la_cura_es_con_el_dr_gil`: de las visitas del lunes, quédate con las de motivo `"Cura"`, comprueba que hay **una sola** y que la atiende el Dr. Gil.
- [ ] Copia este test tal cual:

  ```java
  @Test
  void ninguna_esta_cancelada() {
      assertThat(agenda.delDia(LUNES))
              .allSatisfy(visita -> assertThat(visita.estaProgramada()).isTrue());
  }
  ```

- [ ] Míralo **no** fallar: en `delDia`, en `Agenda`, cambia `.filter(Visita::estaProgramada)` por `.filter(visita -> false)` y lanza `./mvnw test "-Dtest=AgendaTest#ninguna_esta_cancelada"`, con las comillas. La agenda sale vacía y el test sigue en verde.
- [ ] Arregla el test y lánzalo otra vez: ahora tiene que fallar. Después deshaz el cambio de `Agenda`.
- [ ] Ejecuta `./mvnw test`: 27 en verde.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Después, rompe a propósito lo que mira cada uno (un motivo que se pierde, una agenda que incluye las canceladas o que sale vacía…), comprueba que falla, lee el mensaje y deshaz el cambio. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/dominio/modelo/AgendaTest.java`:

```java
// Con este import, además del que ya estaba
import static org.assertj.core.api.Assertions.tuple;

@Test
void quien_atiende_y_por_que() {
    assertThat(agenda.delDia(LUNES))
            .extracting(Visita::getVeterinario, Visita::getMotivo)
            .containsExactly(
                    tuple("Dra. Ruiz", "Vacuna"),
                    tuple("Dr. Gil", "Cura"),
                    tuple("Dra. Ruiz", "Revisión"));
}

@Test
void la_cura_es_con_el_dr_gil() {
    assertThat(agenda.delDia(LUNES))
            .filteredOn(Visita::getMotivo, "Cura")
            .singleElement()
            .extracting(Visita::getVeterinario)
            .isEqualTo("Dr. Gil");
}

@Test
void ninguna_esta_cancelada() {
    assertThat(agenda.delDia(LUNES))
            .isNotEmpty()
            .allSatisfy(visita -> assertThat(visita.estaProgramada()).isTrue());
}
```

En el último también vale `hasSize(3)` en vez de `isNotEmpty()`, y es más exigente.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué hace <code>extracting(Visita::getMotivo)</code>?</summary>

Cambia la lista de visitas por la de sus motivos. Lo que va detrás comprueba esa lista nueva.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo aparecen las tuplas?</summary>

Al extraer dos datos o más de cada elemento de una lista.

</details>

<details class="aviso pregunta">
<summary>Tiene que haber una sola cura. ¿Por qué no basta con <code>first()</code>?</summary>

Porque `first()` mira la primera y no se entera de que hay otra. `singleElement()` falla si no hay exactamente una.

</details>

<details class="aviso pregunta">
<summary>¿Pasa <code>assertThat(List.of()).allSatisfy(…)</code>?</summary>

Sí, diga lo que diga la lambda. Por eso se pone delante `isNotEmpty()` o `hasSize(n)`.

</details>

<details class="aviso pregunta">
<summary>¿Qué comprueba <code>allSatisfy(v -&gt; v.estaProgramada())</code>?</summary>

Nada: dentro falta la aserción. Usa `allMatch(Visita::estaProgramada)`, o un `assertThat` dentro de `allSatisfy`.

</details>

<details class="aviso pregunta">
<summary>¿Qué se pierde al escribir <code>extracting(&quot;motivo&quot;)</code>?</summary>

El aviso del compilador si alguien cambia el nombre: el test compila y falla al ejecutarse.

</details>

## Para la chuleta

<img src="/img/cursos/assertj/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `.extracting(X::getA)` | Un dato de cada uno |
| `tuple(a, b)` | Varios datos por elemento |
| `.filteredOn(X::getA, v)` | Solo los que valen v |
| `.singleElement()` | Hay uno, y pasa a él |
| `.first()` | Pasa al primero |
| `.allSatisfy(x -> …)` | Todos; vacía también pasa |
| `.anySatisfy(x -> …)` | Alguno |
| `.isNotEmpty()` | Antes de allSatisfy |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Aserciones de iterables y arrays](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/group-assertions/)
- Comprobado con AssertJ 3.27.7, JUnit 6.1.3 y Spring Boot 4.2.0 en la clínica: cada ejemplo, los mensajes de los fallos, lo que pasa con una lista vacía y el recuento de tests.

</details>
