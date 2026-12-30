---
title: "Constructores y nulos"
description: "Las tres anotaciones de constructor, la inyección de dependencias de Spring sin escribir el constructor, y @NonNull para rechazar un null en cuanto llega."
sidebar: {"order": 4, "label": "04 · Constructores y nulos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Elegir entre `@RequiredArgsConstructor`, `@AllArgsConstructor` y `@NoArgsConstructor`.
- Inyectar dependencias en Spring sin escribir el constructor.
- Hacer privado el constructor generado.
- Rechazar un `null` con `@NonNull`, y qué error sale.
- Cuándo hay que seguir escribiendo el constructor a mano.

</div>

## Tres anotaciones

Las tres van en la clase. Se diferencian en qué campos piden:

| Campo | `@NoArgs…` | `@RequiredArgs…` | `@AllArgs…` |
|---|---|---|---|
| `final` sin valor | no compila | ✅ | ✅ |
| `@NonNull` sin valor | — | ✅ | ✅ |
| Normal, con o sin valor | — | — | ✅ |
| `final` con valor | — | — | — |
| `static` | — | — | — |

Los parámetros van **en el orden en que están los campos** en la clase. Con esta:

```java
public class Tratamiento {

    private final String nombre;
    private final LocalDate fecha;
    private String notas;
}
```

- `@RequiredArgsConstructor` genera `Tratamiento(String nombre, LocalDate fecha)`.
- `@AllArgsConstructor` genera `Tratamiento(String nombre, LocalDate fecha, String notas)`.
- `@NoArgsConstructor` no compila, porque los campos `final` se quedarían sin valor:

  ```text
  variable nombre might not have been initialized
  ```

<div class="aviso info">
<p class="aviso-titulo">Para qué sirve un constructor vacío</p>

Algunas bibliotecas crean el objeto primero y lo rellenan después; Hibernate es la más conocida. En una entidad de JPA los campos no son `final` y se usa `@NoArgsConstructor`. Existe `@NoArgsConstructor(force = true)`, que pone los campos `final` a `0`, `false` o `null`: compila, pero deja objetos a medio hacer.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Cambiar el orden de los campos cambia el constructor</p>

Si dos campos seguidos son del mismo tipo y los intercambias en la clase, el constructor generado también cambia, pero quien lo llama sigue compilando:

```java
private final String nombre;      // new Contacto("Ana", "600000000")
private final String telefono;    // si los cambias de sitio, «Ana» pasa a ser el teléfono
```

No hay error ni aviso. Con varios campos del mismo tipo es más seguro un builder (capítulo 06).

</div>

## Inyectar dependencias en Spring

Es el uso más habitual. Un servicio guarda sus dependencias en campos `final`, y el constructor solo los asigna:

```java
@Service
@RequiredArgsConstructor
public class MascotaServicio implements RegistrarMascotaCasoUso {

    private final MascotaRepositorio mascotas;
    private final MascotaMapper mapper;

    // …
}
```

Si un bean tiene un solo constructor, Spring lo usa sin necesidad de `@Autowired`. Para añadir una dependencia basta con añadir el campo.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>final</code>, la dependencia se queda a <code>null</code></p>

`@RequiredArgsConstructor` solo pide los campos `final` y los `@NonNull`. Si escribes `private MascotaMapper mapper;`, el constructor no lo incluye, Spring arranca igual y el fallo llega con la primera petición, como una `NullPointerException`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>@Qualifier</code> en el campo se queda en el campo</p>

Lombok no la copia al parámetro del constructor, que es donde la busca Spring. Si la necesitas, se activa en `lombok.config` (capítulo 10):

```properties
lombok.copyableAnnotations += org.springframework.beans.factory.annotation.Qualifier
```

</div>

En la clínica hay un constructor que no conviene cambiar, el de `LaboratorioSimulado`: no asigna lo que recibe, sino un dato que saca de ello (`propiedades.getFallarCada()`). **Lombok solo sabe asignar**; si el constructor hace algo más, se escribe a mano.

## Quién puede usarlo

Con `access` se elige el nivel de acceso, con los mismos valores que en los getters:

```java
@RequiredArgsConstructor(access = AccessLevel.PRIVATE)
public class Visita {
```

Así, la única forma de crear una `Visita` sigue siendo `Visita.programar(…)`, que comprueba las reglas.

Con `staticName`, el constructor sale privado y se genera además un método estático que lo llama:

```java
@RequiredArgsConstructor(staticName = "de")
public class Tratamiento {
    // Tratamiento.de("Rabia", hoy)
}
```

## Los campos con valor de partida

`Visita` empieza siempre `PROGRAMADA`. El constructor a mano lo asignaba dentro; con el generado, el valor se pone en el campo:

```java
private EstadoVisita estado = EstadoVisita.PROGRAMADA;
```

Como no es `final` ni `@NonNull`, `@RequiredArgsConstructor` no lo pide. Con `@AllArgsConstructor` sí lo pediría, y habría que darle un estado.

## Si ya hay un constructor

Aquí Lombok se comporta al revés que con los getters: **tener un constructor escrito no impide que genere el suyo**. Conviven los dos, salvo que reciban lo mismo:

```text
constructor Tratamiento(String,LocalDate) is already defined in class Tratamiento
```

## Cuando la clase hereda de otra

Lombok no pasa nada a la superclase. Si el padre no tiene un constructor vacío, el generado no compila:

```text
constructor Tratamiento in class Tratamiento cannot be applied to given types;
  required: String,LocalDate
  found:    no arguments
```

Es el caso de `Vacuna`, que necesita llamar a `super(nombre, fecha)`. Su constructor se queda escrito a mano, hasta que en el capítulo 07 lo sustituya un builder que sí entiende la herencia.

## Rechazar un `null` con `@NonNull`

En un campo, `@NonNull` hace que los métodos que genera Lombok lo comprueben, tanto el constructor como el setter:

```java
@RequiredArgsConstructor
public class Tratamiento {

    @NonNull
    private final String nombre;
    // …
}
```

```text
java.lang.NullPointerException: nombre is marked non-null but is null
```

También vale en un **parámetro** de un método o de un constructor tuyo, y en un componente de un `record`. La comprobación se añade al principio:

```java
public void apuntar(@NonNull String nota) {
    notas.add(nota);
}
```

<div class="aviso info">
<p class="aviso-titulo">Por qué fallar cuanto antes</p>

Sin la comprobación, el `null` se guarda y el error sale más tarde, en otra clase, cuando alguien usa el dato. Con ella, el error señala a quien lo pasó.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>@NonNull</code> solo mira si es <code>null</code></p>

- Un texto vacío (`""`) pasa. Para eso hace falta una comprobación tuya, como la de `Propietario`.
- En un primitivo no hace nada, y avisa al compilar: `@NonNull is meaningless on a primitive.`
- No es la de otras bibliotecas: en un parámetro solo cuenta `lombok.NonNull`. Mira el `import`.
- `@NoArgsConstructor` no comprueba nada: el campo se queda a `null` hasta que alguien lo rellene.

</div>

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

`Visita.programar` lanza `IllegalArgumentException` cuando falta un dato, y `ManejadorErrores` la convierte en una respuesta 400. `@NonNull` lanza `NullPointerException`, que nadie traduce y acabaría en un 500. Por eso, en lo que llega de fuera, se quedan las comprobaciones escritas a mano. En el capítulo 10 verás cómo cambiar la excepción de `@NonNull`.

</div>

## Práctica

Vas a quitar los constructores que solo asignan, y a hacer que un tratamiento no admita datos `null`.

- [ ] En `MascotaServicio`, `VisitaServicio`, `MascotaController` y `VisitaController`, borra el constructor y pon `@RequiredArgsConstructor` en la clase. No toques el de `LaboratorioSimulado`.
- [ ] En `Visita`, borra el constructor privado y pon `@RequiredArgsConstructor(access = AccessLevel.PRIVATE)`. Da a `estado` su valor de partida en el campo: `EstadoVisita.PROGRAMADA`.
- [ ] En `Tratamiento`, borra el constructor, pon `@RequiredArgsConstructor` en la clase y `@NonNull` en los dos campos.
- [ ] En `Vacuna`, borra el constructor, pon `@RequiredArgsConstructor` y ejecuta `./mvnw compile`: sale el error de la superclase. Déjala como estaba.
- [ ] Ejecuta `./mvnw clean test`: 6 en verde.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`MascotaServicio.java`. Los otros tres cambian igual: el constructor desaparece y los campos se quedan como estaban.

```java
@Service
@RequiredArgsConstructor
public class MascotaServicio implements RegistrarMascotaCasoUso {

    private final MascotaRepositorio mascotas;
    private final MascotaMapper mapper;

    @Override
    public MascotaDTO registrar(NuevaMascotaDTO nueva) {
```

`Visita.java`:

```java
@Getter
@ToString(onlyExplicitlyIncluded = true)
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@RequiredArgsConstructor(access = AccessLevel.PRIVATE)
public class Visita {

    @ToString.Include
    @EqualsAndHashCode.Include
    private final VisitaId id;
    private final MascotaId mascotaId;
    private final String veterinario;
    @ToString.Include
    private final LocalDateTime fechaHora;
    private final String motivo;
    @ToString.Include
    private EstadoVisita estado = EstadoVisita.PROGRAMADA;
```

`Tratamiento.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import java.time.LocalDate;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NonNull;
import lombok.RequiredArgsConstructor;
import lombok.ToString;

/** Objeto de valor: un tratamiento puesto a una mascota. */
@Getter
@ToString
@EqualsAndHashCode
@RequiredArgsConstructor
public class Tratamiento {

    @NonNull
    private final String nombre;
    @NonNull
    private final LocalDate fecha;
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué campos pide <code>@RequiredArgsConstructor</code>?</summary>

Los `final` y los `@NonNull` que no tengan ya un valor, en el orden en que están en la clase.

</details>

<details class="aviso pregunta">
<summary>Añades una dependencia a un servicio y en ejecución vale <code>null</code>. ¿Qué miras primero?</summary>

Si el campo es `final`. Sin `final` ni `@NonNull`, el constructor generado no lo incluye.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>LaboratorioSimulado</code> conserva su constructor?</summary>

Porque no asigna el parámetro tal cual: saca de él un dato. Lombok solo genera asignaciones.

</details>

<details class="aviso pregunta">
<summary>¿Y por qué lo conserva <code>Vacuna</code>?</summary>

Porque su padre no tiene constructor vacío y Lombok no sabe qué pasarle a `super`.

</details>

<details class="aviso pregunta">
<summary>Un campo <code>@NonNull String nombre</code> recibe <code>&quot;&quot;</code>. ¿Qué pasa?</summary>

Nada: se guarda. `@NonNull` solo rechaza `null`.

</details>

<details class="aviso pregunta">
<summary>Una clase tiene un constructor escrito a mano y le pones <code>@AllArgsConstructor</code>. ¿Qué pasa?</summary>

Que tendrá los dos. Solo falla si los dos reciben los mismos tipos.

</details>

## Para la chuleta

<img src="/img/cursos/lombok/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@RequiredArgsConstructor` | Pide final y @NonNull |
| `@AllArgsConstructor` | Pide todos los campos |
| `@NoArgsConstructor` | Constructor vacío |
| `access = PRIVATE` | Constructor privado |
| `staticName = "de"` | Método en vez de new |
| `@NonNull` | Rechaza un null |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Constructores](https://projectlombok.org/features/constructor)
- [@NonNull](https://projectlombok.org/features/NonNull)
- Comprobado con Lombok 1.18.48 en la clínica, porque la documentación no lo dice: los mensajes de error y que la `Vacuna` necesita su propio constructor. Que Spring use el único constructor de un bean es de Spring, no de Lombok.

</details>
