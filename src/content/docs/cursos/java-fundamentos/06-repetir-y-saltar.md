---
title: "Repetir y saltar"
description: "Los cuatro bucles y cuándo usar cada uno, bucles dentro de bucles, y cómo cortar o saltar vueltas con break, continue y etiquetas."
sidebar: {"order": 6, "label": "06 · Repetir y saltar", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Elegir entre `while`, `do … while`, `for` y el `for` de recorrer.
- Leer las tres partes de un `for` y saber cuándo se ejecuta cada una.
- Poner un bucle dentro de otro.
- Terminar un bucle con `break` y saltar una vuelta con `continue`.
- Salir de dos bucles a la vez con una etiqueta.

</div>

## `while`: mientras se cumpla

```java
int litros = 10;
while (litros >= 3) {
    litros -= 3;
    IO.println("Quedan " + litros);
}
```

```text
Quedan 7
Quedan 4
Quedan 1
```

La condición se mira **antes** de cada vuelta. Si no se cumple la primera vez, no se da ninguna.

Algo dentro del bucle tiene que acercar el final. Sin la línea `litros -= 3`, no terminaría nunca: es un **bucle infinito**. En la terminal se corta con `Ctrl+C`.

## `do … while`: al menos una vez

```java
String clave;
do {
    clave = IO.readln("Clave de lanzamiento: ");
} while (!clave.equals("ignición"));
```

Aquí la condición se mira **después**, así que siempre hay una vuelta. Es lo que quieres cuando primero hay que hacer algo y luego ver si se repite. Lleva un `;` al final.

La variable `clave` se declara fuera porque lo que se declara dentro de las llaves no existe en la condición.

## `for`: contar

```java
for (int i = 0; i < 3; i++) {
    IO.println("Vuelta " + i);   // 0, 1 y 2
}
```

Entre los paréntesis hay tres partes, separadas por `;`:

| Parte | En el ejemplo | Cuándo |
|---|---|---|
| Inicio | `int i = 0` | Una vez, al empezar |
| Condición | `i < 3` | Antes de cada vuelta |
| Paso | `i++` | Después de cada vuelta |

Para contar hacia atrás, se cambian las tres: `for (int i = 3; i > 0; i--)`.

La variable del inicio solo existe dentro del `for`. Si la usas después, el compilador no la encuentra (`cannot find symbol`). Si la necesitas fuera, declárala antes.

Las tres partes son opcionales. `for (;;)` no tiene condición y se repite siempre, igual que `while (true)`. También puede haber varias variables del mismo tipo:

```java
for (int i = 0, j = 10; i < j; i += 3, j -= 3) {
    IO.println(i + " " + j);   // 0 10, y después 3 7
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>;</code> tras los paréntesis deja el bucle vacío</p>

Un `;` detrás de los paréntesis deja el bucle vacío, y el bloque se ejecuta una sola vez, al final:

```java
int vueltas = 0;
for (int i = 0; i < 3; i++); {
    vueltas++;
}
IO.println(vueltas);   // 1, no 3
```

</div>

<div class="aviso ojo">
<p class="aviso-titulo">No cuentes vueltas con <code>double</code></p>

No cuentes con `double`. `for (double x = 0; x < 1; x += 0.1)` da **11** vueltas, no 10: como 0.1 no es exacto, la suma se queda un pelo por debajo de 1. Cuenta con `int` y divide dentro.

</div>

## `for` para recorrer

Para pasar por todos los elementos de un array (o de una colección, que son de otro curso) hay una forma más corta, el ***for* mejorado**:

```java
void main(String[] args) {
    for (String etapa : args) {
        IO.println("Etapa " + etapa);
    }
}
```

Se lee «para cada `etapa` de `args`». No hay índice que calcular mal, y por eso conviene usarlo siempre que se pueda. Si necesitas la posición, usa el `for` de contar.

Asignar algo a `etapa` no cambia el array: es una variable aparte con una copia del valor. Los arrays son el capítulo siguiente.

## Un bucle dentro de otro

Por cada vuelta del de fuera, el de dentro da todas las suyas:

```java
for (int fila = 1; fila <= 3; fila++) {
    for (int i = 0; i < fila; i++) {
        IO.print("*");
    }
    IO.println();
}
```

```text
*
**
***
```

## `break` y `continue`

`break` **termina** el bucle. `continue` termina solo **esta vuelta** y pasa a la siguiente:

```java
for (int i = 1; i <= 5; i++) {
    if (i == 2) {
        continue;   // el 2 se salta
    }
    if (i == 4) {
        break;      // en el 4 se acaba
    }
    IO.println(i);  // 1 y 3
}
```

En un `for`, después de un `continue` se ejecuta el paso (`i++`). En un `while` no hay paso.

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>continue</code> puede dejar el <code>while</code> sin fin</p>

En un `while`, un `continue` puede saltarse la línea que hace avanzar el bucle, y no termina nunca:

```java
int i = 1;
while (i <= 5) {
    if (i == 2) {
        continue;   // i se queda en 2 para siempre
    }
    i++;
}
```

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Dentro de un <code>switch</code>, <code>break</code> no sale del bucle</p>

Dentro de un `switch`, `break` termina el `switch`, no el bucle que lo rodea. `continue` sí actúa sobre el bucle.

</div>

`return` también corta un bucle, porque termina el método entero.

## Etiquetas: salir de dos bucles

`break` solo sale del bucle más cercano. Para salir también del de fuera, se le pone un nombre, la **etiqueta**, y se dice en el `break`:

```java
buscar:
for (int a = 1; a <= 5; a++) {
    for (int b = 1; b <= 5; b++) {
        if (a * b == 12) {
            IO.println(a + "x" + b);   // 3x4
            break buscar;              // termina los dos
        }
    }
}
IO.println("Sigue aquí");
```

`break buscar` no vuelve a la etiqueta: sigue **después** del bucle que la lleva. `continue buscar` salta a la siguiente vuelta del bucle de fuera.

Se usan poco. Muchas veces queda más claro sacar los bucles a un método y salir con `return`.

## Código al que no se llega

Java no compila si ve una línea que no se puede ejecutar nunca:

```java
while (true) {
    IO.println("Orbitando");
}
IO.println("Aterrizando");   // no compila
```

```text
error: unreachable statement
```

Pasa lo mismo con lo que va justo detrás de un `break`, un `continue` o un `return`, y con el cuerpo de `while (false)`. Al examen le gusta la excepción: **`if (false)` sí compila**.

## Cuál usar

| Quieres | Usa |
|---|---|
| Recorrerlo todo | `for (T x : datos)` |
| Contar, o saber la posición | `for (int i = 0; …)` |
| Repetir hasta que pase algo | `while` |
| Lo mismo, pero con una vuelta como mínimo | `do … while` |

## Práctica

Un cohete: la cuenta atrás, el combustible, las etapas y la torre de lanzamiento.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java` la clase `Cohete`, en el paquete `dev.javacadabra.practicas.fundamentos.cap06`. Todos los métodos son `static`. Para construir un texto, empieza con `String texto = "";` y ve añadiendo con `+=`.
- [ ] `String cuentaAtras(int desde)`, con `for`. Con 3 devuelve `"3 2 1 ¡Despegue!"`, y con 0, `"¡Despegue!"`.
- [ ] `int dias(int litros, int gasto)`, con `while`: cuántos días enteros dura el combustible si cada día se gastan `gasto` litros. Con 10 y 3, son 3. `gasto` siempre es mayor que 0. Hazlo restando, sin dividir.
- [ ] `int cifras(int numero)`, con `do … while`: cuántas cifras tiene. Con 1000 son 4; con -25, 2, y con 0, 1. Pista: `numero /= 10` quita la última.
- [ ] `int sumarEtapas(int etapas, int averiada)`: suma los números de 1 a `etapas` y se salta el de la averiada con `continue`. Con 5 y 3 da 12.
- [ ] `String torre(int altura)`, con un bucle dentro de otro: devuelve el triángulo de asteriscos. Cada fila termina en `\n`, también la última: con 2 es `"*\n**\n"`.
- [ ] `String codigo(int limite, int producto)`: busca dos números de 1 a `limite` que multiplicados den `producto`, y devuelve la **primera** pareja. Con 5 y 12 es `"3x4"`, no `"4x3"`. Si no hay ninguna, `"ninguno"`. Sal de los dos bucles con `break` y una etiqueta.
- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

```java
package dev.javacadabra.practicas.fundamentos.cap06;

/** Un cohete: la cuenta atrás, el combustible, las etapas y la torre de lanzamiento. */
public class Cohete {

    static String cuentaAtras(int desde) {
        String texto = "";
        for (int i = desde; i > 0; i--) {
            texto += i + " ";
        }
        return texto + "¡Despegue!";
    }

    static int dias(int litros, int gasto) {
        int dias = 0;
        while (litros >= gasto) {
            litros -= gasto;
            dias++;
        }
        return dias;
    }

    static int cifras(int numero) {
        int cifras = 0;
        do {
            numero /= 10;
            cifras++;
        } while (numero != 0);
        return cifras;
    }

    static int sumarEtapas(int etapas, int averiada) {
        int suma = 0;
        for (int i = 1; i <= etapas; i++) {
            if (i == averiada) {
                continue;
            }
            suma += i;
        }
        return suma;
    }

    static String torre(int altura) {
        String dibujo = "";
        for (int fila = 1; fila <= altura; fila++) {
            for (int i = 0; i < fila; i++) {
                dibujo += "*";
            }
            dibujo += "\n";
        }
        return dibujo;
    }

    static String codigo(int limite, int producto) {
        String encontrado = "ninguno";
        buscar:
        for (int a = 1; a <= limite; a++) {
            for (int b = 1; b <= limite; b++) {
                if (a * b == producto) {
                    encontrado = a + "x" + b;
                    break buscar;
                }
            }
        }
        return encontrado;
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuántas vueltas da <code>for (int i = 0; i &lt;= 5; i++)</code>?</summary>

Seis: de 0 a 5, los dos incluidos.

</details>

<details class="aviso pregunta">
<summary>¿Qué bucle ejecuta su cuerpo al menos una vez?</summary>

`do … while`, porque mira la condición al final.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>break</code> y <code>continue</code>?</summary>

`break` termina el bucle. `continue` termina la vuelta y pasa a la siguiente.

</details>

<details class="aviso pregunta">
<summary>Tras <code>break buscar;</code>, ¿por dónde sigue el programa?</summary>

Por la línea que va después del bucle etiquetado. No vuelve a la etiqueta.

</details>

<details class="aviso pregunta">
<summary>¿Compila <code>while (false) { … }</code>? ¿Y <code>if (false) { … }</code>?</summary>

El `while` no: su cuerpo no se puede alcanzar. El `if` sí, como excepción.

</details>

<details class="aviso pregunta">
<summary>¿Puedes usar la <code>i</code> de un <code>for</code> después del bucle?</summary>

No, si la has declarado en el propio `for`. Hay que declararla antes.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `while (cond) { … }` | Cero o más vueltas |
| `do { … } while (cond);` | Al menos una vuelta |
| `for (int i=0; i<n; i++)` | Contar |
| `for (var x : datos)` | Recorrer todo |
| `break` / `continue` | Termina / salta la vuelta |
| `fuera: for (…)` | Pone una etiqueta |
| `break fuera;` | Sale de los dos |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Sentencias de control de flujo](https://dev.java/learn/language/constructs/basics/controlling-flow/)
- En inglés, [JLS 14](https://docs.oracle.com/javase/specs/jls/se25/html/jls-14.html): el `for` (14.14), `break` y `continue` (14.15 y 14.16) y el código inalcanzable (14.22).
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
