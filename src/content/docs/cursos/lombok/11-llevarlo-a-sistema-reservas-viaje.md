---
title: "Llevarlo a sistema-reservas-viaje"
description: "Revisar cómo usa Lombok un proyecto real: buscar los usos con riesgo, subir la versión, fijar reglas con lombok.config y sacar los datos personales de los toString()."
sidebar: {"order": 11, "label": "11 · Llevarlo a sistema-reservas-viaje", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Revisar en unos minutos cómo usa Lombok un proyecto.
- Reconocer un `toString()` que saca datos personales.
- Subir la versión de Lombok con seguridad.
- Dejar escritas las reglas para que las vigile el compilador.
- Distinguir lo que hay que cambiar de lo que está bien como está.

</div>

La clínica era pequeña y la has cambiado tú entera. Aquí es distinto: `sistema-reservas-viaje` ya usa Lombok en más de cien sitios. No se trata de añadir anotaciones, sino de **revisar las que hay**.

## Primero, contar

Antes de cambiar nada, mira qué se usa. Esta orden cuenta cada anotación:

```bash
grep -rhoE '^ *@(Getter|Setter|ToString|EqualsAndHashCode|Data|Value|Builder|Slf4j|RequiredArgsConstructor|FieldDefaults)\b' --include='*.java' . | tr -d ' ' | sort | uniq -c | sort -rn
```

El resultado, con lo que dice de cada una lo que has aprendido:

| Anotación | Usos | Riesgo |
|---|---|---|
| `@Slf4j` | 57 | — |
| `@RequiredArgsConstructor` | 49 | — |
| `@Getter` | 45 | — |
| `@Builder` | 36 | valores por defecto |
| `@EqualsAndHashCode` | 14 | qué campos cuenta |
| `@ToString` | 13 | qué campos escribe |
| `@Setter` | 7 | dónde está |
| `@Data` | 2 | dónde está |
| `@FieldDefaults` | 1 | experimental |

Los 36 de `@Builder` incluyen 10 `@Builder.Default`. Las tres primeras filas son la mayoría y no dan problemas. **El tiempo se dedica a las demás.**

## Lo que está bien

Una revisión también dice qué no hay que tocar:

- **Ningún logger a mano**: todas las clases que escriben logs usan `@Slf4j`.
- **Ningún `@Setter` ni `@Data` en el dominio**: están en las entidades de JPA y en los DTO.
- **El builder de `DatosPersonales`**, en el dominio, usa `@Builder(toBuilder = true)` y escribe a mano el `build()` para comprobar los datos: es lo que en el capítulo 06 se llamaba «completarlo a mano».
- **Los setters de los dos `@Data`**: están en DTO de entrada y salida, que no tienen reglas que proteger. Su `toString()` es otra cosa, como verás ahora.

## Lo que hay que arreglar

### Los `toString()` de las entidades de JPA

`ClienteEntidad` dice qué campos **no** quiere escribir:

```java
@ToString(exclude = "tarjetas")
public class ClienteEntidad {
```

Deja fuera las tarjetas, y con razón: es una relación, y al escribirla se consultaría la base de datos. Pero **todo lo demás entra**: el DNI, el email, el teléfono y la dirección. Basta un `log.debug("Guardando {}", entidad)` para que acaben en un archivo de log. Ha pasado porque la lista es de exclusiones: cada campo nuevo sale, salvo que alguien se acuerde.

`TarjetaCreditoEntidad` tiene el mismo problema, y es peor: escribe el número de la tarjeta. El campo se llama `numeroEncriptado`, pero en este proyecto de ejemplo solo está **codificado en Base64**, y eso lo deshace cualquiera. El propio código avisa de que en producción haría falta un cifrado de verdad.

La solución es darle la vuelta, como en el capítulo 02: **no sale nada que no esté marcado**.

```java
@ToString(onlyExplicitlyIncluded = true)
public class ClienteEntidad {

    @ToString.Include
    private String id;
    // …
}
```

<div class="aviso info">
<p class="aviso-titulo">Los datos personales y los logs</p>

Los logs se copian, se envían a otros sistemas y se guardan mucho tiempo, con menos control que la base de datos. Lo más seguro es que un dato personal no llegue nunca a ellos. Con el identificador basta para buscar al cliente.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Las entidades no son las únicas</p>

El mismo descuido está en más sitios de `servicio-clientes`: `DatosPersonales` excluye el DNI y el teléfono, pero escribe el nombre, el email y la fecha de nacimiento; `Cliente` escribe los datos personales y la dirección, y varios eventos, como `ClienteCreadoEvento`, el email. En `servicio-reservas`, el `@Data` de `IniciarReservaDTO` escribe el email y el teléfono de contacto. La práctica arregla las dos entidades; el resto se corrige igual.

</div>

### `of` y `exclude`, la forma antigua

La igualdad de esas entidades está bien pensada, por el `id`, pero escrita con la forma antigua:

```java
@EqualsAndHashCode(of = "id")
```

Funciona. Aun así, la guía prefiere `@EqualsAndHashCode.Include` en el campo, y avisa de que `of` y `exclude` se marcarán como obsoletos. Ya que vas a tocar esas líneas, cámbialas.

### Ninguna regla escrita

No hay ningún `lombok.config`. Que el dominio no tenga setters es una costumbre del equipo, y las costumbres se olvidan. Con el archivo del capítulo 10 lo comprueba el compilador.

## Subir la versión

El proyecto usa la 1.18.40, en la propiedad `lombok.version` del `pom.xml` de la raíz. Un orden prudente:

1. Lanza los tests **antes** de tocar nada, para saber que parten en verde.
2. Cambia solo la versión y vuelve a lanzarlos.
3. Haz un commit con ese cambio y nada más.

Si algo falla después, sabrás si ha sido la versión o tu cambio.

<div class="aviso info">
<p class="aviso-titulo">Lombok y MapStruct, juntos</p>

Los dos generan código al compilar, y MapStruct necesita ver los getters de Lombok. Por eso el `pom.xml` lleva también `lombok-mapstruct-binding`, que los pone de acuerdo. No lo quites al actualizar.

</div>

## Práctica

Vas a trabajar en tu copia de [sistema-reservas-viaje](https://github.com/java-cadabra/sistema-reservas-viaje), un proyecto público. Solo cambia `servicio-clientes`.

- [ ] Clona el proyecto y crea una rama desde el mismo punto que el capítulo:

  ```bash
  git clone https://github.com/java-cadabra/sistema-reservas-viaje.git
  cd sistema-reservas-viaje
  git switch -c tutorial/lombok c679e53
  ```

- [ ] Lanza los tests, para saber que parten en verde:

  ```bash
  ./mvnw -pl servicio-clientes test
  ```

- [ ] Sube Lombok a la 1.18.48 en el `pom.xml` de la raíz, vuelve a lanzar los tests y haz un commit.
- [ ] Junto a ese `pom.xml`, crea `lombok.config`: que no se busque más arriba y que `build()` y `withX()` lleven `@CheckReturnValue`.
- [ ] En la carpeta `dominio` de `servicio-clientes`, crea otro que prohíba `@Data` y `@Setter`.
- [ ] En `ClienteEntidad`, haz que `toString()` escriba solo `id` y `estado`, y que se siga comparando por `id`. Sin `of` ni `exclude`.
- [ ] En `TarjetaCreditoEntidad`, lo mismo: `toString()` con `id`, `ultimosDigitos` y `validada`, e igualdad por `id`.
- [ ] Lanza `./mvnw -pl servicio-clientes clean test`.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En el `pom.xml` de la raíz:

```xml
<lombok.version>1.18.48</lombok.version>
```

`lombok.config`, en la raíz:

```properties
config.stopBubbling = true
lombok.checkReturnValueAnnotation += lombok
```

`lombok.config`, en `dominio`:

```properties
lombok.data.flagUsage = error
lombok.setter.flagUsage = error
```

`ClienteEntidad.java`, solo lo que cambia:

```java
@ToString(onlyExplicitlyIncluded = true)
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class ClienteEntidad {

    @Id
    @Column(name = "id", nullable = false, length = 36)
    @ToString.Include
    @EqualsAndHashCode.Include
    private String id;

    // … y @ToString.Include también en estado
```

`TarjetaCreditoEntidad.java`, solo lo que cambia:

```java
@ToString(onlyExplicitlyIncluded = true)
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
public class TarjetaCreditoEntidad {

    @Id
    @Column(name = "id", nullable = false, length = 36)
    @ToString.Include
    @EqualsAndHashCode.Include
    private String id;

    // … y @ToString.Include también en ultimosDigitos y en validada
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué es más seguro marcar lo que se incluye que lo que se excluye?</summary>

Porque un campo nuevo no sale hasta que alguien lo decide. Con exclusiones, sale hasta que alguien se da cuenta.

</details>

<details class="aviso pregunta">
<summary><code>@ToString(exclude = &quot;tarjetas&quot;)</code> evitaba un problema y dejaba otro. ¿Cuáles?</summary>

Evitaba consultar la base de datos al escribir la relación. Dejaba los datos personales en el texto.

</details>

<details class="aviso pregunta">
<summary>¿Por qué subir la versión en un commit aparte?</summary>

Para saber, si algo falla, si la causa es la versión o tus otros cambios.

</details>

<details class="aviso pregunta">
<summary>Encuentras <code>@Data</code> en un DTO de entrada. ¿Lo cambias?</summary>

Por los setters, no hace falta: un DTO no tiene reglas que proteger. Pero mira qué escribe su `toString()`: si lleva datos personales, añade `@ToString(onlyExplicitlyIncluded = true)`.

</details>

<details class="aviso pregunta">
<summary>¿Qué gana el proyecto con un <code>lombok.config</code> en <code>dominio</code>, si nadie usa allí <code>@Setter</code>?</summary>

Que siga siendo así: quien lo intente verá el error al compilar.

</details>

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [@ToString](https://projectlombok.org/features/ToString)
- [@EqualsAndHashCode](https://projectlombok.org/features/EqualsAndHashCode)
- [Sistema de configuración](https://projectlombok.org/features/configuration)
- [@Data](https://projectlombok.org/features/Data)
- Comprobado en `sistema-reservas-viaje` (rama `develop`, commit `c679e53`) con Lombok 1.18.40 y 1.18.48: el recuento, lo que escriben los `toString()` y que los tests de `servicio-clientes` pasan con las dos versiones. El riesgo de las relaciones LAZY y de comparar una entidad por su `id` es de JPA, no de Lombok.

</details>
