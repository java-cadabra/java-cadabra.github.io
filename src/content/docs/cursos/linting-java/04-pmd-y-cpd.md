---
title: "PMD y CPD"
description: "Encontrar malas prácticas y código copiado: PMD con tus propias reglas, una regla escrita por ti con XPath y CPD ajustado para que vea las copias que cambian un número."
sidebar: {"order": 4, "label": "04 · PMD y CPD", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Encontrar malas prácticas con PMD y elegir qué reglas usas.
- Escribir una regla tuya en una línea de XPath.
- Encontrar código copiado con CPD, también si la copia cambia un número.
- Silenciar un aviso dejando escrito el motivo.

</div>

## Una factura que cobra de menos

El ejemplo de este capítulo son **las facturas de la clínica**. Es también el proyecto de la práctica, y tiene cuatro clases:

| Clase | Qué hace |
|---|---|
| `Tarifas` | El método `leer` convierte un precio escrito, como «12,50», en un número |
| `FacturaConsulta` | El método `texto` suma los precios y añade el descuento y el IVA |
| `FacturaCirugia` | Lo mismo, con otro IVA |
| `Facturacion` | El `main`: una factura de consulta para Marta y una de cirugía para Luis |

Marta paga dos cosas, una de 35 € y otra de 12,50 €. Al ejecutar el programa:

```text
Cliente: Marta | base 35.00 | descuento 0.00 | IVA 7.35 | total 42.35
Cliente: Luis | base 220.00 | descuento 11.00 | IVA 20.90 | total 229.90
```

La base debería ser 47,50 €, y es 35. El motivo está en `Tarifas`:

```java showLineNumbers
package dev.ejemplo.clinica;

public class Tarifas {

    /** Lee un precio escrito a mano, como «35» o «12,50». */
    public static double leer(String texto) {
        double precio = 0;
        try {
            precio = Double.parseDouble(texto);
        } catch (NumberFormatException e) {
        }
        return precio;
    }
}
```

`Double.parseDouble` espera un punto, no una coma. Con «12,50» lanza una excepción, el `catch` vacío se la calla y el precio se queda en 0. Nadie se entera.

El código está bien colocado y cumple las normas de nombres. `javac -Xlint:all` tampoco avisa. Hace falta una herramienta que busque **malas prácticas**.

## Dos herramientas en una

**PMD** analiza el código y busca costumbres que suelen acabar en un error: un `catch` vacío, un método privado que nadie llama, una variable sin usar. Trae cientos de reglas, repartidas en ocho categorías.

**CPD** (*Copy/Paste Detector*) viene con PMD y hace otra cosa: busca código copiado.

<img src="/img/cursos/linting-java/04-pmd-y-cpd/pmd-y-cpd.svg" alt="PMD mira cada clase por separado y CPD compara unas con otras" width="690" height="321" loading="lazy" />

*PMD mira cada clase; CPD las compara entre ellas.*

| Pregunta | Checkstyle | PMD | CPD |
|---|---|---|---|
| ¿Sigue nuestras convenciones? | ✅ | — | — |
| ¿Hay malas prácticas? | — | ✅ | — |
| ¿Hay código copiado? | — | — | ✅ |

Checkstyle y PMD comparten algunas reglas, como la de las llaves. Pon cada una en un solo sitio, o tendrás dos avisos por lo mismo.

## Ponerlo en Maven

Este `<plugin>` va dentro de `<build><plugins>`, detrás del de Spotless:

```xml
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-pmd-plugin</artifactId>
                <version>3.28.0</version>
                <dependencies>
                    <dependency>
                        <groupId>net.sourceforge.pmd</groupId>
                        <artifactId>pmd-core</artifactId>
                        <version>7.31.0</version>
                    </dependency>
                    <dependency>
                        <groupId>net.sourceforge.pmd</groupId>
                        <artifactId>pmd-java</artifactId>
                        <version>7.31.0</version>
                    </dependency>
                </dependencies>
                <configuration>
                    <rulesets>
                        <ruleset>pmd.xml</ruleset>
                    </rulesets>
                    <printFailingErrors>true</printFailingErrors>
                    <targetJdk>25</targetJdk>
                    <ignoreLiterals>true</ignoreLiterals>
                </configuration>
                <executions>
                    <execution>
                        <goals>
                            <goal>check</goal>
                            <goal>cpd-check</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
```

| Parte | Para qué |
|---|---|
| `<dependencies>` | Usar el PMD actual: el plugin 3.28.0 trae el 7.17.0 |
| `<rulesets>` | Tu lista de reglas |
| `<printFailingErrors>` | Ver cada fallo en la pantalla |
| `<targetJdk>` | La versión de Java de tu código |
| `<ignoreLiterals>` | Es de CPD; se explica más abajo |
| `check` y `cpd-check` | PMD y CPD: cada uno es un *goal* |

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>printFailingErrors</code> no sabes qué falla</p>

De serie, el build se para y solo dice `PMD 7.31.0 has found 2 violations`. El detalle queda en `target/pmd.xml`.

</div>

Los dos se ejecutan en la fase `verify`. Primero va PMD y, si falla, CPD no llega a ejecutarse: al arreglar los avisos del primero pueden aparecer los del segundo.

## Elegir las reglas

Si no pones `<rulesets>`, el plugin usa una lista corta que trae. Con la tuya sabes qué se revisa. Va en `pmd.xml`, junto al `pom.xml`:

```xml
<?xml version="1.0"?>
<ruleset name="Clínica"
         xmlns="http://pmd.sourceforge.net/ruleset/2.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://pmd.sourceforge.net/ruleset/2.0.0 https://pmd.github.io/schema/ruleset_2_0_0.xsd">

    <description>Las reglas de la clínica</description>

    <rule ref="category/java/errorprone.xml/EmptyCatchBlock"/>
    <rule ref="category/java/bestpractices.xml/UnusedPrivateMethod"/>

</ruleset>
```

Cada regla se escribe con su categoría y su nombre. En la [lista de reglas de Java](https://docs.pmd-code.org/latest/pmd_rules_java.html) están todas, con ejemplos. Al ejecutar:

```bash
mvn clean verify
```

```text
[WARNING] PMD Failure: dev.ejemplo.clinica.FacturaCirugia:24 Rule:UnusedPrivateMethod Priority:3 Avoid unused private methods such as 'redondear(double)'..
[WARNING] PMD Failure: dev.ejemplo.clinica.Tarifas:10 Rule:EmptyCatchBlock Priority:3 Avoid empty catch blocks.
[ERROR] BUILD FAILURE
```

Ahí están el `catch` vacío y, de paso, un método que no usa nadie. Las líneas dicen `WARNING`, pero el build se para.

<div class="aviso consejo">
<p class="aviso-titulo">Empieza con pocas</p>

También puedes incluir una categoría entera, pero saldrán avisos que no te interesan. Es mejor añadir reglas de una en una, cuando sepas por qué quieres cada una.

</div>

## Una regla tuya

`EmptyCatchBlock` tiene una excepción: si la variable se llama `ignored`, entiende que es a propósito y no avisa. Es fácil abusar de ella:

```java
} catch (NumberFormatException ignored) {
}
```

El aviso desaparece y Marta sigue pagando de menos. Si en tu equipo eso no vale, puedes escribir una regla que lo prohíba. Va en `pmd.xml`, detrás de las otras dos y antes de `</ruleset>`:

```xml
<!-- PMD perdona un catch vacío si la excepción se llama «ignored». Aquí, no -->
<rule name="NadaDeIgnored" language="java"
      class="net.sourceforge.pmd.lang.rule.xpath.XPathRule"
      message="No ignores la excepción: trátala o deja que suba">
    <description>Prohíbe llamar «ignored» a la excepción de un catch</description>
    <priority>3</priority>
    <properties>
        <property name="xpath">
            <value>//CatchParameter/VariableId[@Name = 'ignored']</value>
        </property>
    </properties>
</rule>
```

PMD convierte el código en un **árbol**: la clase contiene métodos; el método, un `try`; el `try`, un `catch`. **XPath** es un lenguaje para buscar en árboles. La expresión se lee así:

| Trozo | Qué busca |
|---|---|
| `//CatchParameter` | La excepción de cualquier `catch` |
| `/VariableId` | Dentro, su nombre |
| `[@Name = 'ignored']` | Solo si es `ignored` |

Y avisa con tu mensaje:

```text
[WARNING] PMD Failure: dev.ejemplo.clinica.Tarifas:10 Rule:NadaDeIgnored Priority:3 No ignores la excepción: trátala o deja que suba.
```

<div class="aviso info">
<p class="aviso-titulo">Cómo saber los nombres del árbol</p>

PMD tiene un programa, el [Rule Designer](https://docs.pmd-code.org/latest/pmd_userdocs_extending_designer_reference.html), que enseña el árbol de tu código y prueba la expresión sobre él.

</div>

## El código copiado

`FacturaCirugia` se hizo copiando `FacturaConsulta`. El método `texto` es igual, salvo una línea:

| Clase | Línea 14 |
|---|---|
| `FacturaConsulta` | `double iva = (base - descuento) * 0.21;` |
| `FacturaCirugia` | `double iva = (base - descuento) * 0.10;` |

El día que cambie el descuento habrá que acordarse de tocar las dos. CPD existe para encontrar esto y, sin embargo, con sus valores de serie dice que todo está bien.

CPD parte el código en **tokens**: cada palabra, símbolo o número es uno. Solo avisa si encuentra **100 seguidos iguales**. Aquí el `0.21` rompe la copia en dos trozos, y ninguno llega a 100.

Con `<ignoreLiterals>true</ignoreLiterals>`, los números y los textos cuentan todos como iguales, y la copia aparece entera:

```text
[WARNING] CPD Failure: Found 17 lines of duplicated code at locations:
[WARNING]     src/main/java/dev/ejemplo/clinica/FacturaCirugia.java line 6
[WARNING]     src/main/java/dev/ejemplo/clinica/FacturaConsulta.java line 6
```

| Opción | Qué copias encuentra |
|---|---|
| De serie | Iguales, de 100 tokens o más |
| `<ignoreLiterals>` | También si cambian números o textos |
| `<ignoreIdentifiers>` | También si cambian los nombres |
| `<minimumTokens>` | Más cortas, si bajas el número |

Cuanto más abres, más coincidencias falsas salen. Empieza con `ignoreLiterals` y no bajes de 50 sin motivo.

La solución es dejar una sola clase, `Factura`, y pasarle el IVA al crearla: `new Factura(0.21)`.

<div class="aviso info">
<p class="aviso-titulo">No toda copia es mala</p>

Dos trozos pueden ser iguales hoy por casualidad y cambiar mañana por motivos distintos. Si juntarlos obliga a llenar la clase de `if`, es mejor dejarlos separados.

</div>

## Silenciar un aviso

A veces la herramienta se equivoca. Silencia solo ese aviso y escribe el motivo:

| Qué | Cómo |
|---|---|
| Una línea, en PMD | `// NOPMD - el motivo`, al final de la línea |
| Un método o una clase, en PMD | `@SuppressWarnings("PMD.UnusedPrivateMethod")` |
| Un trozo, en CPD | Entre los comentarios `// CPD-OFF` y `// CPD-ON` |

`// NOPMD` silencia **todas** las reglas en esa línea. La anotación, solo la que nombras.

## Práctica

Las facturas de la clínica, con Spotless ya puesto. Harás que PMD y CPD encuentren los tres problemas y los arreglarás.

- [ ] Descarga el [script que monta el proyecto](/practicas/linting-java/cap04.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/linting-java/cap04.sh
  mkdir cap04 && cd cap04 && bash ../cap04.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap04`.

- [ ] Compila y ejecuta. Mira la base de la factura de Marta:

  ```bash
  mvn clean compile
  ```

  ```bash
  java -cp target/classes dev.ejemplo.clinica.Facturacion
  ```

- [ ] Crea `pmd.xml` con las reglas `EmptyCatchBlock` y `UnusedPrivateMethod`.
- [ ] Añade el plugin al `pom.xml`, todavía **sin** `<ignoreLiterals>`, y lanza `mvn clean verify`. Tienen que salir dos avisos de PMD.
- [ ] En `Tarifas`, cambia la `e` del `catch` por `ignored` y repite: ese aviso desaparece. Añade tu regla a `pmd.xml` y vuelve a salir.
- [ ] Arregla `Tarifas`: quita el `try` y cambia la coma por un punto antes de convertir. Si el texto no es un número, que salte la excepción.
- [ ] Borra el método que no se usa. Ahora `mvn clean verify` pasa, y la copia sigue ahí.
- [ ] Añade `<ignoreLiterals>` y comprueba que CPD la encuentra.
- [ ] Deja una sola clase, `Factura`, que reciba el IVA en el constructor.
- [ ] Lanza `mvn clean verify`. Si se queja Spotless, `mvn spotless:apply`.
- [ ] Ejecuta otra vez: Marta tiene una base de 47.50, y la factura de Luis no cambia.
- [ ] Comprueba que Maven termina con `BUILD SUCCESS` y que el programa escribe lo que se pide. Después, compara tu proyecto con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Copia y pega cada bloque en la terminal, en orden y dentro de `cap04`.

El `pom.xml`, con PMD y CPD:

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
                <artifactId>maven-pmd-plugin</artifactId>
                <version>3.28.0</version>
                <dependencies>
                    <dependency>
                        <groupId>net.sourceforge.pmd</groupId>
                        <artifactId>pmd-core</artifactId>
                        <version>7.31.0</version>
                    </dependency>
                    <dependency>
                        <groupId>net.sourceforge.pmd</groupId>
                        <artifactId>pmd-java</artifactId>
                        <version>7.31.0</version>
                    </dependency>
                </dependencies>
                <configuration>
                    <rulesets>
                        <ruleset>pmd.xml</ruleset>
                    </rulesets>
                    <printFailingErrors>true</printFailingErrors>
                    <targetJdk>25</targetJdk>
                    <ignoreLiterals>true</ignoreLiterals>
                </configuration>
                <executions>
                    <execution>
                        <goals>
                            <goal>check</goal>
                            <goal>cpd-check</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
        </plugins>
    </build>
</project>
FIN
```

Las reglas, en `pmd.xml`:

```bash
cat > pmd.xml <<'FIN'
<?xml version="1.0"?>
<ruleset name="Clínica"
         xmlns="http://pmd.sourceforge.net/ruleset/2.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://pmd.sourceforge.net/ruleset/2.0.0 https://pmd.github.io/schema/ruleset_2_0_0.xsd">

    <description>Las reglas de la clínica</description>

    <rule ref="category/java/errorprone.xml/EmptyCatchBlock"/>
    <rule ref="category/java/bestpractices.xml/UnusedPrivateMethod"/>

    <!-- PMD perdona un catch vacío si la excepción se llama «ignored». Aquí, no -->
    <rule name="NadaDeIgnored" language="java"
          class="net.sourceforge.pmd.lang.rule.xpath.XPathRule"
          message="No ignores la excepción: trátala o deja que suba">
        <description>Prohíbe llamar «ignored» a la excepción de un catch</description>
        <priority>3</priority>
        <properties>
            <property name="xpath">
                <value>//CatchParameter/VariableId[@Name = 'ignored']</value>
            </property>
        </properties>
    </rule>

</ruleset>
FIN
```

`Tarifas`, que ya entiende la coma y no se calla los errores:

```bash
cat > src/main/java/dev/ejemplo/clinica/Tarifas.java <<'FIN'
package dev.ejemplo.clinica;

public class Tarifas {

    /** Lee un precio escrito a mano, como «35» o «12,50». */
    public static double leer(String texto) {
        return Double.parseDouble(texto.replace(',', '.'));
    }
}
FIN
```

Borra las dos copias:

```bash
rm src/main/java/dev/ejemplo/clinica/FacturaConsulta.java src/main/java/dev/ejemplo/clinica/FacturaCirugia.java
```

Una sola factura, con el IVA como dato:

```bash
cat > src/main/java/dev/ejemplo/clinica/Factura.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.List;
import java.util.Locale;

public class Factura {

    private final double tipoIva;

    public Factura(double tipoIva) {
        this.tipoIva = tipoIva;
    }

    public String texto(String cliente, List<String> precios) {
        double base = 0;
        for (String precio : precios) {
            base += Tarifas.leer(precio);
        }
        double descuento = base > 200 ? base * 0.05 : 0;
        double iva = (base - descuento) * tipoIva;
        double total = base - descuento + iva;
        return "Cliente: "
                + cliente
                + String.format(Locale.ROOT, " | base %.2f", base)
                + String.format(Locale.ROOT, " | descuento %.2f", descuento)
                + String.format(Locale.ROOT, " | IVA %.2f", iva)
                + String.format(Locale.ROOT, " | total %.2f", total);
    }
}
FIN
```

El programa, con la clase nueva:

```bash
cat > src/main/java/dev/ejemplo/clinica/Facturacion.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.List;

public class Facturacion {

    public static void main(String[] args) {
        System.out.println(new Factura(0.21).texto("Marta", List.of("35", "12,50")));
        System.out.println(new Factura(0.10).texto("Luis", List.of("180", "40")));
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
java -cp target/classes dev.ejemplo.clinica.Facturacion
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué busca PMD que no busca Checkstyle?</summary>

Malas prácticas que suelen acabar en un error, como un `catch` vacío o un método que nadie usa. Checkstyle comprueba convenciones.

</details>

<details class="aviso pregunta">
<summary>El build falla con «PMD has found 2 violations» y nada más. ¿Qué falta?</summary>

`<printFailingErrors>true</printFailingErrors>`. Mientras tanto, el detalle está en `target/pmd.xml`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué CPD no veía la copia de la factura?</summary>

Porque cambiaba el IVA. Ese número partía la copia en dos trozos de menos de 100 tokens. Con `ignoreLiterals` los números cuentan como iguales.

</details>

<details class="aviso pregunta">
<summary>PMD ya no avisa de un <code>catch</code> vacío. ¿Está arreglado?</summary>

No tiene por qué: si la variable se llama `ignored`, la regla lo da por bueno. El error sigue perdiéndose.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace la expresión <code>//CatchParameter/VariableId[@Name = &#x27;ignored&#x27;]</code>?</summary>

Busca en el árbol del código las excepciones de un `catch` que se llamen `ignored`.

</details>

<details class="aviso pregunta">
<summary>¿Hay que eliminar siempre el código repetido?</summary>

No. Si los dos trozos cambian por motivos distintos, juntarlos complica más de lo que ayuda.

</details>

## Para la chuleta

<img src="/img/cursos/linting-java/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `mvn pmd:check` | Malas prácticas |
| `mvn pmd:cpd-check` | Código copiado |
| `<printFailingErrors>` | Enseña cada fallo |
| `<ignoreLiterals>` | Copias con otro número |
| `<minimumTokens>` | Tamaño mínimo (100) |
| `// NOPMD - motivo` | Silencia una línea |
| `// CPD-OFF` | Hasta CPD-ON |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [reglas de Java](https://docs.pmd-code.org/latest/pmd_rules_java.html), [CPD](https://docs.pmd-code.org/latest/pmd_userdocs_cpd.html), [reglas con XPath](https://docs.pmd-code.org/latest/pmd_userdocs_extending_writing_xpath_rules.html), [silenciar avisos](https://docs.pmd-code.org/latest/pmd_userdocs_suppressing_warnings.html) y [opciones del plugin de Maven](https://maven.apache.org/plugins/maven-pmd-plugin/check-mojo.html).
- Comprobado con el JDK 25, Maven 3.10.3, PMD 7.31.0 y maven-pmd-plugin 3.28.0: las órdenes, los avisos, las opciones de CPD y los modos de silenciar.

</details>
