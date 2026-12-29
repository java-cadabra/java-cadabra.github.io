---
title: "Primeros pasos con Maven"
description: "Instalar Maven, crear un proyecto mínimo, compilarlo, empaquetarlo, leer un error y fijar la versión de Maven con el wrapper."
sidebar: {"order": 1, "label": "01 · Primeros pasos con Maven", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué hace Maven por ti.
- Crear un proyecto con un `pom.xml` mínimo.
- Compilarlo, empaquetarlo y ejecutarlo.
- Encontrar el error entre todo lo que escribe Maven.
- Hacer que todo el mundo use la misma versión de Maven.

</div>

## Qué es Maven

Con un solo archivo, `javac` basta. Un proyecto de verdad tiene cientos, usa bibliotecas de otros, pasa tests y acaba en un JAR. Maven hace todo eso con una orden.

<div class="aviso info">
<p class="aviso-titulo">Cuatro palabras</p>

- **JDK**: lo que instalas para programar en Java, con el compilador.
- **JAR**: un archivo con tus clases ya compiladas, listo para usar.
- **Biblioteca**: código de otros que usa tu programa.
- **Plugin**: cada pieza de Maven que hace un trabajo, como compilar o crear el JAR.

</div>

Tú describes **qué** es el proyecto en un archivo, `pom.xml`. El **cómo** ya lo sabe Maven, siempre que pongas cada cosa en la carpeta que espera.

## Instalarlo

Maven necesita un JDK. Este curso usa el 25. Con [SDKMAN](https://sdkman.io/), en Linux, macOS o Windows con WSL:

```bash
sdk install java 25.0.3-tem
sdk install maven
mvn --version
```

```text
Apache Maven 3.10.3 (4234abdc589185140e07bdddc1df8641e20288df)
Maven home: /Users/ana/.sdkman/candidates/maven/current
Java version: 25.0.3, vendor: Eclipse Adoptium, runtime: /Users/ana/.sdkman/candidates/java/25.0.3-tem
```

Mira las dos versiones: la de Maven y la del **Java con el que se ejecuta**. Si la segunda no es la que esperas, elige otro JDK con SDKMAN, o cambia la variable `JAVA_HOME`, que dice dónde está.

## Un proyecto mínimo

Hacen falta dos archivos. El primero, `pom.xml`, en la carpeta principal:

```xml
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>saludo</artifactId>
    <version>1.0-SNAPSHOT</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>
</project>
```

| Línea | Dice |
|---|---|
| `modelVersion` | La versión del formato del archivo. Siempre `4.0.0` en Maven 3 |
| `groupId` | De quién es el proyecto |
| `artifactId` | Cómo se llama |
| `version` | Su versión. `SNAPSHOT` quiere decir «en desarrollo» |
| `maven.compiler.release` | Para qué versión de Java se compila |

El segundo, el código. Va en `src/main/java`, y dentro, en las carpetas del paquete: `src/main/java/dev/ejemplo/Saludo.java`.

```java
package dev.ejemplo;

public class Saludo {

    public static void main(String[] args) {
        System.out.println("¡Hola, Maven!");
    }
}
```

<div class="aviso consejo">
<p class="aviso-titulo">También lo hace el IDE</p>

IntelliJ y VS Code crean proyectos Maven, y [Spring Initializr](https://start.spring.io/), los de Spring Boot. Aquí lo haces a mano una vez, para saber qué es cada cosa.

</div>

## Compilar y empaquetar

Desde la carpeta del `pom.xml`:

```bash
mvn compile
```

```text
[INFO] --- compiler:3.16.0:compile (default-compile) @ saludo ---
[INFO] Recompiling the module because of changed source code.
[INFO] Compiling 1 source file with javac [debug release 25] to target/classes
[INFO] ------------------------------------------------------------------------
[INFO] BUILD SUCCESS
[INFO] ------------------------------------------------------------------------
```

Maven escribe mucho. Lo primero que hay que mirar es si dice `BUILD SUCCESS` o `BUILD FAILURE`.

<img src="/img/cursos/maven/01-primeros-pasos/camino.svg" alt="mvn compile deja el código en target/classes y mvn package crea el JAR" width="690" height="276" loading="lazy" />

*`mvn package` ya compila: no hace falta lanzar los dos.*

| Orden | Qué hace |
|---|---|
| `mvn compile` | Compila |
| `mvn package` | Compila, pasa los tests y crea el JAR |
| `mvn clean` | Borra `target` |
| `mvn clean package` | Empieza de cero y empaqueta |

Todo lo que construye Maven va a `target`. Se puede borrar cuando quieras y no se guarda en Git: ponla en `.gitignore`.

Para ejecutar el programa, dile a Java con `-cp` dónde están las clases:

```bash
java -cp target/classes dev.ejemplo.Saludo
```

```text
¡Hola, Maven!
```

<div class="aviso ojo">
<p class="aviso-titulo"><code>java -jar</code> todavía no funciona con este JAR</p>

El JAR no arranca con `java -jar`:

```text
no hay ningún atributo de manifiesto principal en target/saludo-1.0-SNAPSHOT.jar
```

En inglés, `no main manifest attribute`. No está roto: el *manifiesto* es la ficha que lleva dentro, y no dice qué clase hay que ejecutar. Vale `java -cp target/saludo-1.0-SNAPSHOT.jar dev.ejemplo.Saludo`. En el capítulo 06 verás cómo indicarlo.

</div>

## De dónde salen las descargas

La primera vez, Maven llena la pantalla de líneas `Downloading from central`. Casi todo lo que hace son **plugins**, que se descargan cuando hacen falta. Con las bibliotecas, que llegan en el capítulo 04, pasa lo mismo.

<img src="/img/cursos/maven/01-primeros-pasos/repositorios.svg" alt="De Maven Central a ~/.m2/repository, y de ahí a tus proyectos" width="690" height="228" loading="lazy" />

*Se guardan en `~/.m2/repository`, en tu carpeta personal. La segunda vez no se descargan.*

## Leer un error

Cuando algo falla, Maven repite el error y añade ayuda que casi nunca hace falta. Busca la **primera** línea con `[ERROR]` que no sea un título. Aquí falta un punto y coma:

```text
[ERROR] COMPILATION ERROR : 
[INFO] -------------------------------------------------------------
[ERROR] /Users/ana/saludo/src/main/java/dev/ejemplo/Saludo.java:[6,44] ';' expected
```

`[6,44]` es la línea 6, columna 44. Otros errores del principio:

| Mensaje | Qué pasa |
|---|---|
| `there is no POM in this directory` | No estás en la carpeta del `pom.xml` |
| `Unknown lifecycle phase "compilar"` | La orden no existe: es `compile` |
| `release version 26 not supported` | Tu JDK es más antiguo que la versión que pide el proyecto |
| `Non-parseable POM` o `Non-readable POM` | El XML del `pom.xml` está mal escrito. Dice la línea |

## La misma versión para todos: el *wrapper*

Si cada persona tiene un Maven distinto, el proyecto puede funcionar en un ordenador y fallar en otro. El *wrapper* son unos archivos que se guardan **en el proyecto** y dicen qué Maven usar:

```bash
mvn wrapper:wrapper
```

| Archivo | Para qué |
|---|---|
| `mvnw` | Se usa en lugar de `mvn`, en Linux y macOS |
| `mvnw.cmd` | Lo mismo, en Windows |
| `.mvn/wrapper/maven-wrapper.properties` | La versión de Maven: la que tenías al crearlo |

Desde entonces, en ese proyecto:

```bash
./mvnw package
```

La primera vez descarga esa versión de Maven, así que hace falta conexión. Quien clone el proyecto no tiene que instalar Maven, solo un JDK. Los tres archivos **sí** se guardan en Git.

<div class="aviso info">
<p class="aviso-titulo">Por eso lo ves en los proyectos de Spring Boot</p>

Spring Initializr ya lo incluye. Si un proyecto tiene `mvnw`, usa `./mvnw` y no `mvn`.

</div>

## Práctica

Un conversor de temperaturas, desde una carpeta vacía. Este capítulo no necesita preparación: el proyecto lo creas tú.

- [ ] Crea una carpeta con `mkdir cap01` y entra en ella.
- [ ] Escribe el `pom.xml`: `dev.ejemplo`, `conversor`, `1.0-SNAPSHOT` y Java 25, con `maven.compiler.release`.
- [ ] Crea la clase `dev.ejemplo.Conversor`. Su `main` dice cuántos grados Fahrenheit son 20 °C: multiplica por 9, divide entre 5 y suma 32.
- [ ] Añade el *wrapper*.
- [ ] Crea el JAR con `./mvnw package` y ejecuta el programa con `java -cp`.
- [ ] Rompe algo a propósito: quita un punto y coma, compila y localiza la línea del error. Después, arréglalo.
- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap01`. Se puede copiar entera en la terminal, o crear los dos archivos en el editor:

```bash
mkdir -p src/main/java/dev/ejemplo
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>conversor</artifactId>
    <version>1.0-SNAPSHOT</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>
</project>
FIN
cat > src/main/java/dev/ejemplo/Conversor.java <<'FIN'
package dev.ejemplo;

public class Conversor {

    public static void main(String[] args) {
        System.out.println("20 °C son " + (20 * 9 / 5 + 32) + " °F");
    }
}
FIN
mvn wrapper:wrapper
./mvnw package
java -cp target/classes dev.ejemplo.Conversor
```

Dice `20 °C son 68 °F`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué describe el <code>pom.xml</code>?</summary>

Qué es el proyecto: de quién es, cómo se llama, su versión y lo que necesita. El cómo se construye ya lo sabe Maven.

</details>

<details class="aviso pregunta">
<summary>¿Hay que lanzar <code>mvn compile</code> antes que <code>mvn package</code>?</summary>

No. `package` ya compila.

</details>

<details class="aviso pregunta">
<summary>¿Dónde deja Maven lo que genera? ¿Y lo que descarga?</summary>

Lo que genera, en `target`, dentro del proyecto. Lo que descarga, en `~/.m2/repository`, para todos.

</details>

<details class="aviso pregunta">
<summary>Un proyecto tiene <code>mvnw</code>. ¿Qué ganas usándolo?</summary>

Que se construye con la versión de Maven que dice el proyecto, y no hace falta tener Maven instalado.

</details>

<details class="aviso pregunta">
<summary>Maven dice <code>release version 26 not supported</code>. ¿Qué falla?</summary>

El proyecto pide Java 26 y Maven se ejecuta con un JDK más antiguo. Se ve con `mvn --version`.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `mvn --version` | Maven y Java en uso |
| `mvn compile` | Compila |
| `mvn package` | Compila, prueba y empaqueta |
| `mvn clean` | Borra target |
| `mvn wrapper:wrapper` | Fija la versión de Maven |
| `./mvnw package` | Usa esa versión |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Maven, en inglés: [Maven en cinco minutos](https://maven.apache.org/guides/getting-started/maven-in-five-minutes.html), [instalación](https://maven.apache.org/install.html), [ejecutar Maven](https://maven.apache.org/run.html), [repositorios](https://maven.apache.org/guides/introduction/introduction-to-repositories.html) y [Maven Wrapper](https://maven.apache.org/tools/wrapper/).
- Comprobado con Maven 3.10.3 y el JDK 25: las órdenes, sus salidas y los mensajes de error.

</details>
