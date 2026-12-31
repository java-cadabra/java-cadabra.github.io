---
title: "Excepciones"
description: "Cómo comprobar con AssertJ que el código lanza la excepción esperada, con su mensaje y su causa, que no lanza ninguna, y los despistes que dejan pasar la excepción equivocada."
sidebar: {"order": 3, "label": "03 · Excepciones", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Comprobar que el código lanza una excepción, de qué tipo es y qué dice.
- Elegir entre `assertThatThrownBy` y `assertThatExceptionOfType`.
- Capturar una excepción para mirar también cómo ha quedado todo después.
- Llegar hasta la causa de una excepción.
- Comprobar que algo **no** lanza ninguna excepción.

</div>

Un método que rechaza un dato incorrecto también tiene que probarse. Ahí lo esperado no es un valor, sino una excepción.

## `assertThatThrownBy`

```java
import static org.assertj.core.api.Assertions.assertThatThrownBy;

assertThatThrownBy(() -> visita.cancelar(AHORA))
        .isInstanceOf(VisitaNoPermitidaExcepcion.class)
        .hasMessage("La visita ya está cancelada");
```

El código que tiene que fallar va dentro de una **lambda** (`() -> …`). Así lo ejecuta AssertJ, que recoge la excepción para que puedas comprobarla. Si no se lanza ninguna, el test falla:

```text
Expecting code to raise a throwable.
```

Si se lanza otra, el mensaje dice cuál esperabas y cuál ha llegado:

```text
Expecting actual throwable to be an instance of:
  dev.javacadabra.clinica.dominio.excepcion.VisitaNoPermitidaExcepcion
but was:
  java.lang.IllegalArgumentException: La mascota es obligatoria
```

<div class="aviso ojo">
<p class="aviso-titulo">Sin nada detrás, vale cualquier excepción</p>

`assertThatThrownBy(() -> …)` a solas comprueba que se lanza algo, sea lo que sea. Un `NullPointerException` por un despiste también lo pasa. Di siempre qué tipo esperas.

</div>

<div class="aviso consejo">
<p class="aviso-titulo">En la lambda, solo la línea que tiene que fallar</p>

Prepara los datos fuera. Si dentro hay tres líneas y falla la primera, el test puede pasar sin haber llegado a la que te interesa.

</div>

## El tipo y el mensaje

| Aserción | Pasa si… |
|---|---|
| `isInstanceOf(X.class)` | es de ese tipo **o de uno que hereda de él** |
| `isExactlyInstanceOf(X.class)` | es de ese tipo exacto |
| `hasMessage("…")` | el mensaje es ese, entero |
| `hasMessageContaining("…")` | el mensaje contiene ese texto |
| `hasMessageStartingWith("…")` | el mensaje empieza así |

El tipo solo no siempre basta. `Visita.programar` lanza `IllegalArgumentException` si falta la mascota, el veterinario o la fecha. Si el test mira solo el tipo, puede estar en verde por el motivo equivocado. El mensaje lo aclara:

```text
Expecting message to be:
  "El veterinario es obligatorio"
but was:
  "La mascota es obligatoria"
```

Usa `hasMessageContaining` cuando una parte del mensaje cambia o no te importa. Con un dato que varía, comprueba que está ese dato: `hasMessageContaining(id.toString())`.

## `assertThatExceptionOfType`

Hace lo mismo, pero empieza por el tipo:

```java
import static org.assertj.core.api.Assertions.assertThatExceptionOfType;

assertThatExceptionOfType(VisitaNoPermitidaExcepcion.class)
        .isThrownBy(() -> visita.cancelar(AHORA))
        .withMessage("La visita ya está cancelada");
```

Detrás de `isThrownBy`, las aserciones empiezan por `with` en vez de por `has`: `withMessage`, `withMessageContaining`, `withNoCause`. Cuatro excepciones muy usadas tienen su atajo: `assertThatIllegalArgumentException()`, `assertThatIllegalStateException()`, `assertThatNullPointerException()` y `assertThatIOException()`.

Elige la forma que leas mejor y usa la misma en todo el proyecto.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>isThrownBy</code> no se ejecuta nada</p>

`assertThatExceptionOfType(X.class)` a solas compila y está en verde. Es el despiste del capítulo 01: falta la parte que comprueba.

</div>

## Mirar también lo que pasa después

A veces importa cómo queda todo después del fallo. `catchThrowable` ejecuta el código y te devuelve la excepción, sin comprobar nada:

```java
import static org.assertj.core.api.Assertions.catchThrowable;

Throwable error = catchThrowable(() -> visita.cancelar(AHORA.plusDays(2)));

assertThat(error).isInstanceOf(VisitaNoPermitidaExcepcion.class);
assertThat(visita.getEstado()).isEqualTo(EstadoVisita.PROGRAMADA);
```

El test queda en tres partes: preparar, ejecutar y comprobar.

<div class="aviso ojo">
<p class="aviso-titulo"><code>catchThrowable</code> no falla si no hay excepción</p>

Devuelve `null`. Si no compruebas lo que devuelve, un código que ya no lanza nada deja el test en verde. `isInstanceOf` sí falla con un `null`.

</div>

Si necesitas los datos propios de la excepción (un código de error, por ejemplo), `catchThrowableOfType(MiExcepcion.class, () -> …)` la devuelve ya con su tipo. Falla si es de otro, pero si no se lanza ninguna también da `null`.

## La causa

Muchas excepciones envuelven a otra: «No se pudo guardar», y dentro, el motivo. Esa excepción de dentro es la **causa**. Con `cause()` pasas a ella, y lo que va detrás ya la mira a ella:

```java
assertThatThrownBy(() -> archivo.guardar(ficha))
        .hasMessage("No se pudo guardar")
        .cause()
        .isInstanceOf(IOException.class)
        .hasMessage("disco lleno");
```

Con `assertThatExceptionOfType`, ese paso se llama `havingCause()`. Si hay varias, una dentro de otra, `rootCause()` va a la última, la que lo empezó todo. Si solo te importa el tipo, bastan `hasCauseInstanceOf(…)` y `hasRootCauseInstanceOf(…)`.

## Que no lance nada

```java
import static org.assertj.core.api.Assertions.assertThatCode;

assertThatCode(() -> servicio.programar(nueva)).doesNotThrowAnyException();
```

```text
Expecting code not to raise a throwable but caught
  "dev.javacadabra.clinica.dominio.excepcion.VisitaNoPermitidaExcepcion: …"
```

También vale `assertThatNoException().isThrownBy(() -> …)`. Un test falla igual si se escapa una excepción, así que esto solo merece la pena cuando «no falla» es justo lo que quieres probar. Aquí lo es: se quiere ver que esa visita se acepta. Si te interesa lo que devuelve el método, comprueba eso, y un fallo dirá más.

## Práctica

Vas a completar `VisitaTest` y a crear `VisitaServicioTest`. Usa solo aserciones de AssertJ.

- [ ] Abre tu copia de la clínica, en la rama `tutorial/assertj`, con la práctica del 02 hecha. `./mvnw test` da 16 en verde.

**En `VisitaTest`.** Mira antes cómo están hechos `programar` y `cancelar`, en `Visita`.

- [ ] `no_se_cancela_dos_veces` ya existe y solo mira el tipo. Haz que compruebe también el mensaje: «La visita ya está cancelada».
- [ ] Test `necesita_un_veterinario`: programa una visita con un espacio (`" "`) como veterinario. Tiene que lanzar `IllegalArgumentException` con el mensaje «El veterinario es obligatorio». Usa el atajo de esa excepción.
- [ ] Test `si_no_se_puede_cancelar_sigue_programada`: crea una visita con `visitaPara(AHORA.plusDays(1))` e intenta cancelarla cuando ya ha pasado, con `AHORA.plusDays(2)`. Comprueba la excepción **y** que el estado sigue siendo `PROGRAMADA`.

**En el servicio.** `VisitaServicio` programa visitas y rechaza las que no se pueden.

- [ ] Crea `VisitaServicioTest` en `src/test/java/dev/javacadabra/clinica/aplicacion/servicio/` con este contenido. Los imports de los tests los añadirás tú. El reloj está parado en el 15 de enero de 2027:

  ```java
  package dev.javacadabra.clinica.aplicacion.servicio;

  import java.time.Clock;
  import java.time.Instant;
  import java.time.LocalDateTime;
  import java.time.ZoneOffset;
  import java.util.UUID;

  import dev.javacadabra.clinica.aplicacion.dto.NuevaVisitaDTO;
  import dev.javacadabra.clinica.aplicacion.mapper.VisitaMapper;
  import dev.javacadabra.clinica.dominio.modelo.Especie;
  import dev.javacadabra.clinica.dominio.modelo.Mascota;
  import dev.javacadabra.clinica.dominio.modelo.Propietario;
  import dev.javacadabra.clinica.infraestructura.adaptador.salida.laboratorio.LaboratorioSimulado;
  import dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.MascotaRepositorioEnMemoria;
  import dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.VisitaRepositorioEnMemoria;

  class VisitaServicioTest {

      private static final LocalDateTime LUNES_A_LAS_DIEZ = LocalDateTime.of(2027, 1, 18, 10, 0);

      private final Clock reloj = Clock.fixed(Instant.parse("2027-01-15T10:00:00Z"), ZoneOffset.UTC);
      private final MascotaRepositorioEnMemoria mascotas = new MascotaRepositorioEnMemoria();
      private final VisitaServicio servicio = new VisitaServicio(new VisitaRepositorioEnMemoria(), mascotas,
              new LaboratorioSimulado(0), new VisitaMapper(), reloj);

      private final Mascota luna = Mascota.builder()
              .nombre("Luna")
              .especie(Especie.GATO)
              .propietario(new Propietario("Ana", "600000000", "ana@example.com"))
              .build();

      private static NuevaVisitaDTO visitaCon(String veterinario, UUID mascotaId) {
          return new NuevaVisitaDTO(mascotaId, veterinario, LUNES_A_LAS_DIEZ, "Vacuna");
      }
  }
  ```

- [ ] Test `no_hay_visita_sin_mascota_registrada`: programa una visita con `visitaCon("Dra. Ruiz", …)` y un `UUID.randomUUID()` que no es de ninguna mascota. Tiene que lanzar `NoEncontradoExcepcion`, y el mensaje tiene que decir qué identificador era.
- [ ] Test `dos_veterinarios_a_la_misma_hora`: guarda a Luna con `mascotas.guardar(luna)`, programa una visita con la Dra. Ruiz y comprueba que programar otra con el Dr. Gil a la misma hora no lanza ninguna excepción. El identificador de Luna es `luna.getId().valor()`.
- [ ] Ejecuta `./mvnw test`: 20 en verde.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Después, rompe a propósito lo que mira cada uno (otro mensaje, un veterinario en blanco que se acepta, una visita que queda cancelada aunque se rechace…), comprueba que falla, lee el mensaje y deshaz el cambio. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/dominio/modelo/VisitaTest.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatIllegalArgumentException;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.assertj.core.api.Assertions.catchThrowable;

import java.time.LocalDateTime;

import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.dominio.excepcion.VisitaNoPermitidaExcepcion;

class VisitaTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);

    @Test
    void se_programa_en_el_futuro() {
        Visita visita = visitaPara(AHORA.plusDays(1));

        assertThat(visita.getEstado()).isEqualTo(EstadoVisita.PROGRAMADA);
    }

    @Test
    void una_visita_nueva_esta_programada() {
        Visita visita = visitaPara(AHORA.plusDays(1));

        assertThat(visita.estaProgramada())
                .as("la visita con %s está programada", visita.getVeterinario())
                .isTrue();
    }

    @Test
    void no_se_programa_en_el_pasado() {
        assertThatThrownBy(() -> visitaPara(AHORA.minusMinutes(1)))
                .isInstanceOf(VisitaNoPermitidaExcepcion.class);
    }

    @Test
    void no_se_cancela_dos_veces() {
        Visita visita = visitaPara(AHORA.plusDays(1));
        visita.cancelar(AHORA);

        assertThat(visita.getEstado()).isEqualTo(EstadoVisita.CANCELADA);
        assertThatThrownBy(() -> visita.cancelar(AHORA))
                .isInstanceOf(VisitaNoPermitidaExcepcion.class)
                .hasMessage("La visita ya está cancelada");
    }

    @Test
    void no_se_cancela_una_visita_que_ya_ha_empezado() {
        Visita visita = visitaPara(AHORA.plusDays(1));

        assertThatThrownBy(() -> visita.cancelar(AHORA.plusDays(1))).isInstanceOf(VisitaNoPermitidaExcepcion.class);
    }

    @Test
    void necesita_un_veterinario() {
        assertThatIllegalArgumentException()
                .isThrownBy(() -> Visita.programar(MascotaId.nuevo(), " ", AHORA.plusDays(1), "Vacuna", AHORA))
                .withMessage("El veterinario es obligatorio");
    }

    @Test
    void si_no_se_puede_cancelar_sigue_programada() {
        Visita visita = visitaPara(AHORA.plusDays(1));

        Throwable error = catchThrowable(() -> visita.cancelar(AHORA.plusDays(2)));

        assertThat(error).isInstanceOf(VisitaNoPermitidaExcepcion.class);
        assertThat(visita.getEstado()).isEqualTo(EstadoVisita.PROGRAMADA);
    }

    private static Visita visitaPara(LocalDateTime fechaHora) {
        return Visita.programar(MascotaId.nuevo(), "Dra. Ruiz", fechaHora, "Vacuna", AHORA);
    }
}
```

`src/test/java/dev/javacadabra/clinica/aplicacion/servicio/VisitaServicioTest.java`:

```java
package dev.javacadabra.clinica.aplicacion.servicio;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatExceptionOfType;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.UUID;

