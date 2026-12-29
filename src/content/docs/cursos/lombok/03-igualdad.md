---
title: "Igualdad: equals y hashCode"
description: "@EqualsAndHashCode: qué campos cuentan, la identidad de una entidad frente a un objeto de valor, y la herencia con callSuper."
sidebar: {"order": 3, "label": "03 · Igualdad: equals y hashCode", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Generar `equals` y `hashCode` a la vez con `@EqualsAndHashCode`.
- Elegir qué campos deciden si dos objetos son iguales.
- Por qué una entidad se compara por su `id` y un objeto de valor por todos sus datos.
- Qué hace `callSuper` cuando una clase hereda de otra.
- Evitar que un objeto «desaparezca» de un `HashSet`.

</div>

## Qué genera

Con `@EqualsAndHashCode` en la clase, Lombok escribe los dos métodos a partir de los campos:

```java
@EqualsAndHashCode
public class Tratamiento {

    private final String nombre;
    private final LocalDate fecha;
    // …
}
```

Dos tratamientos con el mismo nombre y la misma fecha son iguales, aunque sean objetos distintos, y tienen el mismo `hashCode`.

<div class="aviso info">
<p class="aviso-titulo">Por qué van siempre juntos</p>

Java exige que dos objetos iguales tengan el mismo `hashCode`. `HashMap` y `HashSet` se apoyan en eso: con el `hashCode` eligen en qué cajón buscar y con `equals` miran si el objeto está dentro. Si los dos métodos no usan los mismos campos, buscan en el cajón equivocado.

</div>

Cuentan todos los campos menos los `static`, los `transient` y los que empiezan por `$`. Cada uno se compara con su propio `equals`; los arrays, por su contenido.

## Elegir qué campos cuentan

Es el mismo esquema que en `@ToString`:

| Quieres… | En la clase | En los campos |
|---|---|---|
| Todos menos algunos | `@EqualsAndHashCode` | `@EqualsAndHashCode.Exclude` |
| Solo algunos | `@EqualsAndHashCode(onlyExplicitlyIncluded = true)` | `@EqualsAndHashCode.Include` |

Cuál usar depende de lo que represente la clase:

| | Objeto de valor | Entidad |
|---|---|---|
| Ejemplo | `Tratamiento` | `Visita` |
| Es igual si… | tiene los mismos datos | tiene el mismo `id` |
| Anotación | `@EqualsAndHashCode` | `onlyExplicitlyIncluded` y el `id` marcado |

Una visita cancelada sigue siendo la misma visita: lo que la identifica es el `id`, no su estado.

```java
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class Visita {

    @EqualsAndHashCode.Include
    private final VisitaId id;
    private EstadoVisita estado;
    // …
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Si cambia un campo del <code>hashCode</code>, la colección pierde el objeto</p>

Si usas todos los campos y uno cambia, el `hashCode` cambia con él y las colecciones pierden el objeto. Pasaría con un `@EqualsAndHashCode` sin más en `Visita`:

```java
Set<Visita> visitas = new HashSet<>();
visitas.add(visita);
visita.cancelar(ahora);      // cambia el estado

visitas.contains(visita);    // false
visitas.size();              // 1: sigue dentro, pero no la encuentra
```

No hay ningún error ni aviso. Se evita comparando solo por campos que no cambian.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>BigDecimal</code>, <code>100</code> y <code>100.0</code> no son iguales</p>

`BigDecimal` tiene en cuenta los decimales que se escriben: para su `equals`, `100` y `100.0` son distintos, y el `equals` generado lo usa tal cual. Se arregla con un método que sustituya al campo:

```java
@EqualsAndHashCode.Include(replaces = "precio")
BigDecimal precioNormalizado() {
    return precio.stripTrailingZeros();
}
```

</div>

## Cuando una clase hereda de otra

`Vacuna` es un `Tratamiento` que además guarda el lote. Si le pones `@EqualsAndHashCode` sin más, Lombok **solo compara el lote**: dos vacunas distintas del mismo lote serían iguales. Por eso avisa al compilar:

```text
[WARNING] Vacuna.java:[12,1] Generating equals/hashCode implementation but without a call to superclass, even though this class does not extend java.lang.Object. If this is intentional, add '@EqualsAndHashCode(callSuper=false)' to your type.
```

Con `callSuper` dices si hay que contar también con la superclase:

```java
@EqualsAndHashCode(callSuper = true)
public class Vacuna extends Tratamiento {

    private final String lote;
    // …
}
```

| Valor | Qué compara | Cuándo |
|---|---|---|
| `callSuper = true` | Lo heredado y lo propio | La superclase tiene un `equals` con sentido |
| `callSuper = false` | Solo lo propio | Lo heredado no cuenta |
| Sin poner | Solo lo propio, con aviso | Nunca: decide tú |

Fíjate en que el aviso sugiere `false`, que lo calla pero deja la comparación a medias. En `Vacuna` lo correcto es `true`.

<div class="aviso ojo">
<p class="aviso-titulo"><code>callSuper = true</code> necesita un <code>equals</code> en el padre</p>

`callSuper = true` llama al `equals` del padre. Si el padre no tiene uno propio, se usa el de `Object`, que solo da por igual al **mismo objeto**: dos hijas con los mismos datos nunca serían iguales. Le pasaría a `Cliente`, de `sistema-reservas-viaje`, que extiende `AbstractAggregateRoot` de Spring Data: por eso lleva `callSuper = false`.

</div>

Y si la clase no hereda de nadie, `callSuper = true` no tiene sentido y no compila:

```text
Generating equals/hashCode with a supercall to java.lang.Object is pointless.
```

### El método `canEqual`

Si miras la clase con `javap -p`, verás un tercer método, `protected boolean canEqual(Object)`. Lo llama el `equals` generado para que la comparación dé lo mismo en los dos sentidos: un `Tratamiento` no es igual a una `Vacuna` con el mismo nombre y la misma fecha, ni al revés. No tienes que hacer nada con él, salvo que escribas tu propio `equals` en esa jerarquía: entonces, sobrescribe también `canEqual`.

## O los dos, o ninguno

Si la clase ya tiene un `equals` **o** un `hashCode`, Lombok no genera ninguno de los dos, porque no puede garantizar que encajen. Avisa al compilar:

```text
[WARNING] Visita.java:[12,1] Not generating equals and hashCode: A method with one of those names already exists. (Either both or none of these methods will be generated).
```

## Práctica

Vas a quitar los últimos métodos repetitivos de `Visita` y `Mascota`, que son entidades, y a crear dos objetos de valor, uno heredero del otro.

- [ ] En `Mascota` y en `Visita`, borra `equals` y `hashCode`. Pon `@EqualsAndHashCode(onlyExplicitlyIncluded = true)` en la clase y `@EqualsAndHashCode.Include` en el `id`. Borra también el `import` de `Objects`, que ya no se usa.
- [ ] En el paquete `dominio.modelo`, crea la clase `Tratamiento` con dos campos `private final`: `String nombre` y `LocalDate fecha`. Escribe a mano un constructor público con los dos, en ese orden (en el capítulo 04 lo hará Lombok).
- [ ] Ponle `@Getter`, `@ToString` y `@EqualsAndHashCode`.
- [ ] En el mismo paquete, crea `Vacuna`, que extiende `Tratamiento` y añade `private final String lote`. Su constructor público recibe `nombre`, `fecha` y `lote`, y pasa los dos primeros a `super`. En las dos clases, importa `java.time.LocalDate` y las anotaciones de `lombok`.
- [ ] Ponle `@Getter`, `@ToString(callSuper = true)` y `@EqualsAndHashCode` **sin más**. Ejecuta `./mvnw clean test | grep "Generating equals"`: sale el aviso de Lombok.
- [ ] Cámbiala por `@EqualsAndHashCode(callSuper = true)` y repite la orden: ya no sale nada. Después, `./mvnw test`: 6 en verde.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`Mascota.java` (no cambia nada más, salvo los dos métodos borrados):

```java
@Getter
@ToString
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class Mascota {

    @EqualsAndHashCode.Include
    private final MascotaId id;
```

`Visita.java`:

```java
@Getter
@ToString(onlyExplicitlyIncluded = true)
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class Visita {

    @ToString.Include
    @EqualsAndHashCode.Include
    private final VisitaId id;
```

`Tratamiento.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import java.time.LocalDate;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.ToString;

/** Objeto de valor: un tratamiento puesto a una mascota. */
@Getter
@ToString
@EqualsAndHashCode
public class Tratamiento {

    private final String nombre;
    private final LocalDate fecha;

    public Tratamiento(String nombre, LocalDate fecha) {
        this.nombre = nombre;
        this.fecha = fecha;
    }
}
```

`Vacuna.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import java.time.LocalDate;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.ToString;

/** Un tratamiento del que además se guarda el lote. */
@Getter
@ToString(callSuper = true)
@EqualsAndHashCode(callSuper = true)
public class Vacuna extends Tratamiento {

    private final String lote;

    public Vacuna(String nombre, LocalDate fecha, String lote) {
        super(nombre, fecha);
        this.lote = lote;
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué <code>Visita</code> se compara solo por su <code>id</code>?</summary>

Porque es una entidad: sigue siendo la misma visita aunque cambie su estado. Además, si contara el estado, al cancelarla cambiaría su `hashCode` y un `HashSet` dejaría de encontrarla.

</details>

<details class="aviso pregunta">
<summary>¿Y por qué <code>Tratamiento</code> se compara por todos sus campos?</summary>

Porque es un objeto de valor: no tiene identidad propia, y dos con los mismos datos son intercambiables.

</details>

<details class="aviso pregunta">
<summary>Una clase hereda de otra y le pones <code>@EqualsAndHashCode</code> sin más. ¿Qué compara?</summary>

Solo los campos propios. Lombok avisa para que elijas `callSuper`.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo es un error poner <code>callSuper = true</code>?</summary>

Cuando la clase no hereda de ninguna: no compila. Y cuando el padre usa el `equals` de `Object`: compila, pero dos objetos con los mismos datos nunca son iguales.

</details>

<details class="aviso pregunta">
<summary>Borras <code>equals</code> pero te dejas <code>hashCode</code>. ¿Qué genera <code>@EqualsAndHashCode</code>?</summary>

Nada. Genera los dos o ninguno, y avisa al compilar.

</details>

<details class="aviso pregunta">
<summary>Dos productos con precio <code>10</code> y <code>10.0</code> salen distintos. ¿Por qué?</summary>

Porque el campo es `BigDecimal` y su `equals` distingue los decimales. Se sustituye con `@EqualsAndHashCode.Include(replaces = "precio")` en un método que use `stripTrailingZeros()`.

</details>

## Para la chuleta

<img src="/img/cursos/lombok/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@EqualsAndHashCode` | Compara los campos |
| `….Exclude` | Ese campo no cuenta |
| `onlyExplicitlyIncluded` | Solo lo marcado |
| `….Include` | Marca el campo |
| `callSuper = true` | Cuenta lo heredado |
| `replaces = "campo"` | Un método en su lugar |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [@EqualsAndHashCode](https://projectlombok.org/features/EqualsAndHashCode)
- Comprobado con Lombok 1.18.48 en la clínica, porque la documentación no lo dice: los mensajes de los avisos y del error, el `HashSet` que no encuentra el objeto y `callSuper = true` con un padre sin `equals`. La diferencia entre entidad y objeto de valor es de DDD, no de Lombok.

</details>
