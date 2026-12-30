---
title: "Copias y herencia"
description: "@With para copiar un objeto inmutable con un dato cambiado, y @SuperBuilder para tener un builder que también conoce los campos de la superclase."
sidebar: {"order": 7, "label": "07 · Copias y herencia", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Copiar un objeto inmutable cambiando un solo dato con `@With`.
- Qué constructor necesita `@With`.
- Por qué `@Builder` se queda corto cuando hay herencia.
- Usar `@SuperBuilder` en toda la jerarquía.
- Reconocer los errores de una jerarquía a medias.

</div>

## Copiar cambiando un dato: `@With`

Un objeto inmutable no tiene setters. Para «cambiarlo» se crea otro igual con un dato distinto, y eso genera `@With`:

```java
@Value(staticConstructor = "de")
public class Dosis {

    String medicamento;
    @With
    double miligramos;
}
```

```java
Dosis normal = Dosis.de("Amoxicilina", 250);
Dosis doble = normal.withMiligramos(500);   // otro objeto; normal sigue en 250
```

El método se llama `with` y el nombre del campo. En la clase, `@With` genera uno por cada campo; en un campo, solo el suyo. Aquí solo lo lleva `miligramos`: cambiar el medicamento de una dosis no tiene sentido, es otra dosis.

<div class="aviso info">
<p class="aviso-titulo">Ya lo conoces de <code>java.time</code></p>

`LocalDate` funciona igual: `hoy.withDayOfMonth(1)` no cambia `hoy`, devuelve otra fecha.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">El resultado hay que guardarlo</p>

`normal.withMiligramos(500);` en una línea suelta no hace nada útil: crea la copia y la pierde. No hay error ni aviso. En el capítulo 10 verás cómo hacer que las herramientas de análisis lo detecten.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>@With</code> necesita un constructor con todos los campos</p>

Lo llama para crear la copia. `@Value` y `@AllArgsConstructor` lo ponen; con `@RequiredArgsConstructor` puede faltar alguno, y entonces no compila:

```text
constructor Dosis in class Dosis cannot be applied to given types;
```

Si lo escribes a mano, tiene que recibir todos los campos en el mismo orden.

</div>

Si el valor nuevo es el mismo que ya había, devuelve el propio objeto en vez de crear otro. No se nota, porque es inmutable.

### `@With` o `toBuilder`

| Quieres… | Mejor |
|---|---|
| Cambiar un dato | `@With` |
| Cambiar varios a la vez | `toBuilder()` |
| Que solo se puedan cambiar algunos | `@With` en esos campos |

## Un builder con herencia

`Vacuna` hereda de `Tratamiento`. Si le pones `@Builder`, **solo conoce sus propios campos**: tendría `lote(…)`, pero ni `nombre(…)` ni `fecha(…)`.

`@SuperBuilder` sí mira a la superclase. A cambio, tiene que estar en **todas las clases** de la jerarquía:

```java
@SuperBuilder
public class Tratamiento {
    private final String nombre;
    private final LocalDate fecha;
}

@SuperBuilder
public class Vacuna extends Tratamiento {
    private final String lote;
}
```

```java
Vacuna rabia = Vacuna.builder()
        .nombre("Rabia")        // de Tratamiento
        .fecha(hoy)             // de Tratamiento
        .lote("L-2027-03")      // de Vacuna
        .build();
```

Lombok genera en cada clase un constructor `protected` que recibe el builder. Por eso `Vacuna` ya no necesita el suyo escrito a mano.

- `@NonNull`, `@Singular` y `@Builder.Default` funcionan igual que con `@Builder`.
- Solo se pone en clases, no en constructores ni en métodos.
- Para copiar, `@SuperBuilder(toBuilder = true)`, también en toda la jerarquía.

<div class="aviso info">
<p class="aviso-titulo">Novedad de la 1.18.48</p>

`@SuperBuilder` era experimental y en esta versión ha pasado al paquete principal: se importa `lombok.SuperBuilder`. En proyectos con una versión anterior verás `lombok.experimental.SuperBuilder`, que sigue existiendo. Si importas los dos paquetes con asterisco, el compilador no sabe cuál quieres: `reference to SuperBuilder is ambiguous`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Los errores de una jerarquía a medias no nombran la causa</p>

| Qué falta | Error |
|---|---|
| `@SuperBuilder` en el padre | `cannot find symbol … class TratamientoBuilder` |
| `@SuperBuilder` en la hija | `constructor Tratamiento … cannot be applied to given types` |
| `toBuilder = true` en el padre | `method does not override or implement a method from a supertype` |

Los tres se arreglan igual: la misma anotación, con las mismas opciones, en todas las clases.

El caso contrario no da error: con `toBuilder = true` solo en el padre, compila, pero el `toBuilder()` de una vacuna crea un `Tratamiento`, sin lote.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>@SuperBuilder</code> y <code>@Builder</code> no se mezclan</p>

No son compatibles: si el padre lleva una, la hija no puede llevar la otra.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Una regla propia obliga a escribir ese constructor</p>

El constructor lo escribe Lombok, y solo comprueba los `@NonNull`. Para una regla como «el nombre no puede estar en blanco», escribe tú el que recibe el builder:

```java
protected Tratamiento(TratamientoBuilder<?, ?> builder) {
    if (builder.nombre == null || builder.nombre.isBlank()) {
        throw new IllegalArgumentException("El nombre es obligatorio");
    }
    this.nombre = builder.nombre;
    this.fecha = builder.fecha;
}
```

Lombok lo respeta, pero ahora asignar y comprobar todos los campos es cosa tuya.

</div>

## Práctica

Vas a poder ajustar una dosis y a crear vacunas con un builder que incluye lo heredado.

- [ ] En `Dosis`, pon `@With` en `miligramos`.
- [ ] En `Tratamiento`, cambia `@RequiredArgsConstructor` por `@SuperBuilder(toBuilder = true)`.
- [ ] Ejecuta `./mvnw compile`: sale el error de la hija sin anotación, el segundo de la tabla.
- [ ] En `Vacuna`, borra el constructor, pon `@SuperBuilder(toBuilder = true)` y haz que el `lote` no pueda ser `null`. Borra el `import` de `LocalDate`, que ya no se usa.
- [ ] Ejecuta `./mvnw clean test`: 6 en verde.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`Dosis.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import lombok.NonNull;
import lombok.Value;
import lombok.With;

/** Objeto de valor: cuánto se da de un medicamento. */
@Value(staticConstructor = "de")
public class Dosis {

    @NonNull
    String medicamento;
    @With
    double miligramos;
}
```

`Tratamiento.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import java.time.LocalDate;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NonNull;
import lombok.SuperBuilder;
import lombok.ToString;

/** Objeto de valor: un tratamiento puesto a una mascota. */
@Getter
@ToString
@EqualsAndHashCode
@SuperBuilder(toBuilder = true)
public class Tratamiento {

    @NonNull
    private final String nombre;
    @NonNull
    private final LocalDate fecha;
}
```

`Vacuna.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NonNull;
import lombok.SuperBuilder;
import lombok.ToString;

/** Un tratamiento del que además se guarda el lote. */
@Getter
@ToString(callSuper = true)
@EqualsAndHashCode(callSuper = true)
@SuperBuilder(toBuilder = true)
public class Vacuna extends Tratamiento {

    @NonNull
    private final String lote;
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué hace <code>normal.withMiligramos(500)</code> con <code>normal</code>?</summary>

Nada: devuelve otra dosis con 500 y `normal` se queda como estaba.

</details>

<details class="aviso pregunta">
<summary><code>@With</code> no compila en una clase con <code>@RequiredArgsConstructor</code>. ¿Por qué?</summary>

Porque necesita un constructor con todos los campos, y ese solo pide los obligatorios.

</details>

<details class="aviso pregunta">
<summary>Pones <code>@Builder</code> en una clase que hereda de otra. ¿Qué le falta al builder?</summary>

Los campos de la superclase.

</details>

<details class="aviso pregunta">
<summary>¿En qué clases hay que poner <code>@SuperBuilder</code>?</summary>

En todas las de la jerarquía, y con el mismo `toBuilder`.

</details>

<details class="aviso pregunta">
<summary>Un proyecto con Lombok 1.18.40 importa <code>lombok.experimental.SuperBuilder</code>. ¿Está mal?</summary>

No: en esa versión era su sitio. Desde la 1.18.48 está en `lombok.SuperBuilder`, y el antiguo sigue valiendo.

</details>

## Para la chuleta

<img src="/img/cursos/lombok/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="201" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@With` | Copia con un dato nuevo |
| `@SuperBuilder` | Builder con lo heredado |
| `toBuilder = true` | En toda la jerarquía |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [@With](https://projectlombok.org/features/With)
- [@SuperBuilder](https://projectlombok.org/features/SuperBuilder)
- Comprobado con Lombok 1.18.48 en la clínica, porque la documentación no lo dice: los mensajes de error, el `toBuilder` solo en el padre y el constructor escrito a mano con `@SuperBuilder`.

</details>
