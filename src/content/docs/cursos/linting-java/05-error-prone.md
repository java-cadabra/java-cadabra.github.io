---
title: "Error Prone"
description: "Encontrar errores mientras se compila: poner Error Prone en Maven, leer lo que propone, decidir qué avisos paran el build y usarlo con Lombok."
sidebar: {"order": 5, "label": "05 · Error Prone", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Poner Error Prone en Maven, con el archivo que necesita para funcionar.
- Distinguir los fallos que paran el build de los que solo avisan, y cambiarlo.
- Aprovechar la solución que propone cada aviso, incluso para que la aplique él.
- Usarlo en un proyecto con Lombok.

</div>

## Un SMS para dentro de un año

El ejemplo de este capítulo son **los recordatorios de la clínica**: una semana después de cada operación hay que revisar los puntos, y el programa prepara el SMS que se lo recuerda al cliente. Es también el proyecto de la práctica, y tiene tres clases:

| Clase | Qué hace |
|---|---|
| `Operacion` | Una operación: mascota, teléfono y día. Se lee de una línea del cuaderno |
| `Recordatorios` | Calcula el día de la revisión y escribe el SMS |
| `Avisos` | El `main`: tres operaciones, las de Misu, Kira y Toby |

A Misu y a Kira las operaron el 23 de diciembre de 2025, y son de la misma clienta. Toby no tiene teléfono apuntado. Al ejecutar el programa:

```text
SMS a 600111222: revisión de Misu el 23/12/2025
SMS a 600111222: revisión de Kira el 23/12/2025
SMS a : revisión de Toby el 26/12/2025
¿Mismo cliente? false
```

Está casi todo mal. La revisión sale el mismo día de la operación, a Toby se le manda un SMS sin número y dice que dos mascotas con el mismo teléfono son de clientes distintos. El código está aquí:

```java showLineNumbers
package dev.ejemplo.clinica;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

public class Recordatorios {

    private static final DateTimeFormatter FECHA =
            DateTimeFormatter.ofPattern("dd/MM/YYYY", Locale.of("es", "ES"));

    /** La revisión es una semana después de la operación. */
    public LocalDate revision(Operacion operacion) {
        LocalDate dia = operacion.dia();
        dia.plusDays(7);
        return dia;
    }

    public String mensaje(Operacion operacion) {
        if (operacion.telefono().isBlank()) {
            new IllegalArgumentException("Falta el teléfono de " + operacion.mascota());
        }
        return "SMS a "
                + operacion.telefono()
                + ": revisión de "
                + operacion.mascota()
                + " el "
                + FECHA.format(revision(operacion));
    }

    public boolean mismoCliente(Operacion una, Operacion otra) {
        return una.telefono() == otra.telefono();
    }
}
```

Compila, el formato es correcto y `javac -Xlint:all` no da ni un aviso. Son errores de **uso**: cada línea es Java válido, pero no hace lo que parece.

## Un compilador más exigente

**Error Prone** es una herramienta de Google que se engancha a `javac`. Mientras se compila, busca en el código cientos de errores conocidos:

<img src="/img/cursos/linting-java/05-error-prone/mientras-compila.svg" alt="Error Prone revisa el código dentro del compilador, antes de crear los .class" width="690" height="119" loading="lazy" />

*No es un paso más del build: si hay un error, el código no compila.*

Esa es la diferencia con PMD, que lee el código por su cuenta y se ejecuta al final, en `verify`. Error Prone trabaja con lo que ya sabe el compilador, como el tipo de cada variable. Y no hay que esperar a `verify`: avisa ya con `mvn compile`.

## Ponerlo en Maven

Hacen falta dos cosas. La primera, este `<plugin>`, dentro de `<build><plugins>` y detrás del de Spotless:

```xml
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
```

| Parte | Para qué |
|---|---|
| `-Xplugin:ErrorProne` | Activa Error Prone. Sus opciones van en esta misma línea |
| `-XDcompilePolicy=simple` y `--should-stop…` | Las pide Error Prone para revisar todas las clases enteras |
| `<annotationProcessorPaths>` | De dónde lo saca el compilador |

La segunda es un archivo, `.mvn/jvm.config`, en la raíz del proyecto. Contiene las opciones con las que arranca Maven:

```text
--add-exports jdk.compiler/com.sun.tools.javac.api=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.file=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.main=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.model=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.parser=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.processing=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.tree=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.util=ALL-UNNAMED
--add-opens jdk.compiler/com.sun.tools.javac.code=ALL-UNNAMED
--add-opens jdk.compiler/com.sun.tools.javac.comp=ALL-UNNAMED
```

Error Prone usa piezas internas del compilador que Java tiene cerradas, y estas líneas se las abren. Se copian tal cual.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>.mvn/jvm.config</code>, Maven no dice qué pasa</p>

Solo sale esto, y parece un fallo de tu código:

```text
[ERROR] COMPILATION ERROR :
[ERROR] An unknown compilation problem occurred
```

Si lo ves después de poner Error Prone, falta el archivo, no está en la raíz o le falta alguna línea.

</div>

## Leer lo que dice

Con las dos cosas en su sitio:

```bash
mvn clean compile
```

```text
[WARNING] …/Recordatorios.java:[32,31] [ReferenceEquality] Comparison using reference equality instead of value equality
    (see https://errorprone.info/bugpattern/ReferenceEquality)
  Did you mean 'return Objects.equals(una.telefono(), otra.telefono());' or 'return una.telefono().equals(otra.telefono());'?
[ERROR] …/Recordatorios.java:[10,40] [MisusedWeekYear] Use of "YYYY" (week year) in a date pattern without "ww" (week in year). You probably meant to use "yyyy" (year) instead.
  Did you mean 'DateTimeFormatter.ofPattern("dd/MM/yyyy", Locale.of("es", "ES"));'?
[ERROR] …/Recordatorios.java:[15,21] [ReturnValueIgnored] Return value of 'plusDays' must be used
  Did you mean 'dia = dia.plusDays(7);' or to remove this line?
[ERROR] …/Recordatorios.java:[21,13] [DeadException] Exception created but not thrown
  Did you mean 'throw new IllegalArgumentException("Falta el teléfono de " + operacion.mascota());'?
[ERROR] BUILD FAILURE
```

Cada aviso trae cuatro cosas: la línea y la columna, el **nombre del error** entre corchetes, un enlace que lo explica y una propuesta, `Did you mean…?` («¿querías decir…?»).

| Error | Qué pasa |
|---|---|
| `ReturnValueIgnored` | `plusDays` no cambia la fecha: devuelve otra, y nadie la recoge |
| `DeadException` | La excepción se crea, pero falta `throw` |
| `MisusedWeekYear` | `YYYY` no es el año, sino el «año de la semana» |
| `ReferenceEquality` | `==` pregunta si es el mismo objeto, no si pone lo mismo |

El de `YYYY` es el más traicionero, porque funciona casi todo el año. El 30 de diciembre de 2025 cae en la primera semana de 2026, así que `YYYY` escribe 2026. Si arreglas solo el `plusDays`, a Misu la citan para el 30/12/2026.

## Decidir qué para el build

De los cuatro, tres son `ERROR` y uno es `WARNING`. Error Prone reparte así sus reglas:

| Nivel | Qué contiene | ¿Para el build? |
|---|---|---|
| `ERROR` | Casi seguro que está mal | ✅ |
| `WARN` | Suele estar mal | — |
| `OFF` | Hay que encenderlas | — |

Un `==` entre textos se queda en aviso. Al arreglar los otros tres, sale `BUILD SUCCESS` y sigue diciendo que Misu y Kira no son del mismo cliente. Además, si vuelves a compilar sin `clean` y nada ha cambiado, el aviso ya no sale.

Para que pare el build se le cambia el nivel, con `-Xep:`, el nombre y el nivel:

```xml
<arg>-Xplugin:ErrorProne -Xep:ReferenceEquality:ERROR</arg>
```

Va **en el mismo `<arg>`** que `-Xplugin:ErrorProne`, separado por un espacio. Se pueden poner tantos como quieras.

| Opción | Qué hace |
|---|---|
| `-Xep:Nombre:ERROR` | Ese fallo para el build |
| `-Xep:Nombre:OFF` | Apaga esa regla |
| `-XepAllErrorsAsWarnings` | Todo avisa y nada para |
| `-XepDisableAllWarnings` | Solo quedan los errores |
| `-XepExcludedPaths:.*/generado/.*` | No mira esas carpetas |

<div class="aviso consejo">
<p class="aviso-titulo">Una regla, y luego otra</p>

Sube a `ERROR` las que ya cumples. Así nadie las vuelve a romper, y el nivel solo puede mejorar.

</div>

<div class="aviso info">
<p class="aviso-titulo">Si te equivocas en el nombre</p>

Error Prone no se lo calla: `Fatal error compiling: ReferenceEqualityy is not a valid checker name`.

</div>

## Que lo arregle él

Las propuestas de `Did you mean` se pueden aplicar solas. Se le dice qué reglas y dónde, y se compila una vez:

```xml
<arg>-Xplugin:ErrorProne -XepPatchChecks:DeadException,ReturnValueIgnored -XepPatchLocation:IN_PLACE</arg>
```

`IN_PLACE` cambia tus archivos. En los recordatorios deja `dia = dia.plusDays(7);` y pone el `throw`. Sirve sobre todo cuando un proyecto tiene el mismo fallo en cincuenta sitios.

<div class="aviso ojo">
<p class="aviso-titulo">Haz un commit antes, y quítalo después</p>

La documentación avisa de que esta función es experimental. Con el commit hecho, `git diff` te enseña qué ha tocado. Mientras la opción siga puesta, los errores salen como avisos y el build no se para.

</div>

## Con Lombok

En cuanto existe `<annotationProcessorPaths>`, el compilador solo busca ahí. Si el proyecto usaba Lombok, deja de funcionar y aparecen errores como este:

```text
[ERROR] …/A.java:[8,35] cannot find symbol
[ERROR]   symbol:   method getB()
```

Se arregla añadiendo Lombok a la lista, al lado de Error Prone:

```xml
                        <path>
                            <groupId>org.projectlombok</groupId>
                            <artifactId>lombok</artifactId>
                            <version>1.18.48</version>
                        </path>
```

Lo mismo vale para MapStruct y para cualquier otra herramienta que genere código al compilar.

## Silenciar un aviso

Con la anotación de siempre y el nombre del error, en el método o en la clase, y el motivo al lado:

```java
// Aquí sí queremos saber si es el mismo objeto
@SuppressWarnings("ReferenceEquality")
```

<div class="aviso info">
<p class="aviso-titulo">Lo que Error Prone no ve</p>

Busca errores concretos y conocidos. No sabe si un valor puede ser `null`, que es el error más frecuente en Java. Para eso tiene un complemento, NullAway, que es el capítulo 06.

</div>

## Práctica

Los recordatorios de la clínica, con Spotless ya puesto. Pondrás Error Prone y arreglarás los cuatro errores.

- [ ] Descarga el [script que monta el proyecto](/practicas/linting-java/cap05.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/linting-java/cap05.sh
  mkdir cap05 && cd cap05 && bash ../cap05.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap05`.

- [ ] Compila y ejecuta. Fíjate en las fechas, en el SMS de Toby y en la última línea:

  ```bash
  mvn clean compile
  ```

  ```bash
  java -cp target/classes dev.ejemplo.clinica.Avisos
  ```

- [ ] Añade el `maven-compiler-plugin` con Error Prone al `pom.xml` y lanza `mvn clean compile` **sin** crear `.mvn/jvm.config`. Reconoce el mensaje.
- [ ] Crea `.mvn/jvm.config` y compila otra vez. Tienen que salir tres errores y un aviso.
- [ ] Arregla **solo los tres errores**. El build pasa, pero el programa sigue diciendo `¿Mismo cliente? false`.
- [ ] Sube `ReferenceEquality` a `ERROR`. Compila, comprueba que ahora falla y arréglalo.
- [ ] Lanza `mvn clean verify`. Si se queja Spotless, `mvn spotless:apply`.
- [ ] Ejecuta otra vez: revisión el 30/12/2025, `Sin avisar: Falta el teléfono de Toby` y `¿Mismo cliente? true`.
- [ ] Comprueba que Maven termina con `BUILD SUCCESS` y que el programa escribe lo que se pide. Después, compara tu proyecto con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Copia y pega cada bloque en la terminal, en orden y dentro de `cap05`.

La carpeta `.mvn`, en la raíz del proyecto:

```bash
mkdir -p .mvn
```

Los permisos que necesita Error Prone, en `.mvn/jvm.config`:

```bash
cat > .mvn/jvm.config <<'FIN'
--add-exports jdk.compiler/com.sun.tools.javac.api=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.file=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.main=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.model=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.parser=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.processing=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.tree=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.util=ALL-UNNAMED
--add-opens jdk.compiler/com.sun.tools.javac.code=ALL-UNNAMED
--add-opens jdk.compiler/com.sun.tools.javac.comp=ALL-UNNAMED
FIN
```

El `pom.xml`, con Error Prone:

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
                        <arg>-Xplugin:ErrorProne -Xep:ReferenceEquality:ERROR</arg>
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
        </plugins>
    </build>
</project>
FIN
```

`Recordatorios`, con los cuatro errores arreglados:

```bash
cat > src/main/java/dev/ejemplo/clinica/Recordatorios.java <<'FIN'
package dev.ejemplo.clinica;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

public class Recordatorios {

    private static final DateTimeFormatter FECHA =
            DateTimeFormatter.ofPattern("dd/MM/yyyy", Locale.of("es", "ES"));

    /** La revisión es una semana después de la operación. */
    public LocalDate revision(Operacion operacion) {
        return operacion.dia().plusDays(7);
    }

    public String mensaje(Operacion operacion) {
        if (operacion.telefono().isBlank()) {
            throw new IllegalArgumentException("Falta el teléfono de " + operacion.mascota());
        }
        return "SMS a "
                + operacion.telefono()
                + ": revisión de "
                + operacion.mascota()
                + " el "
                + FECHA.format(revision(operacion));
    }

    public boolean mismoCliente(Operacion una, Operacion otra) {
        return una.telefono().equals(otra.telefono());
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
java -cp target/classes dev.ejemplo.clinica.Avisos
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿En qué momento trabaja Error Prone?</summary>

Mientras se compila, dentro de `javac`. Por eso basta con `mvn compile`, sin llegar a `verify`.

</details>

<details class="aviso pregunta">
<summary>Acabas de ponerlo y sale <code>An unknown compilation problem occurred</code>. ¿Qué miras?</summary>

El archivo `.mvn/jvm.config`: que exista, que esté en la raíz del proyecto y que tenga todas las líneas.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>fecha.plusDays(7);</code> no hace nada?</summary>

Porque `LocalDate` no cambia nunca. `plusDays` devuelve una fecha nueva, y hay que guardarla o devolverla.

</details>

<details class="aviso pregunta">
<summary>Error Prone avisa de un <code>==</code> entre textos y el build pasa. ¿Cómo haces que falle?</summary>

Subiendo su nivel: `-Xep:ReferenceEquality:ERROR`, en el mismo `<arg>` que `-Xplugin:ErrorProne`.

</details>

<details class="aviso pregunta">
<summary>Al poner Error Prone, Lombok deja de generar los getters. ¿Por qué?</summary>

Porque con `<annotationProcessorPaths>` el compilador solo busca en esa lista. Hay que añadir Lombok también.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>yyyy</code> y <code>YYYY</code> en una fecha?</summary>

`yyyy` es el año. `YYYY` es el año al que pertenece la semana, y en los últimos o los primeros días del año puede ser otro.

</details>

## Para la chuleta

<img src="/img/cursos/linting-java/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `-Xplugin:ErrorProne` | Lo activa |
| `.mvn/jvm.config` | Los permisos que necesita |
| `-Xep:Nombre:ERROR` | Para el build |
| `-Xep:Nombre:OFF` | Apaga la regla |
| `-XepPatchChecks:Nombre` | Qué arregla solo |
| `-XepExcludedPaths:ruta` | Carpetas sin revisar |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [instalación](https://errorprone.info/docs/installation), [opciones](https://errorprone.info/docs/flags), [arreglos automáticos](https://errorprone.info/docs/patching) y [todos los errores que detecta](https://errorprone.info/bugpatterns).
- Comprobado con el JDK 25, Maven 3.10.3, maven-compiler-plugin 3.16.0, Error Prone 2.54.0 y Lombok 1.18.48: los avisos, los niveles, los arreglos automáticos y los mensajes de error.

</details>
