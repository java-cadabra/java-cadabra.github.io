---
title: "Llevarlo a sistema-reservas-viaje"
description: "Los primeros tests del dominio de un proyecto real: por dónde empezar, qué mirar antes y qué hacer con los errores que aparecen."
sidebar: {"order": 11, "label": "11 · Llevarlo a sistema-reservas-viaje", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Preparar un proyecto que ya existe para añadirle tests.
- Elegir por dónde empezar cuando casi no hay ninguno.
- Escribir tests con el estilo del proyecto.
- Qué hacer cuando un test descubre un error.

</div>

En la clínica el camino estaba marcado. En un proyecto real nadie te dice qué probar. `sistema-reservas-viaje` reserva vuelos, hoteles y coches con seis servicios y Camunda, y su README lo dice claro: casi todo está todavía sin tests.

## Antes de escribir nada

Tres comprobaciones que ahorran disgustos.

**¿Se ejecutan los tests que hay?** Si el build ya falla antes de empezar, no sabrás si lo has roto tú. En un proyecto con varios módulos, `-pl` elige uno:

```bash
./mvnw test -pl servicio-reservas
```

**¿Qué versión de JUnit usa?** Este proyecto usa la **6.0.3**, la que trae su Spring Boot, y la clínica la 6.1.3. Para lo de este capítulo da igual. Puedes verla con:

```bash
./mvnw dependency:list -pl servicio-reservas -DincludeGroupIds=org.junit.jupiter
```

**¿Qué ejecuta Maven?** El `pom.xml` de `servicio-reservas` separa los tests por el nombre: los que acaban en `Test` se lanzan con `test`, y los que acaban en `IT` (de *integration test*), con `verify`. Si pones otro nombre, puede que tu test no se ejecute nunca.

## Por dónde empezar

No hace falta probarlo todo. Da más resultado, y es un consejo de este tutorial, empezar por el código que cumple estas tres cosas:

1. **Tiene reglas**: condiciones, límites, cálculos. Una clase que solo guarda datos puede esperar.
2. **Se prueba con `new`**: sin Spring, sin base de datos y sin Camunda.
3. **Hace daño si falla**: dinero, cancelaciones, fechas.

En una arquitectura hexagonal, eso es el **dominio**. Aquí hay dos buenos candidatos en `servicio-reservas`: `PrecioReserva`, que suma y aplica descuentos, y `EstadoReserva`, que decide si una reserva se puede cancelar.

## Escribir como el resto del proyecto

Los tests que ya hay usan **AssertJ** y `@DisplayName`. Sigue ese estilo, aunque en la clínica usaras las aserciones de JUnit: dos estilos mezclados cuestan más de leer.

| Con JUnit | Con AssertJ |
|---|---|
| `assertEquals(esperado, obtenido)` | `assertThat(obtenido).isEqualTo(esperado)` |
| `assertNotEquals(a, b)` | `assertThat(b).isNotEqualTo(a)` |
| `assertTrue(x)` | `assertThat(x).isTrue()` |
| `assertThrows(…)` | `assertThatIllegalArgumentException().isThrownBy(…)` |

Fíjate en el orden: en AssertJ, primero va lo obtenido. A `isThrownBy(…)` se le puede añadir `.withMessage("…")` para comprobar el mensaje.

<div class="aviso info">
<p class="aviso-titulo">AssertJ no sustituye a JUnit</p>

JUnit ejecuta los tests: `@Test`, `@ParameterizedTest`, `@BeforeEach`. AssertJ solo cambia cómo se escriben las comprobaciones.

</div>

## Cuando un test descubre un error

Al probar código que nunca se ha probado, algún test fallará. Antes de tocar nada, pregúntate **quién se equivoca**:

- **El test**, si has entendido mal la regla. Mira la documentación o pregunta a quien la conoce.
- **El código**, si la regla está clara y no se cumple. El test se queda: es la prueba de que el error existe.

Lo que no se hace es cambiar el valor esperado para que pase. Eso deja escrito que el error es lo correcto.

Si lo arreglas, hazlo **con el test ya en rojo**: cuando se ponga verde, sabrás que el arreglo funciona. Si no toca ahora, déjalo con `@Disabled` y el número de la incidencia.

## Práctica

**Prepara el proyecto.** Clónalo y crea tu rama. Se parte de un commit fijo, `c679e53`, para que te salga lo mismo que aquí:

```bash
git clone https://github.com/java-cadabra/sistema-reservas-viaje.git
```

```bash
cd sistema-reservas-viaje
```

```bash
git switch -c tutorial/junit c679e53
```

- [ ] Lanza los tests de `servicio-reservas`: 22 en verde.

**El precio**. Crea `PrecioReservaTest` en `servicio-reservas/src/test/java`, en el mismo paquete que `PrecioReserva`: `dev.javacadabra.reservasviaje.reserva.dominio.modelo.objetovalor`. Mira qué métodos tiene (`de`, `aplicarDescuento`, `sumar`), pero escribe los tests **antes de leer cómo están hechos**:

- [ ] `aplica_el_descuento`, con una tabla: 100 € con un 0, un 10, un 12,5 y un 100 % de descuento se quedan en 100,00, 90,00, 87,50 y 0,00. Usa `BigDecimal` en los parámetros y compara con `getMonto()`.
- [ ] `no_admite_un_descuento_imposible`: con `-0.01` y con `100.01` lanza `IllegalArgumentException`, con el mensaje «El porcentaje debe estar entre 0 y 100». Compruébalo también: el constructor lanza la misma excepción si el precio sale negativo.
- [ ] `es_igual_a_otro_con_la_misma_cantidad`: 100 € y 100,0 € son iguales. Es un objeto de valor, así que cuenta lo que vale, no qué objeto es.
- [ ] `es_distinto_en_otra_moneda`: 100 € y 100 $ son distintos.
- [ ] `no_se_suma_con_otra_moneda`: el mensaje es «Las monedas no coinciden: EUR vs USD».

**El estado**. Crea `EstadoReservaTest`, en el mismo paquete:

- [ ] `se_puede_cancelar`, con `permiteCancelacion()`, si está `PENDIENTE`, `EN_PROCESO` o `CONFIRMADA`.
- [ ] `ya_no_se_puede_cancelar` en cualquier otro estado, sin nombrarlos: `@EnumSource` con `mode = Mode.EXCLUDE`. Si mañana se añade un estado, el test lo probará solo.

**Los errores**:

- [ ] Lanza los tests. Dos fallan, y no es culpa tuya. Lee los mensajes y busca la causa en `PrecioReserva`.
- [ ] Arréglalos en `PrecioReserva`, sin tocar los tests.

<details class="aviso consejo">
<summary>Una pista para cada uno</summary>

**El descuento**: `divide(…)` redondea el porcentaje a dos decimales, y 0,125 pasa a 0,13. Para dividir entre 100 sin redondear está `movePointLeft(2)`.

**La igualdad**: nadie ha escrito `equals`, así que dos precios solo son iguales si son el mismo objeto. El proyecto usa Lombok, que lo escribe con `@EqualsAndHashCode`.

</details>

- [ ] Lanza otra vez los tests de `servicio-reservas`: 37 en verde.
- [ ] Demuestra que tus tests detectan los errores: guarda tu arreglo con `git stash push -- servicio-reservas/src/main`, lanza los tests y comprueba que fallan dos. Recupéralo con `git stash pop` y compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`PrecioReservaTest.java`:

```java
package dev.javacadabra.reservasviaje.reserva.dominio.modelo.objetovalor;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatIllegalArgumentException;

import java.math.BigDecimal;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.ValueSource;

@DisplayName("Un precio")
class PrecioReservaTest {

    private static final PrecioReserva CIEN_EUROS = euros("100");

    @ParameterizedTest(name = "de {0} € con un {1} % se queda en {2} €")
    @CsvSource({
            "100, 0,    100.00",
            "100, 10,    90.00",
            "100, 12.5,  87.50",
            "100, 100,    0.00"
    })
    @DisplayName("aplica el descuento")
    void aplica_el_descuento(BigDecimal precio, BigDecimal porcentaje, BigDecimal esperado) {
        PrecioReserva rebajado = PrecioReserva.de(precio).aplicarDescuento(porcentaje);

        assertThat(rebajado.getMonto()).isEqualTo(esperado);
    }

    @ParameterizedTest
    @ValueSource(strings = {"-0.01", "100.01"})
    @DisplayName("no admite un descuento imposible")
    void no_admite_un_descuento_imposible(BigDecimal porcentaje) {
        assertThatIllegalArgumentException().isThrownBy(() -> CIEN_EUROS.aplicarDescuento(porcentaje))
                .withMessage("El porcentaje debe estar entre 0 y 100");
    }

    @Test
    @DisplayName("es igual a otro con la misma cantidad y moneda")
    void es_igual_a_otro_con_la_misma_cantidad() {
        assertThat(euros("100.0")).isEqualTo(CIEN_EUROS);
    }

    @Test
    @DisplayName("es distinto en otra moneda")
    void es_distinto_en_otra_moneda() {
        assertThat(PrecioReserva.de(new BigDecimal("100"), "USD")).isNotEqualTo(CIEN_EUROS);
    }

    @Test
    @DisplayName("no se suma con otra moneda")
    void no_se_suma_con_otra_moneda() {
        PrecioReserva dolares = PrecioReserva.de(new BigDecimal("100"), "USD");

        assertThatIllegalArgumentException().isThrownBy(() -> CIEN_EUROS.sumar(dolares))
                .withMessage("Las monedas no coinciden: EUR vs USD");
    }

    private static PrecioReserva euros(String cantidad) {
        return PrecioReserva.de(new BigDecimal(cantidad));
    }
}
```

`EstadoReservaTest.java`:

```java
package dev.javacadabra.reservasviaje.reserva.dominio.modelo.objetovalor;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.junit.jupiter.params.provider.EnumSource.Mode;

@DisplayName("Una reserva")
class EstadoReservaTest {

    @ParameterizedTest
    @EnumSource(names = {"PENDIENTE", "EN_PROCESO", "CONFIRMADA"})
    @DisplayName("se puede cancelar")
    void se_puede_cancelar(EstadoReserva estado) {
        assertThat(estado.permiteCancelacion()).isTrue();
    }

    @ParameterizedTest
    @EnumSource(mode = Mode.EXCLUDE, names = {"PENDIENTE", "EN_PROCESO", "CONFIRMADA"})
    @DisplayName("ya no se puede cancelar")
    void ya_no_se_puede_cancelar(EstadoReserva estado) {
        assertThat(estado.permiteCancelacion()).isFalse();
    }
}
```

En `PrecioReserva.java`, con `import lombok.EqualsAndHashCode;`, la anotación va encima de la clase:

```java
@ValueObject
@Getter
@EqualsAndHashCode
public class PrecioReserva implements Serializable, Comparable<PrecioReserva> {
```

Y en `aplicarDescuento`:

```java
BigDecimal factorDescuento = BigDecimal.ONE
        .subtract(porcentaje.movePointLeft(2));
```

El descuento redondeaba dos veces: primero el porcentaje y después el precio. Ahora solo se redondea el precio, en el constructor. Con 0, 10 y 100 % no se notaba. Por eso la tabla lleva un 12,5: elige siempre algún caso que no sea redondo.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Llegas a un proyecto sin tests. ¿Por dónde empiezas?</summary>

Por código con reglas, que se pueda probar con `new` y que haga daño si falla. Casi siempre, el dominio.

</details>

<details class="aviso pregunta">
<summary>Tu test falla con código que lleva un año funcionando. ¿Cambias el valor esperado?</summary>

No sin saber quién se equivoca. Si la regla está clara, el error es del código, aunque nadie lo haya visto.

</details>

<details class="aviso pregunta">
<summary>¿Por qué se arregla el error con el test en rojo?</summary>

Porque, al ponerse en verde, demuestra que lo has arreglado. Si lo escribes después, no sabes si lo habría detectado.

</details>

<details class="aviso pregunta">
<summary>Has creado <code>PrecioReservaPruebas.java</code> y Maven no la ejecuta. ¿Por qué?</summary>

Por el nombre. Maven busca clases que acaben en `Test`, `Tests` o `TestCase`, o que empiecen por `Test`.

</details>

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Clases y tests parametrizados](https://docs.junit.org/6.1.3/writing-tests/parameterized-classes-and-tests.html)
- Oficial y en inglés: [qué clases busca Maven](https://docs.junit.org/6.1.3/running-tests/build-support.html).
- [sistema-reservas-viaje](https://github.com/java-cadabra/sistema-reservas-viaje), en el commit `c679e53`, con JUnit 6.0.3 y Spring Boot 4.1.0. Comprobados ahí los dos errores y su arreglo.

</details>
