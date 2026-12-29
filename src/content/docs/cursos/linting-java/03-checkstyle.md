---
title: "Checkstyle: tus convenciones, en reglas"
description: "Convertir las normas de un equipo en reglas que comprueba el build: la configuración de Checkstyle, por qué no basta la de Google, qué dejar al formateador y las trampas que hacen que no revise nada."
sidebar: {"order": 3, "label": "03 · Checkstyle: tus convenciones, en reglas", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Convertir una norma del equipo en una regla que comprueba el build.
- Escribir un `checkstyle.xml` corto, y por qué no basta con el de Google.
- Adaptar una regla: que admita la ñ, o que explique qué hacer.
- Qué reglas sobran si ya tienes un formateador.
- Reconocer un Checkstyle que está puesto y no revisa nada.

</div>

## Unas normas que nadie comprueba

El ejemplo de este capítulo es **el calendario de vacunas de la clínica**: guarda las vacunas de cada mascota y dice a quién le toca volver, porque hace más de un año de la última. Es también el proyecto de la práctica, y tiene tres clases:

| Clase | Qué hace |
|---|---|
| `Vacuna` | Una vacuna: mascota, nombre y día en que se puso |
| `calendario_vacunas` | Guarda las vacunas y busca las caducadas |
| `Recepcion` | El `main`: apunta tres vacunas y pide los avisos |

El equipo tiene sus normas en un documento, `NORMAS.md`:

1. Llaves siempre, también si dentro hay una sola línea.
2. Las clases, en `MayusculaInicial`; los métodos, en `minusculaInicial`; las constantes, en `MAYUSCULAS_CON_GUIONES`.
3. La ñ y las tildes valen en los nombres.
4. Ningún número suelto en medio del código: va en una constante con su nombre.
5. Fechas con `java.time`. Nada de `java.util.Date` ni `java.util.Calendar`.

Y esta es la clase principal. El formato es perfecto, porque el proyecto ya tiene Spotless, y `javac -Xlint:all` no da ni un aviso:

```java showLineNumbers
package dev.ejemplo.clinica;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class calendario_vacunas {

    static final int maximoPorDia = 10;

    private final List<Vacuna> vacunas = new ArrayList<>();
    private final Date creado = new Date();
    private int avisos;

    public void añadir(Vacuna vacuna) {
        vacunas.add(vacuna);
    }

    public List<String> pendientes(LocalDate hoy) {
        List<String> mascotas = new ArrayList<>();
        for (Vacuna vacuna : vacunas)
            if (vacuna.caducada(hoy) && mascotas.size() < maximoPorDia)
                mascotas.add(vacuna.mascota());
        avisos++;
        return mascotas;
    }

    public String resumen() {
        return "Avisos: " + avisos;
    }

    public Date creado() {
        return creado;
    }
}
```

Se salta tres de las cinco normas: las llaves, los nombres y las fechas. La de los números se la salta `Vacuna`, con un `365` suelto. Y una de ellas esconde un error. Al ejecutar el programa:

```text
Toca vacunar a [Misu, Kira]
Avisos: 1
```

Hay dos mascotas en la lista y un solo aviso. Mira las líneas 22 a 25: sin llaves, el `for` solo repite el `if`. El `avisos++` está fuera y se ejecuta una vez.

Un documento no para a nadie. Alguien tiene que acordarse, revisar cada cambio y escribir otra vez «faltan las llaves». Ese trabajo se lo puedes dar a **Checkstyle**.

## Una norma, una regla

Checkstyle lee el código fuente y lo compara con una lista de **reglas**. Trae más de un centenar, y tú eliges cuáles en un archivo:

<img src="/img/cursos/linting-java/03-checkstyle/norma-a-aviso.svg" alt="De la norma a la regla, y de la regla al aviso" width="690" height="119" loading="lazy" />

*Si una norma no se puede convertir en regla, sigue siendo cosa de la revisión entre personas.*

El archivo se llama `checkstyle.xml` y va en la raíz del proyecto, junto al `pom.xml`:

```xml
<?xml version="1.0"?>
<!DOCTYPE module PUBLIC
        "-//Checkstyle//DTD Checkstyle Configuration 1.3//EN"
        "https://checkstyle.org/dtds/configuration_1_3.dtd">

<module name="Checker">
    <module name="TreeWalker">
        <!-- Llaves siempre, también con una sola línea -->
        <module name="NeedBraces"/>

        <!-- Nombres -->
        <module name="TypeName"/>
        <module name="MethodName"/>
        <module name="ConstantName"/>

        <!-- Los números, con nombre -->
        <module name="MagicNumber"/>

        <!-- Fechas, con java.time -->
        <module name="IllegalImport">
            <property name="illegalClasses" value="java.util.Date, java.util.Calendar"/>
            <message key="import.illegal" value="Usa java.time en vez de {0}."/>
        </module>
    </module>
</module>
```

Todo va dentro de dos módulos, uno dentro del otro: `Checker`, que recorre los archivos, y `TreeWalker`, que recorre el código de cada clase. Casi todas las reglas van en `TreeWalker`.

| Norma | Regla |
|---|---|
| Llaves siempre | `NeedBraces` |
| Nombres de clases, métodos y constantes | `TypeName`, `MethodName`, `ConstantName` |
| Números con nombre | `MagicNumber` |
| Nada de `java.util.Date` | `IllegalImport` |

Un **número mágico** es el que aparece en el código sin decir qué es, como un `365` a secas. `MagicNumber` perdona el -1, el 0, el 1 y el 2, y los que ya están en una constante.

<div class="aviso consejo">
<p class="aviso-titulo">Un mensaje que diga qué hacer</p>

Con `<message>` cambias el texto de una regla. «Usa java.time en vez de java.util.Date» ayuda más que «import prohibido». El `key` de cada mensaje está en la página de la regla.

</div>

## Ponerlo en Maven

Este `<plugin>` va dentro de `<build><plugins>`, detrás del de Spotless:

```xml
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-checkstyle-plugin</artifactId>
                <version>3.6.0</version>
                <dependencies>
                    <dependency>
                        <groupId>com.puppycrawl.tools</groupId>
                        <artifactId>checkstyle</artifactId>
                        <version>14.6.0</version>
                    </dependency>
                </dependencies>
                <configuration>
                    <configLocation>checkstyle.xml</configLocation>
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

El `<dependencies>` **de dentro del plugin** es importante. El plugin trae un Checkstyle de hace años, que no entiende el Java actual. En cuanto alguien use sintaxis moderna, como `case Vacuna(var mascota, _, _)`, se para con `NoViableAltException`. Ahí se le dice que use el nuevo.

Se ejecuta en la fase `verify`, como Spotless. Para lanzarlo suelto:

```bash
mvn checkstyle:check
```

```text
[INFO] There are 7 errors reported by Checkstyle 14.6.0 with checkstyle.xml ruleset.
[ERROR] …/calendario_vacunas.java:[5,1] (imports) IllegalImport: Usa java.time en vez de java.util.Date.
[ERROR] …/calendario_vacunas.java:[8,14] (naming) TypeName: El nombre 'calendario_vacunas' debe coincidir con el patrón '^[A-Z][a-zA-Z0-9]*$'.
[ERROR] …/calendario_vacunas.java:[10,22] (naming) ConstantName: El nombre 'maximoPorDia' debe coincidir con el patrón '^[A-Z][A-Z0-9]*(_[A-Z0-9]+)*$'.
[ERROR] …/calendario_vacunas.java:[16,17] (naming) MethodName: El nombre 'añadir' debe coincidir con el patrón '^[a-z][a-zA-Z0-9]*$'.
[ERROR] …/calendario_vacunas.java:[22,9] (blocks) NeedBraces: La construcción 'for' debe usar '{}' (llaves).
[ERROR] …/calendario_vacunas.java:[23,13] (blocks) NeedBraces: La construcción 'if' debe usar '{}' (llaves).
[ERROR] …/Vacuna.java:[8,32] (coding) MagicNumber: '365' es un número mágico.
```

En cada línea: el archivo, la posición, la familia de la regla y su nombre. Con el nombre buscas la regla en la [documentación](https://checkstyle.org/checks.html). Los mensajes salen en el idioma de tu sistema.

## Adaptar una regla

Seis de los siete avisos tienen razón. El otro no: `añadir` cumple las normas, porque la tercera admite la ñ. La regla, de serie, solo acepta letras inglesas.

No cambies el nombre para contentar a la herramienta. Cambia la regla, con una **propiedad**:

```xml
<module name="MethodName">
    <property name="format" value="^\p{Ll}[\p{L}\p{N}]*$"/>
</module>
```

Es una expresión regular: empieza por una minúscula (`\p{Ll}`) y sigue con letras (`\p{L}`) o números (`\p{N}`) de cualquier idioma. Para las clases es igual, con `\p{Lu}` al principio: mayúscula.

También puedes bajar la importancia de una regla:

```xml
<module name="MagicNumber">
    <property name="severity" value="warning"/>
</module>
```

Así ya no para el build, pero tampoco sale en la pantalla. Una regla que no se ve no sirve de mucho: si no te convence, mejor quítala.

## ¿Y la configuración de Google?

Checkstyle trae dos listas hechas, `google_checks.xml` y `sun_checks.xml`. Basta con escribir ese nombre en `<configLocation>`. Parece lo más cómodo, pero en este proyecto:

| Configuración | Qué dice | ¿Para el build? |
|---|---|---|
| `google_checks.xml` | 0 fallos | — |
| `sun_checks.xml` | Más de 30 | ✅ |
| La nuestra | 7 | ✅ |

<div class="aviso ojo">
<p class="aviso-titulo">El «0 fallos» de Google es falso</p>

Sus reglas tienen importancia `warning`, y el plugin solo cuenta los `error`. Sale `You have 0 Checkstyle violations` y `BUILD SUCCESS`, aunque haya encontrado decenas. Para verlos hace falta `<violationSeverity>warning</violationSeverity>`, dentro de `<configuration>`.

</div>

Al activarlos salen 44, y 31 son de sangrado: Google pide dos espacios y nuestro formateador pone cuatro. Las dos herramientas piden cosas contrarias, y no hay forma de contentar a ambas.

La de Sun es de otra época: pide líneas de 80 caracteres, Javadoc en todo y `final` en cada parámetro.

Úsalas como catálogo: copia de ellas las reglas que te sirvan. Unas pocas que todos entienden valen más que cien que nadie mira.

## Lo que no va en Checkstyle

Si ya tienes un formateador, **ninguna regla de formato**:

| Regla | Quién se encarga |
|---|---|
| `Indentation`, `WhitespaceAround`, `LineLength` | Spotless |
| `UnusedImports`, `CustomImportOrder` | Spotless |
| `NeedBraces`, nombres, números | Checkstyle |

Las de formato, en el mejor de los casos, repiten el trabajo; en el peor, chocan. Además, Checkstyle solo avisa: arreglar lo tienes que hacer tú.

<div class="aviso info">
<p class="aviso-titulo">Otras reglas que suelen compensar</p>

- `MethodLength` y `ParameterNumber`: métodos demasiado largos o con demasiados parámetros.
- `CyclomaticComplexity`: métodos con demasiados caminos (`if`, `for`, `case`…).
- `AvoidStarImport`: nada de `import java.util.*`.
- `MissingSwitchDefault`: un `switch` clásico sin `default`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Los tests no se miran</p>

De serie, Checkstyle solo revisa `src/main/java`. Para incluir los tests, `<includeTestSourceDirectory>true</includeTestSourceDirectory>`, dentro de `<configuration>`.

</div>

## Práctica

El calendario de vacunas, con las normas en `NORMAS.md` y Spotless ya puesto. Convertirás las cinco normas en reglas y arreglarás el código.

- [ ] Descarga el [script que monta el proyecto](/practicas/linting-java/cap03.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/linting-java/cap03.sh
  mkdir cap03 && cd cap03 && bash ../cap03.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap03`.

- [ ] Compila y ejecuta. Fíjate en cuántas mascotas hay en la lista y cuántos avisos:

  ```bash
  mvn clean compile
  ```

  ```bash
  java -cp target/classes dev.ejemplo.clinica.Recepcion
  ```

- [ ] Añade el plugin de Checkstyle al `pom.xml`, primero con `google_checks.xml`. Lanza `mvn checkstyle:check` y comprueba que dice `You have 0 Checkstyle violations`.
- [ ] Escribe tu `checkstyle.xml`, con una regla para cada norma, y ponlo en `<configLocation>`. Tienen que salir siete fallos.
- [ ] Cambia la regla de los métodos para que admita la ñ. Quedan seis.
- [ ] Arregla el código. Al cambiar el nombre de la clase, cambia también el del archivo. Al poner las llaves del `for`, piensa si `avisos++` va dentro.
- [ ] Lanza `mvn clean verify`. Si se queja Spotless, `mvn spotless:apply`.
- [ ] Ejecuta otra vez: dos mascotas y `Avisos: 2`.
- [ ] Comprueba que Maven termina con `BUILD SUCCESS` y que el programa escribe lo que se pide. Después, compara tu proyecto con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Copia y pega cada bloque en la terminal, en orden y dentro de `cap03`.

El `pom.xml`, con Checkstyle:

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
                <artifactId>maven-checkstyle-plugin</artifactId>
                <version>3.6.0</version>
                <dependencies>
                    <dependency>
                        <groupId>com.puppycrawl.tools</groupId>
                        <artifactId>checkstyle</artifactId>
                        <version>14.6.0</version>
                    </dependency>
                </dependencies>
                <configuration>
                    <configLocation>checkstyle.xml</configLocation>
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

Las reglas, en `checkstyle.xml`:

```bash
cat > checkstyle.xml <<'FIN'
<?xml version="1.0"?>
<!DOCTYPE module PUBLIC
        "-//Checkstyle//DTD Checkstyle Configuration 1.3//EN"
        "https://checkstyle.org/dtds/configuration_1_3.dtd">

<module name="Checker">
    <module name="TreeWalker">
        <!-- Llaves siempre, también con una sola línea -->
        <module name="NeedBraces"/>

        <!-- Nombres -->
        <module name="TypeName">
            <property name="format" value="^\p{Lu}[\p{L}\p{N}]*$"/>
        </module>
        <module name="MethodName">
            <property name="format" value="^\p{Ll}[\p{L}\p{N}]*$"/>
        </module>
        <module name="ConstantName"/>

        <!-- Los números, con nombre -->
        <module name="MagicNumber"/>

        <!-- Fechas, con java.time -->
        <module name="IllegalImport">
            <property name="illegalClasses" value="java.util.Date, java.util.Calendar"/>
            <message key="import.illegal" value="Usa java.time en vez de {0}."/>
        </module>
    </module>
</module>
FIN
```

Borra la clase con el nombre antiguo:

```bash
rm src/main/java/dev/ejemplo/clinica/calendario_vacunas.java
```

La misma clase, con su nombre nuevo:

```bash
cat > src/main/java/dev/ejemplo/clinica/CalendarioVacunas.java <<'FIN'
package dev.ejemplo.clinica;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public class CalendarioVacunas {

    static final int MAXIMO_POR_DIA = 10;

    private final List<Vacuna> vacunas = new ArrayList<>();
    private final LocalDate creado = LocalDate.now();
    private int avisos;

    public void añadir(Vacuna vacuna) {
        vacunas.add(vacuna);
    }

    public List<String> pendientes(LocalDate hoy) {
        List<String> mascotas = new ArrayList<>();
        for (Vacuna vacuna : vacunas) {
            if (vacuna.caducada(hoy) && mascotas.size() < MAXIMO_POR_DIA) {
                mascotas.add(vacuna.mascota());
                avisos++;
            }
        }
        return mascotas;
    }

    public String resumen() {
        return "Avisos: " + avisos;
    }

    public LocalDate creado() {
        return creado;
    }
}
FIN
```

`Vacuna`, con el número en una constante:

```bash
cat > src/main/java/dev/ejemplo/clinica/Vacuna.java <<'FIN'
package dev.ejemplo.clinica;

import java.time.LocalDate;

public record Vacuna(String mascota, String nombre, LocalDate puesta) {

    private static final int DIAS_DE_VALIDEZ = 365;

    public boolean caducada(LocalDate hoy) {
        return puesta.plusDays(DIAS_DE_VALIDEZ).isBefore(hoy);
    }
}
FIN
```

`Recepcion`, con el nombre nuevo de la clase:

```bash
cat > src/main/java/dev/ejemplo/clinica/Recepcion.java <<'FIN'
package dev.ejemplo.clinica;

import java.time.LocalDate;

public class Recepcion {

    public static void main(String[] args) {
        CalendarioVacunas calendario = new CalendarioVacunas();
        calendario.añadir(new Vacuna("Misu", "Trivalente", LocalDate.parse("2025-11-03")));
        calendario.añadir(new Vacuna("Toby", "Rabia", LocalDate.parse("2026-05-20")));
        calendario.añadir(new Vacuna("Kira", "Rabia", LocalDate.parse("2025-12-01")));
        System.out.println(
                "Toca vacunar a " + calendario.pendientes(LocalDate.parse("2026-12-28")));
        System.out.println(calendario.resumen());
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
<summary>¿Qué diferencia hay entre lo que mira Spotless y lo que mira Checkstyle?</summary>

Spotless coloca el código: espacios, saltos de línea, `import`. Checkstyle comprueba normas que no son de formato: llaves, nombres, números, clases prohibidas.

</details>

<details class="aviso pregunta">
<summary>Has puesto <code>google_checks.xml</code> y dice que hay 0 fallos. ¿Te lo crees?</summary>

No. Sus reglas son `warning` y el plugin solo cuenta los `error`. Hay que añadir `<violationSeverity>warning</violationSeverity>` para verlos.

</details>

<details class="aviso pregunta">
<summary>Checkstyle rechaza un nombre correcto para tu equipo. ¿Qué haces?</summary>

Cambiar la regla con su propiedad `format`, no el nombre.

</details>

<details class="aviso pregunta">
<summary>¿Por qué se añade <code>com.puppycrawl.tools:checkstyle</code> dentro del plugin?</summary>

Porque el plugin trae una versión antigua, que se para al encontrar sintaxis de Java moderna.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no poner <code>Indentation</code> si ya usas un formateador?</summary>

Porque repite su trabajo o pide lo contrario. El formato lo decide una sola herramienta.

</details>

<details class="aviso pregunta">
<summary>¿Cómo prohíbes una clase en todo el proyecto?</summary>

Con `IllegalImport` y su propiedad `illegalClasses`, y un `<message>` que diga qué usar.

</details>

## Para la chuleta

<img src="/img/cursos/linting-java/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `mvn checkstyle:check` | Falla si hay avisos |
| `<configLocation>` | Qué reglas se usan |
| `<violationSeverity>` | Desde qué importancia cuenta |
| `NeedBraces` | Llaves siempre |
| `MagicNumber` | Números sin nombre |
| `IllegalImport` | Prohíbe clases |
| `<property name="format">` | Cambia el patrón |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [la configuración de Checkstyle](https://checkstyle.org/config.html), [todas las reglas](https://checkstyle.org/checks.html) y [opciones del plugin de Maven](https://maven.apache.org/plugins/maven-checkstyle-plugin/check-mojo.html).
- Comprobado con el JDK 25, Maven 3.10.3, Checkstyle 14.6.0 y maven-checkstyle-plugin 3.6.0: las órdenes, los avisos y las tres configuraciones.

</details>
