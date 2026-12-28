---
title: "Qué es el linting"
description: "Qué es el linting y qué revisa cada herramienta de Java; activar los avisos de javac con -Xlint, leerlos, arreglarlos y hacer que paren el build."
sidebar: {"order": 1, "label": "01 · Qué es el linting", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es el *linting* y qué problemas encuentra.
- Qué revisa cada una de las herramientas del curso.
- Activar todos los avisos de `javac`, que vienen casi apagados.
- Leer un aviso y arreglar lo que señala.
- Hacer que un aviso pare el build.

</div>

## Un programa que compila y cobra mal

Todo el capítulo gira en torno a un programa pequeño: **la caja de una clínica veterinaria**. Calcula lo que paga cada mascota y lo anota. Es también el proyecto de la práctica del final, donde lo arreglarás tú.

Las tarifas de la clínica son estas:

| Consulta | Precio |
|---|---|
| Gato | 35 € |
| Perro | 45 € |
| Otro animal | 55 € |
| Si es urgente | 20 € más |

Además, con cada visita el cliente acumula puntos de descuento: el 10 % de lo que paga. Por una consulta de 35 € se lleva 3,5 puntos.

El programa es un proyecto Maven con una sola clase, `Caja.java`. El método `precio` calcula la tarifa; el método `anotar` apunta la visita y suma los puntos; y el método `main` pasa por caja las tres visitas de hoy: Misu, una gata; Toby, un perro; y Kira, una perra con una urgencia.

```java showLineNumbers
package dev.ejemplo.clinica;

import java.util.ArrayList;
import java.util.List;

public class Caja {

    private final List visitas = new ArrayList();
    private int puntos;

    public int precio(String especie, boolean urgente) {
        int precio = 0;
        switch (especie) {
            case "gato":
                precio = 35;
            case "perro":
                precio = 45;
                break;
            default:
                precio = 55;
        }
        if (urgente);
            precio += 20;
        return precio;
    }

    public void anotar(String mascota, int precio) {
        mascota.trim();
        visitas.add(mascota);
        puntos += precio * 0.1;
        System.out.println("[" + mascota + "] " + precio + " €");
    }

    public static void main(String[] args) {
        Caja caja = new Caja();
        caja.anotar(" Misu ", caja.precio("gato", false));
        caja.anotar("Toby", caja.precio("perro", false));
        caja.anotar("Kira", caja.precio("perro", true));
        System.out.println("Visitas: " + caja.visitas.size() + ", puntos: " + caja.puntos);
    }
}
```

Tiene varios fallos. No hace falta que los encuentres ahora: los iremos viendo uno a uno. Misu debería pagar 35 €, Toby 45 y Kira 65. Al ejecutarlo, sale esto:

```text
[ Misu ] 65 €
[Toby] 65 €
[Kira] 65 €
Visitas: 3, puntos: 18
```

Solo Kira paga lo que debe. A Misu le cobran 30 € de más y a Toby, 20. Y Maven termina con `BUILD SUCCESS`. De dónde sale cada 65 lo verás en «Leer los avisos».

El compilador solo exige que el código sea **Java válido**. Que haga lo que querías es otra cosa. Pero muchos errores dejan un rastro que se puede buscar sin ejecutar nada: un `break` que falta, un `;` de más, un valor que nadie usa. Buscar ese rastro de forma automática es el *linting*.

<div class="aviso info">
<p class="aviso-titulo">Tres palabras</p>

- **Linter**: el programa que revisa el código. El nombre viene de `lint`, una herramienta de los años 70 para el lenguaje C; en inglés, *lint* es la pelusa de la ropa.
- **Build**: todo lo que hace Maven para construir el proyecto: compilar, pasar los tests, crear el JAR.
- **Bytecode**: lo que hay en los archivos `.class`. El compilador traduce tu código a bytecode, y eso es lo que ejecuta Java.

</div>

Un linter no sustituye a los tests. El test comprueba que el gato paga 35 €; el linter te avisa de que falta un `break` aunque a nadie se le haya ocurrido ese test.

## Quién mira qué

En Java no hay un linter único. Cada herramienta mira una cosa, en un momento distinto:

<img src="/img/cursos/linting-java/01-que-es-el-linting/quien-mira-que.svg" alt="Qué herramienta revisa cada fase: código fuente, compilación, bytecode y tests" width="690" height="75" loading="lazy" />

*Cuanto más a la izquierda, antes te enteras.*

| Qué se revisa | Pregunta | Herramientas | Capítulos |
|---|---|---|---|
| Formato | ¿Está bien colocado? | Spotless | 02 |
| Estilo | ¿Sigue nuestras normas? | Checkstyle | 03 |
| Errores | ¿Esto va a fallar? | `javac`, PMD, Error Prone, SpotBugs | 01, 04, 05, 07 |
| Nulos | ¿Puede ser `null`? | NullAway | 06 |
| Arquitectura | ¿Puede usar esa clase? | ArchUnit | Tiene su curso |

Se solapan a propósito, y no hacen falta todas: en el capítulo 10 verás qué combinación elegir. Hoy empezamos por la que ya tienes instalada.

## El linter que ya tienes: `javac`

El compilador sabe encontrar varios de los fallos de `Caja.java`, pero por defecto casi se lo calla. Al compilar la caja de la clínica con `mvn clean compile`, solo deja esta pista, sin decir en qué línea:

```text
[INFO] …/Caja.java uses unchecked or unsafe operations.
[INFO] …/Caja.java: Recompile with -Xlint:unchecked for details.
```

La opción `-Xlint:all` enciende todos los avisos. En Maven se pone en el plugin que compila, dentro de `<build>` y `<plugins>`. En el `pom.xml` de la clínica no hay ningún `<build>`, así que se pega el bloque entero entre `</properties>` y `</project>`:

```xml
    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.16.0</version>
                <configuration>
                    <compilerArgs>
                        <arg>-Xlint:all</arg>
                    </compilerArgs>
                </configuration>
            </plugin>
        </plugins>
    </build>
```

<div class="aviso ojo">
<p class="aviso-titulo">Si sale <code>Unrecognised tag: &#x27;plugin&#x27;</code></p>

El `<plugin>` está suelto, fuera de `<build><plugins>`. Maven no puede leer el `pom.xml` y no llega a compilar.

</div>

Ahora `mvn clean compile` cuenta mucho más:

```text
[WARNING] …/Caja.java:[8,19] found raw type: java.util.List
[WARNING] …/Caja.java:[8,38] found raw type: java.util.ArrayList
[WARNING] …/Caja.java:[22,21] empty statement after if
[WARNING] …/Caja.java:[29,20] unchecked call to add(E) as a member of the raw type java.util.List
[WARNING] …/Caja.java:[30,26] implicit cast from double to int in compound assignment is possibly lossy
[WARNING] …/Caja.java:[16,13] possible fall-through into case
```

Entre corchetes van la línea y la columna. El orden no es el del archivo, así que fíjate en los números.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

Usa `mvn clean compile`, no solo `mvn compile`. Si el código no ha cambiado, Maven no vuelve a compilar y no sale ningún aviso.

</div>

## Leer los avisos

### `empty statement after if`

```java
if (urgente);
    precio += 20;
```

El `;` termina el `if` ahí mismo. La línea de abajo se ejecuta **siempre**, por mucho que esté sangrada. Se arregla quitando el `;` y poniendo llaves.

### `possible fall-through into case`

```java
case "gato":
    precio = 35;
case "perro":
    precio = 45;
    break;
```

Sin `break`, Java sigue con el `case` siguiente: el gato acaba pagando como un perro. Se arregla con el `break`, o con la forma moderna, `case "gato" -> 35;`, que no puede caer en el siguiente.

Con estos dos fallos ya se entiende por qué Misu paga 65 €:

1. Entra en `case "gato"`: `precio` vale 35.
2. Falta el `break`, así que sigue en `case "perro"`: `precio` pasa a valer 45. No se suma, se sustituye.
3. El `if (urgente);` no protege nada: se suman los 20 € aunque no sea una urgencia. 45 + 20 = 65.

A Toby solo le afecta el último paso: 45 + 20 = 65. Kira también paga 65, pero en su caso es lo correcto, porque viene de urgencia.

### `possibly lossy`

```java
private int puntos;
…
puntos += precio * 0.1;
```

El resultado tiene decimales y `puntos` es un `int`. Con `puntos = puntos + precio * 0.1` no compilaría, pero `+=` convierte sin preguntar y tira los decimales en cada suma. Si los decimales importan, la variable es un `double`.

### `raw type` y `unchecked call`

```java
private final List visitas = new ArrayList();
```

Falta decir de qué es la lista. Así admite cualquier cosa, y el error saldría mucho después, al leerla. Con `List<String>` y `new ArrayList<>()` lo comprueba el compilador. Con este cambio en la línea 8 desaparecen tres avisos: los dos `raw type` de esa línea y el `unchecked call` de la 29, que no has tocado. Venían de la misma causa, y pasa a menudo: al arreglar un aviso se van otros.

## Que un aviso pare el build

Los avisos que no obligan a nada se acaban ignorando: hoy son seis y en un año, seiscientos. Cuando los tengas a cero, haz que no pueda entrar ninguno más. Es una línea nueva en el `<configuration>` que ya tienes:

```xml
<configuration>
    <compilerArgs>
        <arg>-Xlint:all</arg>
    </compilerArgs>
    <failOnWarning>true</failOnWarning>
</configuration>
```

`failOnWarning` le pasa a `javac` la opción `-Werror`. Con un solo aviso, el build falla:

```text
[ERROR] …/Caja.java: warnings found and -Werror specified
[ERROR] BUILD FAILURE
```

<div class="aviso ojo">
<p class="aviso-titulo">Primero a cero, después <code>failOnWarning</code></p>

Con `failOnWarning`, `javac` puede pararse antes de haberlo mirado todo. En este programa enseña cinco avisos de seis: el del `break` no sale hasta que arreglas los demás. Para ver la lista entera, déjalo en `false`.

</div>

<div class="aviso info">
<p class="aviso-titulo">Si usas Lombok u otro procesador de anotaciones</p>

Un **procesador de anotaciones** es un programa que `javac` ejecuta mientras compila. Busca ciertas anotaciones y hace algo con ellas: Lombok ve `@Getter` y añade el *getter* a la clase.

El problema viene con las anotaciones que no son suyas:

```java
@Service                  // de Spring: Lombok no la conoce
public class Agenda {
    @Getter               // de Lombok: la procesa
    private int citas;
}
```

Con `-Xlint:all`, `javac` avisa de que nadie se ha ocupado de `@Service`:

```text
[WARNING] No processor claimed any of these annotations: /org.springframework.stereotype.Service
```

No has hecho nada mal. Spring lee `@Service` al arrancar la aplicación, no al compilar, así que es normal que ningún procesador la use. Pero es un aviso, y con `failOnWarning` para el build.

La solución es encender todos los grupos menos ese, `processing`. El signo menos delante del nombre lo apaga:

```xml
<arg>-Xlint:all,-processing</arg>
```

Maven no dice a qué grupo pertenece cada aviso. La lista de grupos, con lo que mira cada uno, sale con `javac --help-lint`.

</div>

## Silenciar un aviso con `@SuppressWarnings`

A veces el código está bien y el aviso sobra. Se silencia solo ahí, con el nombre de su grupo y el motivo:

```java
@SuppressWarnings("fallthrough") // las urgencias pagan también la consulta normal
```

Es el último recurso. Si silencias un aviso porque molesta, vuelves al principio: un programa que compila y cobra mal. En el capítulo 08 verás cómo hacerlo en un proyecto con cientos de avisos.

## Lo que `javac` no ve

Con todo arreglado, el programa cobra bien:

```text
[ Misu ] 35 €
[Toby] 45 €
[Kira] 65 €
Visitas: 3, puntos: 14.5
```

Pero algo sigue mal, y `javac` no dice nada: el nombre de Misu sale con espacios, aunque el código intenta quitarlos. Lo buscarás en la práctica, y en el capítulo 05 verás cómo lo encuentra Error Prone. Por eso hay más de una herramienta.

## Práctica

Ahora te toca a ti arreglar la caja de la clínica, el programa que has visto en el capítulo.

- [ ] Descarga el [script que monta el proyecto](/practicas/linting-java/cap01.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/linting-java/cap01.sh
  mkdir cap01 && cd cap01 && bash ../cap01.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap01`.

- [ ] Compila y ejecútalo. Comprueba que los tres pagan lo mismo:

  ```bash
  mvn clean compile
  ```

  ```bash
  java -cp target/classes dev.ejemplo.clinica.Caja
  ```

  <div class="aviso info">
  <p class="aviso-titulo">Qué hace <code>java -cp</code></p>

  `java` ejecuta una clase ya compilada. `-cp` es la abreviatura de *classpath*: la carpeta donde Java busca los `.class`. Maven los deja en `target/classes`. Al final va el nombre completo de la clase que tiene el `main`, con su paquete y sin `.class`.

  La ruta es relativa: hay que estar en `cap01`. Si no, sale `no se ha encontrado o cargado la clase principal` (en inglés, `Could not find or load main class`).

  </div>

- [ ] Añade al `pom.xml` el plugin del compilador con `-Xlint:all` y vuelve a compilar. Tienen que salir seis avisos.
- [ ] Arréglalos en `Caja.java`, sin silenciar ninguno. Compila después de cada cambio y mira cuáles desaparecen.
- [ ] Ejecuta el programa: 35, 45 y 65 €, y 14.5 puntos.
- [ ] Pon `failOnWarning` en `true`. Quita un `break` para ver cómo falla el build, y vuelve a ponerlo.
- [ ] Los espacios de `[ Misu ]` siguen ahí. Busca qué método tendría que haberlos quitado. No hace falta que lo arregles.

- [ ] Comprueba que `mvn clean compile` termina sin avisos con `failOnWarning` en `true` y que el programa escribe lo que se pide. Después, compara tu proyecto con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

El método es `trim()`: no cambia el texto, devuelve otro nuevo, y aquí nadie lo recoge. Haría falta `mascota = mascota.trim();`.

Copia y pega cada bloque en la terminal, en orden y dentro de `cap01`.

El `pom.xml`, con los avisos encendidos y `failOnWarning`:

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
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.16.0</version>
                <configuration>
                    <compilerArgs>
                        <arg>-Xlint:all</arg>
                    </compilerArgs>
                    <failOnWarning>true</failOnWarning>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
FIN
```

La clase `Caja.java`, con los fallos arreglados:

```bash
cat > src/main/java/dev/ejemplo/clinica/Caja.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.ArrayList;
import java.util.List;

public class Caja {

    private final List<String> visitas = new ArrayList<>();
    private double puntos;

    public int precio(String especie, boolean urgente) {
        int precio = 0;
        switch (especie) {
            case "gato":
                precio = 35;
                break;
            case "perro":
                precio = 45;
                break;
            default:
                precio = 55;
        }
        if (urgente) {
            precio += 20;
        }
        return precio;
    }

    public void anotar(String mascota, int precio) {
        mascota.trim();
        visitas.add(mascota);
        puntos += precio * 0.1;
        System.out.println("[" + mascota + "] " + precio + " €");
    }

    public static void main(String[] args) {
        Caja caja = new Caja();
        caja.anotar(" Misu ", caja.precio("gato", false));
        caja.anotar("Toby", caja.precio("perro", false));
        caja.anotar("Kira", caja.precio("perro", true));
        System.out.println("Visitas: " + caja.visitas.size() + ", puntos: " + caja.puntos);
    }
}
FIN
```

Compila. No tiene que salir ningún aviso:

```bash
mvn clean compile
```

Ejecuta el programa:

```bash
java -cp target/classes dev.ejemplo.clinica.Caja
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué un programa puede compilar y estar mal?</summary>

El compilador solo exige que sea Java válido. No sabe qué querías hacer.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre un linter y un test?</summary>

El linter lee el código sin ejecutarlo y busca errores conocidos. El test lo ejecuta y comprueba un resultado concreto.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace <code>-Xlint:all</code>? ¿Y <code>failOnWarning</code>?</summary>

`-Xlint:all` enciende los avisos de `javac`. `failOnWarning` hace que, si hay alguno, el build falle.

</details>

<details class="aviso pregunta">
<summary>¿Por qué conviene llegar a cero avisos antes de poner <code>failOnWarning</code>?</summary>

Porque con él `javac` puede pararse antes de haberlo mirado todo, y no ves la lista completa.

</details>

<details class="aviso pregunta">
<summary>Has lanzado <code>mvn compile</code> dos veces y la segunda no salen avisos. ¿Se han arreglado?</summary>

No. Como el código no ha cambiado, Maven no ha vuelto a compilar. Con `mvn clean compile` salen otra vez.

</details>

<details class="aviso pregunta">
<summary>¿Cómo se silencia un solo aviso?</summary>

Con `@SuppressWarnings` y el nombre de su grupo, en el sitio más pequeño posible y con el motivo en un comentario.

</details>

## Para la chuleta

<img src="/img/cursos/linting-java/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `-Xlint:all` | Enciende todos los avisos |
| `-Xlint:all,-processing` | Todos menos un grupo |
| `javac --help-lint` | Lista de grupos |
| `<failOnWarning>` | Un aviso para el build |
| `mvn clean compile` | Repite los avisos |
| `@SuppressWarnings` | Silencia un aviso |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [`javac`, con todos los grupos de `-Xlint`](https://docs.oracle.com/en/java/javase/25/docs/specs/man/javac.html) y [opciones del plugin del compilador](https://maven.apache.org/plugins/maven-compiler-plugin/compile-mojo.html).
- Comprobado con el JDK 25, Maven 3.10.3 y maven-compiler-plugin 3.16.0: las órdenes, los avisos y lo que escribe el programa.

</details>
