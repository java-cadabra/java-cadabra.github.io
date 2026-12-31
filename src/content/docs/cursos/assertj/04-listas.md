---
title: "Listas"
description: "Las aserciones de AssertJ para listas y conjuntos: qué mira cada una de la familia contains, cuándo importa el orden y qué deja pasar cada una."
sidebar: {"order": 4, "label": "04 · Listas", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Elegir la aserción de la familia `contains` según te importe el orden y lo que sobra.
- Leer un fallo que dice qué falta, qué sobra y qué está cambiado de sitio.
- Comprobar el tamaño y las listas vacías.
- No contar con el orden de un conjunto.

</div>

Con una lista hay tres preguntas: ¿está lo que espero?, ¿sobra algo?, ¿va en orden? Cada aserción responde a unas y calla las otras.

## La familia `contains`

En los ejemplos, la lista es `["Luna", "Toby", "Kira"]`.

| Aserción | ¿Puede sobrar algo? | ¿Mira el orden? |
|---|---|---|
| `contains("Kira", "Luna")` | sí | no |
| `containsExactly("Luna", "Toby", "Kira")` | no | sí |
| `containsExactlyInAnyOrder("Kira", "Luna", "Toby")` | no | no |

Con estas tres resuelves casi todo. **Empieza por `containsExactly`**: es la que más mira. Pasa a `containsExactlyInAnyOrder` si el orden no está prometido, y a `contains` si de verdad no te importa que haya más cosas.

Cuando falla, el mensaje dice qué ha pasado. Si algo sobra:

```text
Expecting actual:
  ["Luna", "Toby", "Kira"]
to contain exactly (and in same order):
  ["Luna", "Toby"]
but some elements were not expected:
  ["Kira"]
```

Y si están todos, pero en otro orden:

```text
Expecting actual:
  ["Luna", "Toby", "Kira"]
to contain exactly (and in same order):
  ["Luna", "Kira", "Toby"]
but there were differences at these indexes:
  - element at index 1: expected "Kira" but was "Toby"
  - element at index 2: expected "Toby" but was "Kira"
```

Las posiciones empiezan en 0. `isEqualTo(List.of(…))` comprueba lo mismo que `containsExactly`, pero al fallar solo enseña las dos listas.

<div class="aviso ojo">
<p class="aviso-titulo"><code>contains</code> deja pasar lo que sobra</p>

Si un filtro se rompe y devuelve toda la lista, `contains("Luna")` sigue en verde: Luna está. Con `containsExactly("Luna")` se ve que hay más.

</div>

Estas otras hacen falta menos:

| Aserción | Pasa si… |
|---|---|
| `containsOnly("Luna", "Toby")` | no hay nada más, **aunque alguno esté repetido** |
| `containsOnlyOnce("Luna")` | está, y una sola vez |
| `containsAnyOf("Luna", "Nube")` | está alguno de esos |
| `containsSubsequence("Luna", "Kira")` | van en ese orden, con otros en medio o sin ellos |
| `containsSequence("Luna", "Toby")` | van en ese orden y seguidos |
| `doesNotContain("Nube")` | no está |
| `doesNotHaveDuplicates()` | no hay repetidos |

Si lo esperado ya lo tienes en una lista, usa la variante que recibe una: `containsExactlyElementsOf(esperadas)` o `containsAll(esperadas)`.

## El tamaño y la lista vacía

```java
assertThat(nombres).hasSize(3);
assertThat(nombres).isEmpty();
assertThat(nombres).isNotEmpty();
```

```text
Expected size: 2 but was: 3 in:
["Luna", "Toby", "Kira"]
```

Pásale la lista a `assertThat`, no su tamaño: `assertThat(nombres.size()).isEqualTo(2)` dice que hay 3, pero no cuáles. Y detrás de `containsExactly`, `hasSize` sobra: ya cuenta.

<div class="aviso ojo">
<p class="aviso-titulo"><code>doesNotContain</code> pasa con una lista vacía</p>

Si el método deja de devolver nada, «no contiene a Nube» sigue siendo verdad. Compruébalo junto con lo que sí tiene que estar.

</div>

## Conjuntos: sin orden prometido

Un `Set` no repite elementos, y muchos tampoco prometen un orden. AssertJ te deja escribir `containsExactly` con ellos, y puede pasar hoy y fallar mañana sin que nadie haya tocado el test. Los de `Set.of(…)` cambian de orden de una ejecución a otra; un `HashSet` suele mantenerlo, hasta que cambian los datos. Usa `containsExactlyInAnyOrder`.

Pasa igual con una lista que viene de una base de datos sin `ORDER BY`.

## Listas de objetos

Los elementos se comparan con su `equals`. `Visita` solo compara el identificador, así que `containsExactly(vacuna, cura)` comprueba que son **esas** visitas, no que sus datos estén bien. Mirar dentro de cada una es lo del [capítulo 05](/cursos/assertj/05-filtrar-y-extraer/).

<div class="aviso info">
<p class="aviso-titulo">Arrays y mapas</p>

Con un array valen las mismas aserciones. Un mapa tiene las suyas: `containsKey("Luna")`, `containsEntry("Luna", 2)` o `containsOnlyKeys(…)`.

</div>

## Práctica

La clínica no tenía ninguna lista. Vas a añadir una clase, `Agenda`, y a escribir sus tests.

- [ ] Abre tu copia de la clínica, en la rama `tutorial/assertj`, con la práctica del 03 hecha. `./mvnw test` da 20 en verde.
- [ ] Crea `Agenda` en `src/main/java/dev/javacadabra/clinica/dominio/modelo/`. Cópiala tal cual.

  ```java
  package dev.javacadabra.clinica.dominio.modelo;

  import java.time.LocalDate;
  import java.time.LocalTime;
  import java.util.Comparator;
  import java.util.List;
  import java.util.Set;
  import java.util.stream.Collectors;
  import java.util.stream.Stream;

  /** Las visitas de la clínica, para consultarlas por día. */
  public class Agenda {

      private static final LocalTime APERTURA = LocalTime.of(9, 0);
      private static final int HORAS = 5;

      private final List<Visita> visitas;

      public Agenda(List<Visita> visitas) {
          this.visitas = List.copyOf(visitas);
      }

      /** Las visitas programadas de ese día, por orden de hora. */
      public List<Visita> delDia(LocalDate dia) {
          return visitas.stream()
                  .filter(Visita::estaProgramada)
                  .filter(visita -> visita.getFechaHora().toLocalDate().equals(dia))
                  .sorted(Comparator.comparing(Visita::getFechaHora))
                  .toList();
      }

      /** Las horas en punto libres de ese día, de 9:00 a 13:00. */
      public List<LocalTime> horasLibres(LocalDate dia) {
          List<LocalTime> ocupadas = delDia(dia).stream()
                  .map(visita -> visita.getFechaHora().toLocalTime())
                  .toList();
          return Stream.iterate(APERTURA, hora -> hora.plusHours(1))
                  .limit(HORAS)
                  .filter(hora -> !ocupadas.contains(hora))
                  .toList();
      }

      /** Quién tiene alguna visita, sin repetir y sin un orden fijo. */
      public Set<String> veterinarios() {
          return visitas.stream()
                  .map(Visita::getVeterinario)
                  .collect(Collectors.toSet());
      }
  }
  ```

- [ ] Crea `AgendaTest` en `src/test/java/dev/javacadabra/clinica/dominio/modelo/` con estos datos. Los imports que falten los añadirás al escribir los tests. Fíjate en tres cosas: las visitas se guardan desordenadas, la limpieza de las 10:00 está cancelada y hay una del martes.

  ```java
  package dev.javacadabra.clinica.dominio.modelo;

  import java.time.LocalDate;
  import java.time.LocalDateTime;
  import java.util.List;

  import org.junit.jupiter.api.BeforeEach;

  class AgendaTest {

      private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);
      private static final LocalDate LUNES = LocalDate.of(2027, 1, 18);
      private static final LocalDate MARTES = LUNES.plusDays(1);

      private final Visita vacuna = visita("Dra. Ruiz", LUNES.atTime(9, 0), "Vacuna");
      private final Visita limpieza = visita("Dr. Gil", LUNES.atTime(10, 0), "Limpieza");
      private final Visita cura = visita("Dr. Gil", LUNES.atTime(11, 0), "Cura");
      private final Visita revision = visita("Dra. Ruiz", LUNES.atTime(12, 0), "Revisión");
      private final Visita delMartes = visita("Dr. Gil", MARTES.atTime(9, 0), "Vacuna");

      private final Agenda agenda = new Agenda(List.of(revision, delMartes, limpieza, vacuna, cura));

      @BeforeEach
      void cancelarLaLimpieza() {
          limpieza.cancelar(AHORA);
      }

      private static Visita visita(String veterinario, LocalDateTime fechaHora, String motivo) {
          return Visita.programar(MascotaId.nuevo(), veterinario, fechaHora, motivo, AHORA);
      }
  }
  ```

Escribe cuatro tests. Antes de elegir la aserción, piensa si puede sobrar algo y si importa el orden.

- [ ] `las_visitas_del_dia_van_por_orden_de_hora`: `agenda.delDia(LUNES)` devuelve la vacuna, la cura y la revisión.
- [ ] `un_dia_sin_visitas`: el día anterior, `LUNES.minusDays(1)`, no hay ninguna.
- [ ] `las_horas_libres_del_lunes`: `agenda.horasLibres(LUNES)` devuelve las 10:00, que quedaron libres al cancelar la limpieza, y las 13:00. Una hora se escribe `LocalTime.of(10, 0)`.
- [ ] `quien_tiene_visitas`: `agenda.veterinarios()` devuelve a la Dra. Ruiz y al Dr. Gil. Mira en `Agenda` qué tipo devuelve.
- [ ] Ejecuta `./mvnw test`: 24 en verde.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Después, rompe a propósito lo que mira cada uno (una agenda que no ordena, que incluye las canceladas o las de otro día, que ofrece una hora de más…), comprueba que falla, lee el mensaje y deshaz el cambio. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/dominio/modelo/AgendaTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class AgendaTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);
    private static final LocalDate LUNES = LocalDate.of(2027, 1, 18);
    private static final LocalDate MARTES = LUNES.plusDays(1);

    private final Visita vacuna = visita("Dra. Ruiz", LUNES.atTime(9, 0), "Vacuna");
    private final Visita limpieza = visita("Dr. Gil", LUNES.atTime(10, 0), "Limpieza");
    private final Visita cura = visita("Dr. Gil", LUNES.atTime(11, 0), "Cura");
    private final Visita revision = visita("Dra. Ruiz", LUNES.atTime(12, 0), "Revisión");
    private final Visita delMartes = visita("Dr. Gil", MARTES.atTime(9, 0), "Vacuna");

    private final Agenda agenda = new Agenda(List.of(revision, delMartes, limpieza, vacuna, cura));

    @BeforeEach
    void cancelarLaLimpieza() {
        limpieza.cancelar(AHORA);
    }

    @Test
    void las_visitas_del_dia_van_por_orden_de_hora() {
        assertThat(agenda.delDia(LUNES)).containsExactly(vacuna, cura, revision);
    }

    @Test
    void un_dia_sin_visitas() {
        assertThat(agenda.delDia(LUNES.minusDays(1))).isEmpty();
    }

    @Test
    void las_horas_libres_del_lunes() {
        assertThat(agenda.horasLibres(LUNES)).containsExactly(LocalTime.of(10, 0), LocalTime.of(13, 0));
    }

    @Test
    void quien_tiene_visitas() {
        assertThat(agenda.veterinarios()).containsExactlyInAnyOrder("Dra. Ruiz", "Dr. Gil");
    }

    private static Visita visita(String veterinario, LocalDateTime fechaHora, String motivo) {
        return Visita.programar(MascotaId.nuevo(), veterinario, fechaHora, motivo, AHORA);
    }
}
```

`containsExactly` comprueba a la vez el orden, que no falta ninguna y que no se cuelan ni la cancelada ni la del martes.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué dos cosas no mira <code>contains</code>?</summary>

Lo que sobra y el orden.

</details>

<details class="aviso pregunta">
<summary>Un filtro roto devuelve toda la lista y tu test sigue en verde. ¿Qué aserción tenías, y cuál pones?</summary>

`contains`, que deja que sobren elementos. Pon `containsExactly` o `containsExactlyInAnyOrder`.

</details>

<details class="aviso pregunta">
<summary>¿En qué se diferencian <code>containsOnly</code> y <code>containsExactlyInAnyOrder</code>?</summary>

En los repetidos: `containsOnly` los deja pasar; la otra cuenta cuántas veces está cada uno.

</details>

<details class="aviso pregunta">
<summary>Un test con <code>containsExactly</code> sobre un <code>Set.of(…)</code> falla de vez en cuando. ¿Por qué?</summary>

Porque ese conjunto no promete ningún orden. Usa `containsExactlyInAnyOrder`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>assertThat(lista).hasSize(2)</code> es mejor que <code>assertThat(lista.size()).isEqualTo(2)</code>?</summary>

Porque al fallar enseña también los elementos.

</details>

<details class="aviso pregunta">
<summary>¿Pasa <code>assertThat(List.of()).doesNotContain(&quot;Nube&quot;)</code>?</summary>

Sí. En una lista vacía nunca está lo que no quieres: comprueba también lo que sí tiene que estar.

</details>

## Para la chuleta

<img src="/img/cursos/assertj/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `.contains(a, b)` | Están; puede haber más |
| `.containsExactly(a, b)` | Solo esos, en orden |
| `…ExactlyInAnyOrder(a, b)` | Solo esos, sin orden |
| `.containsOnly(a, b)` | Solo esos, repetidos o no |
| `.doesNotContain(a)` | No está |
| `.hasSize(n)` | Cuántos hay |
| `.isEmpty()` | No hay ninguno |
| `.doesNotHaveDuplicates()` | Sin repetidos |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Aserciones de iterables y arrays](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/group-assertions/)
- Comprobado con AssertJ 3.27.7, JUnit 6.1.3 y Spring Boot 4.2.0 en la clínica: cada aserción de las tablas, los mensajes de los fallos y el recuento de tests.

</details>
