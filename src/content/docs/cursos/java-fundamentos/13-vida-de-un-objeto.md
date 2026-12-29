---
title: "Vida de un objeto"
description: "En qué orden se prepara una clase y cada uno de sus objetos, los bloques de inicialización, y cuándo un objeto deja de hacer falta y se recoge."
sidebar: {"order": 13, "label": "13 · Vida de un objeto", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- En qué orden se ejecuta todo al crear un objeto.
- Usar bloques de inicialización, y cuándo no hacen falta.
- Cuándo se prepara la parte `static` de una clase.
- Qué cambia con una clase padre.
- Cuándo puede desaparecer un objeto, y por qué no lo decides tú.

</div>

## Bloques de inicialización

Un campo suele recibir su valor al declararlo o en el constructor. Si necesita varias líneas, hay otra opción: unas llaves sueltas dentro de la clase.

```java
import java.util.Arrays;

class Semillero {

    static final int[] CUADRADOS = new int[5];

    static {                              // bloque estático
        for (int i = 0; i < CUADRADOS.length; i++) {
            CUADRADOS[i] = i * i;
        }
    }

    final int[] macetas = new int[3];

    {                                     // bloque de instancia
        Arrays.fill(macetas, 1);
    }
}
```

| Bloque | Se ejecuta | Sirve para |
|---|---|---|
| `static { … }` | Una vez, con la clase | Campos `static` |
| `{ … }` | Con cada objeto | Lo común a todos los constructores |

El estático es útil para tablas y datos fijos. El de instancia se usa poco: normalmente es más claro un constructor al que los demás llaman con `this(…)`.

## El orden al crear un objeto

La primera vez que se usa la clase, se prepara su parte `static` (en inglés, *initialization*). Después, con cada `new`, la del objeto. En cada parte, los campos y los bloques van **en el orden en que están escritos**, y el constructor, al final:

```java
class Planta {

    static { IO.println("1 static"); }

    int altura = medir();

    { IO.println("3 bloque"); }

    Planta() { IO.println("4 constructor"); }

    int medir() {
        IO.println("2 campo");
        return 0;
    }
}
```

Con `new Planta(); new Planta();`:

```text
1 static
2 campo
3 bloque
4 constructor
2 campo
3 bloque
4 constructor
```

Lo `static` sale una sola vez, aunque haya dos objetos.

<div class="aviso ojo">
<p class="aviso-titulo">Un campo no puede leer otro escrito más abajo</p>

El orden importa. El valor inicial de un campo no puede leer por su nombre otro que está escrito más abajo:

```java
int doble = base * 2;   // no compila
int base = 5;
```

```text
error: illegal forward reference
```

Con `this.base` sí compila, y es peor: lee un 0, porque `base` aún no tiene su valor.

Un bloque sí puede **asignar** un campo declarado después, pero la declaración va más tarde y gana. Con `{ base = 9; }` encima de `int base = 5;`, acaba valiendo 5.

</div>

## Con una clase padre

Primero, todo lo `static`: el de la superclase y el de la subclase. Luego, por cada objeto, **la parte de la superclase entera** (campos, bloques y constructor) y después la de la subclase:

| Orden | Cuándo |
|---|---|
| 1. `static` de la superclase | Una vez |
| 2. `static` de la subclase | Una vez |
| 3. Campos y bloques de la superclase | Con cada objeto |
| 4. Constructor de la superclase | Con cada objeto |
| 5. Campos y bloques de la subclase | Con cada objeto |
| 6. Constructor de la subclase | Con cada objeto |

Es así porque los campos y los bloques se ejecutan justo **después de `super(…)`**. Si un constructor llama a otro con `this(…)`, no se repiten: se ejecutan una vez, en el que llega a `super(…)`.

<div class="aviso info">
<p class="aviso-titulo">Más allá del examen 1Z0-830</p>

Desde **Java 25** puede haber código antes de `super(…)`. Ese prólogo es lo primero de cada objeto, antes del paso 3.

</div>

## Cuándo se prepara una clase

No al arrancar el programa, sino la primera vez que hace falta: al crear un objeto, al llamar a un método `static` o al usar un campo `static`. La clase del `main` se prepara antes de ejecutarlo.

**No** la preparan:

- Declarar una variable de ese tipo (`Planta p = null;`).
- Crear un array (`new Planta[3]`): no hay ninguna planta.
- Leer una **constante** `static final` de tipo primitivo o `String` con un valor fijo, como `static final int MAX = 5;`. El compilador copia el 5 donde la usas.

<div class="aviso ojo">
<p class="aviso-titulo">Si cambias una constante, recompila quien la usa</p>

Por esa copia, si cambias el valor de una constante hay que volver a compilar también las clases que la usan. Las ya compiladas siguen con el valor antiguo.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un fallo en la parte <code>static</code> deja la clase inservible</p>

Si algo falla al preparar la parte `static`, la clase queda inservible. Si salta una excepción, la primera vez sale `ExceptionInInitializerError`, con todo el detalle; las siguientes, otro error que como mucho resume la causa:

```text
java.lang.NoClassDefFoundError: Could not initialize class Planta
```

Busca siempre el primero. Y no leas archivos ni abras conexiones en un bloque `static`.

</div>

## El final: el recolector de basura

En Java no destruyes los objetos. Cuando el programa ya no puede llegar a uno, el **recolector de basura** (*garbage collector*) puede liberar su memoria.

Un objeto se puede recoger cuando **no se llega a él** desde ninguna variable en uso. Pasa, por ejemplo, si:

- La variable que lo tenía recibe otro valor, o `null`.
- La variable local deja de existir, porque termina su bloque.

```java
Planta a = new Planta();   // planta 1
Planta b = new Planta();   // planta 2
Planta c = a;
a = null;                  // la 1 sigue: la tiene c
b = null;                  // la 2 ya se puede recoger
```

Lo que cuenta son los **objetos**, no las variables. En las preguntas del examen, dibuja cada `new` y borra las flechas una a una.

<div class="aviso ojo">
<p class="aviso-titulo">Dos objetos que se apuntan también se recogen</p>

Dos objetos que se apuntan entre ellos, pero a los que ya no llega nadie desde fuera, también se pueden recoger. Java no cuenta referencias: mira si se llega.

</div>

Que se **pueda** recoger no significa que se recoja en ese momento. Lo decide la JVM. `System.gc()` solo lo sugiere, y no garantiza nada.

Tampoco hay un método fiable que se ejecute «al morir» el objeto. `finalize()` existía para eso, pero está marcado para desaparecer: no lo uses. Lo que haya que cerrar, como un archivo, se cierra a mano o con `try` con recursos, que se ve en el curso de excepciones.

<div class="aviso info">
<p class="aviso-titulo">Entonces, ¿puede faltar memoria?</p>

Sí. Si guardas objetos en un sitio que dura siempre, como un campo `static`, se sigue llegando a ellos y no se recogen nunca. No hace falta poner a `null` las variables locales: desaparecen solas.

</div>

## Dónde estás ahora

Con este capítulo terminan los fundamentos. Lo siguiente en Java son la herencia, las interfaces, los `record` y los `enum`, que tienen su propio curso.

## Práctica

Un huerto que nace sembrado, y dos preguntas para resolver a mano, como en el examen.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java` la clase `Huerto`, en el paquete `dev.javacadabra.practicas.fundamentos.cap13`.
- [ ] `static final int[] RIEGO`, con 7 posiciones: los litros de cada día, de lunes a domingo. De lunes a viernes, 2; sábado y domingo, 6. Rellénalo con un bloque `static`.
- [ ] `final int[] bancales`, con 4 posiciones: cada huerto nace con 10 semillas en cada una. Rellénalo con un **bloque de instancia**.
- [ ] `final String dueno` y dos constructores: uno lo recibe; el otro, sin parámetros, pone `"sin dueño"`.
- [ ] En el mismo paquete, crea la clase `Preguntas`. Con estas dos clases:

  ```java
  class Semilla {
      static { IO.print("A"); }
      { IO.print("B"); }
      Semilla() { IO.print("C"); }
  }

  class Brote extends Semilla {
      static { IO.print("D"); }
      { IO.print("E"); }
      Brote() { IO.print("F"); }
  }
  ```

  escribe `static String orden()`, que devuelva lo que sale con `new Brote(); new Brote();`. Dedúcelo **sin ejecutarlo**.
- [ ] En `Preguntas`, `static int recogibles()`: cuántos huertos se pueden recoger al llegar al comentario.

  ```java
  Huerto ana = new Huerto("Ana");
  Huerto leo = new Huerto("Leo");
  Huerto copia = ana;
  ana = null;
  leo = copia;
  // aquí
  ```
- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

`A` y `D` salen una vez, con las clases; `BCEF`, con cada objeto. En la segunda pregunta solo se puede recoger el huerto de Leo: al de Ana llegan `copia` y `leo`.

`Huerto.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap13;

import java.util.Arrays;

/** Un huerto: los litros de riego de cada día y las semillas de cada bancal. */
public class Huerto {

    static final int[] RIEGO = new int[7];

    static {
        for (int dia = 0; dia < RIEGO.length; dia++) {
            RIEGO[dia] = dia < 5 ? 2 : 6;
        }
    }

    final String dueno;
    final int[] bancales = new int[4];

    {
        Arrays.fill(bancales, 10);
    }

    Huerto() {
        dueno = "sin dueño";
    }

    Huerto(String dueno) {
        this.dueno = dueno;
    }
}
```

`Preguntas.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap13;

/** Lo que pasa al crear y al soltar objetos, resuelto a mano. */
public class Preguntas {

    static String orden() {
        return "ADBCEFBCEF";
    }

    static int recogibles() {
        return 1;
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuántas veces se ejecuta un bloque <code>static</code> si creas tres objetos?</summary>

Una.

</details>

<details class="aviso pregunta">
<summary>¿Qué va antes, el constructor o los bloques de instancia de la misma clase?</summary>

Los bloques, junto con los valores de los campos, en el orden en que están escritos.

</details>

<details class="aviso pregunta">
<summary>Creas un objeto de una subclase. ¿Qué constructor termina antes?</summary>

El de la superclase.

</details>

<details class="aviso pregunta">
<summary>¿Prepara <code>new Planta[3]</code> la clase <code>Planta</code>?</summary>

No: no crea ninguna planta.

</details>

<details class="aviso pregunta">
<summary>Pones a <code>null</code> una variable. ¿Se recoge su objeto?</summary>

Solo si no se llega a él por otro camino, y cuando la JVM quiera.

</details>

<details class="aviso pregunta">
<summary>¿Qué garantiza <code>System.gc()</code>?</summary>

Nada. Es una sugerencia.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/13-chuleta.svg" alt="Lo que añade el capítulo 13 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `static { … }` | Una vez, con la clase |
| `{ … }` | Con cada objeto |
| `static → padre → hijo` | Orden al crear |
| `campos → constructor` | Orden en cada clase |
| `a = null;` | Suelta, no destruye |
| `System.gc()` | Solo una sugerencia |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Crear y usar objetos](https://dev.java/learn/language/oop/classes-objects/creating-objects/)
- [Más sobre las clases](https://dev.java/learn/language/oop/classes-objects/more-on-classes/)
- [JEP 513: Cuerpos de constructor flexibles](https://openjdk.org/jeps/513)
- En inglés, [JLS 12](https://docs.oracle.com/javase/specs/jls/se25/html/jls-12.html): cuándo se prepara una clase (12.4.1), el orden al crear un objeto (12.5) y a qué objetos se llega (12.6.1); [JLS 8.3.3](https://docs.oracle.com/javase/specs/jls/se25/html/jls-8.html#jls-8.3.3), leer un campo antes de su declaración; [System.gc](https://docs.oracle.com/en/java/javase/25/docs/api/java.base/java/lang/System.html#gc()), y el [JEP 421](https://openjdk.org/jeps/421), que retira `finalize`.
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
