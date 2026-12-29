---
title: "Acceso y texto: getters, setters y toString"
description: "@Getter y @Setter en campos y clases, sus niveles de acceso y nombres, y @ToString eligiendo qué se imprime."
sidebar: {"order": 2, "label": "02 · Acceso y texto: getters, setters y toString", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Poner `@Getter` y `@Setter` en un campo o en toda la clase, y elegir quién puede usarlos.
- Cómo se llama cada método generado.
- Generar `toString()` con `@ToString` y decidir qué se imprime.
- Dejar fuera de `toString()` los datos personales.
- Qué pasa si el método ya existe.

</div>

## En un campo o en la clase

`@Getter` y `@Setter` se pueden poner en dos sitios:

| Dónde | Qué genera |
|---|---|
| En un campo | El método de ese campo |
| En la clase | Los de todos los campos no estáticos |

```java
public class Ajustes {

    @Getter @Setter private int reintentos;   // getReintentos() y setReintentos(int)
    @Getter private String servidor;          // solo getServidor()
}
```

El getter devuelve el campo; el setter recibe un valor, lo asigna y no devuelve nada (`void`).

Un campo `final` no puede cambiar, así que no tiene setter. Con `@Setter` en la clase, Lombok se salta los campos `final` sin decir nada; si la pones justo en uno, avisa al compilar:

```text
Not generating setter for this field: Setters cannot be generated for final fields.
```

<div class="aviso info">
<p class="aviso-titulo">En la clínica</p>

`Visita` lleva `@Getter` pero no `@Setter`, y es a propósito. Su `estado` no es `final`: con un `setEstado`, cualquiera podría cancelar una visita que ya ha empezado sin pasar por `cancelar()`, que es quien comprueba las reglas. En el dominio, piensa cada setter; donde sí encajan es en una clase de ajustes, como la de la práctica.

</div>

## Cómo se llaman los métodos

Lombok pone `get`, `set` o `is` delante del nombre del campo, con la primera letra en mayúscula. `is` es solo para `boolean`:

| Campo | Getter | Setter |
|---|---|---|
| `String motivo` | `getMotivo()` | `setMotivo(…)` |
| `boolean activa` | `isActiva()` | `setActiva(…)` |
| `Boolean urgente` | `getUrgente()` | `setUrgente(…)` |
| `boolean isNueva` | `isNueva()` | `setNueva(…)` |

Fíjate en la tercera: `Boolean`, con mayúscula, es un objeto y lleva `get`. En la última, el campo ya empieza por `is`: el getter no lo repite y el setter lo quita.

## Quién puede usarlos

Los métodos salen `public`. Para cambiarlo se indica un nivel de acceso, `AccessLevel`:

```java
@Getter
@Setter
public class Ajustes {

    private int reintentos;                                  // getter y setter públicos
    @Setter(AccessLevel.PROTECTED) private String servidor;  // setServidor, protected
    @Setter(AccessLevel.NONE) private int version;           // sin setter
}
```

- Los niveles son los de Java: `PUBLIC`, `PROTECTED`, `PACKAGE` (sin modificador, visible en el paquete) y `PRIVATE`.
- **`NONE`** no genera nada. Sirve para quitar un campo cuando la anotación está en la clase.
- **La anotación del campo manda** sobre la de la clase.

## `@ToString`

`@ToString` en la clase genera el método `toString()`: el nombre de la clase y, entre paréntesis, los campos no estáticos.

```java
@ToString
public class Ajustes {

    private int reintentos = 3;
    private String servidor = "lab";
}
```

```text
Ajustes(reintentos=3, servidor=lab)
```

### Elegir qué se imprime

Hay dos formas, según lo que sea más corto:

| Quieres… | En la clase | En los campos |
|---|---|---|
| Todo menos algunos | `@ToString` | `@ToString.Exclude` en los que sobran |
| Solo algunos | `@ToString(onlyExplicitlyIncluded = true)` | `@ToString.Include` en los que quieres |

La segunda es más segura para datos delicados: si mañana añades un campo, no se imprime hasta que lo marques.

<div class="aviso ojo">
<p class="aviso-titulo"><code>@ToString</code> puede llevar datos personales a los logs</p>

`toString()` acaba en los logs. Si `Mascota` lleva un `@ToString` sin más, escribe también a su propietario, con teléfono y correo:

```text
Mascota(id=…, nombre=Luna, especie=PERRO, fechaNacimiento=2024-05-10, propietario=Propietario[nombre=Ana, telefono=600000000, email=ana@example.com])
```

Al cambiar un `toString()` escrito a mano por `@ToString`, compara lo que imprimía antes con lo que imprime ahora.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Dos <code>@ToString</code> que se apuntan acaban en <code>StackOverflowError</code></p>

Si dos objetos se apuntan el uno al otro y los dos llevan `@ToString`, cada uno imprime al otro sin fin y acaba en `StackOverflowError`. Se arregla con `@ToString.Exclude` en uno de los dos lados. Es típico en las entidades de JPA con relaciones en los dos sentidos.

</div>

### Más opciones

- **Un método**: `@ToString.Include` también vale en un método de instancia sin argumentos, y se imprime lo que devuelve.
- **Otro nombre u otro orden**: `@ToString.Include(name = "tel", rank = 1)`. Los de `rank` más alto salen primero; sin indicarlo, es 0.
- **La superclase**: `@ToString(callSuper = true)` añade el `toString()` del padre. Por defecto sus campos no salen. Sin una superclase propia no lo pongas: el de `Object` no dice nada útil.
- **Los getters**: si un campo tiene getter, Lombok lo llama en vez de leer el campo. Con `doNotUseGetters = true` lee el campo directamente.

No escribas código que lea el texto de un `toString()` generado: el formato puede cambiar entre versiones de Lombok.

## Si el método ya existe

Lombok **no pisa lo que has escrito**. Si ya hay un método con ese nombre y el mismo número de parámetros, se queda el tuyo. Así puedes poner `@Getter` en la clase y escribir a mano solo el getter especial.

<div class="aviso ojo">
<p class="aviso-titulo">Si el método ya existe, Lombok no lo genera</p>

Con la anotación en la clase, Lombok se salta ese getter en silencio. Con `@ToString`, o con `@Getter` en el propio campo, te avisa al compilar:

```text
[WARNING] Visita.java:[11,1] Not generating toString(): A method with that name already exists
```

Si añades `@ToString` y la salida no cambia, seguramente te has dejado el método antiguo.

</div>

## Práctica

Vas a quitar de la clínica los getters de `Mascota` y los dos `toString()` escritos a mano **sin que cambie lo que imprimen**, y a crear una clase de ajustes con `@Setter`.

- [ ] En `Mascota`, pon `@Getter` en la clase y borra sus cinco getters. No toques el builder: se cambia en el capítulo 06.
- [ ] En `Mascota`, pon `@ToString` en la clase y borra el `toString()`. Deja fuera `fechaNacimiento` y `propietario` con `@ToString.Exclude`, para que se siga imprimiendo `Mascota(id=…, nombre=…, especie=…)`.
- [ ] En `Visita`, usa la otra forma: `@ToString(onlyExplicitlyIncluded = true)` en la clase y `@ToString.Include` en `id`, `fechaHora` y `estado`. Borra el `toString()`.
- [ ] En `infraestructura/adaptador/salida/laboratorio`, crea la clase `LaboratorioPropiedades` con un solo campo, `private int fallarCada;`. Ponle `@Getter` y `@Setter` de Lombok, y `@Component` y `@ConfigurationProperties("clinica.laboratorio")` de Spring (`org.springframework.stereotype.Component` y `org.springframework.boot.context.properties.ConfigurationProperties`).
- [ ] En `LaboratorioSimulado`, cambia el parámetro `@Value(…) int fallarCada` del constructor por `LaboratorioPropiedades propiedades`, y asigna `propiedades.getFallarCada()`. Borra también el `import` de `@Value`, que ya no se usa.
- [ ] Ejecuta `./mvnw test`: 6 en verde.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<div class="aviso info">
<p class="aviso-titulo">Para qué sirve aquí el setter</p>

`@ConfigurationProperties` es de Spring Boot: crea el objeto y le pasa los valores de `application.yml`. En una clase como esta, Spring llama a `setFallarCada(3)` con lo que encuentra en `clinica.laboratorio.fallar-cada`. Por eso el campo no es `final` y necesita el setter.

</div>

<details class="aviso ejemplo">
<summary>Solución</summary>

`Mascota.java` (el constructor, `equals`, `hashCode` y el builder no cambian):

```java
@Getter
@ToString
public class Mascota {

    private final MascotaId id;
    private final String nombre;
    private final Especie especie;
    @ToString.Exclude
    private final LocalDate fechaNacimiento;
    @ToString.Exclude
    private final Propietario propietario;
```

`Visita.java`:

```java
@Getter
@ToString(onlyExplicitlyIncluded = true)
public class Visita {

    @ToString.Include
    private final VisitaId id;
    private final MascotaId mascotaId;
    private final String veterinario;
    @ToString.Include
    private final LocalDateTime fechaHora;
    private final String motivo;
    @ToString.Include
    private EstadoVisita estado;
```

`LaboratorioPropiedades.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.laboratorio;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

import lombok.Getter;
import lombok.Setter;

/** Los ajustes de {@code clinica.laboratorio} en application.yml. */
@Component
@ConfigurationProperties("clinica.laboratorio")
@Getter
@Setter
public class LaboratorioPropiedades {

    private int fallarCada;
}
```

Y el constructor de `LaboratorioSimulado.java`, sin el `import` de `@Value`:

```java
public LaboratorioSimulado(LaboratorioPropiedades propiedades) {
    this.fallarCada = propiedades.getFallarCada();
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué getter genera un campo <code>boolean activa</code>? ¿Y uno <code>Boolean activa</code>?</summary>

`isActiva()` el primero y `getActiva()` el segundo: `is` es solo para el tipo primitivo.

</details>

<details class="aviso pregunta">
<summary>Tienes <code>@Setter</code> en la clase y no quieres setter para <code>version</code>. ¿Cómo lo quitas?</summary>

Con `@Setter(AccessLevel.NONE)` en ese campo: la anotación del campo manda sobre la de la clase.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>Visita</code> no lleva <code>@Setter</code>?</summary>

Porque `setEstado` dejaría cancelar una visita sin pasar por `cancelar()`, que es quien comprueba las reglas.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo usas <code>onlyExplicitlyIncluded = true</code> en vez de <code>@ToString.Exclude</code>?</summary>

Cuando quieres imprimir solo unos pocos campos, o cuando hay datos delicados: un campo nuevo no se imprime hasta que lo marques.

</details>

<details class="aviso pregunta">
<summary>Añades <code>@ToString</code> y la salida es la de siempre. ¿Qué ha pasado?</summary>

Que el `toString()` escrito a mano sigue ahí. Lombok no lo pisa: avisa al compilar y no genera nada.

</details>

<details class="aviso pregunta">
<summary>Una subclase con <code>@ToString</code> no imprime los campos del padre. ¿Cómo lo arreglas?</summary>

Con `@ToString(callSuper = true)`.

</details>

## Para la chuleta

<img src="/img/cursos/lombok/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="387" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@Setter class …` | Setters, salvo los final |
| `@Setter private …` | Solo ese campo |
| `AccessLevel.PROTECTED` | Cambia quién lo usa |
| `AccessLevel.NONE` | No genera el método |
| `@ToString` | Imprime los campos |
| `@ToString.Exclude` | Deja fuera un campo |
| `onlyExplicitlyIncluded` | Solo lo marcado |
| `@ToString.Include` | Marca lo que sale |
| `callSuper = true` | Añade el del padre |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [@Getter y @Setter](https://projectlombok.org/features/GetterSetter)
- [@ToString](https://projectlombok.org/features/ToString)
- Comprobado con Lombok 1.18.48 en la clínica, porque la documentación no lo dice: los mensajes de los avisos, cuándo se salta un método en silencio, los campos `final` con `@Setter` en la clase, el setter de un `boolean` que empieza por `is` y el `StackOverflowError` con dos objetos que se apuntan. `@ConfigurationProperties` es de Spring Boot, no de Lombok.

</details>
