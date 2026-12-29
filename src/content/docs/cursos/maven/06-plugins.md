---
title: "Plugins"
description: "Qué son los plugins y sus goals, cómo se configuran y se ejecutan en una fase, y cómo crear un JAR que arranca solo y vigilar las versiones."
sidebar: {"order": 6, "label": "06 · Plugins", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es un plugin y qué es un *goal*.
- Configurar uno y decidir en qué fase se ejecuta.
- Crear un JAR que arranca con `java -jar`.
- Hacer que Maven pare si hay un conflicto de versiones.
- Pasar opciones al compilador y activar Lombok.
- Por qué un plugin bien escrito puede no hacer nada.

</div>

Maven, por sí solo, no sabe compilar. Lo hacen los **plugins**. Cada uno tiene una o varias tareas, los ***goals***. Ya has usado muchos: están en la salida de cualquier orden.

```text
[INFO] --- jar:3.5.1:jar (default-jar) @ cartelera ---
```

Se lee: plugin `jar`, versión 3.5.1, *goal* `jar`. Entre paréntesis, el nombre de la **ejecución**. Las que empiezan por `default-` las pone Maven.

## Fases y goals

Una **fase** es un momento: compilar, empaquetar. Un ***goal*** es un trabajo concreto. Cada fase lanza los *goals* que tenga enganchados.

<img src="/img/cursos/maven/06-plugins/enganches.svg" alt="Al hacer mvn package, cada fase lanza el goal que tiene enganchado" width="690" height="118" loading="lazy" />

*Añadir un plugin es enganchar otro* goal *a una fase.*

| Orden | Qué lanza |
|---|---|
| `mvn package` | Una fase, con todas las anteriores |
| `mvn dependency:tree` | Solo ese *goal* |

Los dos puntos marcan la diferencia. Con ellos es un *goal*, y no se ejecuta nada más.

## Añadir un plugin

Los plugins van en `<build><plugins>`. Este es *shade*, que mete tus clases y las de tus bibliotecas en un solo JAR:

```xml
<build>
    <plugins>
        <plugin>
            <groupId>org.apache.maven.plugins</groupId>
            <artifactId>maven-shade-plugin</artifactId>
            <version>3.6.2</version>
            <executions>
                <execution>
                    <id>un-solo-jar</id>
                    <phase>package</phase>
                    <goals>
                        <goal>shade</goal>
                    </goals>
                    <configuration>
                        <transformers>
                            <transformer implementation="org.apache.maven.plugins.shade.resource.ManifestResourceTransformer">
                                <mainClass>dev.ejemplo.Cartelera</mainClass>
                            </transformer>
                        </transformers>
                    </configuration>
                </execution>
            </executions>
        </plugin>
    </plugins>
</build>
```

| Etiqueta | Qué dice |
|---|---|
| `<version>` | Qué versión del plugin |
| `<id>` | El nombre de esta ejecución |
| `<phase>` | Cuándo se ejecuta |
| `<goals>` | Qué hace |
| `<configuration>` | Los detalles, distintos en cada plugin |

Escribe siempre la versión. Sin ella Maven elige una y avisa: `'build.plugins.plugin.version' for … is missing`.

<div class="aviso info">
<p class="aviso-titulo">¿Dónde va la configuración?</p>

Dentro de `<execution>` vale solo para esa ejecución. Fuera, directamente en `<plugin>`, vale para todas y también cuando lanzas el *goal* a mano.

</div>

## Un JAR que arranca solo

El JAR normal no sabe qué clase ejecutar:

```text
$ java -jar target/cartelera-1.0.0.jar
no hay ningún atributo de manifiesto principal en target/cartelera-1.0.0.jar
```

El **manifiesto** es un archivo de dentro del JAR, `META-INF/MANIFEST.MF`, y ahí se apunta la clase principal. De eso se encarga el `<transformer>` de arriba. Con *shade* puesto, `mvn package` deja en `target` dos JAR:

- `cartelera-1.0.0.jar`: con todo dentro. Es el que se entrega.
- `original-cartelera-1.0.0.jar`: solo con tus clases.

También escribe `dependency-reduced-pom.xml` junto a tu `pom.xml`. No lo guardes en Git: añádelo a `.gitignore`. Y avisa de archivos repetidos (`overlapping resource`), casi siempre licencias: no pasa nada.

En **Spring Boot** no hace falta *shade*: su propio plugin, `spring-boot-maven-plugin`, hace el JAR ejecutable. También arranca la aplicación sin empaquetarla, con `mvn spring-boot:run`.

## Que Maven vigile

En el capítulo 05 el conflicto se descubría al ejecutar. El plugin *enforcer* («el que hace cumplir») lo busca antes de compilar:

```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-enforcer-plugin</artifactId>
    <version>3.7.0</version>
    <executions>
        <execution>
            <id>versiones</id>
            <goals>
                <goal>enforce</goal>
            </goals>
            <configuration>
                <rules>
                    <requireUpperBoundDeps/>
                </rules>
            </configuration>
        </execution>
    </executions>
</plugin>
```

La regla `requireUpperBoundDeps` falla si se usa una versión **más baja** que la que alguien pide:

```text
[ERROR] Require upper bound dependencies error for org.apache.commons:commons-lang3:3.12.0. Paths to dependency are:
[ERROR] +-dev.ejemplo:cartelera:1.0.0
[ERROR]   +-org.apache.commons:commons-lang3:3.12.0
[ERROR] and
[ERROR] +-dev.ejemplo:cartelera:1.0.0
[ERROR]   +-org.apache.commons:commons-text:1.15.0
[ERROR]     +-org.apache.commons:commons-lang3:3.20.0
```

Después propone un bloque de `<dependencyManagement>`. Sirve cuando la biblioteca la traen otras. Si está en tus `<dependencies>`, como aquí, ese bloque no cambia nada, porque gana lo que escribes tú: sube su versión ahí.

Hay más reglas: exigir una versión de Maven o de Java, prohibir una biblioteca… Están en la [lista de reglas](https://maven.apache.org/enforcer/enforcer-rules/index.html).

## ¿Y la fase?

A *enforcer* no le hemos puesto `<phase>`. Muchos *goals* ya traen una. Para saberla, pregunta al plugin:

```bash
mvn help:describe -Dplugin=enforcer -Dgoal=enforce -Ddetail
```

La línea `Bound to phase` («enganchado a la fase») dice cuál. También salen todos los parámetros que admite. Con el mismo plugin, `mvn help:describe -Dcmd=package` enumera las fases y qué trae Maven puesto en cada una. Los plugins que añades tú no salen ahí: esos se ven en la salida de `mvn package`.

## El plugin que compila

*shade* y *enforcer* los has añadido tú. El que compila, `maven-compiler-plugin`, ya viene puesto: por eso `mvn compile` funciona sin escribir nada. Para la versión de Java basta la propiedad `maven.compiler.release`. Solo hay que declararlo para cambiarle algo más, casi siempre una de estas dos cosas:

```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-compiler-plugin</artifactId>
    <version>3.16.0</version>
    <configuration>
        <compilerArgs>
            <arg>-Xlint:all</arg>
        </compilerArgs>
        <annotationProcessorPaths>
            <path>
                <groupId>org.projectlombok</groupId>
                <artifactId>lombok</artifactId>
                <version>1.18.48</version>
            </path>
        </annotationProcessorPaths>
    </configuration>
</plugin>
```

No lleva `<executions>`: Maven ya lo tiene enganchado a `compile` y a `test-compile`. La configuración vale para las dos, así que también afecta a los tests.

| Etiqueta | Qué dice |
|---|---|
| `<compilerArgs>` | Opciones para `javac`, una en cada `<arg>` |
| `<annotationProcessorPaths>` | Qué procesadores de anotaciones usar |

`-Xlint:all` hace que `javac` enseñe todos sus avisos. Cómo leerlos, y cómo hacer que paren el build, se ve en el curso de linting.

<div class="aviso info">
<p class="aviso-titulo">Qué es un procesador de anotaciones</p>

Un programa que `javac` ejecuta mientras compila, y que genera código a partir de tus anotaciones. **Lombok** crea así los *getters* de `@Getter`, y **MapStruct**, las clases que copian datos de un objeto a otro.

</div>

Lombok va en dos sitios: en `<dependencies>`, para poder escribir `@Getter`, y aquí, para que haga su trabajo. Desde Java 23, `javac` ya no busca procesadores por su cuenta entre las dependencias. Si falta esta parte, la anotación se queda sin efecto y el error no menciona a Lombok:

```text
[ERROR] …/Pelicula.java:[10,42] cannot find symbol
[ERROR]   symbol:   method getTitulo()
```

<div class="aviso ojo">
<p class="aviso-titulo">Pon en la lista todos los procesadores</p>

En cuanto escribes `<annotationProcessorPaths>`, solo se usan los de esa lista. Si tienes Lombok y MapStruct, pon los dos.

</div>

## Un plugin que no hace nada

Estos tres errores tienen algo en común: Maven dice `BUILD SUCCESS` y el plugin **no se ejecuta**.

| Qué pasa | Solución |
|---|---|
| Está en `<pluginManagement>` | Ponlo en `<build><plugins>` |
| La ejecución no tiene `<goals>` | Añádelos |
| El *goal* no trae fase | Escribe `<phase>` |

`<pluginManagement>` es a los plugins lo que `<dependencyManagement>` a las dependencias: guarda versión y configuración, pero no activa nada. Es útil en proyectos con varios módulos (capítulo 10).

<div class="aviso consejo">
<p class="aviso-titulo">Cómo comprobarlo</p>

Busca su línea en la salida: `--- shade:3.6.2:shade (un-solo-jar)`. Si no está, no se ha ejecutado.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un plugin se declara una sola vez</p>

Un plugin va **una sola vez** en `<plugins>`. Para usarlo dos veces, pon dos `<execution>` con distinto `<id>`. Si lo repites, Maven se para:

```text
'build.plugins.plugin.(groupId:artifactId)' must be unique but found duplicate declaration
```

</div>

## Práctica

La cartelera de un cine, que se tiene que entregar en un solo JAR. Alguien copió el plugin *shade* de internet, pero `java -jar` sigue sin funcionar.

- [ ] Descarga el [script que monta el proyecto](/practicas/maven/cap06.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/maven/cap06.sh
  mkdir cap06 && cd cap06 && bash ../cap06.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap06`.

- [ ] Lanza `mvn package` y busca `shade` en la salida. No está: mira en qué parte del `pom.xml` lo han puesto.
- [ ] Muévelo a `<build><plugins>`, borra `<pluginManagement>` y vuelve a lanzar `mvn package`. Ahora sí sale.
- [ ] Falta decir la clase principal, `dev.ejemplo.Cartelera`: añade el `<transformer>`.
- [ ] Prueba `java -jar target/cartelera-1.0.0.jar`. Tiene que escribir `Hoy: El Viaje De Chihiro`.
- [ ] Añade *enforcer* con la regla `requireUpperBoundDeps`. Encuentra un conflicto que todavía no había dado la cara.
- [ ] Arréglalo: pon `commons-lang3` en la `3.22.0`.
- [ ] Pregunta con `help:describe` en qué fase se ejecuta `enforcer:enforce` si no se dice nada, y escríbelo en `respuestas.txt`:

  ```text
  fase: …
  ```

- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

El `pom.xml` completo, la prueba y la respuesta:

```bash
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>cartelera</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-lang3</artifactId>
            <version>3.22.0</version>
        </dependency>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-text</artifactId>
            <version>1.15.0</version>
        </dependency>
        <dependency>
            <groupId>org.slf4j</groupId>
            <artifactId>slf4j-simple</artifactId>
            <version>2.0.20</version>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-enforcer-plugin</artifactId>
                <version>3.7.0</version>
                <executions>
                    <execution>
                        <id>versiones</id>
                        <goals>
                            <goal>enforce</goal>
                        </goals>
                        <configuration>
                            <rules>
                                <requireUpperBoundDeps/>
                            </rules>
                        </configuration>
                    </execution>
                </executions>
            </plugin>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-shade-plugin</artifactId>
                <version>3.6.2</version>
                <executions>
                    <execution>
                        <id>un-solo-jar</id>
                        <phase>package</phase>
                        <goals>
                            <goal>shade</goal>
                        </goals>
                        <configuration>
                            <transformers>
                                <transformer implementation="org.apache.maven.plugins.shade.resource.ManifestResourceTransformer">
                                    <mainClass>dev.ejemplo.Cartelera</mainClass>
                                </transformer>
                            </transformers>
                        </configuration>
                    </execution>
                </executions>
            </plugin>
        </plugins>
    </build>
</project>
FIN
mvn clean package
java -jar target/cartelera-1.0.0.jar
echo 'fase: validate' > respuestas.txt
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>mvn package</code> y <code>mvn jar:jar</code>?</summary>

`package` es una fase: lanza también las anteriores. `jar:jar` es un *goal*: solo hace eso, y si no has compilado, el JAR sale vacío.

</details>

<details class="aviso pregunta">
<summary>Has añadido un plugin, Maven dice <code>BUILD SUCCESS</code> y no ha hecho nada. ¿Qué miras?</summary>

Que no esté dentro de `<pluginManagement>`, que su ejecución tenga `<goals>` y que tenga fase, la suya o la que escribas.

</details>

<details class="aviso pregunta">
<summary>¿Para qué sirve el <code>&lt;id&gt;</code> de una ejecución?</summary>

Para distinguirla de las otras del mismo plugin. También sale en la salida, entre paréntesis.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace <code>requireUpperBoundDeps</code>?</summary>

Parar la construcción si se va a usar una versión más baja que la que pide alguna biblioteca.

</details>

<details class="aviso pregunta">
<summary>El código usa <code>@Getter</code>, Lombok está en <code>&lt;dependencies&gt;</code> y sale <code>cannot find symbol</code>. ¿Qué falta?</summary>

Ponerlo también en `<annotationProcessorPaths>`, en el `maven-compiler-plugin`. Desde Java 23, `javac` no lo busca solo.

</details>

<details class="aviso pregunta">
<summary>¿Cuál de los dos JAR de <em>shade</em> se entrega?</summary>

El que tiene el nombre normal. El que empieza por `original-` lleva solo tus clases.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `<build><plugins>` | Donde se activan |
| `<pluginManagement>` | Guarda, pero no activa |
| `<phase>` | Cuándo se ejecuta |
| `mvn plugin:goal` | Lanza solo eso |
| `mvn help:describe` | Qué hace un plugin |
| `maven-shade-plugin` | Todo en un JAR |
| `maven-enforcer-plugin` | Vigila las versiones |
| `maven-compiler-plugin` | Compila; activa Lombok |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Maven, en inglés: [configurar plugins](https://maven.apache.org/guides/mini/guide-configuring-plugins.html), [lista de plugins](https://maven.apache.org/plugins/index.html), [JAR ejecutable con *shade*](https://maven.apache.org/plugins/maven-shade-plugin/examples/executable-jar.html), [`requireUpperBoundDeps`](https://maven.apache.org/enforcer/enforcer-rules/requireUpperBoundDeps.html), [opciones del plugin del compilador](https://maven.apache.org/plugins/maven-compiler-plugin/compile-mojo.html) y [ciclo de vida](https://maven.apache.org/guides/introduction/introduction-to-the-lifecycle.html).
- Comprobado con Maven 3.10.3 y el JDK 25: las órdenes, sus salidas y los mensajes de error.

</details>
