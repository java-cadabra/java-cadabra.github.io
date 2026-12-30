---
title: "Todo en uno: @Data y @Value"
description: "@Data para clases que cambian y @Value para objetos de valor, qué incluye cada una, cuándo no usarlas y en qué se diferencian de un record."
sidebar: {"order": 5, "label": "05 · Todo en uno: @Data y @Value", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué anotaciones reúnen `@Data` y `@Value`.
- Usar `@Data` en una clase de ajustes y `@Value` en un objeto de valor.
- Por qué `@Data` no encaja en una entidad.
- Qué diferencia hay entre `@Value` y un `record`.
- Que un objeto `@Value` puede llevar dentro una lista que cambia.

</div>

## Dos atajos

Cada una equivale a poner varias de las anotaciones que ya conoces:

| Genera | `@Data` | `@Value` |
|---|---|---|
| Getters | ✅ | ✅ |
| Setters | ✅ | — |
| `toString()` | ✅ | ✅ |
| `equals` y `hashCode` | ✅ | ✅ |
| Constructor | de lo obligatorio | de todos los campos |
| Campos `private final` | — | ✅ |
| Clase `final` | — | ✅ |

- **`@Data`** es para objetos que cambian. Su constructor es el de `@RequiredArgsConstructor`.
- **`@Value`** es para objetos que no cambian. Su constructor es el de `@AllArgsConstructor`.

## `@Data`: una clase de ajustes

`LaboratorioPropiedades` es el sitio ideal: Spring crea el objeto, lo rellena con setters y nadie le pide reglas.

```java
@Component
@ConfigurationProperties("clinica.laboratorio")
@Data
public class LaboratorioPropiedades {

    private int fallarCada;
}
```

Si necesitas cambiar una de las partes, añade su anotación y manda la tuya:

```java
@Data
@ToString(onlyExplicitlyIncluded = true)
public class Ajustes {

    @ToString.Include
    private String servidor;
    @Setter(AccessLevel.NONE)
    private int version;
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Si escribes un constructor, <code>@Data</code> ya no genera el suyo</p>

Vale para cualquier constructor, reciba lo que reciba, y lo mismo pasa con `@Value`. No avisa: el error sale en quien usaba el que ha desaparecido. Si quieres los dos, añade `@RequiredArgsConstructor` (o `@AllArgsConstructor`) de forma explícita.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>@Data</code> en una entidad abre la puerta a todo</p>

Si cambiaras las anotaciones de `Visita` por un `@Data` a secas, pasarían tres cosas, y ninguna da error:
- **Un setter para cada campo que no sea `final`**: cualquiera podría llamar a `setEstado(CANCELADA)` y saltarse las reglas de `cancelar()`.
- **La igualdad contaría todos los campos**: al cancelarla, un `HashSet` dejaría de encontrarla, como viste en el capítulo 03.
- **`toString()` lo imprimiría todo**, datos personales incluidos.

En una entidad, pon solo las anotaciones que necesites.

</div>

Si la clase con `@Data` hereda de otra, sale el aviso de `callSuper` del capítulo 03. `@Data` no tiene esa opción: se resuelve añadiendo `@EqualsAndHashCode(callSuper = true)`.

## `@Value`: un objeto de valor

```java
@Value
public class Dosis {

    String medicamento;
    double miligramos;
}
```

Fíjate en los campos: no llevan `private final`, porque `@Value` lo pone. Tampoco se puede heredar de ella:

```text
cannot inherit from final Dosis
```

Con `staticConstructor` el constructor sale privado y se crea con un método que se lee mejor (`@Data` también lo admite):

```java
@Value(staticConstructor = "de")
public class Dosis {
    // Dosis.de("Amoxicilina", 250)
}
```

Si algún campo tiene que poder cambiar, se marca con `@NonFinal`, de `lombok.experimental`. Antes de hacerlo, piensa si la clase sigue siendo un objeto de valor.

<div class="aviso ojo">
<p class="aviso-titulo">Hay otra <code>@Value</code>, la de Spring</p>

Si el IDE importa la de Spring (`org.springframework.beans.factory.annotation.Value`), el error es este:

```text
annotation @Value is missing a default value for the element 'value'
```

La que buscas es `lombok.Value`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>final</code> protege el campo, no lo que hay dentro</p>

Una lista dentro de un `@Value` se puede cambiar, porque el getter devuelve la misma lista:

```java
@Value
public class Receta {
    List<String> medicamentos;
}

receta.getMedicamentos().add("otro");   // funciona, y la receta ha cambiado
```

Se evita pasándole una lista que no se pueda modificar (`List.copyOf(…)`) o con un builder que use `@Singular` (capítulo 06).

</div>

## ¿`@Value` o `record`?

Un `record` es de Java y hace casi lo mismo sin Lombok. En la clínica, `Propietario`, `MascotaId` y todos los DTO son `record`.

| | `record` | `@Value` |
|---|---|---|
| Necesita Lombok | — | ✅ |
| Nombre del getter | `nombre()` | `getNombre()` |
| Constructor privado | — | ✅ |
| Heredar de otra clase | — | ✅ |
| Campos que no van en el constructor | — | ✅ |

**Empieza por `record`**, y usa `@Value` cuando necesites algo que no da: ocultar el constructor, getters con `get` porque una biblioteca los busca, o valores por defecto en un builder.

`Dosis` va con `@Value` porque queremos que solo se cree con `Dosis.de(…)`: el constructor de un `record` no puede ser menos visible que el propio `record`.

## Práctica

Vas a juntar las anotaciones de los ajustes en una y a crear un objeto de valor.

- [ ] En `LaboratorioPropiedades`, cambia `@Getter` y `@Setter` por `@Data`.
- [ ] En `dominio.modelo`, crea `Dosis` con `@Value(staticConstructor = "de")` y dos campos, en este orden: `String medicamento` y `double miligramos`. No escribas `private final`.
- [ ] Haz que el medicamento no pueda ser `null`.
- [ ] Ejecuta `./mvnw clean test`: 6 en verde.
- [ ] Mira lo que se ha generado, con `-p` para ver también lo privado:

  ```bash
  javap -p -cp target/classes dev.javacadabra.clinica.dominio.modelo.Dosis
  ```

- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`LaboratorioPropiedades.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.laboratorio;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

import lombok.Data;

/** Los ajustes de {@code clinica.laboratorio} en application.yml. */
@Component
@ConfigurationProperties("clinica.laboratorio")
@Data
public class LaboratorioPropiedades {

    private int fallarCada;
}
```

`Dosis.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

import lombok.NonNull;
import lombok.Value;

/** Objeto de valor: cuánto se da de un medicamento. */
@Value(staticConstructor = "de")
public class Dosis {

    @NonNull
    String medicamento;
    double miligramos;
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre el constructor de <code>@Data</code> y el de <code>@Value</code>?</summary>

El de `@Data` pide solo los campos `final` y los `@NonNull`; el de `@Value`, todos.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>Visita</code> no lleva <code>@Data</code>?</summary>

Porque tendría `setEstado`, que se salta las reglas. Además, a secas, se compararía por todos sus campos y los imprimiría todos.

</details>

<details class="aviso pregunta">
<summary>Escribes en una clase <code>@Data</code> un constructor con un parámetro y otra clase deja de compilar. ¿Qué ha pasado?</summary>

Que `@Data` ya no genera el suyo, y esa clase lo usaba.

</details>

<details class="aviso pregunta">
<summary>¿Es inmutable un <code>@Value</code> con una <code>List</code> dentro?</summary>

No del todo: no se puede cambiar de lista, pero sí añadir o quitar elementos, si la lista lo permite.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo usarías <code>@Value</code> en lugar de un <code>record</code>?</summary>

Cuando necesitas algo que el `record` no da, como un constructor privado, heredar de otra clase o getters que empiecen por `get`.

</details>

## Para la chuleta

<img src="/img/cursos/lombok/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="223" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@Data` | Para objetos que cambian |
| `@Value` | Para objetos inmutables |
| `staticConstructor = "de"` | Método en vez de new |
| `@NonFinal` | Ese campo puede cambiar |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [@Data](https://projectlombok.org/features/Data)
- [@Value](https://projectlombok.org/features/Value)
- Comprobado con Lombok 1.18.48 en la clínica, porque la documentación no lo dice: los mensajes, el `HashSet` que pierde el objeto y la lista que cambia dentro de un `@Value`. La comparación con `record` y el consejo sobre las entidades no son de la guía.

</details>
