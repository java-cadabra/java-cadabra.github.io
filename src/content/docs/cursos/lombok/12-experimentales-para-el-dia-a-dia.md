---
title: "Experimentales para el día a día"
description: "@StandardException, @UtilityClass, @FieldDefaults, @Accessors, @Jacksonized y @FieldNameConstants: qué hacen, qué riesgo tiene cada una y cuándo compensan."
sidebar: {"order": 12, "label": "12 · Experimentales para el día a día", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué significa que una anotación sea experimental.
- Escribir una excepción completa en dos líneas con `@StandardException`.
- Crear clases de utilidades con `@UtilityClass`.
- Leer un JSON con valores por defecto con `@Jacksonized`.
- Para qué sirven `@FieldDefaults`, `@Accessors` y `@FieldNameConstants`.

</div>

## Qué es «experimental»

Vienen en el mismo JAR y se importan de `lombok.experimental`. Funcionan, pero la guía avisa de que se prueban menos, sus errores tardan más en arreglarse y **pueden cambiar o desaparecer**.

Eso no las prohíbe: `@Value`, `@Builder`, `@With` y `@SuperBuilder` empezaron así. Antes de usar una, piensa cuánto costaría quitarla. Esto es lo que dice la guía de cada una:

| Anotación | Futuro, según la guía |
|---|---|
| `@StandardException` | no lo dice |
| `@Jacksonized` | no lo dice |
| `@FieldDefaults` | neutral |
| `@Accessors` | neutral |
| `@FieldNameConstants` | neutral |
| `@UtilityClass` | negativo |

`@Jacksonized` se importa de otro sitio: `lombok.extern.jackson`.

## `@StandardException`

Una excepción propia debería tener cuatro constructores: vacío, con mensaje, con causa y con los dos. Casi nadie los escribe todos, y un día hace falta la causa y no está. Con esto, están los cuatro:

```java
@StandardException
public class LaboratorioNoDisponibleExcepcion extends RuntimeException {
}
```

```java
throw new LaboratorioNoDisponibleExcepcion("El laboratorio no responde", causa);
```

Si escribes alguno a mano, Lombok genera los demás. La superclase tiene que tener el constructor vacío y el que recibe un `String`.

La guía dice que hay pocas razones para no ponerla en todas tus excepciones.

<div class="aviso info">
<p class="aviso-titulo">Por qué importa la causa</p>

Al convertir una excepción en otra tuya, si no pasas la original como causa, su traza se pierde y en el log no queda rastro de lo que falló de verdad.

</div>

## `@UtilityClass`

Para clases que solo agrupan funciones, como `Math`:

```java
@UtilityClass
public class Telefonos {

    public String normalizar(String telefono) {
        return telefono.replaceAll("[\\s-]", "");
    }
}
```

- La clase sale `final`, con un constructor privado que lanza una excepción.
- **Todos los miembros son `static`** aunque no lo escribas: se llama `Telefonos.normalizar(…)`.

<div class="aviso ojo">
<p class="aviso-titulo">No se pueden importar sus métodos de uno en uno</p>

`import static …Telefonos.normalizar;` no compila si las dos clases se compilan a la vez: `cannot find symbol`. Con asterisco sí (`Telefonos.*`), o sin importación estática. Por este problema la guía ve difícil que deje de ser experimental.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Quien lee no ve el <code>static</code></p>

El método parece normal y no lo es. Si tu equipo no conoce la anotación, una clase `final` con un constructor privado y `static` escrito se entiende mejor, y son dos líneas más.

</div>

## `@Jacksonized`

<div class="aviso info">
<p class="aviso-titulo">Qué es Jackson</p>

Es la biblioteca con la que Spring convierte JSON en objetos y al revés. Para crear un objeto necesita saber cómo: un constructor vacío y setters, un `record` o, como aquí, un builder.

</div>

Jackson no sabe usar por sí solo un builder de Lombok:

```text
Cannot construct instance of PeticionAnaliticaDTO (no Creators, like default constructor, exist)
```

`@Jacksonized`, junto a `@Builder`, se lo explica:

```java
@Value
@Builder
@Jacksonized
public class PeticionAnaliticaDTO {

    UUID visitaId;
    @Singular("prueba")
    List<String> pruebas;
    @Builder.Default
    int plazoDias = 3;
}
```

Lo que se gana frente a un `record` son los **valores por defecto**: si el JSON no trae `plazoDias`, vale 3. Con un `record`, el `int` que falta es un error en Jackson 3.

Hay que decir en `lombok.config` qué Jackson usas. Spring Boot 4 trae la 3:

```properties
lombok.jacksonized.jacksonVersion += 3
```

<div class="aviso ojo">
<p class="aviso-titulo">Sin esa clave, Lombok genera código para Jackson 2</p>

Avisa, y si en el proyecto solo está la 3, no compila:

```text
warning: Ambiguous: Jackson2 and Jackson3 exist; define which variant(s) you want in 'lombok.config'.
error: package com.fasterxml.jackson.databind.annotation does not exist
```

</div>

## `@FieldNameConstants`

Crea una clase interna, `Fields`, con el nombre de cada campo como texto:

```java
PeticionAnaliticaDTO.Fields.plazoDias   // "plazoDias"
```

Sirve donde una biblioteca pide el nombre de un campo como texto, por ejemplo al ordenar una consulta o en un `@Mapping` de MapStruct. Si renombras el campo, el uso antiguo deja de compilar en vez de fallar al ejecutar.

Con `asEnum = true` genera un enum. No vale para las propias anotaciones de Lombok, que necesitan el texto escrito.

## `@FieldDefaults`

Pone `private`, `final` o los dos en todos los campos:

```java
@Service
@RequiredArgsConstructor
@FieldDefaults(level = AccessLevel.PRIVATE, makeFinal = true)
public class MascotaServicio {

    MascotaRepositorio mascotas;
    MascotaMapper mapper;
}
```

Es lo que hace `@Value` por dentro. Un campo que no deba ser `final` se marca con `@NonFinal`, y uno que no deba ser `private`, con `@PackagePrivate`.

Ahorra dos palabras por campo, y a cambio hay que mirar arriba para saber qué es cada uno. **En una clase con pocos campos no compensa.**

## `@Accessors`

Cambia cómo son los getters y los setters:

| Opción | Getter | Setter |
|---|---|---|
| Normal | `getNombre()` | `void setNombre(…)` |
| `chain = true` | `getNombre()` | `setNombre(…)`, devuelve `this` |
| `fluent = true` | `nombre()` | `nombre(…)`, devuelve `this` |

Con `makeFinal = true`, además, salen `final`.

<div class="aviso ojo">
<p class="aviso-titulo">Muchas bibliotecas buscan <code>get</code> y <code>set</code></p>

Las que leen un objeto por sus getters no reconocen `nombre()`. Con Jackson se arregla añadiendo `@Jacksonized` a la clase. Antes de usar `fluent`, mira quién más lee ese objeto.

</div>

## Práctica

Vas a completar las excepciones de la clínica, a guardar los teléfonos siempre igual y a preparar la petición de analíticas que llegará en JSON.

- [ ] En `NoEncontradoExcepcion`, `VisitaNoPermitidaExcepcion` y `LaboratorioNoDisponibleExcepcion`, borra el constructor y pon `@StandardException`.
- [ ] En `dominio.modelo`, crea `Telefonos` con `@UtilityClass` y un método `String normalizar(String telefono)` que quite los espacios y los guiones, sin escribir `static`.
- [ ] En el constructor de `Propietario`, después de las comprobaciones, asigna `telefono = Telefonos.normalizar(telefono);`.
- [ ] En el `lombok.config` de la raíz, indica que usas Jackson 3.
- [ ] En `aplicacion.dto`, crea `PeticionAnaliticaDTO` como la del capítulo: `UUID visitaId`, `List<String> pruebas` e `int plazoDias`, que vale 3 si no llega. Tiene que poder leerse de un JSON y tener las constantes con los nombres de sus campos.
- [ ] Ejecuta `./mvnw clean test`: 6 en verde.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

Una de las excepciones; las otras dos son iguales:

```java
package dev.javacadabra.clinica.dominio.excepcion;

import lombok.experimental.StandardException;

@StandardException
public class NoEncontradoExcepcion extends RuntimeException {
}
```

`Telefonos.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import lombok.experimental.UtilityClass;

/** Operaciones con números de teléfono. */
@UtilityClass
public class Telefonos {

    public String normalizar(String telefono) {
        return telefono.replaceAll("[\\s-]", "");
    }
}
```

`Propietario.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

/** Objeto de valor: los datos de contacto de la persona responsable de una mascota. */
public record Propietario(String nombre, String telefono, String email) {

    public Propietario {
        if (nombre == null || nombre.isBlank()) {
            throw new IllegalArgumentException("El nombre del propietario es obligatorio");
        }
        if (telefono == null || telefono.isBlank()) {
            throw new IllegalArgumentException("El teléfono del propietario es obligatorio");
        }
        telefono = Telefonos.normalizar(telefono);
    }
}
```

Lo que se añade al `lombok.config` de la raíz:

```properties
# La clínica usa Jackson 3, el de Spring Boot 4
lombok.jacksonized.jacksonVersion += 3
```

`PeticionAnaliticaDTO.java`:

```java
package dev.javacadabra.clinica.aplicacion.dto;

import java.util.List;
import java.util.UUID;

import lombok.Builder;
import lombok.Singular;
import lombok.Value;
import lombok.experimental.FieldNameConstants;
import lombok.extern.jackson.Jacksonized;

/** Lo que llega en JSON para pedir una analítica. */
@Value
@Builder
@Jacksonized
@FieldNameConstants
public class PeticionAnaliticaDTO {

    UUID visitaId;
    @Singular("prueba")
    List<String> pruebas;
    @Builder.Default
    int plazoDias = 3;
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué riesgo tiene usar una anotación experimental?</summary>

Que cambie o desaparezca en otra versión, y que sus errores tarden más en arreglarse.

</details>

<details class="aviso pregunta">
<summary>¿Cuántos constructores genera <code>@StandardException</code>?</summary>

Hasta cuatro: vacío, con mensaje, con causa y con los dos. Los que ya tengas escritos no los genera.

</details>

<details class="aviso pregunta">
<summary>En una <code>@UtilityClass</code> escribes <code>public String normalizar(…)</code>. ¿Cómo se llama desde fuera?</summary>

`Telefonos.normalizar(…)`: el método es `static` aunque no lo ponga.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo preferirías <code>@Jacksonized</code> con <code>@Builder</code> a un <code>record</code>?</summary>

Cuando el JSON puede no traer algún dato y quieres un valor por defecto.

</details>

<details class="aviso pregunta">
<summary>Una clase con <code>@Accessors(fluent = true)</code> no se convierte a JSON. ¿Por qué?</summary>

Porque Jackson busca métodos que empiecen por `get`. Se arregla con `@Jacksonized`.

</details>

## Para la chuleta

<img src="/img/cursos/lombok/comunes/12-chuleta.svg" alt="Lo que añade el capítulo 12 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@StandardException` | Los 4 constructores |
| `@UtilityClass` | Todo static |
| `@Jacksonized` | Builder desde JSON |
| `@FieldNameConstants` | Nombres como texto |
| `@FieldDefaults` | private final en todos |
| `@Accessors` | Getters sin get |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Experimental](https://projectlombok.org/features/experimental/index)
- [@StandardException](https://projectlombok.org/features/experimental/StandardException)
- [@UtilityClass](https://projectlombok.org/features/experimental/UtilityClass)
- [@FieldDefaults](https://projectlombok.org/features/experimental/FieldDefaults)
- [@Accessors](https://projectlombok.org/features/experimental/Accessors)
- [@Jacksonized](https://projectlombok.org/features/experimental/Jacksonized)
- [@FieldNameConstants](https://projectlombok.org/features/experimental/FieldNameConstants)
- Comprobado con Lombok 1.18.48 en la clínica, porque la documentación no lo dice: los mensajes y los errores de Jackson. En `@StandardException`, la guía se contradice sobre el mensaje cuando solo se da la causa; en la 1.18.48 se copia el de la causa.

</details>
