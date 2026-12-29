---
title: "Tests"
description: "Qué tests ejecuta Maven y cuáles no, cómo lanzar uno solo, cómo separar los de integración con Failsafe y cómo saltarlos sin engañarse."
sidebar: {"order": 7, "label": "07 · Tests", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué nombre tiene que llevar un test para que Maven lo ejecute.
- Lanzar una sola clase o un solo método.
- Separar los tests rápidos de los de integración.
- Saltar unos, otros o todos, y cuándo es mala idea.
- Detectar un verde que no ha comprobado nada.
- Medir qué parte del código prueban los tests.

</div>

En el capítulo 03 viste que `mvn package` pasa los tests. Lo hace el plugin **Surefire**, que viene puesto. Aquí se ve qué tests elige, porque no los elige todos.

## El nombre decide

Surefire busca las clases de `src/test/java` **por su nombre**:

| Nombre | ¿Lo ejecuta mvn test? |
|---|---|
| `ReservaTest` | ✅ |
| `ReservaTests` | ✅ |
| `TestReserva` | ✅ |
| `ReservaTestCase` | ✅ |
| `ReservaPrueba` | — |
| `ReservaIT` | — |

Lo normal es `*Test`. Los `*IT` son otra cosa, y se ven más abajo.

<div class="aviso ojo">
<p class="aviso-titulo">Un test mal nombrado no se ejecuta, y nadie avisa</p>

Un test con otro nombre **no da error**. Se compila, no se ejecuta, y Maven dice `BUILD SUCCESS`. El IDE sí lo ejecuta cuando lo lanzas a mano, y por eso cuesta verlo. Mira de vez en cuando el número de la última línea:

```text
[INFO] Tests run: 2, Failures: 0, Errors: 0, Skipped: 0
```

</div>

## Lanzar solo uno

Mientras arreglas algo, no hace falta pasarlos todos:

```bash
mvn test -Dtest=ReservaTest
mvn test -Dtest=ReservaTest#unaNoche
mvn test -Dtest='Reserva*'
```

La primera lanza una clase; la segunda, un método; la tercera, todas las que empiezan así. Las comillas evitan que la terminal interprete el asterisco.

Si la clase no existe, Maven se para: `No tests matching pattern "NoExiste" were executed!`. Pero si lo que está mal es el **método**, no avisa: sale `Tests run: 0` y `BUILD SUCCESS`.

## Leer un fallo

```text
[ERROR] Failures: 
[ERROR]   DescuentoTest.desdeSieteNoches:11 expected: <504> but was: <560>
[ERROR] Tests run: 3, Failures: 1, Errors: 0, Skipped: 0
```

Clase, método, línea, lo que se esperaba y lo que ha salido. *Failure* es una comprobación que no se cumple; *error*, una excepción que nadie esperaba. El detalle completo queda en `target/surefire-reports`.

## Tests de integración

Un **test unitario** prueba una clase sola y tarda milisegundos. Uno **de integración** prueba varias piezas juntas, y suele necesitar algo más: archivos, una base de datos, un servidor. Es lento, así que conviene pasarlo aparte.

De eso se encarga otro plugin, **Failsafe**. No viene puesto: hay que añadirlo.

```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-failsafe-plugin</artifactId>
    <version>3.7.0</version>
    <executions>
        <execution>
            <goals>
                <goal>integration-test</goal>
                <goal>verify</goal>
            </goals>
        </execution>
    </executions>
</plugin>
```

Busca las clases `*IT`, `IT*` e `*ITCase` (*integration test*). Se ejecutan después de crear el JAR:

<img src="/img/cursos/maven/07-tests/fases.svg" alt="Surefire pasa los *Test en la fase test. Failsafe pasa los *IT en integration-test y mira el resultado en verify" width="690" height="219" loading="lazy" />

*`mvn test` no llega a los de integración. `mvn verify`, sí.*

¿Por qué dos *goals*? El primero lanza los tests y **no para** aunque fallen: así da tiempo a apagar lo que se haya encendido para ellos. El segundo mira el resultado y, si algo falló, detiene Maven.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>verify</code>, los fallos no paran el build</p>

Si solo pones `integration-test`, los fallos salen en la pantalla y Maven termina bien:

```text
[ERROR] Tests run: 1, Failures: 1, Errors: 0, Skipped: 0
…
[INFO] BUILD SUCCESS
```

Por la misma razón, lánzalos con `mvn verify`, nunca con `mvn integration-test`.

</div>

Los informes de Failsafe están en `target/failsafe-reports`. Para elegir uno se usa `-Dit.test`: `mvn verify -Dit.test=FacturaIT`. Los unitarios se pasan igual.

## Saltar tests

| Orden | Unitarios | De integración |
|---|---|---|
| `mvn verify` | ✅ | ✅ |
| `mvn verify -DskipITs` | ✅ | — |
| `mvn verify -DskipTests` | — | ✅ |
| `mvn verify -Dmaven.test.skip=true` | — | — |

La última ni siquiera los compila.

<div class="aviso info">
<p class="aviso-titulo">Si has leído otra cosa</p>

Hasta Failsafe 3.5, `-DskipTests` saltaba también los de integración. Desde la 3.6 ya no. En internet verás las dos versiones.

</div>

Saltarlos vale para una prueba rápida en tu ordenador. No lo dejes escrito en el `pom.xml`: se queda ahí, y nadie se acuerda.

## La versión de Surefire

Maven 3.10.3 usa Surefire 3.6.1 si no dices otra. Para que todo el equipo use la misma, y vaya a la par de Failsafe, fíjala en `<build><plugins>`:

```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-surefire-plugin</artifactId>
    <version>3.7.0</version>
</plugin>
```

No necesita `<executions>`: Maven ya lo tiene enganchado a la fase `test`.

## Qué parte del código prueban

Que los tests pasen no dice cuánto código han probado. Eso es la **cobertura**, y la mide otro plugin, **JaCoCo**:

```xml
<plugin>
    <groupId>org.jacoco</groupId>
    <artifactId>jacoco-maven-plugin</artifactId>
    <version>0.8.16</version>
    <executions>
        <execution>
            <id>medir</id>
            <goals>
                <goal>prepare-agent</goal>
                <goal>report</goal>
                <goal>check</goal>
            </goals>
        </execution>
    </executions>
    <configuration>
        <rules>
            <rule>
                <limits>
                    <limit>
                        <counter>BRANCH</counter>
                        <minimum>0.80</minimum>
                    </limit>
                </limits>
            </rule>
        </rules>
    </configuration>
</plugin>
```

| *Goal* | Qué hace |
|---|---|
| `prepare-agent` | Apunta qué líneas se ejecutan durante los tests |
| `report` | Escribe el informe |
| `check` | Para Maven si la cobertura no llega al mínimo |

No llevan `<phase>`: los tres traen la suya. El informe sale con `mvn verify`. Ábrelo en el navegador: `target/site/jacoco/index.html`. Al entrar en una clase, cada línea tiene su color: verde, probada; rojo, sin probar; amarillo, a medias.

Esta es la línea del descuento, con tests de una y de tres noches, pero ninguno de siete. Sale en amarillo:

```text
return noches > 7 ? total * 90 / 100 : total;     1 of 2 branches missed.
```

La línea se ha ejecutado, pero solo por uno de sus dos caminos: nadie ha probado el descuento. Por eso se mide `BRANCH` (los caminos de cada `if`, `switch` o `?:`) y no solo las líneas. Con un mínimo del 80 %, `check` detiene Maven:

```text
[WARNING] Rule violated for bundle reservas: branches covered ratio is 0.50, but expected minimum is 0.80
[ERROR] … Coverage checks have not been met.
```

<div class="aviso ojo">
<p class="aviso-titulo">Cobertura no es lo mismo que comprobado</p>

La cobertura dice qué código se ha **ejecutado**, no si el resultado se ha comprobado. Un test sin ningún `assert` también suma. Sirve para encontrar lo que falta por probar; llegar al 100 % no es el objetivo.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Si sale <code>Skipping JaCoCo execution due to missing execution data file</code></p>

JaCoCo no ha medido nada, y Maven termina bien. Suele pasar cuando Surefire tiene su propio `<argLine>`, que borra el de JaCoCo. Se arregla conservándolo: `<argLine>@{argLine} -Xmx512m</argLine>`.

</div>

## Práctica

Las reservas de un hotel. `mvn verify` termina en verde, y hay dos fallos: uno en el precio y otro en la factura.

- [ ] Descarga el [script que monta el proyecto](/practicas/maven/cap07.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/maven/cap07.sh
  mkdir cap07 && cd cap07 && bash ../cap07.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap07`.

- [ ] Lanza `mvn verify` y cuenta los tests: hay tres clases en `src/test/java`, y Surefire solo ejecuta una.
- [ ] `DescuentoPrueba` no se ejecuta por su nombre. Llámala `DescuentoTest`: cambia el del archivo y el de la clase.
- [ ] Lanza solo esa clase con `-Dtest`. Falla: lee en `Reserva.java` lo que dice el comentario y corrige el código, no el test.
- [ ] Mira la salida de `FacturaIT`: falla, y aun así Maven termina bien. Añade a Failsafe el *goal* que falta.
- [ ] Lanza `mvn verify`. Ahora sí se para. Corrige `Factura.java` para que el total lleve el símbolo del euro.
- [ ] Con todo en verde, escribe en `respuestas.txt` la orden que lanza solo `DescuentoTest` y la que hace `mvn verify` sin los tests de integración, pero con los demás:

  ```text
  uno: mvn …
  rapido: mvn …
  ```

- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

El `pom.xml` con los dos *goals*, el test con su nombre nuevo, las dos clases corregidas y las respuestas:

```bash
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>reservas</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>6.1.3</version>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-failsafe-plugin</artifactId>
                <version>3.7.0</version>
                <executions>
                    <execution>
                        <goals>
                            <goal>integration-test</goal>
                            <goal>verify</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
        </plugins>
    </build>
</project>
FIN
rm src/test/java/dev/ejemplo/DescuentoPrueba.java
cat > src/test/java/dev/ejemplo/DescuentoTest.java <<'FIN'
package dev.ejemplo;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class DescuentoTest {

    @Test
    void desdeSieteNoches() {
        assertEquals(504, new Reserva(2, 7).precio());
    }
}
FIN
cat > src/main/java/dev/ejemplo/Reserva.java <<'FIN'
package dev.ejemplo;

public record Reserva(int personas, int noches) {

    /** Precio en euros: 40 por persona y noche, con un 10 % menos desde siete noches. */
    int precio() {
        int total = personas * noches * 40;
        return noches >= 7 ? total * 90 / 100 : total;
    }
}
FIN
cat > src/main/java/dev/ejemplo/Factura.java <<'FIN'
package dev.ejemplo;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class Factura {

    static void guardar(Reserva reserva, Path archivo) throws IOException {
        Files.writeString(archivo, "Total: " + reserva.precio() + " €");
    }
}
FIN
mvn clean verify
cat > respuestas.txt <<'FIN'
uno: mvn test -Dtest=DescuentoTest
rapido: mvn verify -DskipITs
FIN
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>Escribes <code>PagoComprobacion</code> con tres tests y <code>mvn test</code> sale en verde. ¿Está todo bien?</summary>

No: Surefire no la ejecuta, porque el nombre no sigue el patrón. Tiene que ser `PagoComprobacionTest` o parecido.

</details>

<details class="aviso pregunta">
<summary>¿En qué fase se ejecutan los <code>*IT</code>?</summary>

En `integration-test`, después de crear el JAR. El resultado se mira en `verify`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué se usa <code>mvn verify</code> y no <code>mvn integration-test</code>?</summary>

Porque el fallo se comprueba en `verify`. Con `mvn integration-test`, Maven termina bien aunque fallen.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace <code>-DskipTests</code> con los de integración?</summary>

Con Failsafe 3.6 o posterior, nada: se ejecutan. Para saltarlos, `-DskipITs`.

</details>

<details class="aviso pregunta">
<summary><code>mvn test -Dtest=ReservaTest#precio</code> dice <code>Tests run: 0</code> y termina bien. ¿Qué ha pasado?</summary>

Que ese método no existe en la clase. Maven no lo considera un error.

</details>

<details class="aviso pregunta">
<summary>JaCoCo marca una línea en amarillo. ¿Qué significa?</summary>

Que se ha ejecutado, pero no por todos sus caminos: por ejemplo, falta un test en el que la condición se cumpla.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `*Test` | Los ejecuta mvn test |
| `*IT` | De integración, con Failsafe |
| `-Dtest=Clase#metodo` | Solo ese test |
| `-Dit.test=ClaseIT` | De integración, solo ese |
| `mvn verify` | Pasa todos los tests |
| `-DskipITs` | Sin los de integración |
| `-DskipTests` | Sin los unitarios |
| `jacoco-maven-plugin` | Mide la cobertura |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Surefire, en inglés: [lanzar un solo test](https://maven.apache.org/surefire/maven-surefire-plugin/examples/single-test.html), [qué clases ejecuta](https://maven.apache.org/surefire/maven-surefire-plugin/examples/inclusion-exclusion.html) y [saltar tests](https://maven.apache.org/surefire/maven-surefire-plugin/examples/skipping-tests.html).
- Documentación de Failsafe, en inglés: [qué hace](https://maven.apache.org/surefire/maven-failsafe-plugin/index.html), [cómo se usa](https://maven.apache.org/surefire/maven-failsafe-plugin/usage.html) y [saltar tests](https://maven.apache.org/surefire/maven-failsafe-plugin/examples/skipping-tests.html).
- [JaCoCo con Maven](https://www.jacoco.org/jacoco/trunk/doc/maven.html), en inglés.
- Comprobado con Maven 3.10.3 y el JDK 25: las órdenes, sus salidas y los mensajes de error.

</details>
