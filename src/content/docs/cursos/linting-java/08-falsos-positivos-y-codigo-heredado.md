---
title: "Falsos positivos y código heredado"
description: "Poner las herramientas en un proyecto que ya existe: decidir qué se arregla, qué se silencia y qué se deja para después sin que entre nada nuevo."
sidebar: {"order": 8, "label": "08 · Falsos positivos y código heredado", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Dar a cada aviso una de tres respuestas: arreglarlo, silenciarlo o dejarlo para después.
- Silenciar con motivo, en una línea o para todo el proyecto, con cada herramienta.
- Guardar los fallos que ya había en una línea base, para que solo paren el build los nuevos.
- Poner Error Prone y NullAway poco a poco: regla a regla y paquete a paquete.

</div>

## Todo en rojo el primer día

Hasta ahora los proyectos eran de cuatro clases. Este capítulo usa uno de verdad: **la aplicación de la clínica veterinaria**, hecha con Spring Boot, con unas 35 clases, sus tests y su historial de Git. Es también el proyecto de la práctica.

Alguien ha leído los capítulos anteriores y ha puesto Spotless, Error Prone, NullAway y SpotBugs en una tarde. El formato ya lo ha arreglado, como en el capítulo 02. Después lanza `mvn clean verify`:

```text
[INFO] Total bugs: 8
[ERROR] Medium: Exception thrown in class …dominio.modelo.Mascota […] CT_CONSTRUCTOR_THROW
[ERROR] Medium: …exportacion.ExportadorVisitas.getLineas() may expose internal representation […] EI_EXPOSE_REP
[ERROR] Medium: new …exportacion.ExportadorVisitas(List) may expose internal representation […] EI_EXPOSE_REP2
[ERROR] Medium: …ExportadorVisitas.exportar(String) may fail to clean up java.io.Writer […] OBL_UNSATISFIED_OBLIGATION
[ERROR] Medium: …ExportadorVisitas.exportar(String) may fail to close stream […] OS_OPEN_STREAM
[ERROR] Medium: This API (java/io/FileWriter…) writes to a file whose location might be specified by user input […] PATH_TRAVERSAL_OUT
[ERROR] Medium: Call to method of static java.text.DateFormat […] STCAL_INVOKE_ON_STATIC_DATE_FORMAT_INSTANCE
[ERROR] High: …ExportadorVisitas.FECHA is a static field of type java.text.DateFormat […] STCAL_STATIC_SIMPLE_DATE_FORMAT_INSTANCE
[ERROR] BUILD FAILURE
```

Además, Error Prone deja siete avisos al compilar. En una aplicación grande serían cientos. Y aquí es donde muchos equipos lo quitan todo: nadie puede parar una semana para arreglar código que lleva años funcionando.

No hace falta elegir entre arreglarlo todo y no poner nada.

## Tres respuestas

<img src="/img/cursos/linting-java/08-falsos-positivos-y-codigo-heredado/tres-respuestas.svg" alt="Arreglar lo nuevo, filtrar lo que no interesa y apartar lo antiguo" width="690" height="342" loading="lazy" />

*La pregunta no es «¿cuántos avisos hay?», sino «¿qué hacemos con este?».*

- **Es verdad.** Se arregla. Si es código que estás escribiendo hoy, siempre.
- **No nos interesa.** La herramienta se equivoca (un **falso positivo**) o tiene razón en algo que aquí no importa. Se silencia, con el motivo escrito.
- **Es verdad, pero es de antes.** Se aparta en una **línea base**: una lista de lo que ya había. Lo que no esté en ella para el build.

En la clínica hay de las tres.

## No nos interesa: silenciar con motivo

El primer aviso es de `Mascota`. Su constructor lanza una excepción si falta el nombre:

```java
if (builder.nombre == null || builder.nombre.isBlank()) {
    throw new IllegalArgumentException("El nombre de la mascota es obligatorio");
}
```

`CT_CONSTRUCTOR_THROW` avisa de un ataque muy rebuscado, en el que otra clase hereda de la tuya y aprovecha el objeto a medio crear. En esta aplicación nadie de fuera puede hacer eso, y que el constructor compruebe sus datos es justo lo que queremos.

Como va a pasar en todas las clases del dominio, se quita con un **filtro**. En SpotBugs es un archivo, `spotbugs-filtro.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<FindBugsFilter>
    <!-- El dominio comprueba sus datos en el constructor y lanza una excepción si faltan: es lo que queremos -->
    <Match>
        <Class name="~dev\.javacadabra\.clinica\.dominio\..*"/>
        <Bug pattern="CT_CONSTRUCTOR_THROW"/>
    </Match>
</FindBugsFilter>
```

`Match` significa «si se cumple todo esto, no avises». La `~` indica que lo que sigue es una expresión regular. Y en el `<configuration>` de SpotBugs:

```xml
<excludeFilterFile>spotbugs-filtro.xml</excludeFilterFile>
```

<div class="aviso ojo">
<p class="aviso-titulo">Un filtro demasiado ancho apaga la herramienta</p>

Si quitas la línea `<Bug pattern=…>`, el filtro calla **todos** los avisos del dominio, también los de mañana. El build sale verde y ya nadie mira ese código. Di siempre la regla y el sitio.

</div>

Cada herramienta tiene su forma de silenciar un caso suelto y su forma de silenciar muchos:

| Herramienta | Un caso, en el código | Muchos, en la configuración |
|---|---|---|
| Error Prone | `@SuppressWarnings("DeadException")` | `-Xep:DeadException:OFF` |
| NullAway | `@SuppressWarnings("NullAway")` | No marcar el paquete |
| Checkstyle | `@SuppressWarnings("checkstyle:magicnumber")` | `SuppressionFilter` |
| PMD | `// NOPMD - el motivo` | `<excludeFromFailureFile>` |
| SpotBugs | `@SuppressFBWarnings` | `<excludeFilterFile>` |

Dos de ellas necesitan preparación:

- **Checkstyle** no hace caso de la anotación hasta que añades dos módulos a `checkstyle.xml`: `SuppressWarningsFilter`, dentro de `Checker`, y `SuppressWarningsHolder`, dentro de `TreeWalker`.
- **SpotBugs** necesita la dependencia `com.github.spotbugs:spotbugs-annotations`. La anotación tiene un campo para el motivo, `justification`.

<div class="aviso consejo">
<p class="aviso-titulo">El motivo es para quien venga después</p>

«Falso positivo» no explica nada. «El constructor comprueba los datos: es lo que queremos» permite decidir, dentro de un año, si sigue siendo verdad.

</div>

## Es de antes: la línea base

Los otros siete avisos son de una sola clase, `ExportadorVisitas`. Viene de la aplicación anterior:

```java
/** Guarda las visitas en un CSV. Viene de la aplicación anterior y nadie se atreve a tocarla. */
public class ExportadorVisitas {

    public static final SimpleDateFormat FECHA = new SimpleDateFormat("dd/MM/yyyy");

    private List<String> lineas;

    public ExportadorVisitas(List<String> lineas) {
        this.lineas = lineas;
    }

    public List<String> getLineas() {
        return lineas;
    }

    public void exportar(String carpeta) throws IOException {
        FileWriter salida = new FileWriter(carpeta + "/visitas.csv");
        salida.write("Exportado el " + FECHA.format(new Date()) + "\n");
        for (String linea : lineas) {
            salida.write(linea + "\n");
        }
        salida.flush();
    }
}
```

Aquí SpotBugs acierta: no cierra el archivo y comparte un `SimpleDateFormat`, que falla si lo usan dos peticiones a la vez. Habrá que arreglarla, pero no hoy, sin tests y con prisa.

Con el filtro ya puesto, `mvn clean verify` deja en `target/spotbugsXml.xml` la lista de esos siete. Se copia a la raíz del proyecto y se guarda en Git:

```bash
cp target/spotbugsXml.xml spotbugs-base.xml
```

Y se le dice a SpotBugs que los descuente, también en su `<configuration>`:

```xml
<excludeBugsFile>spotbugs-base.xml</excludeBugsFile>
```

El build pasa. La diferencia con un filtro es lo que ocurre después:

| Qué pasa mañana | Filtro para la clase | Línea base |
|---|---|---|
| Alguien añade líneas encima | Pasa | Pasa |
| Alguien añade otro método que no cierra su archivo | Pasa | **Falla** |

La línea base recuerda cada fallo por su clase, su método y su código, no por el número de línea. Lo que ya estaba no molesta y lo nuevo se ve. Con un límite: otro fallo del mismo tipo dentro del mismo método se puede confundir con el que ya estaba.

<div class="aviso info">
<p class="aviso-titulo">Lo que lleva dentro</p>

El archivo incluye rutas de tu ordenador, como la de tu carpeta personal. No afectan al resultado, pero míralo antes de subirlo a un repositorio público.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Una línea base solo puede encoger</p>

Cuando arregles la clase, vuelve a crearla: quita `<excludeBugsFile>`, lanza el build y copia el archivo nuevo. Si se rehace cada vez que el build falla, no sirve de nada: acaba guardando también lo que alguien estropeó ayer.

</div>

<div class="aviso info">
<p class="aviso-titulo">En las otras herramientas</p>

PMD no tiene línea base, pero sí una lista de excepciones por clase y regla. Se indica con `<excludeFromFailureFile>pmd-excepciones.properties</excludeFromFailureFile>`, y dentro va una línea por clase:

```properties
dev.ejemplo.clinica.Tarifas=EmptyCatchBlock
```

Spotless tiene `<ratchetFrom>`, que viste en el capítulo 02: solo mira los archivos que tocas.

</div>

## Error Prone, regla a regla

Los avisos de Error Prone no paran el build, y por eso tampoco los arregla nadie. El camino es escoger **uno**, arreglarlo en todo el proyecto y subirlo a `ERROR`.

En la clínica, el más fácil sale dos veces, en `Mascota` y en `Visita`:

```text
[WARNING] …/Mascota.java:[63,28] [HashCodeInObjectsHash] Calling hashCode() or Objects.hash() inside Objects.hash() is redundant; use Objects.hashCode() for single-argument calls.
  Did you mean 'return Objects.hashCode(id);'?
```

Se cambian las dos líneas y se añade `-Xep:HashCodeInObjectsHash:ERROR`. Esa regla está cerrada para siempre, y la semana que viene se hace otra. Si son muchos casos, `-XepPatchChecks` los arregla por ti, como viste en el capítulo 05.

Los **errores** son otra cosa: esos sí paran el build desde el primer día. Si hay muchos, `-XepAllErrorsAsWarnings` los baja todos a avisos mientras los arreglas.

## NullAway, paquete a paquete

Con `OnlyNullMarked`, NullAway solo mira los paquetes marcados. Es la mejor forma de empezar: uno, y luego otro.

El paquete `aplicacion.servicio` pasa a la primera. El del dominio, no:

```text
[ERROR] …/Mascota.java:[73,27] [NullAway] @NonNull field 'Mascota$Builder.id' not initialized
[ERROR] …/Mascota.java:[74,24] [NullAway] @NonNull field 'Mascota$Builder.nombre' not initialized
```

Y tres más como esos. Tienen razón: los campos de un *builder* están vacíos hasta que alguien los rellena, así que ahí toca `@Nullable`. Es un trabajo para otro día, y mientras tanto el paquete se queda sin marcar.

Empieza por lo que más cambia o por lo que más duele si falla. El código nuevo, siempre en un paquete marcado.

<div class="aviso consejo">
<p class="aviso-titulo">Si el paquete es enorme</p>

NullAway puede poner él mismo un `@SuppressWarnings("NullAway")` en cada fallo, con tres opciones: `-XepOpt:NullAway:SuggestSuppressions=true`, `-XepPatchChecks:NullAway` y `-XepPatchLocation:IN_PLACE`. Así lo marcas hoy, lo nuevo se revisa y las excepciones quedan a la vista para irlas quitando. Está en su [guía de adopción](https://github.com/apache/nullaway/wiki/Adopting-NullAway).

</div>

## Un plan que se puede cumplir

1. **Formato**: un solo commit, con Spotless.
2. **Error Prone** con lo que trae: arregla los errores y deja los avisos.
3. **SpotBugs** con su línea base.
4. **NullAway** en un paquete.
5. Cada semana, una cosa menos: un aviso que sube a `ERROR`, un paquete más o una clase que sale de la línea base.

Desde el primer día, lo que se escribe nuevo cumple todo. Lo antiguo mejora cuando alguien pasa por ahí.

## Práctica

La aplicación de la clínica, tal como la dejó quien puso todas las herramientas de golpe. Conseguirás que el build pase sin tocar la clase antigua y sin tapar nada nuevo. Hace falta conexión a internet: el proyecto se descarga de GitHub.

- [ ] Descarga el [script que monta el proyecto](/practicas/linting-java/cap08.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/linting-java/cap08.sh
  mkdir cap08 && cd cap08 && bash ../cap08.sh
  ```

  Hacen falta Git, con tu nombre y tu correo configurados, y conexión a internet. En Windows, usa Git Bash. Deja el script fuera de `cap08`.

- [ ] Lanza `mvn clean verify`. Tiene que fallar con ocho avisos de SpotBugs.
- [ ] Crea `spotbugs-filtro.xml` para `CT_CONSTRUCTOR_THROW` en el dominio, con su motivo, y ponlo en el `pom.xml`. Lanza el build: quedan siete.
- [ ] Copia `target/spotbugsXml.xml` a `spotbugs-base.xml` y ponlo en `<excludeBugsFile>`. Lanza el build: ahora pasa.
- [ ] Arregla los dos avisos de `HashCodeInObjectsHash` y sube la regla a `ERROR`.
- [ ] Marca con `@NullMarked` el paquete `dev.javacadabra.clinica.aplicacion.servicio`. La dependencia de JSpecify no hace falta: ya viene con Spring Boot.
- [ ] Lanza `mvn clean verify`. Tiene que pasar, sin haber cambiado `ExportadorVisitas`.
- [ ] Comprueba que la línea base no tapa lo nuevo: añade en `ExportadorVisitas` otro método que abra un `FileWriter` y no lo cierre. Lanza `mvn spotless:apply`, para que no falle por el formato, y después `mvn clean verify`: tiene que salir `OS_OPEN_STREAM`. Deshazlo con `git restore src/main/java/dev/javacadabra/clinica/infraestructura`.
- [ ] Comprueba que `mvn clean verify` termina con `BUILD SUCCESS` y que `git status` no enseña cambios en `ExportadorVisitas`. Después, compara tu proyecto con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Copia y pega cada bloque en la terminal, en orden y dentro de `cap08`.

La regla que no interesa en el dominio, en `spotbugs-filtro.xml`:

```bash
cat > spotbugs-filtro.xml <<'FIN'
<?xml version="1.0" encoding="UTF-8"?>
<FindBugsFilter>
    <!-- El dominio comprueba sus datos en el constructor y lanza una excepción si faltan: es lo que queremos -->
    <Match>
        <Class name="~dev\.javacadabra\.clinica\.dominio\..*"/>
        <Bug pattern="CT_CONSTRUCTOR_THROW"/>
    </Match>
</FindBugsFilter>
FIN
```

El `pom.xml`, con el filtro:

```bash
cat > pom.xml <<'FIN'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>4.2.0</version>
        <relativePath/>
    </parent>

    <groupId>dev.javacadabra</groupId>
    <artifactId>clinica-veterinaria</artifactId>
    <version>1.0.0</version>
    <name>Clínica veterinaria</name>
    <description>Proyecto de prácticas de los tutoriales de Java</description>

    <properties>
        <java.version>25</java.version>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-webmvc</artifactId>
        </dependency>

        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-webmvc-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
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
            <plugin>
                <groupId>com.github.spotbugs</groupId>
                <artifactId>spotbugs-maven-plugin</artifactId>
                <version>4.10.5.0</version>
                <configuration>
                    <excludeFilterFile>spotbugs-filtro.xml</excludeFilterFile>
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

Lanza el build, que falla con los siete avisos de la clase antigua:

```bash
mvn clean verify || true
```

Guarda esos avisos como línea base:

```bash
cp target/spotbugsXml.xml spotbugs-base.xml
```

Arregla los dos avisos de `HashCodeInObjectsHash`:

```bash
sed -i 's/Objects.hash(id)/Objects.hashCode(id)/' src/main/java/dev/javacadabra/clinica/dominio/modelo/Mascota.java src/main/java/dev/javacadabra/clinica/dominio/modelo/Visita.java
```

El `pom.xml`, con la línea base y la regla en `ERROR`:

```bash
cat > pom.xml <<'FIN'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>4.2.0</version>
        <relativePath/>
    </parent>

    <groupId>dev.javacadabra</groupId>
    <artifactId>clinica-veterinaria</artifactId>
    <version>1.0.0</version>
    <name>Clínica veterinaria</name>
    <description>Proyecto de prácticas de los tutoriales de Java</description>

    <properties>
        <java.version>25</java.version>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-webmvc</artifactId>
        </dependency>

        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-webmvc-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
            </plugin>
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
                        <arg>-Xplugin:ErrorProne -Xep:NullAway:ERROR -XepOpt:NullAway:OnlyNullMarked=true -Xep:HashCodeInObjectsHash:ERROR</arg>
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
            <plugin>
                <groupId>com.github.spotbugs</groupId>
                <artifactId>spotbugs-maven-plugin</artifactId>
                <version>4.10.5.0</version>
                <configuration>
                    <excludeFilterFile>spotbugs-filtro.xml</excludeFilterFile>
                    <excludeBugsFile>spotbugs-base.xml</excludeBugsFile>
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

El primer paquete revisado por NullAway:

```bash
cat > src/main/java/dev/javacadabra/clinica/aplicacion/servicio/package-info.java <<'FIN'
@NullMarked
package dev.javacadabra.clinica.aplicacion.servicio;

import org.jspecify.annotations.NullMarked;
FIN
```

Comprueba que todo pasa:

```bash
mvn clean verify
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué tres respuestas puede tener un aviso?</summary>

Arreglarlo, silenciarlo con su motivo o apartarlo en una línea base si es de antes.

</details>

<details class="aviso pregunta">
<summary>¿En qué se diferencian un filtro y una línea base?</summary>

El filtro calla una regla en un sitio, también en el futuro. La línea base solo descuenta los fallos que ya había: uno nuevo, en otro método o de otro tipo, para el build.

</details>

<details class="aviso pregunta">
<summary>Alguien vuelve a crear la línea base cada vez que falla el build. ¿Qué problema hay?</summary>

Que guarda también los fallos nuevos. La línea base solo se rehace para quitar lo que ya se ha arreglado.

</details>

<details class="aviso pregunta">
<summary>¿Cómo se adopta Error Prone cuando hay cientos de avisos?</summary>

De uno en uno: se arregla un tipo de aviso en todo el proyecto y se sube a `ERROR`, para que no vuelva.

</details>

<details class="aviso pregunta">
<summary>¿Y NullAway?</summary>

Por paquetes. Se marca uno con `@NullMarked`, se arregla y se pasa al siguiente.

</details>

<details class="aviso pregunta">
<summary>Has puesto <code>@SuppressWarnings(&quot;checkstyle:magicnumber&quot;)</code> y Checkstyle sigue avisando. ¿Qué falta?</summary>

Los módulos `SuppressWarningsFilter` y `SuppressWarningsHolder` en `checkstyle.xml`.

</details>

## Para la chuleta

<img src="/img/cursos/linting-java/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@SuppressWarnings("X")` | Silencia un caso |
| `<excludeFilterFile>` | Reglas que no interesan |
| `<excludeBugsFile>` | Descuenta lo que había |
| `<excludeFromFailureFile>` | Excepciones de PMD |
| `SuppressionFilter` | Excepciones de Checkstyle |
| `-XepAllErrorsAsWarnings` | Avisa y no para |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [filtros de SpotBugs](https://spotbugs.readthedocs.io/en/latest/filter.html), [excepciones de PMD](https://maven.apache.org/plugins/maven-pmd-plugin/examples/violation-exclusions.html), [filtros de Checkstyle](https://checkstyle.org/filters/index.html), [adoptar NullAway](https://github.com/apache/nullaway/wiki/Adopting-NullAway) y [opciones de Error Prone](https://errorprone.info/docs/flags).
- Comprobado con el JDK 25, Maven 3.10.3, Spring Boot 4.2.0, spotbugs-maven-plugin 4.10.5.0, Error Prone 2.54.0, NullAway 0.14.4, PMD 7.31.0 y Checkstyle 14.6.0: los avisos, el filtro, la línea base con líneas movidas y con un fallo nuevo, y las excepciones de PMD y de Checkstyle. `@SuppressFBWarnings`, solo con la documentación.
- El proyecto es [clinica-veterinaria-tutoriales](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales), con licencia MIT.

</details>
