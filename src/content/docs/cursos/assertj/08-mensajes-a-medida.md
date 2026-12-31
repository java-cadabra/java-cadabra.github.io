---
title: "Mensajes a medida"
description: "Hacer que los fallos de AssertJ se entiendan solos: descripciones y mensajes propios, cómo se escriben tus objetos en los mensajes y la configuración para todos los tests."
sidebar: {"order": 8, "label": "08 · Mensajes a medida", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Elegir entre añadir una descripción (`as`) y cambiar el mensaje entero (`withFailMessage`).
- Decidir cómo se escriben tus objetos en los fallos, sin tocar su `toString()`.
- Aplicar una configuración a todos los tests del proyecto.

</div>

Un buen fallo se entiende sin abrir el código. AssertJ ya cuenta mucho, pero no conoce tus clases ni sabe por qué importa cada comprobación.

## `as` añade, `withFailMessage` sustituye

```java
assertThat(visitas.estaOcupado("Dra. Ruiz", LUNES_A_LAS_DIEZ)).isFalse();
```

```text
Expecting value to be false but was true
```

¿Qué valor? Con `as`, el [capítulo 01](/cursos/assertj/01-primeros-pasos/) le ponía un título al mensaje. `withFailMessage` lo cambia entero:

```java
assertThat(visitas.estaOcupado("Dra. Ruiz", LUNES_A_LAS_DIEZ))
        .withFailMessage("%s tendría que estar libre el %s", "Dra. Ruiz", LUNES_A_LAS_DIEZ)
        .isFalse();
```

```text
Dra. Ruiz tendría que estar libre el 2027-01-18T10:00
```

Cada `%s` se cambia por uno de los valores que van detrás. `overridingErrorMessage` hace lo mismo con otro nombre. Si pones también `as`, sale delante: `[la hora] Dra. Ruiz tendría que…`.

<div class="aviso ojo">
<p class="aviso-titulo">Te quedas sin el valor real</p>

El mensaje de AssertJ desaparece, con lo esperado y lo obtenido. En un `isEqualTo` casi siempre es peor: usa `as`. `withFailMessage` gana con `isTrue` e `isFalse`, donde no hay nada que perder.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Siempre antes de la aserción</p>

Como `as`, detrás de `isFalse()` no sirve: cuando la aserción falla, lo demás no se ejecuta. Y vale para todas las que vienen después en la cadena, así que con varias puede acabar diciendo algo que no es.

</div>

## Cómo se escribe una visita

Cuando falla `containsExactly` con visitas, el mensaje usa su `toString()`:

```text
[Visita(id=VisitaId[valor=e70a…], fechaHora=2027-01-18T09:00, estado=PROGRAMADA),
```

No dice de quién es ni para qué. Cambiar `toString()` por los tests no es buena idea: ese texto va también a los logs, y aquí deja fuera a propósito parte de los datos.

AssertJ usa una **representación**, la clase que convierte los objetos en texto para los mensajes. Puedes escribir la tuya:

```java
import org.assertj.core.presentation.StandardRepresentation;

public class ClinicaRepresentacion extends StandardRepresentation {

    @Override
    protected String fallbackToStringOf(Object objeto) {
        if (objeto instanceof Visita visita) {
            return "Visita de %s el %s (%s)".formatted(
                    visita.getVeterinario(), visita.getFechaHora(), visita.getMotivo());
        }
        return super.fallbackToStringOf(objeto);
    }
}
```

`fallbackToStringOf` se llama con los objetos que AssertJ no sabe escribir de una forma especial. Con una `Visita`, devuelves tu texto; con cualquier otra cosa, `super` hace lo de siempre.

Para una sola aserción, se pone con `withRepresentation(new ClinicaRepresentacion())`, delante. El mensaje cambia:

```text
Expecting actual:
  [Visita de Dra. Ruiz el 2027-01-18T09:00 (Vacuna),
    Visita de Dr. Gil el 2027-01-18T09:00 (Revisión)]
```

<div class="aviso ojo">
<p class="aviso-titulo">Hereda de <code>StandardRepresentation</code></p>

La guía enseña también a escribir una `Representation` desde cero y registrarla. Probada así en la 3.27.7, no se aplica a los objetos que van **dentro de una lista**, que es donde más falta hace.

</div>

<div class="aviso info">
<p class="aviso-titulo">No llega a todas partes</p>

Las líneas `element at index 0: expected "Visita(id=…"` siguen usando `toString()`, aunque registres tu representación.

</div>

## Para todos los tests

Ponerla en cada aserción sería pesado. Una clase que hereda de `Configuration` la aplica a todos:

```java
import org.assertj.core.configuration.Configuration;
import org.assertj.core.presentation.Representation;

public class ClinicaConfiguracion extends Configuration {

    @Override
    public Representation representation() {
        return new ClinicaRepresentacion();
    }
}
```

Cuidado con el import: Spring tiene otra `Configuration`, que es una anotación.

AssertJ la encuentra por un archivo de texto con un nombre fijo, en `src/test/resources/META-INF/services/org.assertj.core.configuration.Configuration`. Dentro va una línea, el nombre completo de tu clase:

```text
dev.javacadabra.clinica.ClinicaConfiguracion
```

Si la encuentra, lo dice al lanzar los tests, y enseña todos los valores:

```text
Applying configuration dev.javacadabra.clinica.ClinicaConfiguracion
- representation .................................. = ClinicaRepresentacion
…
- maxElementsForPrinting .......................... = 1000
```

Si no ves esa línea, el archivo no se llama como debe o está en otra carpeta: **no hay ningún error que te avise**.

<div class="aviso ojo">
<p class="aviso-titulo">Si lo que está mal es la clase de dentro, fallan casi todos los tests</p>

El primer fallo lo dice: `ServiceConfigurationError: … Provider dev.javacadabra.clinica.NoExiste not found`. Los demás solo dicen `Could not initialize class …ConfigurationProvider`, que despista. Busca el primero.

</div>

Hay más opciones, cada una con su método para sobrescribir:

| Método | Qué cambia | De serie |
|---|---|---|
| `maxElementsForPrinting()` | cuántos elementos de una lista se escriben | 1000 |
| `maxLengthForSingleLineDescription()` | cuánto cabe en una línea antes de partirla | 80 |
| `maxStackTraceElementsDisplayed()` | cuántas líneas de una traza se escriben | 3 |

Con `maxElementsForPrinting` a 3, una lista de ocho números sale como `[1, 2, ... 8]`.

## Práctica

Primero, que los fallos de toda la clínica digan de quién es cada visita. Después, un mensaje propio.

- [ ] Abre tu copia de la clínica, en la rama `tutorial/assertj`, con la práctica del 07 hecha. `./mvnw test` da 31 en verde.
- [ ] Mira el mensaje de ahora: en `Agenda`, quita la línea `.sorted(Comparator.comparing(Visita::getFechaHora))` y lanza `./mvnw test "-Dtest=AgendaTest#las_visitas_del_dia_van_por_orden_de_hora"`. ¿De quién es la visita que está fuera de sitio? Deja `Agenda` así de momento.
- [ ] Crea `ClinicaRepresentacion` en `src/test/java/dev/javacadabra/clinica/`. Una visita se escribe así: `Visita de Dra. Ruiz el 2027-01-18T09:00 (Vacuna)`.
- [ ] Crea `ClinicaConfiguracion` al lado y regístrala con su archivo en `src/test/resources/META-INF/services/`. Esas carpetas no existen todavía.
- [ ] Lanza otra vez el test. Busca «Applying configuration» y lee el fallo: ahora se entiende.
- [ ] Deshaz el cambio con `git restore src/main/java/dev/javacadabra/clinica/dominio/modelo/Agenda.java`. Si no habías guardado `Agenda` en un commit, vuelve a escribir la línea.
- [ ] Crea `VisitaRepositorioEnMemoriaTest` en `src/test/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/persistencia/`, con el test `una_visita_cancelada_deja_la_hora_libre`: programa una visita con la Dra. Ruiz para el 18 de enero de 2027 a las 10:00, cancélala, guárdala con `guardar` y comprueba que `estaOcupado` da `false` para ese veterinario y esa hora. Si falla, el mensaje tiene que ser «Dra. Ruiz tendría que estar libre el 2027-01-18T10:00».
- [ ] Ejecuta `./mvnw test`: 32 en verde.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Después, rompe a propósito lo que mira cada uno (una agenda que no ordena, un repositorio que cuenta las visitas canceladas: los mensajes tienen que ser los tuyos…), comprueba que falla, lee el mensaje y deshaz el cambio. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/ClinicaRepresentacion.java`:

```java
package dev.javacadabra.clinica;

import org.assertj.core.presentation.StandardRepresentation;

import dev.javacadabra.clinica.dominio.modelo.Visita;

public class ClinicaRepresentacion extends StandardRepresentation {

    @Override
    protected String fallbackToStringOf(Object objeto) {
        if (objeto instanceof Visita visita) {
            return "Visita de %s el %s (%s)".formatted(
                    visita.getVeterinario(), visita.getFechaHora(), visita.getMotivo());
        }
        return super.fallbackToStringOf(objeto);
    }
}
```

`src/test/java/dev/javacadabra/clinica/ClinicaConfiguracion.java`:

```java
package dev.javacadabra.clinica;

import org.assertj.core.configuration.Configuration;
import org.assertj.core.presentation.Representation;

public class ClinicaConfiguracion extends Configuration {

    @Override
    public Representation representation() {
        return new ClinicaRepresentacion();
    }
}
```

`src/test/resources/META-INF/services/org.assertj.core.configuration.Configuration`:

```text
dev.javacadabra.clinica.ClinicaConfiguracion
```

`src/test/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/persistencia/VisitaRepositorioEnMemoriaTest.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDateTime;

import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.dominio.modelo.MascotaId;
import dev.javacadabra.clinica.dominio.modelo.Visita;

class VisitaRepositorioEnMemoriaTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);
    private static final LocalDateTime LUNES_A_LAS_DIEZ = LocalDateTime.of(2027, 1, 18, 10, 0);

    private final VisitaRepositorioEnMemoria visitas = new VisitaRepositorioEnMemoria();

    @Test
    void una_visita_cancelada_deja_la_hora_libre() {
        Visita visita = Visita.programar(MascotaId.nuevo(), "Dra. Ruiz", LUNES_A_LAS_DIEZ, "Vacuna", AHORA);
        visita.cancelar(AHORA);
        visitas.guardar(visita);

        assertThat(visitas.estaOcupado("Dra. Ruiz", LUNES_A_LAS_DIEZ))
                .withFailMessage("%s tendría que estar libre el %s", "Dra. Ruiz", LUNES_A_LAS_DIEZ)
                .isFalse();
    }
}
```

El nombre del veterinario y la hora van dos veces, en la pregunta y en el mensaje. Si te molesta, guárdalos en constantes.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿En qué se diferencian <code>as</code> y <code>withFailMessage</code>?</summary>

`as` pone un título delante del mensaje de AssertJ. `withFailMessage` lo sustituye entero.

</details>

<details class="aviso pregunta">
<summary>¿Con qué aserciones compensa <code>withFailMessage</code>?</summary>

Con `isTrue` e `isFalse`, cuyo mensaje no dice nada. En `isEqualTo` perderías lo esperado y lo obtenido.

</details>

<details class="aviso pregunta">
<summary>Los fallos no dicen de quién es la visita. ¿Cambias su <code>toString()</code>?</summary>

No. Escribe una representación para los tests: `toString()` lo usan también los logs.

</details>

<details class="aviso pregunta">
<summary>Has escrito la configuración y los mensajes no cambian. ¿Dónde miras?</summary>

En el nombre y la carpeta del archivo de `META-INF/services`: si AssertJ no lo encuentra, no avisa. Si lo que está mal es la clase escrita dentro, sí lo notas: fallan casi todos los tests.

</details>

<details class="aviso pregunta">
<summary>¿Cómo sabes que AssertJ ha encontrado tu configuración?</summary>

Porque escribe «Applying configuration…» al lanzar los tests.

</details>

## Para la chuleta

<img src="/img/cursos/assertj/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `.withFailMessage("%s")` | Cambia todo el mensaje |
| `StandardRepresentation` | Base de la tuya |
| `fallbackToStringOf(o)` | Cómo se escribe un objeto |
| `.withRepresentation(r)` | En una sola aserción |
| `extends Configuration` | Para todos los tests |
| `META-INF/services/…` | Donde se registra |
| `maxElementsForPrinting` | Cuántos se escriben |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Sustituir el mensaje de error](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/overriding-error-message/)
- [Controlar el formato de los tipos](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/representation/)
- [Configurar AssertJ](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/configuration/)
- Comprobado con AssertJ 3.27.7, JUnit 6.1.3 y Spring Boot 4.2.0 en la clínica: los mensajes, hasta dónde llega cada representación (la guía no lo dice), los valores de serie y el recuento de tests.

</details>
