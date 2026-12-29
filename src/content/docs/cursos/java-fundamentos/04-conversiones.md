---
title: "Conversiones"
description: "Qué conversiones hace Java solo y cuáles hay que pedir con un cast, qué se pierde al recortar, por qué byte + byte es int y qué esconde +=."
sidebar: {"order": 4, "label": "04 · Conversiones", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué conversiones hace Java por su cuenta y cuáles tienes que pedir.
- Qué se pierde al pasar a un tipo más pequeño.
- Por qué sumar dos `byte` da un `int`.
- Dónde poner el cast para no perder los decimales.
- Qué conversión hace `+=` sin decírtelo.

</div>

## De pequeño a grande: solo

Un número pasa solo a un tipo con más rango que el suyo. Se llama **conversión de ampliación**:

<pre class="mermaid">flowchart LR
  byte --&gt; short --&gt; int --&gt; long --&gt; float --&gt; double
  char --&gt; int</pre>

*Siguiendo las flechas, Java convierte solo.*

```java
int lecturas = 24;
long total = lecturas;      // de int a long
double media = lecturas;    // 24.0
int codigo = 'A';           // 65: cada carácter es un número
```

`boolean` no está en el dibujo: no se convierte en número de ninguna manera, y un número tampoco en `boolean`.

<div class="aviso ojo">
<p class="aviso-titulo">Algunas ampliaciones pierden cifras sin avisar</p>

Tres de estos pasos pueden perder cifras sin avisar: de `int` a `float`, y de `long` a `float` o a `double`. El tamaño del número se conserva, pero no todas sus cifras:

```java
int exacto = 1_234_567_891;
float aprox = exacto;
IO.println((int) aprox);   // 1234567936
```

De `int` a `double` no se pierde nada.

</div>

## De grande a pequeño: con un cast

En el otro sentido puede no caber, y Java no lo hace solo:

```java
double grados = 3.99;
int entero = grados;   // no compila
```

```text
error: incompatible types: possible lossy conversion from double to int
```

«Possible lossy conversion» significa que se podría perder algo. Si lo aceptas, lo dices con un **cast**, el tipo entre paréntesis delante del valor:

```java
int entero = (int) grados;   // 3
```

Un cast de números no falla nunca al ejecutarse. Si el valor no cabe, sale otro:

| Cast | Vale | Por qué |
|---|---|---|
| `(int) 3.99` | 3 | Quita los decimales |
| `(int) -3.99` | -3 | Recorta hacia el cero |
| `(byte) 200` | -56 | Solo quedan 8 bits |
| `(byte) 256` | 0 | Solo quedan 8 bits |
| `(int) 1e20` | 2147483647 | Se queda en el máximo |

Entre enteros se quedan los bits de la derecha y se tiran los demás. De decimal a `int` o `long` se quitan los decimales y, si aun así no cabe, sale el valor más grande o más pequeño del tipo; `NaN` da 0. De decimal a `byte`, `short` o `char` se pasa primero por `int`.

<div class="aviso ojo">
<p class="aviso-titulo">Un cast no redondea</p>

Quita los decimales, sin más. Para ir al entero más cercano está `Math.round`: `Math.round(3.99)` da 4. Los empates van hacia arriba: 2.5 da 3 y -2.5 da -2. Con un `double` devuelve un `long`, así que para guardarlo en un `int` hace falta otro cast: `(int) Math.round(grados)`.

</div>

Un cast tampoco convierte un texto: `(int) "5"` no compila. Para eso está `Integer.parseInt("5")`.

### Cuando el compilador ve que cabe

```java
byte a = 100;    // compila, aunque 100 es un int
byte b = 200;    // no compila: no cabe
```

Si el valor es un `int` **constante** (`100`, `10 + 5` o una variable `final` que vale algo así) y cabe en el `byte`, `short` o `char`, no hace falta cast. Con una variable normal sí, aunque valga 10, porque el compilador solo mira su tipo:

```java
int diez = 10;
byte c = diez;   // no compila

final int DIEZ = 10;
byte d = DIEZ;   // compila
```

## En las cuentas, todo sube

Antes de operar, Java pone los dos números en el mismo tipo. Se llama **promoción numérica**:

1. Si uno es `double`, el otro pasa a `double`.
2. Si no, y uno es `float`, el otro pasa a `float`.
3. Si no, y uno es `long`, el otro pasa a `long`.
4. Si no, **los dos pasan a `int`**, aunque ninguno lo sea.

La cuarta es la que sorprende: `byte`, `short` y `char` nunca se operan como tales.

<div class="aviso ojo">
<p class="aviso-titulo">Sumar dos <code>byte</code> da un <code>int</code></p>

Sumar dos `byte` da un `int`, y no cabe en un `byte` sin cast:

```java
byte a = 10, b = 20;
byte c = a + b;            // no compila
byte d = (byte) (a + b);   // bien
```

```text
error: incompatible types: possible lossy conversion from int to byte
```

Los paréntesis hacen falta. `(byte) a + b` convierte solo `a` y vuelve a dar un `int`.

</div>

Con `char` pasa lo mismo:

| Expresión | Vale |
|---|---|
| `'A' + 1` | `66` |
| `(char) ('A' + 1)` | `'B'` |
| `"" + 'A' + 1` | `"A1"` |

En la última no hay suma: al empezar por un texto, todo se une.

### Dónde va el cast en una división

El cast tiene prioridad sobre `/`, así que convierte solo lo que tiene justo detrás:

```java
int suma = 7;
int lecturas = 2;
IO.println(suma / lecturas);            // 3
IO.println((double) suma / lecturas);   // 3.5
IO.println((double) (suma / lecturas)); // 3.0
```

En la segunda línea, `suma` pasa a `double` antes de dividir y arrastra al otro. En la tercera se divide primero, con enteros, y los decimales ya se han perdido.

### El ternario también promociona

```java
IO.println(true ? 1 : 2.0);   // 1.0
```

Los dos valores acaban en un mismo tipo, aquí `double`, aunque se elija el entero. Hay una excepción: si uno es `char` y el otro un `int` constante que cabe, el resultado es `char`. `true ? 66 : 'A'` da `B`.

## El cast escondido de `+=`

El capítulo anterior decía que `x += 5` equivale a `x = x + 5`. Falta un detalle: `+=` añade un **cast** al tipo de la variable.

```java
short altura = 10;
altura = altura + 5;    // no compila: la suma es int
altura += 5;            // compila: altura = (short) (altura + 5)
```

Es cómodo, pero si algo se pierde, no te enteras:

```java
int precio = 5;
precio *= 1.5;       // 7, no 7.5

byte nivel = 100;
nivel += 100;        // -56
```

`++` y `--` hacen lo mismo: un `byte` que vale 127 pasa a -128 con `++`, y un `char` con `'A'` pasa a `'B'`.

## Un `byte` sin signo

Los sensores y los archivos usan a menudo bytes de 0 a 255, y el `byte` de Java va de -128 a 127. El 200 (`11001000`) entra como -56, porque Java lee el primer bit como el signo. Los bits son los correctos: solo cambia cómo se leen. Para recuperarlo:

```java
byte dato = (byte) 200;       // -56
int valor = dato & 0xFF;      // 200
```

Al operar, `dato` pasa a `int` y sigue valiendo -56. `0xFF` son ocho bits a 1: el `&` se queda con los ocho bits del dato y pone a cero los 24 de delante, que solo repetían el signo.

## Práctica

Una estación meteorológica de montaña con poca memoria, que guarda sus lecturas en tipos pequeños.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java` la clase `Estacion`, en el paquete `dev.javacadabra.practicas.fundamentos.cap04`. Todos los métodos son `static`.
- [ ] `double media(int suma, int lecturas)`: la media con sus decimales. Con 7 y 2 da 3.5.
- [ ] `int sinDecimales(double grados)`: quita los decimales. Con 3.9 da 3 y con -3.9 da -3.
- [ ] `int redondear(double grados)`: el entero más cercano, con `Math.round`. Con -3.9 da -4.
- [ ] `short corregir(short lectura, int ajuste)`: suma el ajuste con `+=` y devuelve la lectura.
- [ ] `char siguienteZona(char zona)`: la letra siguiente. Con `'A'` da `'B'`.
- [ ] `byte guardar(int humedad)`: mete en un `byte` un número de 0 a 255. Con 200 da -56, y es lo correcto.
- [ ] `int recuperar(byte dato)`: devuelve el número original. Con -56 da 200.
- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

```java
package dev.javacadabra.practicas.fundamentos.cap04;

/** Una estación meteorológica de montaña que guarda sus lecturas en tipos pequeños. */
public class Estacion {

    static double media(int suma, int lecturas) {
        return (double) suma / lecturas;
    }

    static int sinDecimales(double grados) {
        return (int) grados;
    }

    static int redondear(double grados) {
        return (int) Math.round(grados);
    }

    static short corregir(short lectura, int ajuste) {
        lectura += ajuste;
        return lectura;
    }

    static char siguienteZona(char zona) {
        return (char) (zona + 1);
    }

    static byte guardar(int humedad) {
        return (byte) humedad;
    }

    static int recuperar(byte dato) {
        return dato & 0xFF;
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Compila <code>long x = 5; int y = x;</code>?</summary>

No. De `long` a `int` hace falta un cast, aunque el valor quepa: `(int) x`.

</details>

<details class="aviso pregunta">
<summary>¿Cuánto vale <code>(int) -2.9</code>? ¿Y <code>Math.round(-2.9)</code>?</summary>

-2 y -3. El cast recorta hacia el cero; `Math.round` va al más cercano.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>byte b = 10; b = b * 2;</code> no compila y <code>b *= 2;</code> sí?</summary>

`b * 2` es un `int` y no cabe en un `byte` sin cast. `*=` lleva ese cast dentro.

</details>

<details class="aviso pregunta">
<summary>¿Qué da <code>(double) (1 / 2)</code>?</summary>

`0.0`. La división se hace antes, con enteros. Sería `(double) 1 / 2`.

</details>

<details class="aviso pregunta">
<summary>¿Qué imprime <code>IO.println(&#x27;a&#x27; + &#x27;b&#x27;)</code>: <code>ab</code> o un número?</summary>

Un número, 195: los `char` pasan a `int` y se suman (97 + 98).

</details>

<details class="aviso pregunta">
<summary>¿Puede fallar un cast de números al ejecutarse?</summary>

No. Si el valor no cabe, sale otro distinto, sin avisar.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `(int) 3.99` | Recorta: 3 |
| `(int) Math.round(x)` | Redondea a entero |
| `(double) a / b` | División con decimales |
| `(byte) (a + b)` | La suma es int |
| `(char) (c + 1)` | Letra siguiente |
| `x += y` | Suma con cast incluido |
| `dato & 0xFF` | Byte sin signo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Usar operadores en tus programas](https://dev.java/learn/language/constructs/basics/using-operators/)
- En inglés, [JLS 5](https://docs.oracle.com/javase/specs/jls/se25/html/jls-5.html): ampliación (5.1.2), recorte (5.1.3), asignación de constantes (5.2) y promoción numérica (5.6).
- En inglés, [JLS 15.26.2](https://docs.oracle.com/javase/specs/jls/se25/html/jls-15.html#jls-15.26.2), la asignación compuesta, y la [clase Math](https://docs.oracle.com/en/java/javase/25/docs/api/java.base/java/lang/Math.html).
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