import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.aplicacion.dto.NuevaVisitaDTO;
import dev.javacadabra.clinica.aplicacion.mapper.VisitaMapper;
import dev.javacadabra.clinica.dominio.excepcion.NoEncontradoExcepcion;
import dev.javacadabra.clinica.dominio.modelo.Especie;
import dev.javacadabra.clinica.dominio.modelo.Mascota;
import dev.javacadabra.clinica.dominio.modelo.Propietario;
import dev.javacadabra.clinica.infraestructura.adaptador.salida.laboratorio.LaboratorioSimulado;
import dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.MascotaRepositorioEnMemoria;
import dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.VisitaRepositorioEnMemoria;

class VisitaServicioTest {

    private static final LocalDateTime LUNES_A_LAS_DIEZ = LocalDateTime.of(2027, 1, 18, 10, 0);

    private final Clock reloj = Clock.fixed(Instant.parse("2027-01-15T10:00:00Z"), ZoneOffset.UTC);
    private final MascotaRepositorioEnMemoria mascotas = new MascotaRepositorioEnMemoria();
    private final VisitaServicio servicio = new VisitaServicio(new VisitaRepositorioEnMemoria(), mascotas,
            new LaboratorioSimulado(0), new VisitaMapper(), reloj);

    private final Mascota luna = Mascota.builder()
            .nombre("Luna")
            .especie(Especie.GATO)
            .propietario(new Propietario("Ana", "600000000", "ana@example.com"))
            .build();

