---
title: "Arrays"
description: "Guardar muchos valores del mismo tipo en una sola variable: crear un array, recorrerlo, copiarlo, compararlo y ordenarlo, y arrays de arrays con filas de distinta longitud."
sidebar: {"order": 7, "label": "07 · Arrays", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Crear un array vacío o con sus valores, y qué contiene al empezar.
- Recorrerlo sin salirte.
- Por qué asignar un array a otra variable no lo copia, y cómo copiarlo.
- Ordenar, buscar, rellenar y comparar con la clase `Arrays`.
- Usar arrays de arrays, con filas de distinta longitud.

</div>

## Muchos valores, una variable

Un **array** guarda un número **fijo** de valores del mismo tipo, uno detrás de otro. Ya conoces uno: el `String[] args` de `main`.

```java
int[] tiempos = {58, 52, 61};
IO.println(tiempos[0]);       // 58
tiempos[0] = 57;              // cambia el primero
IO.println(tiempos.length);   // 3
```

- Cada valor es un **elemento**, y su posición es el **índice**.
- El primer índice es **0**, así que el último es `length - 1`.
- `length` dice cuántos hay. Va **sin paréntesis**: en un array es un dato, no un método. En un `String` sí es un método, `nombre.length()`.

El tipo es `int[]`, «array de `int`». El tamaño no forma parte del tipo: a la misma variable le puedes dar después un array más largo. Lo que no puede cambiar es la longitud de un array ya creado.

## Crearlo

| Sabes | Escribes |
|---|---|
| Los valores | `int[] t = {58, 52, 61};` |
| Solo cuántos | `int[] t = new int[3];` |
| Los valores, sin declarar a la vez | `t = new int[] {58, 52, 61};` |

Con `new int[3]`, los elementos empiezan con el valor predeterminado de su tipo, igual que los campos: `0`, `0.0`, `false` o `null`. Vale también si el array es una variable local.

```java
String[] nadadores = new String[2];
IO.println(nadadores[1]);   // null
```

La forma corta, solo con llaves, únicamente sirve **al declarar** la variable, y con el tipo escrito. Con `var t = {1, 2};` sale:

```text
error: cannot infer type for local variable t
  (array initializer needs an explicit target-type)
```

<div class="aviso ojo">
<p class="aviso-titulo">El tamaño y los valores no van juntos</p>

`new int[2] {1, 2}` no compila: el tamaño ya lo dicen los valores.

```text
error: array creation with both dimension expression and initialization is illegal
```

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>int[] a, b</code> y <code>int c[], d</code> no son lo mismo</p>

Los corchetes también se pueden poner detrás del nombre, y al examen le gusta mezclarlos. Junto al tipo valen para todas las variables; detrás de un nombre, solo para ese:

```java
int[] a, b;   // dos arrays
int c[], d;   // un array y un int
```

Ponlos siempre junto al tipo.

</div>

## Recorrerlo

Con el `for` de recorrer, si solo quieres los valores; con el de contar, si necesitas la posición o vas a cambiarlos:

```java
for (int tiempo : tiempos) {
    IO.println(tiempo);
}

for (int i = 0; i < tiempos.length; i++) {
    tiempos[i] += 1;   // un segundo más a cada uno
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>&lt;=</code>, la última vuelta se sale</p>

La condición es `i < tiempos.length`. Con `<=`, la última vuelta se sale. Compila, y falla al ejecutarse:

```text
java.lang.ArrayIndexOutOfBoundsException: Index 3 out of bounds for length 3
```

</div>

## Dos variables, un solo array

Un array es un objeto, así que la variable no lo contiene: guarda una **referencia** a él. Al asignarla, se copia la referencia y no el array:

```java
int[] salida = {58, 52, 61};
int[] otra = salida;
otra[0] = 99;
IO.println(salida[0]);   // 99
```

<pre class="mermaid">flowchart LR
  S[&quot;salida&quot;] --&gt; A[&quot;99 · 52 · 61&quot;]
  O[&quot;otra&quot;] --&gt; A
  C[&quot;copia&quot;] --&gt; B[&quot;58 · 52 · 61&quot;]</pre>

*`salida` y `otra` llevan al mismo array. Una copia hecha antes del cambio tiene el suyo.*

Para tener otro de verdad, cópialo. Los métodos están en la clase `Arrays`, que en una clase normal necesita `import java.util.Arrays;`:

| Llamada, con `t` = 58, 52, 61 | Da |
|---|---|
| `Arrays.copyOf(t, 3)` | 58, 52, 61 |
| `Arrays.copyOf(t, 2)` | 58, 52 |
| `Arrays.copyOf(t, 5)` | 58, 52, 61, 0, 0 |
| `Arrays.copyOfRange(t, 1, 3)` | 52, 61 |

En `copyOfRange`, el primer índice se incluye y el último no. `t.clone()` copia el array entero. Si el destino ya existe, `System.arraycopy(origen, 1, destino, 0, 2)` copia 2 elementos: los lee desde el índice 1 y los deja desde el 0.

## Ver y comparar

Un array no sabe escribirse ni compararse por su contenido:

```java
int[] a = {1, 2, 3};
int[] b = {1, 2, 3};
IO.println(a);                     // [I@1dbd16a6
IO.println(a == b);                // false
IO.println(a.equals(b));           // false
IO.println(Arrays.toString(a));    // [1, 2, 3]
IO.println(Arrays.equals(a, b));   // true
```

`==` y `a.equals(b)` preguntan si son **el mismo** array. `Arrays.equals` mira si tienen los mismos valores en el mismo orden. Lo que sale con `println(a)` es el tipo (`[I`, array de `int`) y un número que puede cambiar cada vez.

## Ordenar, rellenar y buscar

```java
int[] t = {40, 10, 30};
Arrays.sort(t);                              // cambia t: 10, 30, 40
IO.println(Arrays.binarySearch(t, 30));      // 1, su índice
Arrays.fill(t, 0);                           // 0, 0, 0
```

<div class="aviso ojo">
<p class="aviso-titulo"><code>Arrays.sort</code> cambia el array que le das</p>

`Arrays.sort` no devuelve un array nuevo: **ordena el que le das**. Si necesitas el orden original, ordena una copia.

</div>

`binarySearch` busca muy rápido, pero **solo en un array ya ordenado**. Sin ordenar, el resultado no vale nada. Si no encuentra el valor, da un número negativo: el índice donde habría que insertarlo, cambiado de signo y menos 1. Al buscar 20 en 10, 30, 40, iría en el índice 1, y sale `-2`.

Los textos se ordenan por el código de cada carácter: primero los dígitos, después las mayúsculas y luego las minúsculas. La ñ y las vocales con tilde quedan detrás de la z. Por eso `"10"` va antes que `"9"`:

```java
String[] s = {"b", "A", "a", "10", "9"};
Arrays.sort(s);
IO.println(Arrays.toString(s));   // [10, 9, A, a, b]
```

## Arrays de arrays

Los elementos de un array pueden ser arrays. Se usa para tablas:

```java
int[][] series = {
    {58, 52, 61},
    {55, 57}
};
IO.println(series[0][2]);        // 61: fila 0, posición 2
IO.println(series.length);       // 2: las filas
IO.println(series[1].length);    // 2: lo que hay en la fila 1
```

Cada fila es un array aparte, y **no tienen por qué medir lo mismo**. Pregunta siempre la longitud de cada una:

```java
for (int[] serie : series) {
    for (int tiempo : serie) {
        IO.print(tiempo + " ");
    }
    IO.println();
}
```

| Creación | Qué hay |
|---|---|
| `new int[2][3]` | 2 filas de 3 ceros |
| `new int[2][]` | 2 filas sin crear: `null` |

Con la segunda, creas cada fila cuando sepas su tamaño: `series[0] = new int[4];`. Si la usas antes, falla con una `NullPointerException`.

<div class="aviso ojo">
<p class="aviso-titulo">Los arrays de arrays necesitan los métodos <code>deep</code></p>

Con arrays de arrays, los métodos normales se quedan en la primera capa. Para llegar al fondo están `Arrays.deepToString` y `Arrays.deepEquals`. Y `clone()` copia la lista de filas, no las filas: si cambias un número en la copia, cambia también en el original.

</div>

## Cuándo no usar un array

Como su longitud es fija, no puedes añadir ni quitar elementos. Si los datos crecen, se usan las colecciones, como `ArrayList`, que son de otro curso.

## Práctica

Una competición de natación: quién va primero, en qué calle nada cada uno, los relevos y el plan de entrenamiento.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java` la clase `Natacion`, en el paquete `dev.javacadabra.practicas.fundamentos.cap07`. Todos los métodos son `static`. Los tiempos son segundos: cuanto más bajo, mejor.
- [ ] `int mejor(int[] tiempos)`: el tiempo más bajo. Hay al menos uno. No cambies el orden del array.
- [ ] `int calle(String[] nadadores, String nombre)`: en qué calle nada. El primero del array va por la calle **1**. Si no está, devuelve 0.
- [ ] `int[] podio(int[] tiempos)`: los tres mejores, del más bajo al más alto. Si hay menos de tres, todos. El array que recibes tiene que quedar como estaba. Pista: `Math.min(a, b)` da el menor de dos números.
- [ ] `boolean mismosTiempos(int[] unos, int[] otros)`: si tienen los mismos valores en el mismo orden.
- [ ] `int[] relevos(int[][] equipos)`: cada fila son los tiempos de un equipo. Devuelve la suma de cada uno. No todos tienen los mismos relevistas: con `{{30, 31}, {29, 28, 33}}` da 61 y 90.
- [ ] `int[][] entrenamiento(int dias)`: el día 1 se nada una serie de 100 metros; el 2, dos de 200; el 3, tres de 300… Con 3 devuelve `{{100}, {200, 200}, {300, 300, 300}}`. Rellena cada fila con `Arrays.fill`.
- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

```java
package dev.javacadabra.practicas.fundamentos.cap07;

import java.util.Arrays;

/** Una competición de natación: los tiempos, en segundos, las calles y los entrenamientos. */
public class Natacion {

    static int mejor(int[] tiempos) {
        int mejor = tiempos[0];
        for (int tiempo : tiempos) {
            if (tiempo < mejor) {
                mejor = tiempo;
            }
        }
        return mejor;
    }

    static int calle(String[] nadadores, String nombre) {
        for (int i = 0; i < nadadores.length; i++) {
            if (nadadores[i].equals(nombre)) {
                return i + 1;
            }
        }
        return 0;
    }

    static int[] podio(int[] tiempos) {
        int[] ordenados = Arrays.copyOf(tiempos, tiempos.length);
        Arrays.sort(ordenados);
        return Arrays.copyOf(ordenados, Math.min(3, ordenados.length));
    }

    static boolean mismosTiempos(int[] unos, int[] otros) {
        return Arrays.equals(unos, otros);
    }

    static int[] relevos(int[][] equipos) {
        int[] totales = new int[equipos.length];
        for (int equipo = 0; equipo < equipos.length; equipo++) {
            for (int tiempo : equipos[equipo]) {
                totales[equipo] += tiempo;
            }
        }
        return totales;
    }

    static int[][] entrenamiento(int dias) {
        int[][] plan = new int[dias][];
        for (int i = 0; i < dias; i++) {
            plan[i] = new int[i + 1];
            Arrays.fill(plan[i], (i + 1) * 100);
        }
        return plan;
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuál es el último índice de un array de 10 elementos?</summary>

El 9. Se cuentan desde 0, y `t[10]` lanza `ArrayIndexOutOfBoundsException`.

</details>

<details class="aviso pregunta">
<summary>¿Qué hay en <code>new boolean[2]</code>? ¿Y en <code>new String[2]</code>?</summary>

Dos `false` y dos `null`.

</details>

<details class="aviso pregunta">
<summary>Después de <code>int[] b = a; b[0] = 7;</code>, ¿cuánto vale <code>a[0]</code>?</summary>

7. Las dos variables llevan al mismo array.

</details>

<details class="aviso pregunta">
<summary>¿Cómo compruebas que dos arrays tienen los mismos valores?</summary>

Con `Arrays.equals(a, b)`. Si son arrays de arrays, con `Arrays.deepEquals`.

</details>

<details class="aviso pregunta">
<summary>¿Qué devuelve <code>Arrays.sort(t)</code>?</summary>

Nada: ordena el propio `t`.

</details>

<details class="aviso pregunta">
<summary>En <code>int[][] g = new int[3][];</code>, ¿qué da <code>g[0].length</code>?</summary>

Una `NullPointerException`: hay sitio para tres filas, pero ninguna está creada.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="334" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `int[] t = {5, 2, 9};` | Crear con valores |
| `new int[3]` | Crear con ceros |
| `t[0]` / `t.length` | El primero / cuántos hay |
| `Arrays.toString(t)` | Ver el contenido |
| `Arrays.equals(a, b)` | Comparar el contenido |
| `Arrays.copyOf(t, n)` | Copia con n elementos |
| `Arrays.sort(t)` | Ordena el propio array |
| `Arrays.fill(t, 0)` | Rellenar |
| `new int[2][3]` | Tabla: 2 filas de 3 |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Crear arrays en tus programas](https://dev.java/learn/language/constructs/basics/arrays/)
- En inglés, [JLS 10](https://docs.oracle.com/javase/specs/jls/se25/html/jls-10.html), los arrays (los corchetes detrás del nombre, 10.2), y [la clase Arrays](https://docs.oracle.com/en/java/javase/25/docs/api/java.base/java/util/Arrays.html): qué da `binarySearch` si no encuentra el valor y los métodos `deep`.
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
