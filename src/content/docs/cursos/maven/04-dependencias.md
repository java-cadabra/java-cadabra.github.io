---
title: "Dependencias"
description: "Añadir bibliotecas a un proyecto, elegir su ámbito, entender de dónde salen y resolver los errores más frecuentes."
sidebar: {"order": 4, "label": "04 · Dependencias", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Encontrar una biblioteca y añadirla al proyecto.
- Elegir su ámbito: para el código, para los tests o para ejecutar.
- Ver qué bibliotecas usa de verdad tu proyecto.
- Resolver los tres errores más frecuentes.
- Por qué tu JAR no arranca solo.

</div>

Una **dependencia** es una biblioteca que tu proyecto necesita. Dices cuál es, y Maven la descarga y la pone donde haga falta.

## Añadir una

Las bibliotecas se identifican con las mismas tres coordenadas que tu proyecto. Búscala en [Maven Central](https://central.sonatype.com/), que te da el bloque ya escrito para copiar:

```xml
<dependencies>
    <dependency>
        <groupId>org.apache.commons</groupId>
        <artifactId>commons-lang3</artifactId>
        <version>3.22.0</version>
    </dependency>
</dependencies>
```

`<dependencies>` va una sola vez, dentro de `<project>`. Dentro, un `<dependency>` por biblioteca. La próxima vez que lances Maven, la descarga.

Después de cambiar el `pom.xml`, el IDE tiene que volver a leerlo. IntelliJ enseña un botón para recargar; VS Code pregunta.

<div class="aviso consejo">
<p class="aviso-titulo">Antes de añadirla</p>

Comprueba que el `groupId` es el del proyecto de verdad, con su página oficial: hay imitaciones con nombres parecidos. Elige una versión estable, sin `alpha`, `beta`, `M1` ni `RC`.

</div>

Si varias bibliotecas van juntas y comparten versión, usa una propiedad:

```xml
<properties>
    <slf4j.version>2.0.20</slf4j.version>
</properties>
```

Y en cada una, `<version>${slf4j.version}</version>`. Al actualizar, se cambia una línea.

## El ámbito

No todas las bibliotecas hacen falta siempre. JUnit, por ejemplo, solo hace falta para los tests, y no debería ir con tu programa. Eso se dice con `<scope>`:

```xml
<dependency>
    <groupId>org.junit.jupiter</groupId>
    <artifactId>junit-jupiter</artifactId>
    <version>6.1.3</version>
    <scope>test</scope>
</dependency>
```

<img src="/img/cursos/maven/04-dependencias/ambitos.svg" alt="Qué ámbitos hay al compilar, al pasar los tests y al ejecutar" width="560" height="206" loading="lazy" />

*Al pasar los tests está todo. Al compilar y al ejecutar, solo una parte.*

| Ámbito | Úsalo para | Ejemplo |
|---|---|---|
| `compile` | Lo que importa tu código. Es el de por defecto: no se escribe | Commons Lang |
| `test` | Lo que solo importan los tests | JUnit |
| `runtime` | Lo que nadie importa, pero hace falta al ejecutar | El controlador (*driver*) de la base de datos |
| `provided` | Lo que ya estará donde se ejecute | La API de *servlets*, la base de las aplicaciones web: la trae el servidor |

Un truco para elegir: mira **quién la importa**. Si es `src/main/java`, `compile`. Si solo es `src/test/java`, `test`. Si no es nadie, `runtime`.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>test</code>, tu código no puede usarla</p>

Si pones `test` a algo que usa tu código, no compila, y el mensaje es el mismo que si no estuviera:

```text
[ERROR] …/Recetario.java:[3,32] package org.apache.commons.lang3 does not exist
```

</div>

## Dependencias de tus dependencias

Has añadido una, pero `mvn dependency:tree` enseña más:

```text
[INFO] dev.ejemplo:recetario:jar:1.0.0
[INFO] +- org.apache.commons:commons-lang3:jar:3.22.0:compile
[INFO] \- org.junit.jupiter:junit-jupiter:jar:6.1.3:test
[INFO]    +- org.junit.jupiter:junit-jupiter-api:jar:6.1.3:test
[INFO]    |  +- org.opentest4j:opentest4j:jar:1.3.0:test
…
```

JUnit necesita otras, y Maven las trae solo. Se llaman **transitivas**. Al final de cada línea está su ámbito: estas son `test` porque las trae JUnit, que es `test`. Qué pasa cuando dos piden versiones distintas de la misma es el capítulo 05.

## Errores frecuentes

**No existe esa versión.** Un número mal copiado:

```text
[ERROR] 	Could not find artifact org.slf4j:slf4j-api:jar:2.0.99 in central (https://repo.maven.apache.org/maven2)
```

<div class="aviso ojo">
<p class="aviso-titulo">Si la versión existe y no la encuentra, usa <code>-U</code></p>

Maven **recuerda** que no la encontró. La segunda vez el mensaje es otro, `This failure was cached in the local repository`, y no vuelve a buscarla hasta pasado un tiempo. Si la versión sí existe, porque la acaban de publicar, oblígalo con `-U`: `mvn -U compile`. Los fallos de conexión no los recuerda: basta con repetir la orden.

</div>

**Falta la dependencia.** El código importa algo que no está en el `pom.xml`: `package … does not exist`. El nombre del paquete da la pista: `org.apache.commons.lang3` es `commons-lang3`, del grupo `org.apache.commons`. Si no lo ves claro, mira la página de la biblioteca.

**Falta la versión.** `'dependencies.dependency.version' for … is missing`. En los proyectos de Spring Boot muchas dependencias van sin versión, y funciona porque la pone otro `pom.xml` (capítulo 09). En uno normal hay que escribirla.

## Ejecutar con dependencias

El JAR que crea Maven lleva **solo tus clases**. Con lo aprendido en el capítulo 01, falla:

```bash
java -cp target/recetario-1.0.0.jar dev.ejemplo.Recetario
```

```text
Exception in thread "main" java.lang.NoClassDefFoundError: org/slf4j/LoggerFactory
```

Falta decirle a Java dónde están las bibliotecas. Mientras programas, lo hace el IDE, o Maven con un plugin que descarga solo, *Exec Maven Plugin*:

```bash
mvn compile exec:java -Dexec.mainClass=dev.ejemplo.Recetario
```

Para entregar el programa hay plugins que lo juntan todo en un solo JAR; es lo que hace Spring Boot. Se ve en el capítulo 06.

## Práctica

Un recetario al que le falta una biblioteca y que tiene otras mal puestas. Usa SLF4J para escribir mensajes, que son dos piezas: `slf4j-api`, la que importa el código, y `slf4j-simple`, la que los escribe en la pantalla.

- [ ] Descarga el [script que monta el proyecto](/practicas/maven/cap04.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/maven/cap04.sh
  mkdir cap04 && cd cap04 && bash ../cap04.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap04`.

- [ ] Lanza `mvn compile`. El `pom.xml` pide una versión de SLF4J que no existe: pon la `2.0.20` en las dos piezas.
- [ ] Compila otra vez. Falta una biblioteca: búscala en Maven Central y añádela.
- [ ] Pon a JUnit y a `slf4j-simple` el ámbito que les toca. Mira quién los importa: a `slf4j-simple`, nadie.
- [ ] Comprueba los ámbitos con `mvn dependency:tree`.
- [ ] Pasa los tests y ejecuta el programa con `exec:java`. Tiene que escribir `Receta: Tortilla`. No uses `-q` aquí: también calla los mensajes de `slf4j-simple`.
- [ ] Quita un momento `slf4j-simple` y vuelve a ejecutarlo. Compila, pero avisa de que falta quien escriba los mensajes. Eso es una dependencia `runtime`. Vuelve a ponerla.
- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

El `pom.xml` completo, con la versión de SLF4J en una propiedad, y las dos órdenes del final:

```bash
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>recetario</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
        <slf4j.version>2.0.20</slf4j.version>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-lang3</artifactId>
            <version>3.22.0</version>
        </dependency>
        <dependency>
            <groupId>org.slf4j</groupId>
            <artifactId>slf4j-api</artifactId>
            <version>${slf4j.version}</version>
        </dependency>
        <dependency>
            <groupId>org.slf4j</groupId>
            <artifactId>slf4j-simple</artifactId>
            <version>${slf4j.version}</version>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>6.1.3</version>
            <scope>test</scope>
        </dependency>
    </dependencies>
</project>
FIN
mvn clean package
mvn exec:java -Dexec.mainClass=dev.ejemplo.Recetario
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué ámbito tiene una dependencia sin <code>&lt;scope&gt;</code>?</summary>

`compile`: está siempre.

</details>

<details class="aviso pregunta">
<summary>Tu código no importa el controlador de PostgreSQL, pero lo necesita para funcionar. ¿Qué ámbito?</summary>

`runtime`.

</details>

<details class="aviso pregunta">
<summary>Maven dice <code>package … does not exist</code>, y la dependencia está en el <code>pom.xml</code>. ¿Qué miras?</summary>

Su ámbito: si es `test` o `runtime`, el código de `src/main/java` no la ve.

</details>

<details class="aviso pregunta">
<summary>¿Qué es una dependencia transitiva?</summary>

Una que no has pedido tú: la necesita otra que sí. Se ven con `mvn dependency:tree`.

</details>

<details class="aviso pregunta">
<summary>Compila y pasa los tests, pero el JAR da <code>NoClassDefFoundError</code>. ¿Por qué?</summary>

Porque el JAR lleva solo tus clases, no las bibliotecas. Hay que indicarlas al ejecutar, o empaquetarlas.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `compile` | La importa tu código |
| `test` | Solo para los tests |
| `runtime` | Solo al ejecutar |
| `provided` | Ya está donde se ejecuta |
| `mvn dependency:tree` | Todas, con su ámbito |
| `mvn -U compile` | Vuelve a buscarlas |
| `mvn compile exec:java` | Ejecuta con ellas |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Maven, en inglés: [las dependencias](https://maven.apache.org/guides/introduction/introduction-to-dependency-mechanism.html), [referencia del POM](https://maven.apache.org/pom.html#Dependencies), [repositorios](https://maven.apache.org/guides/introduction/introduction-to-repositories.html) y [Dependency Plugin](https://maven.apache.org/plugins/maven-dependency-plugin/).
- [Exec Maven Plugin](https://www.mojohaus.org/exec-maven-plugin/), en inglés.
- Comprobado con Maven 3.10.3 y el JDK 25: las órdenes, sus salidas y los mensajes de error.

</details>
