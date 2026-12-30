---
title: "Etiquetas, orden y timeouts"
description: "Separar los tests lentos de los rápidos, descubrir los que dependen del orden y no quedarse esperando para siempre."
sidebar: {"order": 8, "label": "08 · Etiquetas, orden y timeouts", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Etiquetar los tests y elegir desde Maven cuáles se ejecutan.
- Crear tu propia anotación.
- Descubrir los tests que solo pasan en un orden.
- Poner un límite de tiempo a los tests.
- Configurar JUnit en un archivo.

</div>

## Etiquetar: `@Tag`

En el capítulo 07 dejaste fuera un test lento con una propiedad. Si tienes varios, es más cómodo ponerles una **etiqueta** y decidir al lanzar. Va en un test o en toda la clase, y puede haber varias:

```java
@Tag("informes")
@Test
void genera_el_informe_anual() {
    // …
}
```

Desde Maven se eligen con `groups` y `excludedGroups`:

```bash
./mvnw test -Dgroups=informes
```

```bash
./mvnw test -DexcludedGroups=informes
```

Los que se quedan fuera no salen como omitidos: es como si no existieran. Las etiquetas se combinan con `&` (y), `|` (o) y `!` (no), entre comillas: `-Dgroups='informes & !lento'`.

<div class="aviso ojo">
<p class="aviso-titulo">Una etiqueta mal escrita no avisa</p>

Con `@Tag("infromes")`, ese test no sale al pedir `informes`, y tampoco se queda fuera al excluirlos. Por eso conviene escribir la etiqueta una sola vez, en una anotación tuya.

</div>

### Tu propia anotación

Una anotación puede llevar otras dentro. JUnit la trata como si pusieras las de dentro, y se llama **anotación compuesta**:

```java
@Target({ElementType.TYPE, ElementType.METHOD})
@Retention(RetentionPolicy.RUNTIME)
@Tag("informes")
public @interface Informe {
}
```

Ahora basta con `@Informe`, y si te equivocas al escribirla no compila. `@Target` dice dónde se puede poner, aquí en clases y métodos. `@Retention(RUNTIME)` hace que JUnit la vea al ejecutar: sin ella, no hace nada.

## El orden no debería importar

JUnit ejecuta los métodos siempre en el mismo orden, pero **a propósito no dice cuál**. Un test unitario no debería depender de otro. El problema es que, si depende, puedes tardar meses en enterarte: hasta que añades o renombras un test.

Para descubrirlo, pide un orden **aleatorio**:

```java
@TestMethodOrder(MethodOrderer.Random.class)
class RecetasTest {
```

Cada vez sale un orden distinto. Si un test pasa unas veces y otras no, depende de los demás.

<div class="aviso consejo">
<p class="aviso-titulo">Repetir un orden que ha fallado</p>

El orden aleatorio sale de una **semilla**, un número. Con la misma semilla sale el mismo orden: `-Djunit.jupiter.execution.order.random.seed=2`. Si no la pones, JUnit elige una y Maven no la enseña. Para poder repetir un fallo, prueba tú con varias, 1, 2, 3…, hasta que una falle.

</div>

A veces el orden sí importa, como en un test que recorre la aplicación paso a paso. Entonces se escribe:

```java
@TestMethodOrder(MethodOrderer.OrderAnnotation.class)
class AltaDeMascotaTest {

    @Test
    @Order(1)
    void rellena_el_formulario() { … }

    @Test
    @Order(2)
    void recibe_la_confirmacion() { … }
}
```

Sin `@TestMethodOrder`, los `@Order` no hacen nada. Es para casos especiales: si el primer paso falla, los siguientes fallan también y cuesta ver por qué.

## Un límite de tiempo: `@Timeout`

Un test que espera algo que no llega puede dejar el build parado para siempre. Con `@Timeout`, falla al pasar ese tiempo, en segundos si no dices otra cosa:

```java
@Test
@Timeout(5)
void responde_a_tiempo() {
    // …
}
```

```text
responde_a_tiempo() timed out after 5 seconds
```

Para otra unidad: `@Timeout(value = 500, unit = TimeUnit.MILLISECONDS)`. En la clase vale para todos sus tests, pero **no para `@BeforeEach` ni los demás métodos de preparación**, que necesitan el suyo.

<div class="aviso ojo">
<p class="aviso-titulo">JUnit interrumpe, no obliga</p>

Al pasar el tiempo, JUnit *interrumpe* el hilo del test. `Thread.sleep` y casi todas las esperas de Java paran al recibirlo. Un bucle que no lo mire sigue hasta terminar. Para esos casos está `threadMode = ThreadMode.SEPARATE_THREAD`, que ejecuta el test en otro hilo; con Spring puede dar problemas, porque guarda cosas, como la transacción, en el hilo del test.

</div>

<div class="aviso info">
<p class="aviso-titulo">No es para medir rendimiento</p>

El tiempo depende de la máquina y de lo ocupada que esté. Pon un límite holgado: sirve para no quedarse colgado.

</div>

## Configurarlo para todos

En lugar de repetir anotaciones, puedes cambiar lo que JUnit hace por defecto en `src/test/resources/junit-platform.properties`:

```properties
junit.jupiter.testmethod.order.default = org.junit.jupiter.api.MethodOrderer$Random
junit.jupiter.execution.timeout.default = 10 s
```

Se aplica en Maven y en el IDE. El timeout por defecto sí incluye los `@BeforeEach`. Una anotación en el test gana al archivo, y una opción `-D` al lanzar, también.

Si paras un test con el depurador, el timeout seguiría contando. Con `junit.jupiter.execution.timeout.mode = disabled_on_debug` no se aplica mientras depuras.

## Práctica

**Los lentos, aparte**:

- [ ] Crea la anotación `@Lento` en el paquete `dev.javacadabra.clinica`, dentro de `src/test/java`. Pone la etiqueta `lento` y vale para clases y métodos.
- [ ] Úsala en `ClinicaApplicationTests`, que arranca Spring, y en `no_repite_numeros_a_fondo`, en lugar de la condición del capítulo 07.
- [ ] Lanza `./mvnw test -DexcludedGroups=lento` y después `-Dgroups=lento`.

**Un test que depende de otro.** Copia esta clase junto a `VisitaRepositorioEnMemoriaTest`. Pasa siempre, pero tiene una trampa:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia;

import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.dominio.modelo.Especie;
import dev.javacadabra.clinica.dominio.modelo.Mascota;
import dev.javacadabra.clinica.dominio.modelo.MascotaId;
import dev.javacadabra.clinica.dominio.modelo.Propietario;

class MascotaRepositorioEnMemoriaTest {

    private static final MascotaRepositorioEnMemoria mascotas = new MascotaRepositorioEnMemoria();
    private static final Mascota LUNA = Mascota.builder()
            .id(MascotaId.nuevo())
            .nombre("Luna")
            .especie(Especie.GATO)
            .propietario(new Propietario("Ana", "600000000", null))
            .build();

    @Test
    void guarda_una_mascota() {
        mascotas.guardar(LUNA);

        assertSame(LUNA, mascotas.buscarPorId(LUNA.getId()).orElseThrow());
    }

    @Test
    void encuentra_la_guardada() {
        assertTrue(mascotas.buscarPorId(LUNA.getId()).isPresent());
    }

    @Test
    void no_encuentra_otra() {
        assertTrue(mascotas.buscarPorId(MascotaId.nuevo()).isEmpty());
    }
}
```

- [ ] Lánzala: tres en verde.
- [ ] Crea `src/test/resources/junit-platform.properties` con el orden aleatorio para los métodos y también para las clases (`junit.jupiter.testclass.order.default`, con `org.junit.jupiter.api.ClassOrderer$Random`).
- [ ] Lánzala varias veces, hasta que falle. ¿Qué test depende de cuál?
- [ ] Arréglala: cada test empieza con un repositorio vacío y prepara lo suyo.
- [ ] En `no_encuentra_otra`, guarda antes a Luna. En un repositorio vacío nunca se encuentra nada, y el test pasaría aunque la búsqueda estuviera mal.

**Que nada se quede colgado**:

- [ ] Añade al archivo un límite de 5 segundos para todos los métodos, que no se aplique al depurar.
- [ ] Pruébalo: en `LaboratorioSimulado`, añade una espera de un minuto justo después de la línea de `incrementAndGet()`. Lanza `LaboratorioSimuladoTest`: sus seis tests fallan a los 5 segundos cada uno.

  ```java
  try {
      Thread.sleep(60_000);
  } catch (InterruptedException e) {
      throw new IllegalStateException(e);
  }
  ```

- [ ] Deshaz el cambio:

  ```bash
  git restore src/main/java/dev/javacadabra/clinica/infraestructura/adaptador/salida/laboratorio/LaboratorioSimulado.java
  ```

Para terminar:

- [ ] Ejecuta `./mvnw test`: 583 tests, 2 omitidos. Sin los lentos son 81.
- [ ] Comprueba que `MascotaRepositorioEnMemoriaTest` pasa con varios órdenes: lánzala con `-Djunit.jupiter.execution.order.random.seed=1`, y después con 2, 3, 4, 5 y 6. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`Lento.java`, en `src/test/java/dev/javacadabra/clinica/`:

```java
package dev.javacadabra.clinica;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

import org.junit.jupiter.api.Tag;

/** Para los tests que tardan: se dejan fuera con -DexcludedGroups=lento. */
@Target({ElementType.TYPE, ElementType.METHOD})
@Retention(RetentionPolicy.RUNTIME)
@Tag("lento")
public @interface Lento {
}
```

En `ClinicaApplicationTests`, `@Lento` va encima de `@SpringBootTest`. En `LaboratorioConcurrenteTest`, con `import dev.javacadabra.clinica.Lento;`:

```java
@RepeatedTest(500)
@Lento
void no_repite_numeros_a_fondo() {
    assertEquals(10, numerosDistintos());
}
```

`junit-platform.properties`:

```properties
junit.jupiter.testmethod.order.default = org.junit.jupiter.api.MethodOrderer$Random
junit.jupiter.testclass.order.default = org.junit.jupiter.api.ClassOrderer$Random
junit.jupiter.execution.timeout.default = 5 s
junit.jupiter.execution.timeout.mode = disabled_on_debug
```

`MascotaRepositorioEnMemoriaTest.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia;

import static org.junit.jupiter.api.Assertions.assertSame;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.dominio.modelo.Especie;
import dev.javacadabra.clinica.dominio.modelo.Mascota;
import dev.javacadabra.clinica.dominio.modelo.MascotaId;
import dev.javacadabra.clinica.dominio.modelo.Propietario;

class MascotaRepositorioEnMemoriaTest {

    private static final Mascota LUNA = Mascota.builder()
            .id(MascotaId.nuevo())
            .nombre("Luna")
            .especie(Especie.GATO)
            .propietario(new Propietario("Ana", "600000000", null))
            .build();

    private final MascotaRepositorioEnMemoria mascotas = new MascotaRepositorioEnMemoria();

    @Test
    void guarda_una_mascota() {
        mascotas.guardar(LUNA);

        assertSame(LUNA, mascotas.buscarPorId(LUNA.getId()).orElseThrow());
    }

    @Test
    void encuentra_la_guardada() {
        mascotas.guardar(LUNA);

        assertTrue(mascotas.buscarPorId(LUNA.getId()).isPresent());
    }

    @Test
    void no_encuentra_otra() {
        mascotas.guardar(LUNA);

        assertTrue(mascotas.buscarPorId(MascotaId.nuevo()).isEmpty());
    }
}
```

El repositorio era `static`, así que los tres tests compartían el mismo, y `encuentra_la_guardada` contaba con que `guarda_una_mascota` ya se hubiera ejecutado. Sin `static`, cada test tiene el suyo: JUnit crea un objeto de la clase por test.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿En qué se diferencia un test excluido por su etiqueta de uno con <code>@Disabled</code>?</summary>

El desactivado sale como omitido, con su motivo. El excluido no aparece en el informe.

</details>

<details class="aviso pregunta">
<summary>Has creado <code>@Rapido</code> con <code>@Tag(&quot;rapido&quot;)</code> dentro, y Maven no encuentra ningún test. ¿Qué miras?</summary>

Que la anotación lleve `@Retention(RetentionPolicy.RUNTIME)`. Sin ella, JUnit no la ve.

</details>

<details class="aviso pregunta">
<summary>Has puesto <code>@Order</code> en los tests y se siguen ejecutando en otro orden. ¿Qué falta?</summary>

`@TestMethodOrder(MethodOrderer.OrderAnnotation.class)` en la clase.

</details>

<details class="aviso pregunta">
<summary>Un test falla solo con el orden aleatorio. ¿Quitas el orden aleatorio?</summary>

No. El orden ha descubierto un problema: ese test depende de otro. Haz que prepare lo que necesita.

</details>

<details class="aviso pregunta">
<summary>Has puesto <code>@Timeout(2)</code> en la clase y un <code>@BeforeEach</code> se queda colgado. ¿Por qué no salta?</summary>

Porque el de la clase no se aplica a los métodos de preparación. Pon otro en ese método, o un timeout por defecto en el archivo.

</details>

## Para la chuleta

<img src="/img/cursos/junit/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@Tag("lento")` | Etiqueta un test |
| `-DexcludedGroups=lento` | Deja fuera la etiqueta |
| `-Dgroups=lento` | Solo esa etiqueta |
| `@TestMethodOrder(…)` | Orden de los métodos |
| `MethodOrderer.Random` | Orden al azar |
| `@Timeout(5)` | Falla a los 5 segundos |
| `junit-platform.properties` | Configura JUnit |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Etiquetado y filtrado](https://docs.junit.org/6.1.3/writing-tests/tagging-and-filtering.html)
- [Orden de ejecución de los tests](https://docs.junit.org/6.1.3/writing-tests/test-execution-order.html)
- [Timeouts](https://docs.junit.org/6.1.3/writing-tests/timeouts.html)
- Oficiales y en inglés: [expresiones de etiquetas](https://docs.junit.org/6.1.3/running-tests/tags.html), [Maven](https://docs.junit.org/6.1.3/running-tests/build-support.html) y [parámetros de configuración](https://docs.junit.org/6.1.3/running-tests/configuration-parameters.html).
- Comprobado con JUnit 6.1.3 y Maven en la clínica: el mensaje del timeout, que la semilla repite el orden y que los tests excluidos no se cuentan.

</details>
