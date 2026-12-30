---
title: "Adiós al NullPointerException"
description: "Decir en el código qué puede ser null y que el build lo haga cumplir: las anotaciones de JSpecify, NullAway y sus límites con Lombok y con los datos de fuera."
sidebar: {"order": 6, "label": "06 · Adiós al NullPointerException", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Escribir en el código qué puede ser `null` y qué no.
- Hacer que el build falle si alguien usa un valor que puede faltar sin comprobarlo.
- Leer los avisos de NullAway y decidir cómo arreglar cada uno.
- Reconocer un NullAway que está puesto y no revisa nada.
- Qué se le escapa: Lombok y los datos que llegan de fuera.

</div>

## La mascota sin chip

El ejemplo de este capítulo son **las fichas de la clínica**: se guardan las mascotas y, en recepción, se busca una por su nombre. Es también el proyecto de la práctica, y tiene cuatro clases:

| Clase | Qué hace |
|---|---|
| `Mascota` | Nombre, chip y propietario |
| `Propietario` | Nombre y correo |
| `Fichero` | Guarda las mascotas y las busca |
| `Recepcion` | Escribe la ficha de una mascota. Su `main` pide tres: Misu, Toby y Kira |

Misu tiene todos los datos. Toby no tiene chip y su dueño no ha dejado correo. Kira no ha venido nunca, así que no tiene ficha. Al ejecutar el programa:

```text
Misu | chip ES-941 | marta@ejemplo.dev
Exception in thread "main" java.lang.NullPointerException: Cannot invoke "String.toUpperCase(java.util.Locale)" because the return value of "dev.ejemplo.clinica.Mascota.chip()" is null
```

El método que falla es este:

```java
    public String ficha(String nombre) {
        Mascota mascota = fichero.buscar(nombre);
        return mascota.nombre()
                + " | chip "
                + mascota.chip().toUpperCase(Locale.ROOT)
                + " | "
                + mascota.propietario().correo().toLowerCase(Locale.ROOT);
    }
```

Error Prone ya está puesto en el proyecto y no dice nada. Es normal: en ningún sitio pone que el chip pueda faltar. `Mascota` lo declara así:

```java
public record Mascota(String nombre, String chip, Propietario propietario) {}
```

En Java, `String chip` significa «un texto, o nada». Con `nombre` pasa lo mismo, aunque el nombre no falte nunca. Quien lee la clase no puede saber cuál es cuál, y una herramienta, tampoco.

## Decirlo en el código

**JSpecify** es un conjunto de anotaciones para escribirlo. Lo han acordado varias empresas y proyectos de Java, para que todas las herramientas entiendan las mismas. Las que más se usan son dos:

| Anotación | Dónde | Qué dice |
|---|---|---|
| `@NullMarked` | En el paquete o la clase | Aquí nada es `null`, salvo que se diga |
| `@Nullable` | En un tipo | Esto puede ser `null` |

La idea es darle la vuelta a la norma: lo normal es que un valor esté, y se marca solo lo que puede faltar.

<img src="/img/cursos/linting-java/06-adios-al-nullpointerexception/dos-pasos.svg" alt="Marcar el paquete, señalar lo que puede faltar y comprobarlo al usarlo" width="690" height="115" loading="lazy" />

*Las anotaciones solo informan. Quien las hace cumplir es NullAway.*

Para marcar un paquete se crea en él un archivo `package-info.java`:

```java
@NullMarked
package dev.ejemplo.clinica;

import org.jspecify.annotations.NullMarked;
```

Y se anota lo que puede faltar:

```java
public record Mascota(String nombre, @Nullable String chip, Propietario propietario) {}
```

Son una dependencia normal, dentro de `<dependencies>`:

```xml
        <dependency>
            <groupId>org.jspecify</groupId>
            <artifactId>jspecify</artifactId>
            <version>1.0.1</version>
        </dependency>
```

<div class="aviso info">
<p class="aviso-titulo">¿Y los demás <code>@Nullable</code>?</p>

Hay muchos: de Jakarta, de Spring, de JetBrains… NullAway los entiende casi todos. En código nuevo, usa los de JSpecify.

</div>

<div class="aviso info">
<p class="aviso-titulo">En una lista o en un array</p>

`@Nullable` afecta al tipo que tiene justo detrás. `@Nullable List<String>` es una lista que puede faltar; `List<@Nullable String>`, una lista en la que pueden faltar elementos. En un array, para decir que puede faltar entero, se escribe `String @Nullable []`.

</div>

## NullAway: que se cumpla

**NullAway** es un complemento de Error Prone. Se pone en el mismo plugin del capítulo 05, y cambian dos cosas. Una entrada más en `<annotationProcessorPaths>`:

```xml
                        <path>
                            <groupId>com.uber.nullaway</groupId>
                            <artifactId>nullaway</artifactId>
                            <version>0.14.4</version>
                        </path>
```

Y sus opciones, en la línea de Error Prone:

```xml
<arg>-Xplugin:ErrorProne -Xep:NullAway:ERROR -XepOpt:NullAway:OnlyNullMarked=true</arg>
```

| Opción | Para qué |
|---|---|
| `-Xep:NullAway:ERROR` | Que pare el build. De serie solo avisa |
| `-XepOpt:NullAway:OnlyNullMarked=true` | Revisar solo lo marcado con `@NullMarked` |

La segunda es obligatoria: NullAway necesita saber qué código tiene que revisar. Sin ella no compila nada, y Maven solo dice `An unknown compilation problem occurred`. La alternativa es dar los paquetes por su nombre, con `-XepOpt:NullAway:AnnotatedPackages=dev.ejemplo`.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>@NullMarked</code>, NullAway no revisa nada y sale <code>BUILD SUCCESS</code></p>

Es fácil poner el plugin, ver que todo pasa y creer que no hay nulos. Comprueba siempre que falla cuando debe: escribe un `return null;` y compila.

Además, `@NullMarked` vale solo para **su** paquete. No llega a `dev.ejemplo.clinica.informes`: cada uno necesita su `package-info.java`. Para que te avise de los que faltan, añade `-Xep:RequireExplicitNullMarking:WARN`.

</div>

## Primera ronda: qué puede faltar

Con el paquete marcado, `mvn clean compile` da tres errores:

```text
[ERROR] …/Fichero.java:[15,9] [NullAway] returning @Nullable expression from method with @NonNull return type
[ERROR] …/Recepcion.java:[26,45] [NullAway] passing @Nullable parameter 'null' where @NonNull is required
[ERROR] …/Recepcion.java:[26,75] [NullAway] passing @Nullable parameter 'null' where @NonNull is required
```

`@NonNull` es lo contrario de `@Nullable`: no puede ser `null`. No lo has escrito tú: es lo que vale todo en un paquete marcado.

El código dice que nada es `null`, y NullAway ha encontrado tres sitios donde no es verdad:

- `Fichero.buscar` devuelve lo que da `Map.get`, que es `null` si no encuentra nada.
- Al crear a Toby se pasa `null` como chip y como correo.

Ninguno es un despiste: son datos que pueden faltar. Se dice con `@Nullable` en los tres sitios:

```java
public record Mascota(String nombre, @Nullable String chip, Propietario propietario) {}
```

```java
public record Propietario(String nombre, @Nullable String correo) {}
```

```java
public @Nullable Mascota buscar(String nombre) {
```

<div class="aviso ojo">
<p class="aviso-titulo"><code>@Nullable</code> no es para callar el aviso</p>

Si lo pones en todas partes, vuelves al principio: todo puede faltar y nadie sabe qué. Pregúntate primero si ese dato **puede** faltar de verdad. Si no puede, lo que está mal es quien pasa el `null`.

</div>

## Segunda ronda: quién lo usa

Al compilar otra vez, los errores se han movido. Ahora señalan a quien usa esos datos sin mirar:

```text
[ERROR] …/Recepcion.java:[15,23] [NullAway] dereferenced expression 'mascota' is @Nullable
[ERROR] …/Recepcion.java:[17,33] [NullAway] dereferenced expression 'mascota.chip()' is @Nullable
[ERROR] …/Recepcion.java:[19,49] [NullAway] dereferenced expression 'mascota.propietario().correo()' is @Nullable
```

*Dereferenced* quiere decir que se usa lo que hay dentro, por ejemplo llamando a uno de sus métodos. Son los tres puntos donde el programa podía fallar. En la ejecución solo habías visto uno.

Se arregla comprobando el valor antes. NullAway sigue los `if` y sabe que, después, ya no es `null`:

```java
    public String ficha(String nombre) {
        Mascota mascota = fichero.buscar(nombre);
        if (mascota == null) {
            return nombre + " | no tiene ficha";
        }
        String chip = mascota.chip();
        String correo = mascota.propietario().correo();
        return mascota.nombre()
                + " | chip "
                + (chip == null ? "sin poner" : chip.toUpperCase(Locale.ROOT))
                + " | "
                + (correo == null ? "sin correo" : correo.toLowerCase(Locale.ROOT));
    }
```

No hay una respuesta única para cada caso. Puede ser un texto por defecto, una excepción con un mensaje claro u otro camino. Lo que cambia es que ahora hay que decidirlo.

<div class="aviso consejo">
<p class="aviso-titulo">Si sabes que no es <code>null</code> y NullAway no puede saberlo</p>

`Objects.requireNonNull(valor)` lo convence, y si te equivocas falla ahí mismo, no tres clases más allá.

</div>

## Lo que se le escapa

### Los datos de fuera

Las anotaciones se comprueban al compilar. Al ejecutar no hacen nada: si llega un JSON sin nombre, o una fila de la base de datos con un hueco, el `null` entra aunque el tipo diga que no. En esas puertas sigue haciendo falta validar.

### Lombok

La documentación de NullAway no recomienda usarlos juntos, aunque intenta que funcionen `@Builder`, que crea el objeto paso a paso, y `@Data`, que genera *getters*, *setters* y `equals`. Se queda corto en un caso frecuente:

```java
Mascota.builder().chip("ES-941").build()   // falta el nombre
```

El nombre es obligatorio y nadie lo ha puesto, pero esto **compila sin avisos**. Para eso, anota el campo con `@NonNull` de Lombok: no lo verás al compilar, pero fallará al crear el objeto y no más tarde.

<div class="aviso info">
<p class="aviso-titulo">¿Y <code>Optional</code>?</p>

Sirve para lo mismo en lo que **devuelve** un método: `Optional<Mascota> buscar(…)` obliga a pensar en el caso vacío. Para campos y parámetros, `@Nullable` es más sencillo. Se pueden usar los dos.

</div>

## Práctica

Las fichas de la clínica, con Spotless y Error Prone ya puestos. Marcarás el paquete y seguirás los avisos hasta que las tres fichas salgan bien.

- [ ] Descarga el [script que monta el proyecto](/practicas/linting-java/cap06.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/linting-java/cap06.sh
  mkdir cap06 && cd cap06 && bash ../cap06.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap06`.

- [ ] Compila y ejecuta. Se para en la ficha de Toby:

  ```bash
  mvn clean compile
  ```

  ```bash
  java -cp target/classes dev.ejemplo.clinica.Recepcion
  ```

- [ ] Añade al `pom.xml` la dependencia de JSpecify y NullAway, con sus dos opciones. Compila: `BUILD SUCCESS`, y ningún aviso.
- [ ] Crea `package-info.java` con `@NullMarked` en `src/main/java/dev/ejemplo/clinica`. Compila: tres errores.
- [ ] Pon `@Nullable` en lo que puede faltar. Compila: otros tres errores, todos en `Recepcion`.
- [ ] Arréglalos. Si no hay chip, tiene que poner `sin poner`; si no hay correo, `sin correo`; y si no hay ficha, `no tiene ficha`.
- [ ] Lanza `mvn clean verify`. Si se queja Spotless, `mvn spotless:apply`.
- [ ] Ejecuta otra vez. Tienen que salir las tres:

  ```text
  Misu | chip ES-941 | marta@ejemplo.dev
  Toby | chip sin poner | sin correo
  Kira | no tiene ficha
  ```

- [ ] Comprueba que Maven termina con `BUILD SUCCESS` y que el programa escribe lo que se pide. Después, compara tu proyecto con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Copia y pega cada bloque en la terminal, en orden y dentro de `cap06`.

El `pom.xml`, con JSpecify y NullAway:

```bash
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>clinica</artifactId>
    <version>1.0-SNAPSHOT</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.jspecify</groupId>
            <artifactId>jspecify</artifactId>
            <version>1.0.1</version>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>com.diffplug.spotless</groupId>
                <artifactId>spotless-maven-plugin</artifactId>
                <version>3.12.0</version>
                <configuration>
                    <java>
                        <googleJavaFormat>
                            <version>2.0.0</version>
                            <style>AOSP</style>
                        </googleJavaFormat>
                    </java>
                </configuration>
                <executions>
                    <execution>
                        <goals>
                            <goal>check</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.16.0</version>
                <configuration>
                    <compilerArgs>
                        <arg>-XDcompilePolicy=simple</arg>
                        <arg>--should-stop=ifError=FLOW</arg>
                        <arg>-Xplugin:ErrorProne -Xep:NullAway:ERROR -XepOpt:NullAway:OnlyNullMarked=true</arg>
                    </compilerArgs>
                    <annotationProcessorPaths>
                        <path>
                            <groupId>com.google.errorprone</groupId>
                            <artifactId>error_prone_core</artifactId>
                            <version>2.54.0</version>
                        </path>
                        <path>
                            <groupId>com.uber.nullaway</groupId>
                            <artifactId>nullaway</artifactId>
                            <version>0.14.4</version>
                        </path>
                    </annotationProcessorPaths>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
FIN
```

El paquete, marcado:

```bash
cat > src/main/java/dev/ejemplo/clinica/package-info.java <<'FIN'
@NullMarked
package dev.ejemplo.clinica;

import org.jspecify.annotations.NullMarked;
FIN
```

El chip puede faltar:

```bash
cat > src/main/java/dev/ejemplo/clinica/Mascota.java <<'FIN'
package dev.ejemplo.clinica;

import org.jspecify.annotations.Nullable;

public record Mascota(String nombre, @Nullable String chip, Propietario propietario) {}
FIN
```

El correo, también:

```bash
cat > src/main/java/dev/ejemplo/clinica/Propietario.java <<'FIN'
package dev.ejemplo.clinica;

import org.jspecify.annotations.Nullable;

public record Propietario(String nombre, @Nullable String correo) {}
FIN
```

Y puede que no haya ficha:

```bash
cat > src/main/java/dev/ejemplo/clinica/Fichero.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.HashMap;
import java.util.Map;
import org.jspecify.annotations.Nullable;

public class Fichero {

    private final Map<String, Mascota> mascotas = new HashMap<>();

    public void guardar(Mascota mascota) {
        mascotas.put(mascota.nombre(), mascota);
    }

    public @Nullable Mascota buscar(String nombre) {
        return mascotas.get(nombre);
    }
}
FIN
```

`Recepcion`, que ahora se ocupa de los tres casos:

```bash
cat > src/main/java/dev/ejemplo/clinica/Recepcion.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.Locale;

public class Recepcion {

    private final Fichero fichero;

    public Recepcion(Fichero fichero) {
        this.fichero = fichero;
    }

    public String ficha(String nombre) {
        Mascota mascota = fichero.buscar(nombre);
        if (mascota == null) {
            return nombre + " | no tiene ficha";
        }
        String chip = mascota.chip();
        String correo = mascota.propietario().correo();
        return mascota.nombre()
                + " | chip "
                + (chip == null ? "sin poner" : chip.toUpperCase(Locale.ROOT))
                + " | "
                + (correo == null ? "sin correo" : correo.toLowerCase(Locale.ROOT));
    }

    public static void main(String[] args) {
        Fichero fichero = new Fichero();
        fichero.guardar(
                new Mascota("Misu", "es-941", new Propietario("Marta", "Marta@Ejemplo.dev")));
        fichero.guardar(new Mascota("Toby", null, new Propietario("Luis", null)));
        Recepcion recepcion = new Recepcion(fichero);
        System.out.println(recepcion.ficha("Misu"));
        System.out.println(recepcion.ficha("Toby"));
        System.out.println(recepcion.ficha("Kira"));
    }
}
FIN
```

Comprueba que todo pasa:

```bash
mvn clean verify
```

Ejecuta el programa:

```bash
java -cp target/classes dev.ejemplo.clinica.Recepcion
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre JSpecify y NullAway?</summary>

JSpecify son las anotaciones: dicen qué puede ser `null`. NullAway es la herramienta que comprueba que se cumple.

</details>

<details class="aviso pregunta">
<summary>¿Qué cambia al poner <code>@NullMarked</code> en un paquete?</summary>

Que todo lo que no lleve `@Nullable` se da por presente. Y, con `OnlyNullMarked`, que NullAway empieza a revisarlo.

</details>

<details class="aviso pregunta">
<summary>Has puesto NullAway y no sale ningún aviso. ¿Te lo crees?</summary>

No. Puede que el paquete no esté marcado. Escribe un `return null;` y comprueba que falla.

</details>

<details class="aviso pregunta">
<summary>NullAway dice <code>returning @Nullable expression from method with @NonNull return type</code>. ¿Qué opciones hay?</summary>

Si el método puede no tener respuesta, su tipo lleva `@Nullable`. Si siempre debe tenerla, hay que devolver otra cosa o lanzar una excepción.

</details>

<details class="aviso pregunta">
<summary>Llega un JSON sin el campo <code>nombre</code>, que no es <code>@Nullable</code>. ¿Lo evita NullAway?</summary>

No. Solo mira el código al compilar. Los datos que entran de fuera hay que validarlos.

</details>

<details class="aviso pregunta">
<summary>¿Qué fallo de un <em>builder</em> de Lombok no ve?</summary>

Que falte un campo obligatorio al llamar a `build()`.

</details>

## Para la chuleta

<img src="/img/cursos/linting-java/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@NullMarked` | Nada es null, salvo aviso |
| `@Nullable` | Esto puede faltar |
| `package-info.java` | Donde se marca el paquete |
| `-Xep:NullAway:ERROR` | Para el build |
| `OnlyNullMarked=true` | Revisa solo lo marcado |
| `Objects.requireNonNull` | Falla cuanto antes |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [guía de JSpecify](https://jspecify.dev/docs/user-guide/) y, de NullAway, [configuración](https://github.com/apache/nullaway/wiki/Configuration), [mensajes](https://github.com/apache/nullaway/wiki/Error-Messages), [uso con JSpecify](https://github.com/apache/nullaway/wiki/JSpecify-Support) y [Lombok](https://github.com/apache/nullaway#lombok).
- Comprobado con el JDK 25, Maven 3.10.3, Error Prone 2.54.0, NullAway 0.14.4, JSpecify 1.0.1 y Lombok 1.18.48: los avisos de las dos rondas, el paquete sin marcar, los subpaquetes y el *builder* incompleto.

</details>
