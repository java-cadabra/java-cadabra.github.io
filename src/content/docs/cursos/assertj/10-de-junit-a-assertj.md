---
title: "De JUnit a AssertJ"
description: "Pasar a AssertJ los tests que ya existen: convertirlos con OpenRewrite, repasar a mano lo que la herramienta no mejora y encontrar con SpotBugs las aserciones olvidadas."
sidebar: {"order": 10, "label": "10 · De JUnit a AssertJ", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Convertir tests de JUnit a AssertJ sin escribirlos otra vez.
- Repasar lo convertido: qué deja a medias una herramienta.
- Encontrar los `assertThat` sin aserción que lleves meses arrastrando.
- Decidir qué merece la pena migrar.

</div>

Hasta ahora has escrito los tests con AssertJ desde el principio. Muchos proyectos ya tienen tests, y usan `assertEquals`. En este capítulo conviertes uno sin escribirlo otra vez.

## Qué cambia

| Con JUnit | Con AssertJ |
|---|---|
| `assertEquals(esperado, real)` | `assertThat(real).isEqualTo(esperado)` |
| `assertTrue(x)` | `assertThat(x).isTrue()` |
| `assertNull(x)` | `assertThat(x).isNull()` |
| `assertEquals(2, lista.size())` | `assertThat(lista).hasSize(2)`, a mano |
| `assertThrows(X.class, () -> …)` | `assertThatExceptionOfType(X.class).isThrownBy(() -> …)` |

El peligro está en la primera fila: el orden se invierte. A mano, y con cien tests, es fácil equivocarse.

## Convertir con OpenRewrite

**OpenRewrite** cambia código siguiendo recetas. Entiende Java, no solo busca y reemplaza texto, así que coloca bien los valores y arregla los imports. La receta `JUnitToAssertj` pasa las aserciones de JUnit a AssertJ, y se lanza sin tocar el `pom.xml`:

```bash
./mvnw org.openrewrite.maven:rewrite-maven-plugin:6.46.1:run -Drewrite.recipeArtifactCoordinates=org.openrewrite.recipe:rewrite-testing-frameworks:3.44.0 -Drewrite.activeRecipes=org.openrewrite.java.testing.assertj.JUnitToAssertj
```

La guía de AssertJ propone además unos scripts que buscan y reemplazan texto. Sirven para casos sencillos, pero no entienden el código.

<div class="aviso ojo">
<p class="aviso-titulo">Hay otra receta, y toca más de la cuenta</p>

`org.openrewrite.java.testing.assertj.Assertj`, sin «JUnitTo», también reescribe tests que ya usan AssertJ. En la clínica cambia tres de los capítulos anteriores, y donde había una cadena en tres líneas deja una sola, muy larga.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Antes, un commit</p>

La receta escribe sobre tus archivos. Con todo guardado, `git diff` te enseña exactamente qué ha cambiado, y `git restore` lo deshace.

</div>

## Lo que hay que repasar a mano

La herramienta traduce; no mejora. Esto es lo que deja en el test de la práctica:

**Una lista, elemento a elemento.** Convierte cada línea por separado:

```java
assertThat(delLunes.size()).isEqualTo(2);
assertThat(delLunes.get(0).getMotivo()).isEqualTo("Vacuna");
assertThat(delLunes.get(1).getMotivo()).isEqualTo("Cura");
```

Son tres comprobaciones que caben en una, y el fallo enseña todos los motivos:

```java
assertThat(agenda.delDia(LUNES))
        .extracting(Visita::getMotivo)
        .containsExactly("Vacuna", "Cura");
```

**Lo real y lo esperado, al revés.** Quien escribió `assertEquals(vacuna.getFechaHora(), LUNES.atTime(9, 0))` puso los valores en el orden contrario. El test pasaba, y nadie se enteró. La receta se fía, y queda `assertThat(LUNES.atTime(9, 0)).isEqualTo(vacuna.getFechaHora())`: también pasa, pero al fallar llama «esperada» a la hora equivocada. Dale la vuelta.

**La excepción, en una variable.** Convierte `assertThrows` así, en una línea muy larga y seguido de una segunda aserción:

```java
VisitaNoPermitidaExcepcion error = assertThatExceptionOfType(VisitaNoPermitidaExcepcion.class)
        .isThrownBy(() -> cura.cancelar(AHORA)).actual();
assertThat(error.getMessage().contains("ya está cancelada")).isTrue();
```

El mensaje se comprueba en la misma cadena, con `withMessageContaining(…)`, y la variable sobra.

Y repasar es buen momento para ver qué **no se comprobaba**: un `assertThrows` que solo mira el tipo, por ejemplo.

## Buscar aserciones olvidadas

Con AssertJ hay un error que JUnit no permitía: `assertThat(x)` sin nada detrás. **SpotBugs** analiza el código compilado y lo encuentra:

```bash
./mvnw test-compile com.github.spotbugs:spotbugs-maven-plugin:4.10.5.0:check -Dspotbugs.includeTests=true -Dspotbugs.onlyAnalyze=dev.javacadabra.clinica.dominio.modelo.VisitaEnAgendaTest -Dspotbugs.threshold=Low
```

```text
Low: Return value of org.assertj.core.api.Assertions.assertThat(boolean) ignored in …VisitaEnAgendaTest.nace_programada() … RV_RETURN_VALUE_IGNORED
```

`includeTests` hace que mire también los tests, y `onlyAnalyze` lo limita a una clase; sin esa opción, las mira todas.

<div class="aviso ojo">
<p class="aviso-titulo">Con los valores de serie, se calla lo principal</p>

Para SpotBugs, un `assertThat(x)` a solas es un aviso leve: sin `-Dspotbugs.threshold=Low` no sale, y crees que está todo bien. Una cadena que acaba en `extracting(…)` o en `as(…)` sí sale siempre. A cambio, con `Low` salen también avisos de otras cosas, sobre todo si miras el proyecto entero.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Hay despistes que tampoco ve</p>

Encuentra `assertThat(x)`, `assertThatExceptionOfType(X.class)` o una cadena que acaba en `extracting(…)`. En la prueba para este capítulo **no** vio unas `SoftAssertions` sin `assertAll()`. Romper el código a propósito sigue siendo la mejor comprobación.

</div>

## ¿Hay que migrarlo todo?

No. Los dos estilos conviven: un test con `assertEquals` que está bien no da ningún problema. Convierte una clase cuando vayas a tocarla, o un módulo entero en un commit aparte, sin mezclarlo con otros cambios. Y en los tests nuevos, un solo estilo.

## Práctica

Un test de la clínica escrito con JUnit, para convertirlo, mejorarlo y buscarle un olvido.

- [ ] Abre tu copia de la clínica, en la rama `tutorial/assertj`, con la práctica del 09 hecha. `./mvnw test` da 34 en verde.
- [ ] Crea `VisitaEnAgendaTest` en `src/test/java/dev/javacadabra/clinica/dominio/modelo/` y copia esto tal cual:

  ```java
  package dev.javacadabra.clinica.dominio.modelo;

  import static org.junit.jupiter.api.Assertions.assertEquals;
  import static org.junit.jupiter.api.Assertions.assertNotNull;
  import static org.junit.jupiter.api.Assertions.assertThrows;
  import static org.junit.jupiter.api.Assertions.assertTrue;

  import java.time.LocalDate;
  import java.time.LocalDateTime;
  import java.util.List;

  import org.junit.jupiter.api.Test;

  import dev.javacadabra.clinica.dominio.excepcion.VisitaNoPermitidaExcepcion;

  class VisitaEnAgendaTest {

      private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);
      private static final LocalDate LUNES = LocalDate.of(2027, 1, 18);

      private final Visita vacuna = visita(MascotaId.nuevo(), LUNES.atTime(9, 0), "Vacuna");
      private final Visita cura = visita(MascotaId.nuevo(), LUNES.atTime(11, 0), "Cura");
      private final Agenda agenda = new Agenda(List.of(cura, vacuna));

      @Test
      void salen_por_orden_de_hora() {
          List<Visita> delLunes = agenda.delDia(LUNES);

          assertEquals(2, delLunes.size());
          assertEquals("Vacuna", delLunes.get(0).getMotivo());
          assertEquals("Cura", delLunes.get(1).getMotivo());
      }

      @Test
      void nace_programada() {
          assertNotNull(vacuna.getId());
          assertEquals(EstadoVisita.PROGRAMADA, vacuna.getEstado());
      }

      @Test
      void guarda_la_fecha_y_la_hora() {
          assertEquals(vacuna.getFechaHora(), LUNES.atTime(9, 0));
      }

      @Test
      void al_cancelarla_sale_de_la_agenda() {
          cura.cancelar(AHORA);

          assertEquals(List.of(vacuna), agenda.delDia(LUNES));
      }

      @Test
      void no_se_cancela_dos_veces() {
          cura.cancelar(AHORA);

          VisitaNoPermitidaExcepcion error = assertThrows(VisitaNoPermitidaExcepcion.class, () -> cura.cancelar(AHORA));
          assertTrue(error.getMessage().contains("ya está cancelada"));
      }

      @Test
      void necesita_una_mascota() {
          assertThrows(IllegalArgumentException.class, () -> visita(null, LUNES.atTime(9, 0), "Vacuna"));
      }

      private static Visita visita(MascotaId mascota, LocalDateTime fechaHora, String motivo) {
          return Visita.programar(mascota, "Dra. Ruiz", fechaHora, motivo, AHORA);
      }
  }
  ```

- [ ] Lanza los tests, 40 en verde, y **haz un commit**.

**Convierte.**

- [ ] Lanza la orden de OpenRewrite desde la carpeta del proyecto. La primera vez descarga unas cuantas dependencias y puede tardar un par de minutos.
- [ ] Mira el resultado con `git diff` y vuelve a lanzar los tests: siguen los 40 en verde. Solo tiene que haber cambiado esa clase.

**Mejora a mano.**

- [ ] `salen_por_orden_de_hora`: una sola cadena, con los motivos en orden.
- [ ] `guarda_la_fecha_y_la_hora`: lo real, dentro de `assertThat`.
- [ ] `no_se_cancela_dos_veces`: el tipo y el mensaje, en una cadena y sin variable.
- [ ] `necesita_una_mascota`: `IllegalArgumentException` salta por varios motivos. Comprueba que es este: «La mascota es obligatoria».

**Busca el olvido.**

- [ ] Añade esta línea al final de `nace_programada`, tal cual, y lanza los tests: siguen en verde.

  ```java
  assertThat(vacuna.estaProgramada());
  ```

- [ ] Lanza la orden de SpotBugs. Acaba en `BUILD FAILURE` y dice en qué línea está el problema.
- [ ] Completa la aserción: una visita recién creada está programada. Lanza SpotBugs otra vez: ya no se queja.
- [ ] Lanza los tests por última vez: 40 en verde.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Después, rompe a propósito lo que mira cada uno (una agenda que no ordena, otra hora, otro mensaje en las excepciones…), comprueba que falla, lee el mensaje y deshaz el cambio. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/dominio/modelo/VisitaEnAgendaTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatExceptionOfType;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.dominio.excepcion.VisitaNoPermitidaExcepcion;

class VisitaEnAgendaTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);
    private static final LocalDate LUNES = LocalDate.of(2027, 1, 18);

    private final Visita vacuna = visita(MascotaId.nuevo(), LUNES.atTime(9, 0), "Vacuna");
    private final Visita cura = visita(MascotaId.nuevo(), LUNES.atTime(11, 0), "Cura");
    private final Agenda agenda = new Agenda(List.of(cura, vacuna));

    @Test
    void salen_por_orden_de_hora() {
        assertThat(agenda.delDia(LUNES))
                .extracting(Visita::getMotivo)
                .containsExactly("Vacuna", "Cura");
    }

    @Test
    void nace_programada() {
        assertThat(vacuna.getId()).isNotNull();
        assertThat(vacuna.getEstado()).isEqualTo(EstadoVisita.PROGRAMADA);
        assertThat(vacuna.estaProgramada()).isTrue();
    }

    @Test
    void guarda_la_fecha_y_la_hora() {
        assertThat(vacuna.getFechaHora()).isEqualTo(LUNES.atTime(9, 0));
    }

    @Test
    void al_cancelarla_sale_de_la_agenda() {
        cura.cancelar(AHORA);

        assertThat(agenda.delDia(LUNES)).containsExactly(vacuna);
    }

    @Test
    void no_se_cancela_dos_veces() {
        cura.cancelar(AHORA);

        assertThatExceptionOfType(VisitaNoPermitidaExcepcion.class)
                .isThrownBy(() -> cura.cancelar(AHORA))
                .withMessageContaining("ya está cancelada");
    }

    @Test
    void necesita_una_mascota() {
        assertThatExceptionOfType(IllegalArgumentException.class)
                .isThrownBy(() -> visita(null, LUNES.atTime(9, 0), "Vacuna"))
                .withMessage("La mascota es obligatoria");
    }

    private static Visita visita(MascotaId mascota, LocalDateTime fechaHora, String motivo) {
        return Visita.programar(mascota, "Dra. Ruiz", fechaHora, motivo, AHORA);
    }
}
```

En `al_cancelarla_sale_de_la_agenda` también vale dejar el `isEqualTo(List.of(vacuna))` de la receta. `containsExactly` dice además qué sobra.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuál es el error más fácil al pasar <code>assertEquals</code> a mano?</summary>

Dejar los valores en el mismo orden. En AssertJ, el real va en `assertThat` y el esperado, en la aserción.

</details>

<details class="aviso pregunta">
<summary>OpenRewrite ha convertido todo y los tests están en verde. ¿Has terminado?</summary>

No. Queda repasar: listas comprobadas elemento a elemento, valores al revés y excepciones en variables.

</details>

<details class="aviso pregunta">
<summary>¿Qué haces antes de lanzar una receta?</summary>

Un commit, para ver con `git diff` qué ha cambiado y poder deshacerlo.

</details>

<details class="aviso pregunta">
<summary>SpotBugs no da avisos en tus tests. ¿Qué compruebas?</summary>

Que mira los tests (`includeTests`) y que el umbral es `Low`. Con los valores de serie, un `assertThat(x)` olvidado no sale.

</details>

<details class="aviso pregunta">
<summary>¿Hay que convertir todos los tests antiguos?</summary>

No. Un `assertEquals` correcto no molesta. Conviértelos cuando vayas a tocarlos, o en un commit aparte.

</details>

## Para la chuleta

<img src="/img/cursos/assertj/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `rewrite-maven-plugin` | Convierte desde JUnit |
| `JUnitToAssertj` | La receta |
| `git diff` | Repasar lo convertido |
| `assertThat(real)` | Lo real, siempre aquí |
| `spotbugs:check` | Busca aserciones olvidadas |
| `spotbugs.threshold=Low` | Sin esto, avisa a medias |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Migrar aserciones](https://docs.assertj.dev/assertj-core/3.27/migration/)
- [Evitar usos incorrectos](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/incorrect-usage/)
- Comprobado en la clínica con AssertJ 3.27.7, OpenRewrite 6.46.1 (recetas 3.44.0) y SpotBugs 4.10.5.0: lo que convierte cada receta, lo que encuentra cada análisis y el recuento de tests. La guía llama al aviso de SpotBugs `RV_RETURN_VALUE_IGNORED_INFERRED`; el que sale es `RV_RETURN_VALUE_IGNORED`.

</details>
