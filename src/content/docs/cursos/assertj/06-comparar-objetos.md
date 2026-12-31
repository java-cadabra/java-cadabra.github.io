---
title: "Comparar objetos"
description: "Comparar dos objetos campo a campo con AssertJ cuando equals no sirve: la comparación recursiva, qué campos ignorar, cómo leer las diferencias y qué se queda sin comprobar."
sidebar: {"order": 6, "label": "06 · Comparar objetos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Ver por qué `isEqualTo` puede decir que dos objetos distintos son iguales.
- Comparar campo a campo con `usingRecursiveComparison`.
- Ignorar lo que no se puede saber de antemano, sin ignorar de más.
- Comparar dos objetos de clases distintas.
- Comparar así también los elementos de una lista.

</div>

Un mapper copia seis datos. Escribir seis aserciones cansa, y si mañana hay un séptimo, nadie se acordará de añadirlo. Lo cómodo sería comparar el objeto entero.

## `isEqualTo` se fía de `equals`

`Mascota` es una entidad: dos mascotas son la misma si tienen el mismo identificador, y eso es lo único que mira su `equals`. Por eso esto está en verde aunque todo lo demás sea distinto:

```java
Mascota otra = Mascota.builder().id(luna.getId())
        .nombre("Otra").especie(Especie.AVE).propietario(luna.getPropietario()).build();

assertThat(otra).isEqualTo(luna);    // pasa: el mismo identificador
```

Y si una clase no tiene `equals`, pasa lo contrario: dos objetos con los mismos datos son distintos. Un `record` sí compara todos sus datos.

## La comparación recursiva

```java
assertThat(otra)
        .usingRecursiveComparison()
        .isEqualTo(luna);
```

AssertJ va campo a campo, y si un campo es otro objeto de tu código, entra también en él. No usa los `equals` de tus clases. El fallo enumera **todas** las diferencias:

```text
when recursively comparing field by field, but found the following 3 differences:

field/property 'especie' differ:
- actual value  : AVE
- expected value: GATO

field/property 'fechaNacimiento' differ:
- actual value  : null
- expected value: 2024-05-10 (java.time.LocalDate)

field/property 'nombre' differ:
- actual value  : "Otra"
- expected value: "Luna"
```

Debajo sale la configuración usada en la comparación. Es larga y casi nunca hace falta leerla.

## Ignorar un campo

Una mascota nueva recibe un identificador al azar. No puedes saberlo de antemano, así que se deja fuera:

```java
assertThat(mapper.aDominio(nueva))
        .usingRecursiveComparison()
        .ignoringFields("id")
        .isEqualTo(luna);
```

A un dato de dentro se llega con puntos: `ignoringFields("propietario.telefono")`. En los mensajes sale igual: `field/property 'propietario.telefono' differ`.

| Configuración | Qué hace |
|---|---|
| `ignoringFields("id")` | deja fuera esos campos |
| `comparingOnlyFields("nombre", "especie")` | mira solo esos |
| `ignoringFieldsOfTypes(UUID.class)` | deja fuera los de ese tipo |
| `ignoringCollectionOrder()` | no mira el orden de las listas de dentro |
| `ignoringExpectedNullFields()` | deja fuera los que son `null` en lo esperado |

Todas van **antes** de `isEqualTo`.

<div class="aviso ojo">
<p class="aviso-titulo">Lo que ignoras, nadie lo comprueba</p>

Ignora lo mínimo y, si importa, compruébalo aparte. `ignoringExpectedNullFields()` es la más traicionera: si te olvidas de rellenar un dato en lo esperado, deja de mirarse y el test sigue en verde.

</div>

<div class="aviso info">
<p class="aviso-titulo">Si escribes mal un nombre</p>

En `comparingOnlyFields` salta un error: «The following fields don't exist». En `ignoringFields` no hay aviso: el campo que querías ignorar se compara, y normalmente el test falla.

</div>

## Dos clases distintas

La comparación no pide que sean del mismo tipo, solo que los campos se llamen igual. Sirve para comprobar que lo que devuelve un servicio es lo que le enviaste:

```java
assertThat(nueva)                       // NuevaMascotaDTO
        .usingRecursiveComparison()
        .ignoringFields("especie")
        .isEqualTo(registrada);         // MascotaDTO
```

`MascotaDTO` tiene un `id` que `NuevaMascotaDTO` no tiene, y no molesta: **se comparan los campos del objeto que va en `assertThat`**. Al revés, falla:

```text
MascotaDTO can't be compared to NuevaMascotaDTO as NuevaMascotaDTO does not declare all MascotaDTO fields, it lacks these: [id]
```

`especie` se ignora porque en uno es un enum y en el otro un texto, y para la comparación no son iguales: «expected field is a java.lang.String but actual field is an enum». Como importa, se comprueba en otra línea. También puedes añadir `withEnumStringComparison()`, que los compara por el nombre.

<div class="aviso info">
<p class="aviso-titulo"><code>BigDecimal</code>, otra vez</p>

Los tipos de Java sí se comparan con su `equals`. Un precio de 3,50 y otro de 3,5 salen distintos, como en el [capítulo 02](/cursos/assertj/02-textos-numeros-y-fechas/). Se arregla con `withComparatorForType(BigDecimal::compareTo, BigDecimal.class)`.

</div>

## Los elementos de una lista

Para comparar dos listas enteras, vale lo mismo: `assertThat(lista).usingRecursiveComparison().isEqualTo(esperada)`. Pero detrás de `usingRecursiveComparison` no tienes `contains` ni `containsExactly`. Si los necesitas, usa esto:

```java
assertThat(mascotas)
        .usingRecursiveFieldByFieldElementComparatorIgnoringFields("id")
        .containsExactly(luna, toby);
```

El nombre es largo, y su fallo no dice qué campo cambia: solo qué elementos faltan y sobran.

## Que no quede nada sin rellenar

```java
assertThat(luna).usingRecursiveAssertion().hasNoNullFields();
```

Recorre el objeto, también por dentro, y falla si algún campo es `null`. No sabe si los valores son correctos, solo que están.

## Práctica

Dos tests, uno en una clase que ya tienes y otro en una nueva.

- [ ] Abre tu copia de la clínica, en la rama `tutorial/assertj`, con la práctica del 05 hecha. `./mvnw test` da 27 en verde.

**Todos los datos, de una vez.** `mapper.aDominio` convierte un `NuevaMascotaDTO` en una `Mascota`.

- [ ] En `MascotaMapperTest`, comprueba que `luna` tiene fecha de nacimiento. Si no, añádele `.fechaNacimiento(LocalDate.of(2024, 5, 10))`.
- [ ] Test `crea_la_mascota_con_todos_los_datos`: crea un `NuevaMascotaDTO` con los datos de Luna, conviértelo y compáralo con `luna`. Los datos del DTO, en orden: nombre, especie, fecha de nacimiento, nombre del propietario, teléfono y email.
- [ ] Lánzalo primero sin ignorar nada: `./mvnw test -Dtest=MascotaMapperTest`. Lee en el fallo qué campo cambia, e ignora solo ese. Sale como `id.valor` porque el identificador es un objeto con un dato dentro; ignorar `id` lo deja fuera entero.

**Lo que entra y lo que sale.** `MascotaServicio.registrar` recibe un `NuevaMascotaDTO` y devuelve un `MascotaDTO`.

- [ ] Crea `MascotaServicioTest` junto a `VisitaServicioTest`, con dos campos: `servicio`, con `new MascotaServicio(new MascotaRepositorioEnMemoria(), new MascotaMapper())`, y `nueva`, un `NuevaMascotaDTO` con los datos de Luna. Todas las clases existen ya: deja que el editor ponga los imports.
- [ ] Test `devuelve_los_datos_enviados`: registra `nueva` y compara los dos DTO campo a campo. Piensa cuál va en `assertThat`.
- [ ] La especie, tal cual, da un fallo: ignórala y compruébala en otra línea. En el DTO que devuelve es el texto `"GATO"`.
- [ ] Ejecuta `./mvnw test`: 29 en verde.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Después, rompe a propósito lo que mira cada uno (un mapper que pierde la fecha de nacimiento o que cambia el teléfono por el email…), comprueba que falla, lee el mensaje y deshaz el cambio. Por último, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/java/dev/javacadabra/clinica/aplicacion/mapper/MascotaMapperTest.java`:

```java
@Test
void crea_la_mascota_con_todos_los_datos() {
    NuevaMascotaDTO nueva = new NuevaMascotaDTO("Luna", Especie.GATO, LocalDate.of(2024, 5, 10),
            "Ana", "600000000", "ana@example.com");

    assertThat(mapper.aDominio(nueva))
            .usingRecursiveComparison()
            .ignoringFields("id")
            .isEqualTo(luna);
}
```

`src/test/java/dev/javacadabra/clinica/aplicacion/servicio/MascotaServicioTest.java`:

```java
package dev.javacadabra.clinica.aplicacion.servicio;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;

import org.junit.jupiter.api.Test;

import dev.javacadabra.clinica.aplicacion.dto.MascotaDTO;
import dev.javacadabra.clinica.aplicacion.dto.NuevaMascotaDTO;
import dev.javacadabra.clinica.aplicacion.mapper.MascotaMapper;
import dev.javacadabra.clinica.dominio.modelo.Especie;
import dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.MascotaRepositorioEnMemoria;

class MascotaServicioTest {

    private final MascotaServicio servicio = new MascotaServicio(new MascotaRepositorioEnMemoria(), new MascotaMapper());

    private final NuevaMascotaDTO nueva = new NuevaMascotaDTO("Luna", Especie.GATO, LocalDate.of(2024, 5, 10),
            "Ana", "600000000", "ana@example.com");

    @Test
    void devuelve_los_datos_enviados() {
        MascotaDTO registrada = servicio.registrar(nueva);

        assertThat(nueva)
                .usingRecursiveComparison()
                .ignoringFields("especie")
                .isEqualTo(registrada);
        assertThat(registrada.especie()).isEqualTo("GATO");
    }
}
```

En el segundo, `nueva` va en `assertThat` porque tiene menos campos: el `id` que añade el servicio no se mira.

</details>

## Repaso

<details class="aviso pregunta">
<summary>Dos mascotas con el mismo identificador y distinto nombre: ¿pasa <code>isEqualTo</code>? ¿Y la comparación recursiva?</summary>

`isEqualTo` sí, porque el `equals` de `Mascota` solo mira el identificador. La recursiva no: compara el nombre.

</details>

<details class="aviso pregunta">
<summary>Comparas dos objetos de clases distintas. ¿Qué campos se miran?</summary>

Los del objeto que va en `assertThat`. El esperado puede tener más, pero no menos.

</details>

<details class="aviso pregunta">
<summary>¿Cómo ignoras el teléfono del propietario, que está dentro de la mascota?</summary>

Con `ignoringFields("propietario.telefono")`.

</details>

<details class="aviso pregunta">
<summary>¿Qué peligro tiene <code>ignoringExpectedNullFields()</code>?</summary>

Que un dato que olvidaste rellenar en lo esperado deja de comprobarse, y el test sigue en verde.

</details>

<details class="aviso pregunta">
<summary>¿Dónde va <code>ignoringFields</code>, antes o después de <code>isEqualTo</code>?</summary>

Antes. Lo que configura una aserción va siempre delante de ella.

</details>

<details class="aviso pregunta">
<summary>Necesitas <code>containsExactly</code> comparando los elementos campo a campo. ¿Qué usas?</summary>

`usingRecursiveFieldByFieldElementComparatorIgnoringFields(…)`, delante de `containsExactly`.

</details>

## Para la chuleta

<img src="/img/cursos/assertj/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `usingRecursiveComparison` | Campo a campo, sin equals |
| `.ignoringFields("id")` | Deja fuera ese campo |
| `"propietario.telefono"` | Un campo de dentro |
| `.comparingOnlyFields(…)` | Solo esos campos |
| `ignoringCollectionOrder` | Sin mirar el orden |
| `withComparatorForType(…)` | Otra forma de comparar |
| `usingRecursiveAssertion` | Recorre todos los campos |
| `.hasNoNullFields()` | Sin campos nulos |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Comparación recursiva campo a campo](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/recursive-comparison/)
- [Aserciones recursivas](https://docs.assertj.dev/assertj-core/3.27/assertions-guide/recursive-assertion/)
- Comprobado con AssertJ 3.27.7, JUnit 6.1.3 y Spring Boot 4.2.0 en la clínica: cada ejemplo, los mensajes de los fallos y el recuento de tests. El orden de las listas (`ignoringCollectionOrder`) y los nombres mal escritos no salen en la guía.

</details>
