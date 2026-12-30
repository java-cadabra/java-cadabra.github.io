---
title: "Configuración y delombok"
description: "lombok.config para fijar cómo se comporta Lombok en todo el proyecto o en un paquete, prohibir anotaciones en el dominio y ver el código generado con delombok."
sidebar: {"order": 10, "label": "10 · Configuración y delombok", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Cambiar el comportamiento de Lombok en todo el proyecto con `lombok.config`.
- Tener reglas distintas en un paquete.
- Prohibir `@Data` y `@Setter` en el dominio, y que lo vigile el compilador.
- Ver el código que genera Lombok con delombok.

</div>

## `lombok.config`

Es un archivo de texto con una clave por línea. Vale para **la carpeta en la que está y todas las de dentro**:

```properties
# Esto es un comentario
config.stopBubbling = true
lombok.log.fieldName = registro
```

Lombok lo busca subiendo desde cada archivo `.java` hasta la raíz del disco. `config.stopBubbling = true` le dice que no siga subiendo. Ponlo en el de la raíz del proyecto, para que no le afecte otro que haya por encima.

Si hay varios, **gana el más cercano** al archivo:

```text
clinica-veterinaria-lombok/
├── lombok.config                    → todo el proyecto
├── pom.xml
└── src/main/java/…/clinica/
    ├── dominio/
    │   └── lombok.config            → solo el dominio, además del de arriba
    └── infraestructura/
```

| Escribes | Qué hace |
|---|---|
| `clave = valor` | Fija el valor |
| `clave += valor` | Lo añade, si la clave es una lista |
| `clave -= valor` | Lo quita de la lista |
| `clear clave` | Vuelve al valor por defecto |
| `import ../comun.config` | Trae otro archivo; va al principio |

<div class="aviso ojo">
<p class="aviso-titulo">Después de cambiarlo, compila con <code>clean</code></p>

Maven solo recompila si cambia algún `.java`, y `lombok.config` no lo es. Sin `clean`, parece que tu cambio no hace nada:

```bash
./mvnw clean test
```

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Una errata en la clave no es un error</p>

Lombok escribe una línea y sigue compilando, así que es fácil no verla:

```text
Unknown key 'lombok.data.flagUsag' (…/lombok.config:2)
```

</div>

## Claves útiles

| Clave | Para qué |
|---|---|
| `lombok.nonNull.exceptionType` | Qué lanza `@NonNull` |
| `lombok.<anotación>.flagUsage` | Avisar o prohibir su uso |
| `lombok.equalsAndHashCode.callSuper` | `callSuper` por defecto |
| `lombok.singular.auto` | Singulares en inglés, sí o no |
| `lombok.log.fieldName` | Nombre del campo de log |
| `lombok.checkReturnValueAnnotation` | Avisar si se ignora una copia |
| `lombok.copyableAnnotations` | Anotaciones que se copian |

- **`nonNull.exceptionType`**: con `IllegalArgumentException`, un dato que falta en un `@NonNull` acaba en un 400 en la clínica, como los demás. Es lo que quedó pendiente en el capítulo 04.
- **`singular.auto = false`**: te obliga a escribir el singular en `@Singular`. Muy recomendable si programas en español.
- **`checkReturnValueAnnotation += lombok`**, nueva en la 1.18.48: marca con `@CheckReturnValue` los métodos generados que no sirven de nada si no usas lo que devuelven, como `build()`, los `withX()` y los getters. IntelliJ, Error Prone y SpotBugs avisan entonces si alguien no usa lo que devuelven, el despiste del capítulo 07.
- **`copyableAnnotations`**: el constructor generado no lleva las anotaciones de tus campos. Si usas, por ejemplo, `@Qualifier` de Spring en un campo, añádela a esta lista para que pase al parámetro.

Para ver todas las que admite tu versión, o las que se aplican a una carpeta o a un archivo concreto:

```bash
java -jar ~/.m2/repository/org/projectlombok/lombok/1.18.48/lombok-1.18.48.jar config -g --verbose
```

```bash
java -jar ~/.m2/repository/org/projectlombok/lombok/1.18.48/lombok-1.18.48.jar config src/main/java/dev/javacadabra/clinica/dominio
```

<div class="aviso info">
<p class="aviso-titulo">Lombok y la cobertura de los tests</p>

Lombok marca lo que genera con `@lombok.Generated`, y JaCoCo, que mide qué código pasa por los tests, lo salta. En muchos proyectos verás `lombok.addLombokGeneratedAnnotation = true` para activarlo. En la 1.18.48 **ya viene activado**.

</div>

## Prohibir una anotación

`flagUsage` admite `warning` y `error`. Con `error`, usarla no compila:

```properties
lombok.data.flagUsage = error
```

```text
Use of @Data is flagged according to lombok configuration.
```

En la clínica, el dominio cambia con métodos que comprueban reglas, no con setters. Hasta ahora era una costumbre; con un `lombok.config` en `dominio`, **lo vigila el compilador**. Fuera, `LaboratorioPropiedades` sigue usando `@Data` sin problema.

`lombok.experimental.flagUsage` sirve para todas las experimentales a la vez.

<div class="aviso ojo">
<p class="aviso-titulo">Las claves <code>fieldDefaults</code> cambian clases sin Lombok</p>

`lombok.fieldDefaults.defaultFinal` y `lombok.fieldDefaults.defaultPrivate` hacen `final` o `private` los campos de **todas** las clases, tengan o no una anotación de Lombok. Quien lea el código no lo verá por ninguna parte.

</div>

## Delombok: ver el código generado

`javap` enseña qué métodos hay; delombok enseña el código Java completo. Va dentro del mismo JAR. Con `-p` lo escribe en pantalla:

```bash
java -jar ~/.m2/repository/org/projectlombok/lombok/1.18.48/lombok-1.18.48.jar delombok -p src/main/java/dev/javacadabra/clinica/dominio/modelo/Dosis.java
```

Un trozo de lo que sale:

```java
public Dosis withMiligramos(final double miligramos) {
    return this.miligramos == miligramos ? this : new Dosis(this.medicamento, miligramos);
}
```

Para una carpeta entera, con `-d` se indica dónde dejar el resultado. Tus archivos no cambian. Verás muchos errores de paquetes que no encuentra, como los de Spring, porque no le hemos dado las bibliotecas (se hace con `--classpath`); aun así, escribe los archivos:

```bash
java -jar ~/.m2/repository/org/projectlombok/lombok/1.18.48/lombok-1.18.48.jar delombok src/main/java -d target/delombok
```

Sirve para tres cosas:

- **Entender** qué hace una anotación, o por qué algo no va como esperas.
- **Dar el código a una herramienta que no entiende Lombok**, como `javadoc`.
- **Dejar de usar Lombok**: es un buen punto de partida, pero quedan marcas como `@lombok.Generated` y algún `import`. Hay que borrarlas antes de quitar la dependencia.

<div class="aviso consejo">
<p class="aviso-titulo">También desde IntelliJ</p>

En el menú `Refactor > Delombok` puedes sustituir una anotación por su código en el propio archivo. Es cómodo para mirar, y se deshace con `Ctrl+Z`.

</div>

## Práctica

Vas a fijar las reglas de Lombok en la clínica y a proteger el dominio.

- [ ] Junto al `pom.xml`, crea `lombok.config` con tres cosas: que no se busque más arriba, que `build()` y `withX()` lleven `@CheckReturnValue` y que `@NonNull` lance `IllegalArgumentException`.
- [ ] En `src/main/java/dev/javacadabra/clinica/dominio`, crea otro `lombok.config` que prohíba `@Data` y `@Setter`.
- [ ] Pruébalo: pon `@Data` en `Visita` y ejecuta `./mvnw clean compile`. No compila. Quítala.
- [ ] Mira con delombok qué excepción lanza ahora `Dosis` si el medicamento es `null`.
- [ ] Ejecuta `./mvnw clean test`: 6 en verde.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`lombok.config`, en la raíz:

```properties
# No buscar más lombok.config por encima de esta carpeta
config.stopBubbling = true

# Avisar a quien no use lo que devuelven build() y withX()
lombok.checkReturnValueAnnotation += lombok

# Un dato obligatorio que falta es un argumento incorrecto
lombok.nonNull.exceptionType = IllegalArgumentException
```

`dominio/lombok.config`:

```properties
# El dominio cambia de estado con sus métodos, no con setters
lombok.data.flagUsage = error
lombok.setter.flagUsage = error
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Dónde se pone <code>lombok.config</code> para que valga en todo el proyecto?</summary>

En la raíz, junto al `pom.xml`, con `config.stopBubbling = true`.

</details>

<details class="aviso pregunta">
<summary>Has cambiado una clave y todo sigue igual. ¿Qué miras?</summary>

Primero, si has compilado con `clean`. Después, si hay un `Unknown key` en la salida por una errata.

</details>

<details class="aviso pregunta">
<summary>¿Cómo evitas que alguien ponga <code>@Data</code> en una entidad del dominio?</summary>

Con `lombok.data.flagUsage = error` en un `lombok.config` de esa carpeta.

</details>

<details class="aviso pregunta">
<summary>El de la raíz prohíbe <code>@Data</code> y quieres permitirla en un paquete. ¿Qué escribes en el suyo?</summary>

`clear lombok.data.flagUsage`.

</details>

<details class="aviso pregunta">
<summary>¿Qué da delombok que no dé <code>javap</code>?</summary>

El código de cada método, no solo su nombre.

</details>

## Para la chuleta

<img src="/img/cursos/lombok/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `config.stopBubbling` | No busca más arriba |
| `….flagUsage = error` | Prohíbe una anotación |
| `nonNull.exceptionType` | Qué lanza @NonNull |
| `clear clave` | Vuelve a lo normal |
| `delombok -p Archivo` | Enseña lo generado |
| `config -g --verbose` | Todas las claves |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Sistema de configuración](https://projectlombok.org/features/configuration)
- [Delombok](https://projectlombok.org/features/delombok)
- [@NonNull](https://projectlombok.org/features/NonNull)
- Comprobado con Lombok 1.18.48 en la clínica, porque la documentación no lo dice: los mensajes, que Maven no recompila al cambiar `lombok.config` y que `lombok.addLombokGeneratedAnnotation` ya vale `true` por defecto (lo dice `lombok.jar config -g --verbose`; la guía explica la clave sin dar su valor por defecto).

</details>
