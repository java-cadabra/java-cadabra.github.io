---
title: "Variables y tipos"
description: "Los ocho tipos primitivos, cómo se escribe cada valor, qué vale una variable sin inicializar, var, las constantes y el guion bajo para lo que no se usa."
sidebar: {"order": 2, "label": "02 · Variables y tipos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Elegir entre los ocho tipos primitivos, y cuál no usar para dinero.
- Escribir números, caracteres y textos en el código.
- Qué vale una variable a la que no has dado valor.
- Cuándo se puede escribir `var` en lugar del tipo.
- Declarar constantes y nombrar bien las variables.

</div>

## Declarar una variable

Una variable es un nombre para un valor. Al declararla dices su **tipo**, y ese tipo ya no cambia:

```java
int planetas = 8;
planetas = 9;          // bien: otro valor del mismo tipo
planetas = "nueve";    // no compila: un texto no es un int
```

Esto es el **tipado estático**: los errores de tipo salen al compilar, no con el programa en marcha.

## Los ocho tipos primitivos

| Tipo | Guarda | Tamaño | Rango |
|---|---|---|---|
| `byte` | Entero | 8 bits | -128 a 127 |
| `short` | Entero | 16 bits | -32.768 a 32.767 |
| `int` | Entero | 32 bits | -2.147.483.648 a 2.147.483.647 |
| `long` | Entero | 64 bits | ±9,2 trillones |
| `float` | Decimal | 32 bits | — |
| `double` | Decimal | 64 bits | — |
| `char` | Carácter | 16 bits | 0 a 65.535 |
| `boolean` | Sí o no | No especificado | `true` y `false` |

En la práctica, `int` para enteros y `double` para decimales. `long`, cuando `int` se queda corto. `byte`, `short` y `float` sirven sobre todo para ahorrar memoria en arrays muy grandes.

<div class="aviso info">
<p class="aviso-titulo">Primitivos y referencias</p>

Un **primitivo** es el valor en sí. Todo lo demás (`String`, `BigDecimal`, tus clases) son objetos, y la variable guarda una **referencia**: algo parecido a la dirección del objeto. Una referencia puede ser `null`, que significa «ningún objeto»; un primitivo, nunca. `String` no es primitivo, aunque se escriba con comillas y sin `new`.

</div>

### Un `int` da la vuelta sin avisar

Si una cuenta no cabe, no hay error: el resultado sale mal.

```java
IO.println(Integer.MAX_VALUE);       //  2147483647
IO.println(Integer.MAX_VALUE + 1);   // -2147483648
```

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>long</code> no arregla una cuenta hecha con <code>int</code></p>

Guardar el resultado en un `long` no lo arregla, porque la cuenta ya se ha hecho con `int`:

```java
long mal  = 365  * 24 * 60 * 60 * 1000;   //  1471228928
long bien = 365L * 24 * 60 * 60 * 1000;   // 31536000000
```

El primer número tiene que ser `long`: a partir de ahí, toda la cuenta lo es.

</div>

### Dinero: ni `float` ni `double`

`float` y `double` guardan muchos decimales solo de forma aproximada:

```java
IO.println(0.1 + 0.2);                                       // 0.30000000000000004
IO.println(new BigDecimal("0.1").add(new BigDecimal("0.2"))); // 0.3
```

Para importes exactos está `BigDecimal`. No es un primitivo, así que no usa `+` ni `*`, sino métodos: `add`, `multiply`… Fuera de un archivo compacto necesita `import java.math.BigDecimal;`.

<div class="aviso ojo">
<p class="aviso-titulo">Crea los <code>BigDecimal</code> desde un texto</p>

Créalo desde un texto, con comillas. `new BigDecimal(0.1)` parte de un `double` que ya no era exacto, y se queda con el error:

```text
0.1000000000000000055511151231257827021181583404541015625
```

</div>

## Escribir los valores

Un **literal** es un valor escrito tal cual en el código.

| Literal | Tipo |
|---|---|
| `26` | `int` |
| `26L` | `long` |
| `1.5`, `1.2e3` | `double` |
| `1.5f` | `float` |
| `'C'` | `char` |
| `"C"` | `String` |
| `true`, `false` | `boolean` |
| `null` | Cualquier referencia |

Los enteros se pueden escribir también en hexadecimal (`0x1a`) y en binario (`0b11010`). Las dos formas valen 26.

Para leer mejor los números largos, separa los dígitos con guiones bajos: `149_597_870_700L`. Solo valen **entre dos dígitos**: ni al principio, ni al final, ni junto al punto o a la `L`, ni justo detrás de `0x` o `0b`.

<div class="aviso ojo">
<p class="aviso-titulo">Tres trampas de los literales</p>

Los literales tienen tres trampas:

- Un número sin letra es `int`. Si no cabe, no compila aunque la variable sea `long`. `long l = 3_000_000_000;` da:

  ```text
  error: integer number too large
  ```

- Un decimal sin letra es `double`, y no entra en un `float`. `float f = 1.5;` da:

  ```text
  error: incompatible types: possible lossy conversion from double to float
  ```

- Un cero delante cambia el número a base 8 (octal): `032` vale 26, no 32. No pongas ceros para alinear.

</div>

Dentro de un texto, la barra invertida introduce caracteres especiales: `\n` es un salto de línea; `\t`, un tabulador; `\"`, unas comillas, y `\\`, la propia barra.

## Dónde se declara

| Clase de variable | Dónde está | Sin valor inicial |
|---|---|---|
| De instancia | En la clase | Predeterminado |
| De clase (`static`) | En la clase | Predeterminado |
| Local | En un método | **No se puede leer** |
| Parámetro | Entre los paréntesis del método | Lo da quien llama |

Las dos primeras se llaman **campos**. De una variable de instancia hay una copia por objeto; de una de clase, una sola para todos.

El valor predeterminado de un campo es `0` (o `0.0`) para los números, `false` para `boolean`, el carácter número 0 para `char` y `null` para las referencias:

```java
String nombre;
int lecturas;
double maxima;
boolean activa;

void main() {
    IO.println(nombre + " " + lecturas + " " + maxima + " " + activa);
}
```

```text
null 0 0.0 false
```

Fiarse de esos valores se considera mal estilo: mejor escribirlos.

A una variable **local** nadie le da valor, y el compilador no te deja leerla si puede estar vacía:

```java
int precio;
if (esNino) {
    precio = 8;
}
IO.println(precio);   // no compila: si no es niño, no tiene valor
```

```text
error: variable precio might not have been initialized
```

Se arregla con un valor al declararla o asignando en todos los caminos (aquí, con un `else`).

## `var`: que el tipo lo ponga el compilador

En una variable local con valor inicial puedes escribir `var` en lugar del tipo:

```java
var visitantes = 42;                       // int
var precio = new BigDecimal("12.35");      // BigDecimal
var nombres = new ArrayList<String>();     // ArrayList<String>
```

(`ArrayList<String>` es una lista de textos: lo que va entre `<` y `>` dice qué guarda.)

No es una variable «de cualquier tipo». El tipo se decide al compilar y ya no cambia:

```java
var visitantes = 42;
visitantes = "muchos";   // no compila
```

```text
error: incompatible types: String cannot be converted to int
```

| Sitio | ¿Vale `var`? |
|---|---|
| Variable local con valor inicial | ✅ |
| Variable de un `for` | ✅ |
| Campo | — |
| Parámetro de un método | — |
| Tipo que devuelve un método | — |

Necesita un valor del que sacar el tipo, así que tampoco compilan `var a;` ni `var b = null;`. Úsalo cuando el tipo se vea a la derecha; si hay que adivinarlo, escríbelo.

## Constantes: `final`

Una variable `final` solo recibe valor una vez:

```java
final int planetas = 8;
planetas = 9;   // no compila
```

```text
error: cannot assign a value to final variable planetas
```

Una **constante** de la clase es un campo `static final`. Por convención, su nombre va en mayúsculas:

```java
static final int DIAS_POR_SEMANA = 7;
```

## Los nombres

Un nombre lleva letras, dígitos, `_` y `$`, no puede empezar por un dígito y no puede ser una palabra reservada, como `class` o `int`. Mayúsculas y minúsculas cuentan: `edad` y `Edad` son dos variables distintas.

Eso es lo que obliga el compilador. Por convención:

| Qué | Cómo | Ejemplo |
|---|---|---|
| Variable | Minúscula y mayúsculas internas | `distanciaMedia` |
| Constante | Mayúsculas y `_` | `DISTANCIA_MEDIA` |

El `$` no se usa, y las palabras van enteras: `velocidad` mejor que `v`.

## `_`: lo que no se va a usar

A veces Java te obliga a declarar una variable que no te interesa. Desde Java 22 puedes llamarla `_`:

```java
try {
    Integer.parseInt(texto);
    return true;
} catch (NumberFormatException _) {
    return false;
}
```

<div class="aviso info">
<p class="aviso-titulo">Qué hace este código</p>

`Integer.parseInt` convierte un texto en número. Si el texto no es un número, lanza una **excepción**, un aviso de error que salta al bloque `catch`. El `catch` exige ponerle un nombre a la excepción aunque aquí no se use; con `_` se ve que es a propósito.

</div>

Lo que se llama `_` no se puede leer después. Vale en variables locales con valor inicial, en los bucles `for` (capítulo 06), en `catch` y en las lambdas (funciones sin nombre, que son de otro curso); no vale en campos ni en parámetros de método.

<div class="aviso info">
<p class="aviso-titulo">Más allá del examen 1Z0-830</p>

`_` como nombre de variable es definitivo desde **Java 22**. En Java 21, el del examen, solo se podía activar como prueba. `var` sí entra: es de Java 10.

</div>

## Práctica

Los datos de un planetario: distancias enormes, un reloj en milisegundos y una taquilla que no puede perder ni un céntimo.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java` la clase `Planetario`, en el paquete `dev.javacadabra.practicas.fundamentos.cap02`.
- [ ] Declara dos constantes de la clase (`static final`), con guiones bajos cada tres dígitos: `DISTANCIA_LUNA_KM`, de tipo `int`, con 384400, y `DISTANCIA_SOL_M`, de tipo `long`, con 149597870700.
- [ ] Declara tres campos sin `static` y sin valor inicial: `int visitantes`, `boolean abierto` y `String guia`.
- [ ] Escribe `String ficha()`, que devuelva la guía, los visitantes y si está abierto, separados por `" / "`. Antes de seguir, piensa qué saldrá en un planetario recién creado.
- [ ] Escribe `static long milisegundosEn365Dias()`, que haga la cuenta con una multiplicación. Tiene que dar 31536000000.
- [ ] Escribe `static BigDecimal importe(int entradas)`, con su `import`. Cada entrada cuesta 12.35: guarda el precio en una variable con `var` y multiplícalo por `BigDecimal.valueOf(entradas)`.
- [ ] Copia este método en `Planetario` y cambia el nombre de la excepción por `_`:

  ```java
  static boolean esNumero(String texto) {
      try {
          Integer.parseInt(texto);
          return true;
      } catch (NumberFormatException e) {
          return false;
      }
  }
  ```

- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

En un planetario recién creado, `ficha()` devuelve `null / 0 / false`.

```java
package dev.javacadabra.practicas.fundamentos.cap02;

import java.math.BigDecimal;

/** Los datos de un planetario: distancias, tiempo, visitantes y taquilla. */
public class Planetario {

    static final int DISTANCIA_LUNA_KM = 384_400;
    static final long DISTANCIA_SOL_M = 149_597_870_700L;

    int visitantes;
    boolean abierto;
    String guia;

    String ficha() {
        return guia + " / " + visitantes + " / " + abierto;
    }

    static long milisegundosEn365Dias() {
        return 365L * 24 * 60 * 60 * 1000;
    }

    static BigDecimal importe(int entradas) {
        var precio = new BigDecimal("12.35");
        return precio.multiply(BigDecimal.valueOf(entradas));
    }

    static boolean esNumero(String texto) {
        try {
            Integer.parseInt(texto);
            return true;
        } catch (NumberFormatException _) {
            return false;
        }
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué <code>long ms = 365 * 24 * 60 * 60 * 1000;</code> da un resultado absurdo?</summary>

Todos los números son `int`, así que la cuenta se hace en `int` y se desborda antes de guardarse en el `long`. Se arregla con `365L`.

</details>

<details class="aviso pregunta">
<summary>¿Qué imprime un campo <code>String</code> sin inicializar? ¿Y una variable local <code>String</code> sin inicializar?</summary>

El campo, `null`. La variable local no llega a imprimir nada: no compila.

</details>

<details class="aviso pregunta">
<summary>¿Compila <code>float precio = 9.99;</code>?</summary>

No. `9.99` es `double` y no entra en un `float`. Sería `9.99f`, y para un precio de verdad, `new BigDecimal("9.99")`.

</details>

<details class="aviso pregunta">
<summary>Después de <code>var n = 1;</code>, ¿puedes escribir <code>n = &quot;uno&quot;;</code>?</summary>

No. `n` es `int` desde que se declara; `var` solo te ahorra escribirlo.

</details>

<details class="aviso pregunta">
<summary>¿Cuánto vale <code>010</code>?</summary>

Ocho. El cero delante indica octal.

</details>

<details class="aviso pregunta">
<summary>¿Cuál de estos no compila: <code>1_000</code>, <code>1__000</code>, <code>1000_</code>?</summary>

`1000_`. Los guiones bajos van entre dígitos, los que quieras seguidos.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `int` / `long` | Enteros: 32 y 64 bits |
| `double` | Decimales, no exactos |
| `new BigDecimal("9.99")` | Importe exacto |
| `365L * 24` | Cuenta en long |
| `1_000_000` | Número legible |
| `0x1a` / `0b11010` | Hexadecimal / binario |
| `var x = …;` | Local, tipo deducido |
| `final int x = 8;` | Un solo valor |
| `static final int MAX` | Constante de la clase |
| `catch (Exception _)` | Variable sin usar (22) |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Crear variables y darles nombre](https://dev.java/learn/language/constructs/basics/variables/)
- [Crear variables de tipos primitivos en tus programas](https://dev.java/learn/language/constructs/basics/primitive-types/)
- [Usar el identificador de tipo var](https://dev.java/learn/language/constructs/basics/using-var/)
- [JEP 286: Inferencia de tipos de variables locales](https://openjdk.org/jeps/286)
- [JEP 456: Variables y patrones sin nombre](https://openjdk.org/jeps/456)
- En inglés: [JLS 3.10.1, literales enteros](https://docs.oracle.com/javase/specs/jls/se25/html/jls-3.html#jls-3.10.1) (octales) y [JLS 4.2.2, operaciones con enteros](https://docs.oracle.com/javase/specs/jls/se25/html/jls-4.html#jls-4.2.2) (el desbordamiento no avisa).
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
