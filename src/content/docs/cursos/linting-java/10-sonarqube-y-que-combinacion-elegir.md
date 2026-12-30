---
title: "SonarQube, y qué combinación elegir"
description: "Un panel con la historia del código y un umbral que lo nuevo tiene que cumplir. Y para terminar, qué herramientas poner en un proyecto nuevo y en uno heredado."
sidebar: {"order": 10, "label": "10 · SonarQube, y qué combinación elegir", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Levantar SonarQube en tu ordenador y analizar un proyecto.
- Qué es el umbral de calidad, y por qué el primer análisis pasa siempre.
- Qué te da SonarQube que no te da el build, y qué no ve.
- Qué herramientas poner en un proyecto nuevo y en uno heredado.
- Montar esa combinación desde cero.

</div>

## Cuatro fallos, ninguna herramienta

El último ejemplo es **el cierre de caja de la clínica**: al final del día se leen los cobros, se cuentan los que se han pagado en efectivo, se guardan en un archivo y se suma el total. Es también el proyecto de la práctica, y tiene cuatro clases:

| Clase | Qué hace |
|---|---|
| `Cobro` | Un cobro: servicio y forma de pago |
| `Tarifas` | El precio de cada servicio |
| `Caja` | Guarda los cobros y suma el total |
| `Cierre` | El `main`: tres cobros, dos de ellos en efectivo |

```text
En efectivo: 0
Guardados: 0
Exception in thread "main" java.lang.NullPointerException: Cannot invoke "java.lang.Integer.intValue()" because the return value of "dev.ejemplo.clinica.Tarifas.precio(String)" is null
```

A estas alturas del curso puedes imaginar qué pasa: un `==` entre textos, un archivo sin cerrar y un servicio, la peluquería, que no tiene precio. El cuarto es el formato de `Tarifas`, que no ha colocado nadie.

Esta vez el proyecto no tiene ninguna herramienta. Antes de ponerlas, veamos qué dice la más famosa.

## Un servidor, no un plugin

Las herramientas anteriores contestan a una pregunta: ¿pasa o no pasa? **SonarQube** es un servidor con una página web. Guarda cada análisis y enseña cómo va cambiando el código: cuántos fallos hay, cuántas líneas están repetidas, qué parte se prueba con tests.

La edición gratuita se llama **Community Build**. Se prueba con Docker:

```bash
docker run -d --name sonarqube -e SONAR_ES_BOOTSTRAP_CHECKS_DISABLE=true -p 127.0.0.1:9000:9000 sonarqube:26.12.0.136340-community
```

La imagen ocupa más de 1 GB y el servidor tarda un par de minutos en arrancar. Después:

1. Abre [localhost:9000](http://localhost:9000) y entra con usuario `admin` y contraseña `admin`. Te pedirá que la cambies.
2. Ve a **A** (tu avatar, arriba a la derecha) > **My account** > **Security**, o directamente a [localhost:9000/account/security](http://localhost:9000/account/security).
3. En **Generate Tokens**, escribe un nombre, elige **User Token** en **Type** y pulsa **Generate**. Copia el *token*: no se vuelve a enseñar.

Un **token** es una contraseña para programas. Se guarda en una variable de la terminal, no en el `pom.xml`:

```bash
export SONAR_TOKEN=pega-aquí-el-tuyo
```

<div class="aviso ojo">
<p class="aviso-titulo">Esto es para probar, no para tu equipo</p>

Así, SonarQube usa una base de datos de prueba, y la propia página lo avisa. En un equipo hace falta una de verdad, como PostgreSQL. Con `127.0.0.1` solo se puede entrar desde tu ordenador.

</div>

## El primer análisis pasa siempre

No hay que tocar el `pom.xml`. El plugin se llama por su nombre completo:

```bash
mvn verify org.sonarsource.scanner.maven:sonar-maven-plugin:5.9.0.7382:sonar -Dsonar.host.url=http://localhost:9000 -Dsonar.qualitygate.wait=true
```

```text
[INFO] QUALITY GATE STATUS: PASSED - View details on http://localhost:9000/dashboard?id=dev.ejemplo%3Aclinica
[INFO] BUILD SUCCESS
```

`PASSED`. Sin embargo, si abres el enlace y vas a la pestaña **Overall Code**, hay un fallo: el `==` de `Cobro`.

SonarQube compara el código con un **umbral de calidad** (*quality gate*), una lista de condiciones. El que trae, *Sonar way*, tiene cuatro, y las cuatro hablan solo del **código nuevo**:

| Condición, en el código nuevo | Valor |
|---|---|
| Fallos | Ninguno |
| Cubierto por tests | 80 % o más |
| Líneas repetidas | 3 % o menos |
| Puntos de seguridad revisados | Todos |

<img src="/img/cursos/linting-java/10-sonarqube-y-que-combinacion-elegir/umbral.svg" alt="Maven analiza, SonarQube guarda y el umbral mira solo lo nuevo" width="690" height="128" loading="lazy" />

*Es la misma idea que la línea base del capítulo 08, ya montada.*

<div class="aviso ojo">
<p class="aviso-titulo">Sin JaCoCo, SonarQube no sabe qué cubren tus tests</p>

No mide la cobertura: lee el informe de otra herramienta, normalmente JaCoCo. La condición del 80 % se aplica a partir de 20 líneas nuevas que probar, así que en la práctica no la notarás. En un proyecto de verdad, añade antes `jacoco-maven-plugin`.

</div>

En el primer análisis no hay nada con que comparar, así que no hay código nuevo y todo pasa. A partir de ahí, cuenta lo que añadas. Si escribes una clase con otro `==` y analizas otra vez:

```text
[ERROR] QUALITY GATE STATUS: FAILED - View details on http://localhost:9000/dashboard?id=dev.ejemplo%3Aclinica
[ERROR] BUILD FAILURE
```

<div class="aviso ojo">
<p class="aviso-titulo"><code>PASSED</code> no significa «sin fallos»</p>

Significa «lo nuevo cumple». Lo que ya había está en **Overall Code**, y nadie lo mira si no entra ahí.

</div>

<div class="aviso info">
<p class="aviso-titulo">Para qué sirve <code>-Dsonar.qualitygate.wait=true</code></p>

Sin esa opción, Maven envía el análisis y termina bien sin esperar el resultado. Con ella, espera y falla si el umbral no se cumple. En el servidor de integración la necesitas.

</div>

## Lo que no ha visto

El cierre de caja tiene cuatro fallos y SonarQube ha encontrado uno. No ha dicho nada del archivo sin cerrar, del precio que falta ni del formato.

En parte es por el **perfil**, la lista de reglas que usa. Hay tres para cada lenguaje, y el que viene puesto es el más corto:

| Perfil | Reglas de Java |
|---|---|
| *Sonar way core* (el de serie) | 263 |
| *Sonar way extended* | 326 |
| *Sonar way comprehensive* | 608 |

Se cambia en la página del proyecto, en el menú de la izquierda: **Quality profiles**. Con el más completo, en esta prueba salen cuatro avisos más, casi todos por usar `System.out`, pero ninguno de los tres fallos que faltan.

Tampoco busca inyecciones de SQL: la página del proyecto avisa de que la edición gratuita no lo hace. Y solo analiza una rama. Para revisar cada *pull request* en SonarQube hace falta una edición de pago.

No es que sea peor. Es que hace **otro trabajo**: dar una visión de conjunto, con historia, de muchos proyectos y varios lenguajes. No sustituye a lo que has puesto en el build.

## Qué combinación elegir

Estas son las herramientas del curso, con lo que aporta cada una que no dan las demás:

| Herramienta | Lo que solo hace ella |
|---|---|
| `javac -Xlint` | Avisos del lenguaje, sin instalar nada |
| Spotless | Coloca el código, no solo avisa |
| Checkstyle | Las normas de tu equipo |
| PMD y CPD | Código copiado y reglas propias fáciles |
| Error Prone | Errores al compilar, con la solución |
| NullAway | Los nulos |
| SpotBugs | Sigue cada valor en el bytecode, y seguridad |
| SonarQube | Historia y visión de conjunto |

No las pongas todas. Se repiten entre ellas, cada una necesita mantenimiento y, con demasiados avisos, nadie lee ninguno. Mi recomendación:

| Herramienta | Proyecto nuevo | Proyecto heredado |
|---|---|---|
| Spotless | ✅ | ✅ en un solo commit |
| Error Prone | ✅ | ✅ regla a regla |
| NullAway | ✅ | ✅ paquete a paquete |
| SpotBugs | ✅ | ✅ con línea base |
| Checkstyle | Si hay normas propias | Si ya lo usáis |
| PMD y CPD | Opcional | CPD, para ver qué está copiado |
| SonarQube | Si sois varios equipos | ✅ si ya lo tenéis |

Las cuatro primeras son la base: cada una mira algo distinto y casi no se pisan. Spotless quita de en medio las discusiones, Error Prone y NullAway avisan al compilar, y SpotBugs vigila lo que ellas no ven.

- **¿Solo puedes poner una?** Error Prone. Casi no se equivoca y encuentra errores de verdad.
- **¿Usas mucho Lombok?** NullAway te dará menos, como viste en el capítulo 06.
- **¿Y ArchUnit?** Comprueba la arquitectura, que ninguna de estas mira. Tiene su propio curso.

<div class="aviso consejo">
<p class="aviso-titulo">La señal de que vas bien</p>

No es tener cero avisos, sino que, cuando sale uno, alguien lo lee.

</div>

## Práctica

El cierre de caja, sin ninguna herramienta. Primero lo verás en SonarQube y después montarás la combinación recomendada desde cero. Para la primera parte hace falta Docker.

- [ ] Descarga el [script que monta el proyecto](/practicas/linting-java/cap10.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/linting-java/cap10.sh
  mkdir cap10 && cd cap10 && bash ../cap10.sh
  ```

  Hacen falta Docker y Git, con tu nombre y tu correo configurados. En Windows, usa Git Bash. Deja el script fuera de `cap10`.

### Con SonarQube

- [ ] Levanta el servidor, cambia la contraseña, crea un *token* y guárdalo en `SONAR_TOKEN`.
- [ ] Analiza el proyecto. Es la orden de antes, en una línea:

  ```bash
  mvn verify org.sonarsource.scanner.maven:sonar-maven-plugin:5.9.0.7382:sonar -Dsonar.host.url=http://localhost:9000 -Dsonar.qualitygate.wait=true
  ```

- [ ] Mira `QUALITY GATE STATUS`. Abre el enlace y busca el fallo en **Overall Code**.
- [ ] Añade una clase con un fallo, en `src/main/java/dev/ejemplo/clinica/Clientes.java`:

  ```java
  package dev.ejemplo.clinica;

  public class Clientes {

      public boolean mismo(String uno, String otro) {
          return uno == otro;
      }
  }
  ```

- [ ] Analiza otra vez y mira el resultado. Después, borra `Clientes.java`.
- [ ] Apunta los dos resultados y compáralos con los de la solución.

- [ ] Cuando termines, borra el servidor con todo lo que ha guardado:

  ```bash
  docker rm -f sonarqube
  ```

### La combinación, desde cero

- [ ] Pon Spotless en el `pom.xml` y lanza `mvn spotless:apply`.
- [ ] Pon Error Prone, con `.mvn/jvm.config` y `ReferenceEquality` en `ERROR`. Arregla lo que encuentre.
- [ ] Pon NullAway y JSpecify, y marca el paquete. Si un servicio no tiene precio, el programa escribe `Sin precio: peluquería` y sigue sumando.
- [ ] Pon SpotBugs con Find Security Bugs. Arregla lo que encuentre.
- [ ] Lanza `mvn clean verify` y ejecuta el programa:

  ```bash
  java -cp target/classes dev.ejemplo.clinica.Cierre
  ```

  ```text
  En efectivo: 2
  Guardados: 3
  Sin precio: peluquería
  Total: 55 €
  ```

- [ ] Comprueba que Maven termina con `BUILD SUCCESS` y que el programa escribe lo que se pide. Después, compara tu proyecto con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Copia y pega cada bloque en la terminal, en orden y dentro de `cap10`.

Lo que has visto en SonarQube: el primer análisis da `PASSED` y el segundo, `FAILED`.

La carpeta `.mvn`:

```bash
mkdir -p .mvn
```

Los permisos de Error Prone:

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

El `pom.xml`, con las cuatro herramientas:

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
                        <arg>-Xplugin:ErrorProne -Xep:NullAway:ERROR -XepOpt:NullAway:OnlyNullMarked=true -Xep:ReferenceEquality:ERROR</arg>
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

El paquete, marcado:

```bash
cat > src/main/java/dev/ejemplo/clinica/package-info.java <<'FIN'
@NullMarked
package dev.ejemplo.clinica;

import org.jspecify.annotations.NullMarked;
FIN
```

`Cobro`, que compara con `equals`:

```bash
cat > src/main/java/dev/ejemplo/clinica/Cobro.java <<'FIN'
package dev.ejemplo.clinica;

public record Cobro(String servicio, String metodo) {

    /** Lee una línea de la caja, como «consulta;efectivo». */
    public static Cobro leer(String linea) {
        String[] datos = linea.split(";", -1);
        return new Cobro(datos[0], datos[1]);
    }

    public boolean enEfectivo() {
        return metodo.equals("efectivo");
    }
}
FIN
```

`Tarifas`, que avisa de que puede no haber precio:

```bash
cat > src/main/java/dev/ejemplo/clinica/Tarifas.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.Map;
import org.jspecify.annotations.Nullable;

public class Tarifas {

    private static final Map<String, Integer> PRECIOS = Map.of("consulta", 35, "vacuna", 20);

    public @Nullable Integer precio(String servicio) {
        return PRECIOS.get(servicio);
    }
}
FIN
```

`Caja`, que cierra el archivo y cuenta con que falte un precio:

```bash
cat > src/main/java/dev/ejemplo/clinica/Caja.java <<'FIN'
package dev.ejemplo.clinica;

import java.io.BufferedWriter;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

public class Caja {

    private final Tarifas tarifas = new Tarifas();

    public int total(List<Cobro> cobros) {
        int total = 0;
        for (Cobro cobro : cobros) {
            Integer precio = tarifas.precio(cobro.servicio());
            if (precio == null) {
                System.out.println("Sin precio: " + cobro.servicio());
            } else {
                total += precio;
            }
        }
        return total;
    }

    public void guardar(Path archivo, List<Cobro> cobros) throws IOException {
        try (BufferedWriter salida = Files.newBufferedWriter(archivo)) {
            for (Cobro cobro : cobros) {
                salida.write(cobro.servicio() + ";" + cobro.metodo());
                salida.newLine();
            }
        }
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
java -cp target/classes dev.ejemplo.clinica.Cierre
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué es un umbral de calidad?</summary>

Una lista de condiciones que tiene que cumplir el código. Si no las cumple, el análisis sale como `FAILED`.

</details>

<details class="aviso pregunta">
<summary>El primer análisis sale <code>PASSED</code>. ¿Está limpio el código?</summary>

No tiene por qué. El umbral de serie mira solo el código nuevo, y en el primer análisis no hay. Lo que ya había está en **Overall Code**.

</details>

<details class="aviso pregunta">
<summary>El umbral falla en la web, pero el build de tu servidor sale verde. ¿Qué falta?</summary>

`-Dsonar.qualitygate.wait=true`. Sin esa opción, Maven no espera el resultado.

</details>

<details class="aviso pregunta">
<summary>Ya tenéis SonarQube. ¿Sobran Error Prone y SpotBugs?</summary>

No. En esta práctica, SonarQube encontró uno de los cuatro fallos. Hace otro trabajo: visión de conjunto e historia.

</details>

<details class="aviso pregunta">
<summary>¿Qué cuatro herramientas pondrías en un proyecto nuevo?</summary>

Spotless, Error Prone, NullAway y SpotBugs con Find Security Bugs.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no ponerlas todas?</summary>

Porque se repiten, cada una hay que mantenerla y, con demasiados avisos, nadie los lee.

</details>

## Para la chuleta

<img src="/img/cursos/linting-java/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `mvn verify …:sonar` | Analiza y envía |
| `SONAR_TOKEN` | Con qué se identifica |
| `-Dsonar.host.url` | Dónde está el servidor |
| `sonar.qualitygate.wait` | Espera y falla |
| `Overall Code` | Todo, no solo lo nuevo |
| `Sonar way core` | Las reglas de serie |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [probar SonarQube](https://docs.sonarsource.com/sonarqube-community-build/try-out-sonarqube), [análisis con Maven](https://docs.sonarsource.com/sonarqube-community-build/analyzing-source-code/scanners/sonarscanner-for-maven), [umbrales](https://docs.sonarsource.com/sonarqube-community-build/quality-standards-administration/managing-quality-gates/introduction-to-quality-gates), [código nuevo](https://docs.sonarsource.com/sonarqube-community-build/user-guide/about-new-code) y [perfiles](https://docs.sonarsource.com/sonarqube-community-build/quality-standards-administration/managing-quality-profiles/built-in-quality-profiles).
- Comprobado con el JDK 25, Maven 3.10.3, SonarQube Community Build 26.12.0.136340 en Docker y sonar-maven-plugin 5.9.0.7382: los dos análisis, los perfiles con su número de reglas, las condiciones del umbral y los nombres de los menús. La combinación recomendada es una opinión, a partir de lo probado en el curso.

</details>
