---
title: "Clases y objetos"
description: "Crear tus propios tipos: una clase con campos y métodos, objetos con new, la referencia this y qué cambia cuando algo es static."
sidebar: {"order": 8, "label": "08 · Clases y objetos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- La diferencia entre una clase y un objeto.
- Escribir una clase con campos y métodos, y crear objetos con `new`.
- Qué se copia cuando asignas un objeto a otra variable.
- Cuándo hace falta `this`.
- Qué es de cada objeto y qué es de la clase (`static`).

</div>

## La clase es el plano

Una **clase** describe un tipo de cosa: qué datos guarda y qué sabe hacer. Un **objeto** es una de esas cosas, hecha a partir de la clase. Con el plano de un faro puedes construir muchos faros:

```java
class Faro {

    String nombre;
    int destellos = 1;

    void encender() {
        IO.println(nombre + ": " + destellos + " destellos");
    }
}
```

- `nombre` y `destellos` son **campos**: los datos de cada faro.
- `encender()` es un **método**: algo que hace un faro, con sus propios datos.

<div class="aviso info">
<p class="aviso-titulo">Dónde escribir este código</p>

`Faro` va en su propio archivo, `Faro.java`. El código que la usa, en un `main` de otro archivo de la misma carpeta, como `Prueba.java`, y se lanza con `java Prueba.java`. No metas `Faro` dentro de un archivo compacto: allí es una clase anidada (capítulo 12), y los ejemplos con `static` no compilan.

</div>

El nombre de una clase empieza por mayúscula y suele ser un sustantivo; el de un método, por minúscula y con un verbo.

<div class="aviso info">
<p class="aviso-titulo">Clases y archivos</p>

Una clase `public` va en un archivo con su mismo nombre: `public class Faro`, en `Faro.java`. Si no, el compilador lo rechaza:

```text
error: class Faro is public, should be declared in a file named Faro.java
```

En un archivo puede haber más clases, pero solo una `public`. Lo habitual es un archivo por clase.

</div>

## Crear objetos y usarlos

```java
Faro hercules = new Faro();
hercules.nombre = "Hércules";
hercules.destellos = 4;
hercules.encender();             // Hércules: 4 destellos

Faro otro = new Faro();
otro.encender();                 // null: 1 destellos
```

`new Faro()` crea el objeto y devuelve una referencia a él. Con el punto llegas a sus campos y a sus métodos.

Cada objeto tiene **su propia copia** de los campos: cambiar `hercules` no afecta a `otro`. Un campo sin valor inicial empieza con el predeterminado, y por eso `otro` se llama `null`.

Los paréntesis de `new Faro()` llaman a un **constructor**, el código que prepara el objeto. Si no escribes ninguno, Java pone uno vacío. Los tuyos los harás en el capítulo 10.

## La variable guarda una referencia

Pasa lo mismo que con los arrays. Al asignar un objeto a otra variable no se crea otro objeto:

```java
Faro a = new Faro();
Faro b = a;            // el mismo faro
Faro c = new Faro();   // otro faro
b.destellos = 9;
IO.println(a.destellos);   // 9
IO.println(a == b);        // true
IO.println(a == c);        // false
```

`==` entre objetos pregunta si son **el mismo**, no si se parecen. Con tus clases, `a.equals(c)` da lo mismo que `==` mientras no digas otra cosa. En `String` sí está hecho, y por eso los textos se comparan con `equals`.

<div class="aviso ojo">
<p class="aviso-titulo">Usar una referencia <code>null</code> hace fallar el programa</p>

Una referencia puede ser `null`: no hay ningún objeto. Si le pides algo, el programa falla, y el mensaje te dice qué era `null`:

```java
Faro faro = null;
faro.encender();
```

```text
java.lang.NullPointerException: Cannot invoke "Faro.encender()" because "<local1>" is null
```

`<local1>` es aquí la variable `faro`. Sale con su nombre si compilas con `javac -g`, que es lo que hacen Maven y los IDE.

</div>

Si escribes un objeto con `println`, sale su clase y un número: `Faro@1dbd16a6`. Se cambia escribiendo un método `toString`, que se estudia en el curso de objetos.

## `this`: este objeto

Dentro de un método, `this` es el objeto con el que se le ha llamado. En `hercules.encender()`, `this` es `hercules`. Casi nunca hace falta escribirlo: `destellos` ya significa `this.destellos`.

Sí hace falta cuando un parámetro **se llama igual que un campo**. El parámetro lo tapa:

```java
void cambiarDestellos(int destellos) {
    this.destellos = destellos;   // el campo = el parámetro
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>this</code>, el campo no cambia</p>

Sin `this`, `destellos = destellos;` asigna el parámetro a sí mismo. Compila, y el campo no cambia.

</div>

También sirve para devolver o pasar el propio objeto:

```java
Faro masRapido(Faro otro) {
    return otro.destellos > destellos ? otro : this;
}
```

## `static`: de la clase, no de cada objeto

Un campo `static` existe **una sola vez**, haya los objetos que haya. Todos comparten el mismo:

```java
class Faro {

    static int construidos;   // uno para todos
    String nombre;            // uno por faro

    static Faro construir(String nombre) {
        Faro faro = new Faro();
        faro.nombre = nombre;
        construidos++;
        return faro;
    }
}
```

Un método `static` se llama con el nombre de la clase, sin ningún objeto delante:

```java
Faro hercules = Faro.construir("Hércules");
Faro.construir("Chipiona");
IO.println(Faro.construidos);   // 2
```

Como no hay objeto, dentro de un método `static` **no existe `this`**, ni se pueden usar a secas los campos y los métodos de instancia (los que no son `static`):

```java
static void saludar() {
    IO.println(nombre);   // no compila: ¿el nombre de qué faro?
}
```

```text
error: non-static variable nombre cannot be referenced from a static context
```

| Desde un método | ¿Usa a secas lo de instancia? | ¿Y lo `static`? |
|---|---|---|
| De instancia | ✅ | ✅ |
| `static` | — | ✅ |

Para usar lo de instancia hace falta un objeto. Es lo que hace `construir` con `faro.nombre`. Este error sale mucho al empezar, porque el `main` clásico es `static`.

<div class="aviso ojo">
<p class="aviso-titulo">No uses lo <code>static</code> desde un objeto</p>

Java también te deja llegar a lo `static` desde un objeto: `hercules.construidos`. No lo hagas, porque parece un dato de ese faro. Al examen le gusta con `null`:

```java
Faro faro = null;
IO.println(faro.construidos);   // no falla
```

Para algo `static` solo cuenta el **tipo** de la variable, no el objeto.

</div>

Úsalo para las constantes (`static final`) y para los métodos que solo dependen de lo que reciben, como `Math.min(a, b)`. Los que has escrito hasta ahora en las prácticas eran así. Un dato `static` que cambia lo ve y lo toca todo el programa: usa los menos posibles.

## Práctica

Una fábrica de drones: cada uno con su nombre y su batería, y una cuenta de los que se han fabricado.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java` la clase `Dron`, en el paquete `dev.javacadabra.practicas.fundamentos.cap08`. No escribas ningún constructor.
- [ ] Campos de cada dron: `String nombre`, sin valor inicial, e `int bateria`, que empieza en 100.
- [ ] De la clase: `int fabricados` y la constante `int GASTO_POR_MINUTO`, que vale 2.
- [ ] `Dron fabricar(String nombre)`, `static`: crea un dron, le pone el nombre, suma 1 a `fabricados` y lo devuelve. Los métodos que siguen son de cada dron, sin `static`.
- [ ] `void cambiarBateria(int bateria)`: cambia el campo. El parámetro tiene que llamarse así.
- [ ] `boolean puedeVolar(int minutos)`: si la batería llega para esos minutos. Con 100 puede volar 50, pero no 51.
- [ ] `void volar(int minutos)`: si puede volar, gasta la batería que toca. Si no, no hace nada.
- [ ] `Dron conMasBateria(Dron otro)`: devuelve el que tenga más batería de los dos. Si empatan, el propio.
- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

```java
package dev.javacadabra.practicas.fundamentos.cap08;

/** Un dron de reparto: su nombre, su batería y cuántos se han fabricado. */
public class Dron {

    static final int GASTO_POR_MINUTO = 2;
    static int fabricados;

    String nombre;
    int bateria = 100;

    static Dron fabricar(String nombre) {
        Dron dron = new Dron();
        dron.nombre = nombre;
        fabricados++;
        return dron;
    }

    void cambiarBateria(int bateria) {
        this.bateria = bateria;
    }

    boolean puedeVolar(int minutos) {
        return bateria >= minutos * GASTO_POR_MINUTO;
    }

    void volar(int minutos) {
        if (puedeVolar(minutos)) {
            bateria -= minutos * GASTO_POR_MINUTO;
        }
    }

    Dron conMasBateria(Dron otro) {
        return otro.bateria > bateria ? otro : this;
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuántos objetos hay después de <code>Faro a = new Faro(); Faro b = a;</code>?</summary>

Uno. Lo crea `new`, y las dos variables llevan a él.

</details>

<details class="aviso pregunta">
<summary>Dos faros distintos tienen los mismos datos. ¿Qué da <code>a == b</code>?</summary>

`false`. Pregunta si son el mismo objeto.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no funciona <code>void poner(String nombre) { nombre = nombre; }</code>?</summary>

Los dos nombres son el parámetro. Falta `this.nombre = nombre;`.

</details>

<details class="aviso pregunta">
<summary>Hay tres faros y un campo <code>static int construidos</code>. ¿Cuántas copias del campo hay?</summary>

Una, compartida por todos.

</details>

<details class="aviso pregunta">
<summary>¿Puede un método <code>static</code> usar un campo de instancia?</summary>

No a secas. Con un objeto delante, sí: `faro.nombre`.

</details>

<details class="aviso pregunta">
<summary>¿Cuántas clases <code>public</code> caben en un archivo?</summary>

Una, y con el mismo nombre que el archivo.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `class Faro { … }` | Declara una clase |
| `String nombre;` | Dato de cada objeto |
| `new Faro()` | Crea un objeto |
| `faro.encender()` | Llama a su método |
| `this.x = x;` | Campo = parámetro |
| `static int total;` | Uno para todos |
| `Faro.total` | Usar algo static |
| `a == b` | ¿Es el mismo objeto? |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Crear clases](https://dev.java/learn/language/oop/classes-objects/creating-classes/)
- [Crear y usar objetos](https://dev.java/learn/language/oop/classes-objects/creating-objects/)
- [Más sobre las clases](https://dev.java/learn/language/oop/classes-objects/more-on-classes/)
- En inglés, [JLS 8](https://docs.oracle.com/javase/specs/jls/se25/html/jls-8.html), las clases (los campos `static`, 8.3.1.1, y los métodos `static`, 8.4.3.2), y [JLS 15.11](https://docs.oracle.com/javase/specs/jls/se25/html/jls-15.html#jls-15.11): un campo `static` a través de `null` no falla.
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
