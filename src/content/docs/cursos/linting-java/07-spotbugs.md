---
title: "SpotBugs"
description: "Encontrar en el bytecode archivos sin cerrar, listas que se prestan y agujeros de seguridad: SpotBugs con Find Security Bugs en Maven."
sidebar: {"order": 7, "label": "07 · SpotBugs", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué ve SpotBugs que no ven las herramientas anteriores.
- Encontrar archivos y conexiones que nadie cierra.
- Añadirle Find Security Bugs, que busca agujeros de seguridad.
- Leer un aviso y buscar qué significa su código.
- Reconocer un SpotBugs que termina bien porque no ha mirado nada.

</div>

## Un archivo vacío

El ejemplo de este capítulo es **el archivo de vacunas de la clínica**: guarda en un CSV las vacunas que se han puesto y las busca en la base de datos. Es también el proyecto de la práctica, y tiene cinco clases:

| Clase | Qué hace |
|---|---|
| `Vacuna` | Una vacuna: mascota y nombre |
| `Cartilla` | La lista de vacunas puestas |
| `Informe` | Las escribe en un archivo |
| `Historial` | Busca en la base de datos las de una mascota |
| `Archivo` | El `main`: apunta dos vacunas, las guarda y cuenta las líneas del archivo |

Al ejecutar el programa:

```text
Escritas: 2
En el archivo: 0
```

Dice que ha escrito dos y el archivo está vacío. No hay ninguna excepción. Este es el método que escribe:

```java
    /** Escribe una vacuna por línea y devuelve cuántas ha escrito. */
    public int guardar(Path archivo, List<Vacuna> vacunas) throws IOException {
        BufferedWriter salida = Files.newBufferedWriter(archivo);
        for (Vacuna vacuna : vacunas) {
            salida.write(vacuna.mascota() + ";" + vacuna.nombre());
            salida.newLine();
        }
        return vacunas.size();
    }
```

Un `BufferedWriter` no escribe cada línea en el disco: las junta en memoria y las guarda todas de golpe cuando se llena o cuando se **cierra**. Aquí nadie lo cierra, así que se pierden. Con muchas vacunas sería peor, porque se guardaría una parte y nadie se daría cuenta.

El proyecto ya tiene Spotless y Error Prone, y ninguno se queja. En nuestra prueba, PMD con sus reglas de serie tampoco.

## Leer lo compilado

**SpotBugs** no lee tus archivos `.java`. Lee los `.class`, el **bytecode** que ha creado el compilador, y sigue el camino de cada valor: dónde se crea, por dónde pasa y si al final alguien lo cierra.

<img src="/img/cursos/linting-java/07-spotbugs/lee-el-bytecode.svg" alt="SpotBugs lee los archivos compilados, no el código fuente" width="690" height="104" loading="lazy" />

*Trabaja el último, porque necesita el código ya compilado.*

Se le pueden añadir complementos. El más conocido es **Find Security Bugs**, que busca más de un centenar de problemas de seguridad: consultas SQL que se pueden manipular, contraseñas escritas en el código, cifrados débiles.

| Pregunta | Error Prone | PMD | SpotBugs |
|---|---|---|---|
| ¿Has olvidado un `throw`? | ✅ | — | ✅ |
| ¿Hay un `catch` vacío? | ✅ | ✅ | — |
| ¿Se cierra el archivo? | — | A mano | ✅ |
| ¿Se puede manipular la consulta? | — | — | ✅ |

«A mano» quiere decir que PMD tiene una regla para eso, `CloseResource`, pero no está entre las de serie: hay que añadirla a tu conjunto.

## Ponerlo en Maven

Este `<plugin>` va dentro de `<build><plugins>`, detrás de los otros:

```xml
            <plugin>
                <groupId>com.github.spotbugs</groupId>
                <artifactId>spotbugs-maven-plugin</artifactId>
                <version>4.10.5.0</version>
                <configuration>
                    <plugins>
                        <plugin>
                            <groupId>com.h3xstream.findsecbugs</groupId>
                            <artifactId>findsecbugs-plugin</artifactId>
                            <version>1.14.0</version>
                        </plugin>
                    </plugins>
                </configuration>
                <executions>
                    <execution>
                        <goals>
                            <goal>check</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
```

El `<plugins>` **de dentro de `<configuration>`** es el de SpotBugs, no el de Maven: ahí van sus complementos.

Se ejecuta en la fase `verify`:

```bash
mvn clean verify
```

```text
[INFO] Total bugs: 4
[ERROR] Medium: dev.ejemplo.clinica.Cartilla.vacunas() may expose internal representation by returning Cartilla.vacunas […] At Cartilla.java:[line 15] EI_EXPOSE_REP
[ERROR] Medium: This use of java/sql/Statement.executeQuery(…) can be vulnerable to SQL injection (with JDBC) […] At Historial.java:[line 16] SQL_INJECTION_JDBC
[ERROR] High: dev.ejemplo.clinica.Historial.buscar(Connection, String) passes a nonconstant String to an execute or addBatch method on an SQL statement […] At Historial.java:[line 16] SQL_NONCONSTANT_STRING_PASSED_TO_EXECUTE
[ERROR] Medium: dev.ejemplo.clinica.Informe.guardar(Path, List) may fail to close stream […] At Informe.java:[line 13] OS_OPEN_STREAM
[ERROR] BUILD FAILURE
```

Las líneas son largas. Léelas empezando por el final: el **código** del error, y justo antes, la clase y la línea. Con el código se busca la explicación, en la lista de [SpotBugs](https://spotbugs.readthedocs.io/en/latest/bugDescriptions.html) o en la de [Find Security Bugs](https://find-sec-bugs.github.io/bugs.htm). La palabra del principio, `High` o `Medium`, indica cuánta seguridad tiene SpotBugs de que es un error.

<div class="aviso ojo">
<p class="aviso-titulo"><code>mvn clean spotbugs:check</code> dice que todo está bien</p>

Esa orden borra lo compilado y lanza SpotBugs, que no encuentra nada que leer. Solo deja un aviso, y sale `BUILD SUCCESS`:

```text
[WARNING] No files found to generate report on. Check if compile phase has been run.
```

Usa `mvn verify` o, si lo quieres suelto, `mvn compile spotbugs:check`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>Unsupported class file major version 69</code></p>

El 69 es Java 25. SpotBugs tiene que conocer la versión de Java con la que compilas, y uno antiguo no la entiende. Se arregla subiendo la versión del plugin.

</div>

## Los tres fallos

### `OS_OPEN_STREAM`: nadie lo cierra

Se arregla con *try-with-resources*. Lo que se abre entre los paréntesis se cierra solo al salir, también si hay una excepción:

```java
        try (BufferedWriter salida = Files.newBufferedWriter(archivo)) {
            for (Vacuna vacuna : vacunas) {
                salida.write(vacuna.mascota() + ";" + vacuna.nombre());
                salida.newLine();
            }
        }
```

### `SQL_INJECTION_JDBC`: una consulta que escribe otro

`Historial` monta la consulta pegando el nombre que le llega:

```java
"SELECT mascota, nombre FROM vacunas WHERE mascota = '" + mascota + "'"
```

Con `Misu` funciona. Pero si alguien escribe `' OR '1'='1` en el buscador, la consulta que llega a la base de datos es esta:

```sql
SELECT mascota, nombre FROM vacunas WHERE mascota = '' OR '1'='1'
```

Como `'1'='1'` siempre es verdad, devuelve las vacunas de todas las mascotas. Es una **inyección de SQL**, uno de los ataques más conocidos. Se evita dejando un hueco, `?`, y dando el valor aparte. Así la base de datos nunca lo confunde con una orden:

```java
        String consulta = "SELECT mascota, nombre FROM vacunas WHERE mascota = ?";
        List<Vacuna> vacunas = new ArrayList<>();
        try (PreparedStatement orden = conexion.prepareStatement(consulta)) {
            orden.setString(1, mascota);
```

SpotBugs y su complemento avisan los dos de esta línea, cada uno con su código. Al arreglarla desaparecen ambos.

### `EI_EXPOSE_REP`: una lista prestada

`Cartilla` devuelve su propia lista. Quien la recibe puede cambiarla sin pasar por `poner`:

```java
cartilla.vacunas().clear();   // y la cartilla se queda vacía
```

Se arregla devolviendo una copia que no se puede modificar, `List.copyOf(vacunas)`.

<div class="aviso info">
<p class="aviso-titulo">El aviso que más discusiones trae</p>

`EI_EXPOSE_REP` sale mucho, sobre todo en clases que solo llevan datos de un sitio a otro, y ahí a menudo no importa. En el capítulo 08 verás cómo decirle que una regla no te interesa en una parte del código.

</div>

## Cuánto quieres que busque

Dos opciones, dentro de `<configuration>`:

| Opción | Valores | Qué cambia |
|---|---|---|
| `<effort>` | `Min`, `Default`, `Max` | Cuánto analiza: más encuentra, más tarda |
| `<threshold>` | `High`, `Default`, `Low` | Desde qué seguridad avisa |

Con `<threshold>Low</threshold>` salen también las sospechas, y muchas son falsas. Empieza sin tocar nada. Y cuidado al escribirlo: si pones un valor que no existe, SpotBugs no protesta y usa el de serie.

Es la herramienta más lenta del curso. Con cinco clases, `mvn clean verify` pasa de unos 2 segundos a unos 5. En un proyecto grande se nota más; en el capítulo 09 verás cuándo conviene lanzarla.

## Práctica

El archivo de vacunas, con Spotless y Error Prone ya puestos. Añadirás SpotBugs y arreglarás lo que encuentre.

- [ ] Descarga el [script que monta el proyecto](/practicas/linting-java/cap07.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/linting-java/cap07.sh
  mkdir cap07 && cd cap07 && bash ../cap07.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap07`.

- [ ] Compila y ejecuta. Dice que ha escrito dos vacunas y en el archivo hay cero:

  ```bash
  mvn clean verify
  ```

  ```bash
  java -cp target/classes dev.ejemplo.clinica.Archivo
  ```

- [ ] Añade SpotBugs al `pom.xml`, con Find Security Bugs. Lanza `mvn clean spotbugs:check` y busca el aviso que dice que no ha mirado nada.
- [ ] Lanza `mvn clean verify`. Tienen que salir cuatro avisos, dos de la misma línea.
- [ ] Cierra el archivo en `Informe`.
- [ ] Saca el nombre de la consulta en `Historial`, con `PreparedStatement`.
- [ ] Devuelve una copia en `Cartilla`.
- [ ] Lanza `mvn clean verify`. Si se queja Spotless, `mvn spotless:apply`.
- [ ] Ejecuta otra vez: `Escritas: 2` y `En el archivo: 2`.
- [ ] Comprueba que Maven termina con `BUILD SUCCESS` y que el programa escribe lo que se pide. Después, compara tu proyecto con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Copia y pega cada bloque en la terminal, en orden y dentro de `cap07`.

El `pom.xml`, con SpotBugs y Find Security Bugs:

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
                        <arg>-Xplugin:ErrorProne</arg>
                    </compilerArgs>
                    <annotationProcessorPaths>
                        <path>
                            <groupId>com.google.errorprone</groupId>
                            <artifactId>error_prone_core</artifactId>
                            <version>2.54.0</version>
                        </path>
                    </annotationProcessorPaths>
                </configuration>
            </plugin>
            <plugin>
                <groupId>com.github.spotbugs</groupId>
                <artifactId>spotbugs-maven-plugin</artifactId>
                <version>4.10.5.0</version>
                <configuration>
                    <plugins>
                        <plugin>
                            <groupId>com.h3xstream.findsecbugs</groupId>
                            <artifactId>findsecbugs-plugin</artifactId>
                            <version>1.14.0</version>
                        </plugin>
                    </plugins>
                </configuration>
                <executions>
                    <execution>
                        <goals>
                            <goal>check</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
        </plugins>
    </build>
</project>
FIN
```

`Informe`, que ahora cierra el archivo:

```bash
cat > src/main/java/dev/ejemplo/clinica/Informe.java <<'FIN'
package dev.ejemplo.clinica;

import java.io.BufferedWriter;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

public class Informe {

    /** Escribe una vacuna por línea y devuelve cuántas ha escrito. */
    public int guardar(Path archivo, List<Vacuna> vacunas) throws IOException {
        try (BufferedWriter salida = Files.newBufferedWriter(archivo)) {
            for (Vacuna vacuna : vacunas) {
                salida.write(vacuna.mascota() + ";" + vacuna.nombre());
                salida.newLine();
            }
        }
        return vacunas.size();
    }
}
FIN
```

`Historial`, con el nombre fuera de la consulta:

```bash
cat > src/main/java/dev/ejemplo/clinica/Historial.java <<'FIN'
package dev.ejemplo.clinica;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class Historial {

    public List<Vacuna> buscar(Connection conexion, String mascota) throws SQLException {
        String consulta = "SELECT mascota, nombre FROM vacunas WHERE mascota = ?";
        List<Vacuna> vacunas = new ArrayList<>();
        try (PreparedStatement orden = conexion.prepareStatement(consulta)) {
            orden.setString(1, mascota);
            try (ResultSet filas = orden.executeQuery()) {
                while (filas.next()) {
                    vacunas.add(new Vacuna(filas.getString("mascota"), filas.getString("nombre")));
                }
            }
        }
        return vacunas;
    }
}
FIN
```

`Cartilla`, que entrega una copia:

```bash
cat > src/main/java/dev/ejemplo/clinica/Cartilla.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.ArrayList;
import java.util.List;

public class Cartilla {

    private final List<Vacuna> vacunas = new ArrayList<>();

    public void poner(Vacuna vacuna) {
        vacunas.add(vacuna);
    }

    public List<Vacuna> vacunas() {
        return List.copyOf(vacunas);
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
java -cp target/classes dev.ejemplo.clinica.Archivo
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué lee SpotBugs?</summary>

Los archivos `.class`, es decir, el código ya compilado. Por eso se ejecuta después de compilar.

</details>

<details class="aviso pregunta">
<summary>El programa dice que ha escrito dos líneas y el archivo está vacío. ¿Qué ha pasado?</summary>

Que nadie ha cerrado el `BufferedWriter`. Las líneas estaban en memoria y se han perdido.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>mvn clean spotbugs:check</code> termina bien aunque haya errores?</summary>

Porque `clean` borra lo compilado y no queda nada que revisar. Hay que compilar antes.

</details>

<details class="aviso pregunta">
<summary>¿Cómo se evita una inyección de SQL?</summary>

Con `PreparedStatement`: un `?` en la consulta y el valor aparte, con `setString`. Nunca pegando textos.

</details>

<details class="aviso pregunta">
<summary>¿Para qué sirve Find Security Bugs?</summary>

Es un complemento de SpotBugs que busca problemas de seguridad.

</details>

<details class="aviso pregunta">
<summary>¿Dónde se mira qué significa <code>OS_OPEN_STREAM</code>?</summary>

En la lista de errores de SpotBugs, buscando ese código.

</details>

## Para la chuleta

<img src="/img/cursos/linting-java/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `mvn compile spotbugs:check` | Revisa lo compilado |
| `findsecbugs-plugin` | Añade la seguridad |
| `<threshold>` | Desde qué seguridad avisa |
| `<effort>` | Cuánto analiza |
| `OS_OPEN_STREAM` | Archivo sin cerrar |
| `SQL_INJECTION_JDBC` | Consulta manipulable |
| `EI_EXPOSE_REP` | Presta su lista |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [SpotBugs con Maven](https://spotbugs.readthedocs.io/en/latest/maven.html), [los errores que detecta](https://spotbugs.readthedocs.io/en/latest/bugDescriptions.html), [los de Find Security Bugs](https://find-sec-bugs.github.io/bugs.htm) y [opciones del plugin](https://spotbugs.github.io/spotbugs-maven-plugin/check-mojo.html).
- Comprobado con el JDK 25, Maven 3.10.3, spotbugs-maven-plugin 4.10.5.0 y findsecbugs-plugin 1.14.0: los avisos, los tiempos, el análisis sin nada compilado y el fallo de un SpotBugs antiguo (4.8.6.6) con Java 25. La consulta no se ha lanzado contra una base de datos.

</details>
