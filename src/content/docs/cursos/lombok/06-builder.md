---
title: "Builder"
description: "@Builder en una clase o en un constructor, valores por defecto con @Builder.Default, colecciones con @Singular y copias con toBuilder."
sidebar: {"order": 6, "label": "06 · Builder", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Sustituir un builder escrito a mano por `@Builder`.
- Cuándo ponerlo en la clase y cuándo en el constructor.
- Dar valores por defecto con `@Builder.Default`.
- Añadir elementos a una lista de uno en uno con `@Singular`.
- Copiar un objeto cambiando algo con `toBuilder`.

</div>

## Qué genera

Un builder crea un objeto dando cada dato por su nombre, sin tener que recordar el orden:

```java
Mascota luna = Mascota.builder()
        .nombre("Luna")
        .especie(Especie.PERRO)
        .propietario(ana)
        .build();
```

En la clínica está escrito a mano y ocupa más de 40 líneas de `Mascota`. `@Builder` genera lo mismo:

- un método `builder()`, que crea el builder;
- una clase interna, `MascotaBuilder`, con un método por dato, que devuelve el propio builder para seguir encadenando;
- un método `build()`, que crea el objeto.

## En la clase o en el constructor

| Dónde va | Qué datos pide | Tus comprobaciones |
|---|---|---|
| En la clase | todos los campos | — |
| En un constructor | sus parámetros | ✅ |
| En un método | sus parámetros | ✅ |

**En la clase** es lo más corto. Lombok genera también el constructor con todos los campos, y sirve cuando no hay nada que comprobar.

**En un constructor**, `build()` llama al tuyo. Es lo que necesita `Mascota`, que exige un nombre y se inventa el `id` si no se lo dan:

```java
@Builder
private Mascota(MascotaId id, String nombre, Especie especie, LocalDate fechaNacimiento, Propietario propietario) {
    if (nombre == null || nombre.isBlank()) {
        throw new IllegalArgumentException("El nombre de la mascota es obligatorio");
    }
    // …
    this.id = id == null ? MascotaId.nuevo() : id;
    // …
}
```

El constructor puede ser privado: el builder está dentro de la clase y llega a él.

<div class="aviso ojo">
<p class="aviso-titulo">Lo que no le das vale <code>null</code>, <code>0</code> o <code>false</code></p>

El builder no obliga a nada: `Mascota.builder().build()` compila. Si falta un dato, `build()` pasa `null` y sigue. Protégete con tus comprobaciones o con `@NonNull`: en el campo, si `@Builder` está en la clase; en el parámetro, si está en un constructor.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>@Builder</code> y <code>@NoArgsConstructor</code> juntas no compilan</p>

`@Builder` en la clase solo genera el constructor con todos los campos si no hay ningún otro. Con `@NoArgsConstructor` ya hay uno:

```text
constructor Mascota in class Mascota cannot be applied to given types;
  required: no arguments
  found:    MascotaId,String
```

Se arregla añadiendo también `@AllArgsConstructor`. Las tres juntas son lo normal en una entidad de JPA.

</div>

## Valores por defecto

El valor que pones en un campo **no lo usa el builder**. Lombok avisa al compilar:

```text
[WARNING] @Builder will ignore the initializing expression entirely. If you want the initializing expression to serve as default, add @Builder.Default. If it is not supposed to be settable during building, make the field final.
```

Con `@Builder.Default` sí lo usa, si no le das otro:

```java
@Value
@Builder
public class Analitica {

    @Builder.Default
    int plazoDias = 3;
}
```

- Solo vale con `@Builder` en la clase. En un constructor, el valor por defecto lo pones tú, como el `id` de `Mascota`.
- La expresión no puede usar otros campos del objeto ni `this`.

<div class="aviso ojo">
<p class="aviso-titulo">Un constructor tuyo no usa el valor de <code>@Builder.Default</code></p>

Lombok saca el valor del campo y lo guarda aparte. Los constructores que genera él lo tienen en cuenta; los que escribes tú, no: el campo se queda a 0 o, si es `final`, no compila. Asígnalo tú o llama a uno generado con `this(…)`.

</div>

## Listas con `@Singular`

En un campo que es una colección, `@Singular` permite añadir los elementos de uno en uno:

```java
@Singular("prueba")
List<String> pruebas;
```

```java
Analitica analitica = Analitica.builder()
        .visitaId(visitaId)
        .prueba("Sangre")
        .prueba("Orina")
        .pruebas(otrasDos)      // añade todas las de otra colección
        .build();
```

Además, la lista que sale de `build()` **no se puede modificar**: `getPruebas().add(…)` lanza `UnsupportedOperationException`. Y si no añades nada, es una lista vacía y no `null`. Hay también un `clearPruebas()`, que vacía lo añadido.

Funciona con `List`, `Set`, `Map` y sus variantes ordenadas de `java.util`, y con las colecciones inmutables de Guava.

<div class="aviso ojo">
<p class="aviso-titulo">Los singulares se sacan en inglés: escribe siempre el tuyo</p>

Sin el nombre entre paréntesis, Lombok supone que el campo está en plural **inglés** y le quita la terminación. En español a veces acierta y a veces no, sin avisar:

| Campo | Método para añadir uno |
|---|---|
| `pruebas` | `prueba` |
| `observaciones` | `observacione` |
| `meses` | `mese` |
| `personal` | no compila |

En el último caso el error es `Can't singularize this name; please specify the singular explicitly`. Con `lombok.singular.auto = false` en `lombok.config` (capítulo 10), Lombok te obliga a escribirlo siempre.

</div>

Pasar `null` al método que añade varias lanza `NullPointerException`. Con `@Singular(ignoreNullCollections = true)` lo ignora.

## Copiar con `toBuilder`

`@Builder(toBuilder = true)` añade al objeto un método `toBuilder()`, que devuelve un builder con sus datos ya puestos:

```java
Analitica urgente = analitica.toBuilder().plazoDias(1).build();
```

La primera no cambia. Es una copia **superficial**: si un campo es una lista normal, la copia comparte la misma lista.

## Más opciones

- **Nombres**: `builderMethodName`, `buildMethodName` y `builderClassName` cambian los nombres de los métodos y de la clase.
- **Acceso**: `@Builder(access = AccessLevel.PRIVATE)` esconde el builder para usarlo solo dentro de la clase.
- **Completarlo a mano**: si escribes tú la clase `MascotaBuilder` con algún método, Lombok añade solo lo que falte.
- **Prefijos**: `setterPrefix = "con"` haría `conNombre(…)`. La guía lo desaconseja.

## Práctica

Vas a quitar el builder a mano de `Mascota` sin perder sus comprobaciones, y a crear la petición de una analítica.

- [ ] En `Mascota`, cambia el parámetro del constructor privado, `Builder builder`, por los cinco datos, en el orden de los campos. Dentro, quita `builder.` de todas partes: las comprobaciones se quedan.
- [ ] Pon `@Builder` encima de ese constructor. Borra la clase `Builder` y el método `builder()`.
- [ ] En `dominio.modelo`, crea `Analitica` con `@Value` y `@Builder` y tres campos: `VisitaId visitaId`, que no puede ser `null`; `List<String> pruebas`, que se añaden de una en una con `prueba(…)`, e `int plazoDias`, que vale 3 si no se dice otro.
- [ ] Ejecuta `./mvnw clean test`: 6 en verde. `MascotaMapper` no ha cambiado y sigue funcionando.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`Mascota.java`, sin la clase `Builder` ni el método `builder()`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import java.time.LocalDate;

import lombok.Builder;
import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.ToString;

/** Agregado: una mascota y los datos de su propietario. */
@Getter
@ToString
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class Mascota {

    @EqualsAndHashCode.Include
    private final MascotaId id;
    private final String nombre;
    private final Especie especie;
    @ToString.Exclude
    private final LocalDate fechaNacimiento;
    @ToString.Exclude
    private final Propietario propietario;

    @Builder
    private Mascota(MascotaId id, String nombre, Especie especie, LocalDate fechaNacimiento, Propietario propietario) {
        if (nombre == null || nombre.isBlank()) {
            throw new IllegalArgumentException("El nombre de la mascota es obligatorio");
        }
        if (especie == null) {
            throw new IllegalArgumentException("La especie es obligatoria");
        }
        if (propietario == null) {
            throw new IllegalArgumentException("El propietario es obligatorio");
        }
        this.id = id == null ? MascotaId.nuevo() : id;
        this.nombre = nombre;
        this.especie = especie;
        this.fechaNacimiento = fechaNacimiento;
        this.propietario = propietario;
    }
}
```

`Analitica.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import java.util.List;

import lombok.Builder;
import lombok.NonNull;
import lombok.Singular;
import lombok.Value;

/** Las pruebas que se piden al laboratorio en una visita. */
@Value
@Builder
public class Analitica {

    @NonNull
    VisitaId visitaId;
    @Singular("prueba")
    List<String> pruebas;
    @Builder.Default
    int plazoDias = 3;
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué <code>@Builder</code> va en el constructor de <code>Mascota</code> y no en la clase?</summary>

Para que `build()` pase por las comprobaciones y por el `id` nuevo, que están en ese constructor.

</details>

<details class="aviso pregunta">
<summary>Un campo <code>int plazoDias = 3;</code> sale a 0 al crear el objeto con el builder. ¿Qué falta?</summary>

`@Builder.Default`. Sin ella, el builder no hace caso del valor, y Lombok avisa al compilar.

</details>

<details class="aviso pregunta">
<summary>¿Qué ganas con <code>@Singular</code>, además de añadir de uno en uno?</summary>

Que la lista no se puede modificar después y que nunca es `null`.

</details>

<details class="aviso pregunta">
<summary>Tienes un campo <code>List&lt;String&gt; observaciones</code> con <code>@Singular</code>. ¿Cómo se llama el método que añade una?</summary>

`observacione`. Se arregla con `@Singular("observacion")`.

</details>

<details class="aviso pregunta">
<summary>Una clase con <code>@Builder</code> deja de compilar al ponerle <code>@NoArgsConstructor</code>. ¿Cómo se arregla?</summary>

Con `@AllArgsConstructor`: el builder necesita el constructor con todos los campos, y ya no se genera solo.

</details>

## Para la chuleta

<img src="/img/cursos/lombok/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="223" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@Builder` | Genera el builder |
| `@Builder.Default` | Valor si no das otro |
| `@Singular("prueba")` | Añade de uno en uno |
| `toBuilder = true` | Copia y cambia algo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [@Builder](https://projectlombok.org/features/Builder)
- [@Builder @Singular](https://projectlombok.org/features/BuilderSingular)
- Comprobado con Lombok 1.18.48 en la clínica, porque la documentación no lo dice: los mensajes, los singulares de palabras en español y que un `@Builder` en la clase no pasa por las comprobaciones del constructor.

</details>