    @Test
    void no_hay_visita_sin_mascota_registrada() {
        UUID desconocida = UUID.randomUUID();

        assertThatExceptionOfType(NoEncontradoExcepcion.class)
                .isThrownBy(() -> servicio.programar(visitaCon("Dra. Ruiz", desconocida)))
                .withMessageContaining(desconocida.toString());
    }

    @Test
    void dos_veterinarios_a_la_misma_hora() {
        mascotas.guardar(luna);
        servicio.programar(visitaCon("Dra. Ruiz", luna.getId().valor()));

        assertThatCode(() -> servicio.programar(visitaCon("Dr. Gil", luna.getId().valor())))
                .doesNotThrowAnyException();
    }

    private static NuevaVisitaDTO visitaCon(String veterinario, UUID mascotaId) {
        return new NuevaVisitaDTO(mascotaId, veterinario, LUNES_A_LAS_DIEZ, "Vacuna");
    }
}
```

En los dos primeros también vale la otra forma. En `si_no_se_puede_cancelar_sigue_programada` puedes usar `assertThatThrownBy` y comprobar el estado en la línea siguiente.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué comprueba <code>assertThatThrownBy(() -&gt; visita.cancelar(AHORA));</code>, sin nada detrás?</summary>

Que se lanza alguna excepción, la que sea. Falta decir cuál.

</details>

<details class="aviso pregunta">
<summary>Esperas una <code>IllegalArgumentException</code> y el test está en verde, pero por otro motivo. ¿Cómo lo evitas?</summary>

Comprobando también el mensaje: varias reglas pueden lanzar el mismo tipo.

</details>

<details class="aviso pregunta">
<summary>¿En qué se diferencian <code>isInstanceOf</code> e <code>isExactlyInstanceOf</code>?</summary>

`isInstanceOf` acepta también los tipos que heredan del que pides; `isExactlyInstanceOf`, no.

</details>

<details class="aviso pregunta">
<summary>¿Qué devuelve <code>catchThrowable</code> si el código no falla?</summary>

`null`, y el test sigue. Por eso hay que comprobar lo que devuelve.

</details>

<details class="aviso pregunta">
<summary>Una excepción dice «No se pudo guardar» y el motivo está dentro. ¿Cómo lo compruebas?</summary>

Con `cause()`: las aserciones que van detrás miran la causa.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo tiene sentido <code>doesNotThrowAnyException</code>?</summary>

Cuando lo que pruebas es justo eso, que algo se acepta. Si el método devuelve un resultado, mejor comprueba el resultado.

</details>

## Para la chuleta

<img src="/img/cursos/assertj/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="334" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `assertThatThrownBy(…)` | Lanza alguna excepción |
| `.isInstanceOf(X.class)` | De ese tipo |
| `.hasMessage("…")` | Mensaje exacto |
| `.hasMessageContaining(t)` | El mensaje lo contiene |
| `assertThatExceptionOfType` | Empieza por el tipo |
| `.isThrownBy(() -> …)` | Ejecuta el código |
| `catchThrowable(() -> …)` | La devuelve, o null |
| `.cause()` | Pasa a la causa |
| `doesNotThrowAnyException` | No lanza nada |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Aserciones de excepciones](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/exception-assertions/)
- Comprobado con AssertJ 3.27.7, JUnit 6.1.3 y Spring Boot 4.2.0 en la clínica: los mensajes de los fallos, los avisos y el recuento de tests.

</details>
