---
title: "Métodos"
description: "Qué recibe y qué devuelve un método, por qué los argumentos se copian, varios métodos con el mismo nombre y argumentos variables, con el orden en que el compilador elige."
sidebar: {"order": 9, "label": "09 · Métodos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Las partes de un método y cuáles forman su firma.
- Qué exige el compilador con `return`.
- Por qué un método no puede cambiar tu variable, pero sí tu objeto.
- Escribir varios métodos con el mismo nombre, y cuál se elige.
- Recibir cualquier número de argumentos con `...`.

</div>

## Las partes de un método

```java
static int precio(int raciones, boolean aDomicilio) {
    return raciones * 3 + (aDomicilio ? 5 : 0);
}
```

| Parte | Aquí | ¿Obligatoria? |
|---|---|---|
| Modificadores | `static` | — |
| Tipo que devuelve | `int` | ✅ |
| Nombre | `precio` | ✅ |
| Parámetros | `(int raciones, boolean aDomicilio)` | ✅ los paréntesis |
| Cuerpo | `{ … }` | ✅ |

La **firma** es el nombre y los tipos de los parámetros, en orden: `precio(int, boolean)`. Ni el tipo que devuelve ni los nombres de los parámetros forman parte de ella.

<div class="aviso info">
<p class="aviso-titulo">Parámetro y argumento</p>

El **parámetro** es la variable que declaras en el método, `raciones`. El **argumento** es el valor que le das al llamarlo: el `8` de `precio(8, true)`.

</div>

Los **modificadores** son palabras que van delante y cambian cómo se usa: `static`, o `public`, que verás en el capítulo 11.

## Devolver un valor

`return` termina el método y da el resultado. Si el método es `void`, no devuelve nada; ahí `return;`, a secas, sirve para salir antes.

Si no es `void`, **todos los caminos** tienen que acabar devolviendo algo:

```java
static String tamano(int raciones) {
    if (raciones > 10) {
        return "grande";
    }
}   // no compila: ¿y si son 10 o menos?
```

```text
error: missing return statement
```

El valor tiene que caber en el tipo declarado, con las mismas reglas que una asignación.

## Los argumentos se copian

Java pasa los argumentos **por valor**: el parámetro es una variable nueva que recibe una copia. Cambiarlo no toca la variable de quien llama:

```java
static void subir(int precio) {
    precio = 99;
}

void main() {
    int precio = 18;
    subir(precio);
    IO.println(precio);   // 18
}
```

Con un objeto o un array también se copia el valor de la variable, pero ese valor es una **referencia**. El método recibe otra referencia **al mismo objeto**. Por eso lo que cambie dentro del objeto se ve fuera:

```java
static void poner(int[] cajas) {
    cajas[0] = 7;                // se ve fuera
    cajas = new int[] {0, 0};    // no se ve fuera
    cajas[1] = 5;                // cambia el array nuevo
}

void main() {
    int[] cajas = {1, 2};
    poner(cajas);
    IO.println(Arrays.toString(cajas));   // [7, 2]
}
```

| Dentro del método | ¿Se nota fuera? |
|---|---|
| Dar otro valor al parámetro | — |
| Cambiar el objeto al que lleva | ✅ |

Si quieres que quien llama tenga un valor nuevo, haz que el método lo devuelva (`static int subir(int precio)`) y guárdalo: `precio = subir(precio);`.

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>String</code> no se modifica: guarda el resultado</p>

Un `String` también es un objeto, pero no se puede cambiar. `texto.toUpperCase()` no lo modifica: devuelve otro. Si no guardas el resultado, no pasa nada.

</div>

Un parámetro `final` no puede recibir otro valor dentro del método. No protege al objeto: con `final int[] cajas`, `cajas[0] = 7` sigue valiendo.

## Mismo nombre, distintos parámetros

En una clase puede haber varios métodos con el mismo nombre si cambia la lista de parámetros. Se llama **sobrecarga**:

```java
static int precio(int raciones) { … }
static int precio(int raciones, boolean aDomicilio) { … }
static int precio(String sabor) { … }
```

El compilador elige por el número y el tipo de los argumentos. Ya la usas: `IO.println` acepta con argumento o sin él.

<div class="aviso ojo">
<p class="aviso-titulo">Cambiar solo el tipo que devuelve no es sobrecargar</p>

El tipo que devuelve no cuenta. Dos métodos con la misma firma no compilan, aunque devuelvan cosas distintas:

```text
error: method precio(int) is already defined in class Pasteleria
```

</div>

Úsala solo si los métodos hacen lo mismo con datos distintos. Si hacen cosas diferentes, dales nombres diferentes.

## Un número cualquiera de argumentos

Con tres puntos detrás del tipo, el método acepta los argumentos que quieras, también ninguno. Se llaman **argumentos variables** o *varargs*:

```java
static int total(int... precios) {
    int suma = 0;
    for (int precio : precios) {
        suma += precio;
    }
    return suma;
}
```

```java
total();                       // 0
total(24, 18, 3);              // 45
total(new int[] {24, 18});     // 42: también vale un array
```

Dentro, `precios` es un array normal. Sin argumentos, es un array vacío, no `null`.

- Solo puede haber uno, y tiene que ser **el último** parámetro.
- Para el compilador es un array: `total(int[] p)` y `total(int... p)` no pueden estar en la misma clase.

## A cuál se llama

Cuando valen varios, el compilador busca en tres rondas y se queda en la primera que encuentra alguno:

1. **Tal cual**, o ampliando el tipo: de `int` a `long`, por ejemplo.
2. Convirtiendo entre un primitivo y su objeto: de `int` a `Integer`.
3. Con argumentos variables.

<div class="aviso info">
<p class="aviso-titulo">Qué es Integer</p>

Cada primitivo tiene una clase **envoltorio** que lo guarda como objeto: `Integer` para `int`, `Long` para `long`, `Character` para `char`… Java convierte de uno a otro cuando hace falta. Se ven en el curso de la API básica.

</div>

```java
static void envio(long peso)      { IO.println("long"); }
static void envio(Integer peso)   { IO.println("Integer"); }
static void envio(int... pesos)   { IO.println("varios"); }

void main() {
    envio(5);   // long
}
```

Gana `long`, porque sale en la primera ronda. Sin él ganaría `Integer`, y sin los dos, `int...`.

Si en la misma ronda valen varios, gana el **más concreto**: entre `int` y `long`, `int`; entre `String` y `Object` (el tipo en el que cabe cualquier objeto), `String`. Con `null` pasa igual: `envio(null)` elige el de `String`.

<div class="aviso ojo">
<p class="aviso-titulo">Si ninguna versión es más concreta, no compila</p>

Si ninguno es más concreto, no compila. Pasa con `envio(1, 2)` si tienes `envio(int, long)` y `envio(long, int)`:

```text
error: reference to envio is ambiguous
```

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>int</code> no se convierte en <code>Long</code></p>

Java no hace los dos cambios a la vez. Un `int` no llega a `Long`, porque habría que ampliarlo y después envolverlo:

```text
error: incompatible types: int cannot be converted to Long
```

Se arregla con `5L`. Al revés sí vale: envolverlo en `Integer` y tratarlo como `Object`. Un número tampoco se encoge solo: para un parámetro `short` no vale el `5`, y hace falta `(short) 5`, aunque `short s = 5;` sí compile.

</div>

## Práctica

Una pastelería: precios que se calculan de varias formas, etiquetas con dedicatoria y el escaparate.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java`, en el paquete `dev.javacadabra.practicas.fundamentos.cap09`, la clase `Tarta`, con dos campos sin `static`: `String sabor` e `int velas`.
- [ ] En el mismo paquete, crea la clase `Pasteleria`. Todos sus métodos son `static`.
- [ ] `int precio(int raciones)`: 3 € por ración.
- [ ] `int precio(int raciones, boolean aDomicilio)`: lo mismo, y 5 € más si es a domicilio. Llama al anterior en vez de repetir la cuenta.
- [ ] `int precio(String sabor)`: la tarta entera cuesta 24 si es de `"chocolate"` y 18 si es de otra cosa.
- [ ] `int total(…)`: suma todos los precios que le des, los que sean. Sin ninguno, 0.
- [ ] `String etiqueta(…)`: recibe el nombre y, detrás, las palabras de la dedicatoria que quieras. `etiqueta("Ana", "feliz", "cumpleaños")` devuelve `"Ana feliz cumpleaños"`, y `etiqueta("Ana")`, `"Ana"`.
- [ ] `void ponerVelas(Tarta tarta, int velas)`: cambia las velas de esa tarta.
- [ ] `void intercambiar(Tarta[] escaparate, int a, int b)`: cambia de sitio las tartas de las posiciones `a` y `b`. Antes, piensa por qué no funcionaría un `intercambiar(Tarta una, Tarta otra)`.
- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

`intercambiar(Tarta una, Tarta otra)` solo cambiaría las dos copias de las referencias: fuera del método, cada variable seguiría llevando a su tarta. Con el array sí funciona, porque se cambian sus casillas, y el array es el mismo.

`Tarta.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap09;

/** Una tarta del escaparate. */
public class Tarta {

    String sabor;
    int velas;
}
```

`Pasteleria.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap09;

/** Una pastelería: precios, etiquetas y el escaparate. */
public class Pasteleria {

    static int precio(int raciones) {
        return raciones * 3;
    }

    static int precio(int raciones, boolean aDomicilio) {
        return precio(raciones) + (aDomicilio ? 5 : 0);
    }

    static int precio(String sabor) {
        return sabor.equals("chocolate") ? 24 : 18;
    }

    static int total(int... precios) {
        int suma = 0;
        for (int precio : precios) {
            suma += precio;
        }
        return suma;
    }

    static String etiqueta(String nombre, String... dedicatoria) {
        String texto = nombre;
        for (String palabra : dedicatoria) {
            texto += " " + palabra;
        }
        return texto;
    }

    static void ponerVelas(Tarta tarta, int velas) {
        tarta.velas = velas;
    }

    static void intercambiar(Tarta[] escaparate, int a, int b) {
        Tarta primera = escaparate[a];
        escaparate[a] = escaparate[b];
        escaparate[b] = primera;
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué forma la firma de un método?</summary>

Su nombre y los tipos de sus parámetros, en orden.

</details>

<details class="aviso pregunta">
<summary>Un método recibe un <code>int</code> y le asigna 10. ¿Cambia la variable de quien llama?</summary>

No. El parámetro es una copia.

</details>

<details class="aviso pregunta">
<summary>¿Y si recibe un array y hace <code>t[0] = 10</code>?</summary>

Sí se ve fuera: la referencia es una copia, pero lleva al mismo array.

</details>

<details class="aviso pregunta">
<summary>Hay <code>f(long)</code> y <code>f(Integer)</code>. ¿A cuál llama <code>f(5)</code>?</summary>

A `f(long)`. Ampliar va antes que envolver.

</details>

<details class="aviso pregunta">
<summary>¿Compila <code>void f(int... n, String s)</code>?</summary>

No. Los argumentos variables van al final.

</details>

<details class="aviso pregunta">
<summary>¿Pueden convivir <code>int f(int a)</code> y <code>void f(int b)</code>?</summary>

No: tienen la misma firma, `f(int)`.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `int f(int a) { … }` | Recibe y devuelve |
| `void f() { … }` | No devuelve nada |
| `f(int)` / `f(String)` | Sobrecarga |
| `f(int... n)` | Cero o más, en array |
| `p = 9;` | Fuera no se nota |
| `p.x = 9;` | Fuera sí se nota |
| `long → Integer → int...` | Orden para un int |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Definir métodos](https://dev.java/learn/language/oop/classes-objects/defining-methods/)
- [Llamar a métodos y constructores](https://dev.java/learn/language/oop/classes-objects/calling-methods-constructors/)
- [Más sobre las clases](https://dev.java/learn/language/oop/classes-objects/more-on-classes/)
- En inglés, [JLS 15.12.2](https://docs.oracle.com/javase/specs/jls/se25/html/jls-15.html#jls-15.12.2), las tres rondas y el método más concreto, y [JLS 8.4](https://docs.oracle.com/javase/specs/jls/se25/html/jls-8.html#jls-8.4), la firma (8.4.2) y los argumentos variables (8.4.1).
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
