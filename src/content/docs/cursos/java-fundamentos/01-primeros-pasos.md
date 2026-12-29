---
title: "Primeros pasos con Java"
description: "Qué pasa al compilar y ejecutar un programa, el archivo compacto con void main(), la clase IO y el main clásico con sus argumentos."
sidebar: {"order": 1, "label": "01 · Primeros pasos con Java", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué hacen `javac` y `java`, y qué hay en un `.class`.
- Escribir un programa entero con solo `void main()`.
- Leer del teclado y escribir en la pantalla con `IO`.
- Leer el `public static void main(String[] args)` de siempre, pieza a pieza.
- Qué `main` se ejecuta cuando hay más de uno.

</div>

## Del código al programa

Un programa Java se escribe en archivos `.java`. El ordenador no los ejecuta directamente: primero se **compilan**.

<pre class="mermaid">flowchart LR
  A[&quot;Entrada.java&lt;br&gt;lo que escribes&quot;] --&gt;|javac| B[&quot;Entrada.class&lt;br&gt;bytecode&quot;]
  B --&gt;|java| C[&quot;JVM&lt;br&gt;lo ejecuta&quot;]</pre>

*Los dos pasos: `javac` compila y `java` ejecuta.*

<div class="aviso info">
<p class="aviso-titulo">Qué son el bytecode, la JVM y el JDK</p>

El **bytecode** es el código que sale de compilar: no es para un procesador concreto, sino para la **JVM** (máquina virtual de Java), el programa que lo ejecuta. Por eso el mismo `.class` funciona en Linux, en Windows y en Mac. El **JDK** es lo que instalas para programar: trae el compilador `javac`, la JVM y la biblioteca de clases.

</div>

Con esta clase en `Entrada.java`:

```java
public class Entrada {
    public static void main(String[] args) {
        System.out.println("Entrada para " + args[0]);
    }
}
```

se compila y se ejecuta así:

```bash
javac Entrada.java
java Entrada Ana
```

```text
Entrada para Ana
```

`javac` recibe un **archivo**, con su `.java`. `java` recibe el nombre de una **clase**, sin extensión, y detrás los datos para el programa. Si la clase está en un **paquete** (la carpeta lógica que la agrupa con otras), el nombre lo lleva delante: `java teatro.Entrada Ana`.

<div class="aviso ojo">
<p class="aviso-titulo">Se ejecuta sin la extensión <code>.class</code></p>

Si escribes `java Entrada.class`, Java busca una clase llamada así, con el punto y todo:

```text
Error: no se ha encontrado o cargado la clase principal Entrada.class
Causado por: java.lang.ClassNotFoundException: Entrada.class
```

Se arregla quitando la extensión. Este mensaje sale en el idioma de tu sistema; los del compilador, aquí, en inglés.

</div>

### En un solo paso

Para un programa pequeño no hace falta compilar aparte. Si a `java` le das el archivo fuente, lo compila y lo ejecuta de una vez, sin dejar ningún `.class`:

```bash
java Entrada.java Ana
```

## El programa más pequeño

Desde Java 25, esto es un archivo `.java` completo:

```java
void main() {
    IO.println("Se abre el telón");
}
```

Se llama **archivo fuente compacto**. No has escrito ninguna clase, pero la hay: el compilador mete tus métodos y tus campos en una clase que declara por ti.

<div class="aviso info">
<p class="aviso-titulo">Más allá del examen 1Z0-830</p>

Los archivos compactos, el `main` sin `static` y la clase `IO` son definitivos desde **Java 25**. El examen es de Java 21: allí el `main` que vale es el clásico y se escribe con `System.out`.

</div>

Un archivo compacto puede tener más métodos y campos al lado de `main`:

```java
String obra = "La vida es sueño";

String cartel() {
    return "Hoy: " + obra;
}

void main() {
    IO.println(cartel());
}
```

Tiene tres límites:

- Tiene que haber un `main` que se pueda lanzar.
- No puede llevar `package`.
- Su clase no tiene un nombre que puedas escribir: no puedes crearla con `new` ni usarla desde otra clase.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>main</code>, los métodos sueltos no compilan</p>

Si escribes métodos sueltos y olvidas el `main`, no compila:

```text
Hola.java:1: error: compact source file does not have main method in the form of void main() or void main(String[] args)
```

También sale si se te ha olvidado la clase en un archivo normal, porque el compilador lo toma por uno compacto.

</div>

## Leer y escribir con `IO`

`IO` es una clase para hablar con la consola. Está siempre disponible, sin importar nada, también en las clases normales.

| Llamada | Qué hace |
|---|---|
| `IO.println(x)` | Escribe y salta de línea |
| `IO.println()` | Solo salta de línea |
| `IO.print(x)` | Escribe sin saltar |
| `IO.readln("¿…? ")` | Pregunta y lee una línea |
| `IO.readln()` | Lee una línea |

`readln` devuelve lo que se ha escrito, siempre como texto (`String`):

```java
void main() {
    String obra = IO.readln("¿Qué obra quieres ver? ");
    IO.println("Buscando " + obra + "…");
}
```

El `+` une textos. Entre comillas va el texto fijo; sin comillas, el nombre de la variable.

<div class="aviso ojo">
<p class="aviso-titulo"><code>println</code> no funciona sin <code>IO.</code> delante</p>

Hay que escribir `IO.` delante. Con `println("hola")` a secas:

```text
Hola.java:1: error: cannot find symbol
void main() { println("hola"); }
              ^
  symbol:   method println(String)
  location: class Hola
```

Verás ejemplos en internet que lo hacen: son de las versiones de prueba, anteriores a Java 25.

</div>

Antes de Java 25 se escribía con `System.out.println(…)`. Sigue funcionando igual, y es lo que verás en casi todo el código que ya existe.

## El `main` clásico

Casi todos los programas Java empiezan así:

```java
public class Entrada {
    public static void main(String[] args) {
```

| Pieza | Qué dice |
|---|---|
| `public` | Se puede llamar desde cualquier sitio |
| `static` | Se llama sin crear un objeto |
| `void` | No devuelve nada |
| `main` | El nombre que busca Java |
| `String[] args` | Los datos de la línea de órdenes |

Hasta Java 24 hacían falta todas. En Java 25 bastan `void` y `main`, también dentro de una clase normal; las otras tres se pueden quitar.

### Los argumentos

`args` es un **array**: una lista de tamaño fijo, aquí de textos. Las posiciones se cuentan desde **0**, y `args.length` dice cuántas hay.

```bash
java Entrada Ana 7B
```

| Expresión | Vale |
|---|---|
| `args[0]` | `"Ana"` |
| `args[1]` | `"7B"` |
| `args.length` | `2` |

Los argumentos se separan por espacios. Si uno lleva espacios dentro, va entre comillas: `java Entrada "Ana Ruiz" 7B`.

<div class="aviso ojo">
<p class="aviso-titulo">Pedir una posición que no existe falla al ejecutar</p>

Si pides una posición que no existe, el programa compila y falla al ejecutarse. Con `java Entrada`, sin nombre:

```text
Exception in thread "main" java.lang.ArrayIndexOutOfBoundsException: Index 0 out of bounds for length 0
```

Se lee así: has pedido la posición 0 de una lista con 0 elementos.

</div>

### Qué `main` se elige

Si una clase tiene los dos, gana **el que recibe `String[]`**:

```java
void main() {
    IO.println("sin argumentos");
}

void main(String[] args) {
    IO.println("con argumentos: " + args.length);
}
```

```text
con argumentos: 0
```

Sale ese aunque no le pases ninguno. Si el elegido no es `static`, Java crea antes un objeto de la clase para poder llamarlo.

## De compacto a clase normal

Cuando el programa crece, se envuelve en una clase. El `main` no cambia:

```java
class Cartelera {

    void main() {
        IO.println("Se abre el telón");
    }
}
```

Una cosa sí cambia: en un archivo compacto, clases como `List` o `BigDecimal` se usan sin importarlas; en una clase normal hay que poner su `import`.

## Práctica

La taquilla de un teatro: un saludo en un archivo compacto y una entrada con el `main` clásico.

- [ ] Crea un proyecto Maven vacío con Java 25.
- [ ] Crea `src/compactos/cap01/Saludo.java`, un archivo compacto que pregunte `¿Cómo te llamas?` y escriba `Hola, ` y el nombre. Si contestas `Ana`, sale `Hola, Ana`.
- [ ] Ejecútalo sin compilar aparte: `java src/compactos/cap01/Saludo.java`.
- [ ] En `src/main/java`, crea la clase pública `Entrada` en el paquete `dev.javacadabra.practicas.fundamentos.cap01`, con el `main` clásico. Con los argumentos `Ana 7B` escribe dos líneas:

  ```text
  Entrada para Ana, butaca 7B
  Datos recibidos: 2
  ```

- [ ] Compílala con `mvn compile` y ejecútala. Maven deja los `.class` en `target/classes`, y `-cp` le dice a Java que los busque ahí:

  ```bash
  java -cp target/classes dev.javacadabra.practicas.fundamentos.cap01.Entrada Ana 7B
  ```

- [ ] Ejecútala sin argumentos y lee el error.
- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/compactos/cap01/Saludo.java`:

```java
void main() {
    String nombre = IO.readln("¿Cómo te llamas? ");
    IO.println("Hola, " + nombre);
}
```

`Entrada.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap01;

/** Imprime la entrada de un teatro con los datos que recibe al ejecutarla: el nombre y la butaca. */
public class Entrada {

    public static void main(String[] args) {
        IO.println("Entrada para " + args[0] + ", butaca " + args[1]);
        IO.println("Datos recibidos: " + args.length);
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>java Entrada</code> y <code>java Entrada.java</code>?</summary>

El primero ejecuta una clase ya compilada. El segundo compila el archivo fuente y lo ejecuta, sin dejar un `.class`.

</details>

<details class="aviso pregunta">
<summary>¿Hay alguna clase en un archivo compacto?</summary>

Sí: la declara el compilador y mete en ella tus campos y métodos. Lo que no tiene es un nombre que puedas usar.

</details>

<details class="aviso pregunta">
<summary>Una clase tiene <code>void main()</code> y <code>void main(String[] args)</code>. La ejecutas sin argumentos. ¿Cuál se lanza?</summary>

El de `String[]`. Va siempre primero, haya argumentos o no.

</details>

<details class="aviso pregunta">
<summary>Con <code>java Entrada Ana 7B</code>, ¿qué da <code>args[2]</code>?</summary>

Una `ArrayIndexOutOfBoundsException`: hay dos elementos, en las posiciones 0 y 1.

</details>

<details class="aviso pregunta">
<summary>En el examen 1Z0-830, ¿vale <code>void main()</code> para arrancar un programa?</summary>

No. El examen es de Java 21, donde hace falta el clásico: `public static void main(String[] args)`.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `javac Hola.java` | Compila el código |
| `java Hola` | Ejecuta la clase compilada |
| `java Hola.java` | Compila y ejecuta |
| `java -cp ruta Hola` | Dónde buscar las clases |
| `void main() { … }` | Programa mínimo (25) |
| `main(String[] args)` | Recibe argumentos |
| `args[0]` | El primer argumento |
| `IO.println(x)` | Escribe una línea (25) |
| `IO.readln("¿…? ")` | Pregunta y lee (25) |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [JEP 512: Archivos fuente compactos y métodos main de instancia](https://openjdk.org/jeps/512)
- En inglés: [la herramienta javac](https://docs.oracle.com/en/java/javase/25/docs/specs/man/javac.html), [la herramienta java](https://docs.oracle.com/en/java/javase/25/docs/specs/man/java.html), [la clase IO](https://docs.oracle.com/en/java/javase/25/docs/api/java.base/java/lang/IO.html) y [JLS 12.1, arranque de la JVM](https://docs.oracle.com/javase/specs/jls/se25/html/jls-12.html#jls-12.1).
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
