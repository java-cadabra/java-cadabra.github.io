---
title: "Operadores"
description: "Qué se calcula primero, la división entera y el resto, ++ delante o detrás, comparar, el cortocircuito de && y ||, el operador ?: y los bits."
sidebar: {"order": 3, "label": "03 · Operadores", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- En qué orden se calcula una expresión, y cuándo poner paréntesis.
- Qué hacen `/` y `%` con enteros, también con negativos.
- La diferencia entre `i++` y `++i`.
- Por qué `&&` te protege de un `null` y `&` no.
- Guardar varias opciones en los bits de un número.

</div>

## Cuentas con enteros

`+`, `-` y `*` hacen lo que esperas. Con dos enteros, `/` da un entero, sin decimales, y `%` da el **resto**:

```java
IO.println(7 / 2);     // 3
IO.println(7 % 2);     // 1
IO.println(7 / 2.0);   // 3.5: basta con que uno sea double
```

Juntos sirven para repartir. 125 minutos son `125 / 60` horas (2) y `125 % 60` minutos (5).

Con negativos, la división recorta hacia el cero y el resto lleva el signo del **primer** número:

| Expresión | Vale |
|---|---|
| `-7 / 2` | `-3` |
| `-7 % 2` | `-1` |
| `7 % -2` | `1` |

<div class="aviso ojo">
<p class="aviso-titulo"><code>n % 2 == 1</code> falla con los negativos</p>

Para saber si un número es impar, `n % 2 == 1` falla con los negativos: `-7 % 2` es `-1`. Compara con cero: `n % 2 != 0`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Dividir un entero entre cero compila, pero falla</p>

Dividir un entero entre cero compila, pero falla al ejecutarse:

```text
Exception in thread "main" java.lang.ArithmeticException: / by zero
```

Con `double` no hay error: `5.0 / 0` da `Infinity` (infinito) y `0.0 / 0` da `NaN`, que significa «no es un número».

</div>

### `+` también une textos

Si uno de los dos lados es un texto, `+` los une. Se lee de izquierda a derecha, y eso cambia el resultado:

```java
IO.println("Total: " + 1 + 2);     // Total: 12
IO.println("Total: " + (1 + 2));   // Total: 3
IO.println(1 + 2 + " euros");      // 3 euros
```

En la primera línea, `"Total: " + 1` ya es un texto, así que el 2 se pega detrás.

## Asignar

`=` guarda en la izquierda lo que vale la derecha. Se puede combinar con una cuenta:

| Corto | Equivale a |
|---|---|
| `x += 5` | `x = x + 5` |
| `x -= 5` | `x = x - 5` |
| `x *= 5` | `x = x * 5` |
| `x /= 5` | `x = x / 5` |
| `x %= 5` | `x = x % 5` |

La equivalencia tiene letra pequeña cuando los tipos son distintos: es del capítulo siguiente.

Una asignación también **vale** algo, lo que se ha guardado. Por eso se puede encadenar, de derecha a izquierda: `x = y = 7` pone 7 en las dos.

## `i++` y `++i`

Los dos suman 1 a la variable. Cambia lo que vale la expresión: `i++` da el valor **de antes**; `++i`, el **de después**.

```java
int i = 3;
IO.println(i++);   // 3, y ahora i es 4
IO.println(i);     // 4
IO.println(++i);   // 5
```

Sueltos en una línea, da igual cuál uses. `--` funciona igual, restando.

Al examen le gusta mezclarlos en la misma expresión. La regla es que primero se calcula el lado izquierdo entero y después el derecho:

```java
int a = 2;
IO.println(a++ * a);   // 6
```

`a++` vale 2 y deja `a` en 3; después, `2 * 3`. En tu código, evítalo: una línea para cada cosa.

<div class="aviso ojo">
<p class="aviso-titulo"><code>n = n++</code> no hace nada</p>

`n++` da el valor de antes, suma 1, y la asignación vuelve a guardar el valor de antes. Escribe solo `n++`.

</div>

## Comparar

`==`, `!=`, `<`, `<=`, `>` y `>=` dan un `boolean`.

<div class="aviso ojo">
<p class="aviso-titulo"><code>=</code> asigna y <code>==</code> compara</p>

En la condición de un `if` (lo que decide si se hace algo), con números el compilador te avisa si te equivocas:

```text
error: incompatible types: int cannot be converted to boolean
```

Con `boolean` no avisa: `if (abierto = true)` compila, cambia `abierto` y se cumple siempre. Escribe `if (abierto)`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>==</code> no compara el contenido de los objetos</p>

Con objetos, `==` pregunta si son **el mismo objeto**, no si contienen lo mismo:

```java
String a = "Ana";
String b = new String("Ana");
IO.println(a == b);        // false
IO.println(a.equals(b));   // true
```

Los textos se comparan con `equals`, un método (una operación que se le pide al objeto, con un punto). A veces `==` da `true` con dos textos iguales, porque Java reutiliza los que escribes entre comillas; no te fíes.

</div>

Con `double` tampoco es de fiar: `0.1 + 0.2 == 0.3` da `false`.

`instanceof` pregunta si un objeto es de una clase: `x instanceof String` es `true` si `x` guarda un texto. Con `null` siempre da `false`.

## Unir condiciones

| Operador | Se cumple si |
|---|---|
| `a && b` | Se cumplen las dos |
| `a \|\| b` | Se cumple alguna |
| `!a` | No se cumple `a` |
| `a ^ b` | Se cumple solo una |

`&&` y `||` hacen **cortocircuito**: si con la primera ya se sabe el resultado, la segunda ni se mira. Por eso esto es seguro:

```java
matricula != null && !matricula.isEmpty()   // isEmpty(): ¿está vacío el texto?
```

Si `matricula` es `null`, la primera parte es falsa y no se llega a llamar a `isEmpty()`. El orden importa: la pregunta que protege va delante.

<div class="aviso ojo">
<p class="aviso-titulo"><code>&amp;</code> y <code>|</code> miran siempre los dos lados</p>

`&` y `|` también valen con `boolean`, pero **miran siempre los dos lados**. Con `matricula != null & !matricula.isEmpty()` y sin matrícula:

```text
java.lang.NullPointerException: Cannot invoke "String.isEmpty()" because "matricula" is null
```

Maven guarda los nombres de las variables. Si lo ejecutas con `java Archivo.java`, en lugar de `matricula` verás `<local1>` o `<parameter1>`.

</div>

Para saber si un número está entre dos, hacen falta dos comparaciones: `1 < x && x < 10`. Lo de las matemáticas, `1 < x < 10`, no compila.

## Elegir un valor: `? :`

```java
int precio = abonado ? 0 : 6;
```

Se lee: «si es abonado, 0; si no, 6». Es el único operador con tres partes, y por eso se llama **ternario**. Va bien con valores cortos; si hay que hacer algo más que elegir, es mejor un `if`.

## Qué se calcula primero

De más a menos prioridad:

| Grupo | Operadores |
|---|---|
| Detrás | `x++` `x--` |
| Delante | `++x` `--x` `-x` `!` `~` `(tipo)` |
| Multiplicar | `*` `/` `%` |
| Sumar | `+` `-` |
| Desplazar | `<<` `>>` `>>>` |
| Comparar | `<` `<=` `>` `>=` `instanceof` |
| Igualdad | `==` `!=` |
| Bits | `&`, luego `^`, luego `\|` |
| Condiciones | `&&`, luego `\|\|` |
| Ternario | `? :` |
| Asignar | `=` `+=` `-=`… |

A igual prioridad, de izquierda a derecha: `10 - 4 - 3` es 3. El ternario y las asignaciones, al revés, de derecha a izquierda.

Lo que más se olvida es que `&&` va antes que `||`: `true || false && false` da `true`, porque se agrupa como `true || (false && false)`. `(tipo)` es el cast, del capítulo siguiente. No hace falta saberse la tabla para programar: con paréntesis se entiende a la primera.

## Trabajar con bits

Un entero son bits, unos y ceros. Estos operadores los tocan uno a uno. Con 6 (`110`) y 3 (`011`):

| Operador | Bit a 1 si | Resultado |
|---|---|---|
| `6 & 3` | Lo tienen los dos | `010` = 2 |
| `6 \| 3` | Lo tiene alguno | `111` = 7 |
| `6 ^ 3` | Lo tiene solo uno | `101` = 5 |
| `~6` | No lo tenía | -7 |

`~` da la vuelta a los 32 bits del `int`, no solo a los tres que se ven aquí. Por eso sale un negativo: `~n` es siempre `-n - 1`.

Su uso típico es guardar varios «sí o no» en un solo número, con un bit para cada uno:

```java
static final int CUBIERTA  = 0b001;
static final int ELECTRICA = 0b010;
static final int ADAPTADA  = 0b100;

int plaza = CUBIERTA | ADAPTADA;               // 101: las dos opciones
boolean enchufe = (plaza & ELECTRICA) != 0;    // false
```

`|` enciende un bit sin tocar los demás. `&` mira si está encendido.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>&amp;</code>, los paréntesis son obligatorios</p>

Los paréntesis de `(plaza & ELECTRICA) != 0` son obligatorios, porque `!=` va antes que `&`. Sin ellos:

```text
error: bad operand types for binary operator '&'
  first type:  int
  second type: boolean
```

</div>

### Desplazar

| Expresión | Qué hace | Vale |
|---|---|---|
| `5 << 1` | A la izquierda | 10 |
| `20 >> 2` | A la derecha | 5 |
| `-20 >> 2` | Conserva el signo | -5 |
| `-20 >>> 28` | Mete ceros | 15 |

Cada paso a la izquierda multiplica por 2, mientras el resultado quepa. Cada paso a la derecha con `>>` divide entre 2, pero redondeando hacia abajo: `-7 >> 1` es -4 y `-7 / 2` es -3. Con un `int` solo cuentan pasos de 0 a 31: `1 << 32` da la vuelta y vale 1.

## Práctica

Un aparcamiento: cuánto tiempo has estado, en qué planta, quién entra y qué tiene cada plaza.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java` la clase `Aparcamiento`, en el paquete `dev.javacadabra.practicas.fundamentos.cap03`.
- [ ] Escribe `static String duracion(int minutos)`: con 125 devuelve `2 h 5 min`; con 45, `0 h 45 min`.
- [ ] Escribe `static boolean esPlantaImpar(int planta)`. Tiene que valer también en el sótano: la planta -3 es impar.
- [ ] Escribe `static boolean puedeEntrar(String matricula, int libres)`: hace falta una matrícula que no sea `null` ni esté vacía (`isEmpty()`) y que quede alguna plaza libre. Con `null` devuelve `false`, sin fallar.
- [ ] Escribe `static int precio(boolean abonado, int horas)` con `? :`. Un abonado no paga; los demás, 2 euros por hora.
- [ ] Declara el campo `int siguiente = 1;` y escribe `int sacarTicket()`, sin `static`, que devuelva el número del ticket y deje preparado el siguiente. El primero es el 1. Se puede hacer en una línea.
- [ ] Copia las tres constantes `CUBIERTA`, `ELECTRICA` y `ADAPTADA` del ejemplo.
- [ ] Escribe `static int marcar(int plaza, int opcion)`, que añada una opción sin borrar las que había. Marcar dos veces la misma no cambia nada.
- [ ] Escribe `static boolean tiene(int plaza, int opcion)`, que diga si la plaza tiene esa opción.
- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

```java
package dev.javacadabra.practicas.fundamentos.cap03;

/** Un aparcamiento: duraciones, plantas, tickets y las opciones de cada plaza guardadas en bits. */
public class Aparcamiento {

    static final int CUBIERTA = 0b001;
    static final int ELECTRICA = 0b010;
    static final int ADAPTADA = 0b100;

    int siguiente = 1;

    static String duracion(int minutos) {
        return minutos / 60 + " h " + minutos % 60 + " min";
    }

    static boolean esPlantaImpar(int planta) {
        return planta % 2 != 0;
    }

    static boolean puedeEntrar(String matricula, int libres) {
        return matricula != null && !matricula.isEmpty() && libres > 0;
    }

    static int precio(boolean abonado, int horas) {
        return abonado ? 0 : horas * 2;
    }

    int sacarTicket() {
        return siguiente++;
    }

    static int marcar(int plaza, int opcion) {
        return plaza | opcion;
    }

    static boolean tiene(int plaza, int opcion) {
        return (plaza & opcion) != 0;
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué imprime <code>IO.println(&quot;Suma: &quot; + 2 + 3)</code>?</summary>

`Suma: 23`. De izquierda a derecha, `"Suma: " + 2` ya es un texto, y el 3 se pega detrás.

</details>

<details class="aviso pregunta">
<summary>Con <code>int x = 5;</code>, ¿cuánto vale <code>x++ + x</code>?</summary>

11. `x++` vale 5 y deja `x` en 6; después, 5 + 6.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>n % 2 == 1</code> no sirve para saber si <code>n</code> es impar?</summary>

Con los impares negativos el resto es `-1`. Sirve `n % 2 != 0`.

</details>

<details class="aviso pregunta">
<summary>¿Es seguro <code>!texto.isEmpty() &amp;&amp; texto != null</code>?</summary>

No. Con `null` falla en la primera parte, antes de llegar a la pregunta que protege. Hay que ponerlas al revés.

</details>

<details class="aviso pregunta">
<summary>¿Cuánto vale <code>false &amp;&amp; true || true</code>?</summary>

`true`. `&&` va antes: `(false && true) || true`.

</details>

<details class="aviso pregunta">
<summary>¿Cómo sabes si el bit de <code>ADAPTADA</code> está encendido en <code>plaza</code>?</summary>

`(plaza & ADAPTADA) != 0`, con los paréntesis.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="334" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `7 / 2` | División entera: 3 |
| `7 % 2` | Resto: 1 |
| `n % 2 != 0` | Es impar |
| `i++` / `++i` | Valor antes / después |
| `a != null && a.f()` | Protege de null |
| `a.equals(b)` | Compara textos |
| `cond ? x : y` | Elige un valor |
| `(x & BIT) != 0` | Bit encendido |
| `x \| BIT` | Enciende un bit |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Usar operadores en tus programas](https://dev.java/learn/language/constructs/basics/using-operators/)
- [Resumen de operadores](https://dev.java/learn/language/constructs/basics/all-operators/)
- [Expresiones, sentencias y bloques](https://dev.java/learn/language/constructs/basics/expressions-statements-blocks/)
- En inglés, [JLS 15](https://docs.oracle.com/javase/specs/jls/se25/html/jls-15.html): orden de evaluación (15.7), división y resto (15.17), desplazamientos (15.19), igualdad de objetos (15.21.3) y operador ternario (15.25).
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
