---
title: "Constructores"
description: "Que un objeto nazca completo y válido: escribir constructores, encadenarlos con this, los campos final, llamar al de la clase padre y qué se puede hacer antes desde Java 25."
sidebar: {"order": 10, "label": "10 · Constructores", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Escribir un constructor, y por qué a veces `new Clase()` deja de compilar.
- Tener varios sin repetir código, con `this(…)`.
- Rechazar datos que no valen.
- Usar campos `final`, que ya no cambian.
- Llamar al constructor de la clase padre, y qué puede ir antes.

</div>

## Para qué sirven

Sin constructor, un objeto nace vacío y hay que rellenarlo después. Si se te olvida un campo, tienes un billete sin destino. Un **constructor** pide los datos al crearlo:

```java
class Billete {

    String origen;
    String destino;

    Billete(String origen, String destino) {
        this.origen = origen;
        this.destino = destino;
    }
}
```

```java
Billete billete = new Billete("Cádiz", "Jaén");
```

Se parece a un método, con dos diferencias: se llama **igual que la clase** y no tiene tipo de retorno, ni siquiera `void`.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>void</code>, ya no es un constructor</p>

Si le pones `void`, compila, pero ya no es un constructor: es un método que se llama como la clase, y `new` no lo usa. El error sale lejos, al crear el objeto:

```text
error: constructor Billete in class Billete cannot be applied to given types;
  required: no arguments
  found:    String,String
```

</div>

## El constructor que pone Java

Si no escribes ninguno, el compilador añade el **constructor predeterminado**: sin parámetros, y que solo llama al de la clase padre (la verás más abajo). Por eso funcionaba `new Dron()`.

En cuanto escribes uno, **ese regalo desaparece**. Con la clase de arriba, `new Billete()` ya no compila. Si quieres tener también uno sin parámetros, escríbelo.

## Varios constructores: `this(…)`

Los constructores se sobrecargan como los métodos. Para no repetir código, uno llama a otro con `this(…)`:

```java
Billete(String origen, String destino, int asiento) {
    this.origen = origen;
    this.destino = destino;
    this.asiento = asiento;
}

Billete(String origen, String destino) {
    this(origen, destino, 0);   // 0: sin reserva
}
```

El que tiene más parámetros hace el trabajo; los otros solo ponen los valores que faltan.

No confundas `this(…)`, que llama a otro constructor, con `this.`, que es el objeto. Dos constructores que se llaman uno al otro no compilan (`recursive constructor invocation`).

## Rechazar lo que no vale

El constructor es el sitio para comprobar los datos. Si no valen, lanza una excepción, y `new` no devuelve ningún objeto:

```java
Billete(String origen, String destino, int asiento) {
    if (origen.equals(destino)) {
        throw new IllegalArgumentException("El origen y el destino son el mismo");
    }
    this.origen = origen;
    …
}
```

<div class="aviso info">
<p class="aviso-titulo">Qué hace throw</p>

`throw` lanza una excepción: corta el método y avisa a quien ha llamado. `IllegalArgumentException` es la habitual para «este argumento no vale». Las excepciones tienen su propio curso.

</div>

Así, ningún `Billete` nace con el mismo origen y destino. Para que tampoco cambie después, hacen falta campos `final`.

## Campos `final`

Un campo `final` que no es `static` recibe su valor una sola vez: al declararlo, en el constructor o en un bloque de inicialización (capítulo 13). Después no cambia:

```java
class Billete {
    final String origen;

    Billete(String origen) {
        this.origen = origen;
    }
}
```

El compilador comprueba que **todos** los constructores se lo den:

```text
error: variable origen might not have been initialized
```

Un campo normal empezaría con `null`; con uno `final`, Java no se conforma con eso: tienes que dárselo tú. Y si un método intenta cambiarlo, sale `cannot assign a value to final variable origen`.

Pon `final` en todo lo que no tenga que cambiar.

## La clase padre: `super(…)`

<div class="aviso info">
<p class="aviso-titulo">Qué es extends</p>

Una clase puede partir de otra con `extends`. `class BilleteGrupo extends Billete` dice que un billete de grupo **es** un billete, con sus campos y sus métodos, y algo más. `Billete` es la clase padre o **superclase**, y `BilleteGrupo`, la **subclase**. Se llama herencia y se estudia en el curso de objetos; aquí solo interesa qué pasa con los constructores.

</div>

Los constructores **no se heredan**. Cada clase tiene los suyos, y el de la subclase tiene que llamar a uno de la superclase, con `super(…)`, para que prepare su parte. Lo hace él mismo o el constructor al que llame con `this(…)`:

```java
class BilleteGrupo extends Billete {

    final int personas;

    BilleteGrupo(String origen, String destino, int personas) {
        super(origen, destino);
        this.personas = personas;
    }
}
```

Si no escribes ni `super(…)` ni `this(…)`, el compilador pone `super()`, sin argumentos, al principio.

<div class="aviso ojo">
<p class="aviso-titulo">El <code>super()</code> invisible puede no compilar</p>

Ese `super()` invisible falla si la superclase no tiene un constructor sin parámetros. El error habla del constructor de la clase padre, aunque no hayas escrito `super`:

```text
error: constructor Billete in class Billete cannot be applied to given types;
  required: String,String
  found:    no arguments
```

Se arregla llamando a `super(…)` con los datos que pide.

</div>

## Antes de `super(…)` o de `this(…)`

Desde Java 25 puedes escribir código antes de esa llamada. Sirve para comprobar los datos **antes** de que la superclase haga su trabajo:

```java
BilleteGrupo(String origen, String destino, int personas) {
    if (personas < 10) {
        throw new IllegalArgumentException("Un grupo son 10 personas o más");
    }
    super(origen, destino);
    this.personas = personas;
}
```

Lo que va antes es el **prólogo**. Ahí el objeto aún no está listo, así que no puedes leer sus campos ni llamar a sus métodos de instancia. Si lees `this.personas`:

```text
error: cannot reference this before supertype constructor has been called
```

| En el prólogo | ¿Se puede? |
|---|---|
| Usar los parámetros y variables locales | ✅ |
| Lanzar una excepción | ✅ |
| Dar valor a un campo propio sin valor inicial | ✅ |
| Leer un campo del objeto | — |
| Llamar a un método de instancia suyo | — |

Solo puede haber una llamada, `this(…)` o `super(…)`, y no puede ir dentro de un `if` ni de otro bloque.

<div class="aviso info">
<p class="aviso-titulo">Más allá del examen 1Z0-830</p>

En Java 21, el del examen, `this(…)` o `super(…)` tiene que ser **la primera sentencia** del constructor. Si ves algo delante, la respuesta es que no compila. Allí, para comprobar antes, se usa un método `static` dentro de la llamada: `super(origen, comprobar(destino));`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">No llames desde el constructor a métodos que se puedan sobrescribir</p>

No llames desde un constructor a un método que una subclase pueda **sobrescribir**, es decir, sustituir por otro suyo con la misma firma. El constructor de la superclase va antes, y el método de la subclase vería sus campos todavía a `null` o a 0. Dar valor a los campos en el prólogo también lo evita, si no lo tienen ya en su declaración.

</div>

## Práctica

Una taquilla de tren que no deja emitir billetes sin sentido.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java` la clase `Billete`, en el paquete `dev.javacadabra.practicas.fundamentos.cap10`.
- [ ] Declara un contador `static int emitidos` y tres campos `final`: `String origen`, `String destino` e `int asiento`.
- [ ] Un constructor con los tres datos, en ese orden. Si el origen y el destino son iguales, lanza una `IllegalArgumentException`. Si todo va bien, guarda los datos y, al final, suma 1 a `emitidos`.
- [ ] Otro solo con el origen y el destino, que llame al primero con `this(…)`. El asiento es 0, «sin reserva».
- [ ] En el mismo paquete, crea `BilleteGrupo`, que parte de `Billete` con `extends` y añade `final int personas`.
- [ ] Su constructor recibe el origen, el destino y las personas, y emite un billete sin reserva. Con menos de 10 personas lanza una `IllegalArgumentException`, y en ese caso `emitidos` **no puede subir**.
- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

`Billete.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap10;

/** Un billete de tren. El asiento 0 significa «sin reserva». */
public class Billete {

    static int emitidos;

    final String origen;
    final String destino;
    final int asiento;

    Billete(String origen, String destino, int asiento) {
        if (origen.equals(destino)) {
            throw new IllegalArgumentException("El origen y el destino son el mismo");
        }
        this.origen = origen;
        this.destino = destino;
        this.asiento = asiento;
        emitidos++;
    }

    Billete(String origen, String destino) {
        this(origen, destino, 0);
    }
}
```

`BilleteGrupo.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap10;

/** Un billete para un grupo de 10 personas o más, sin asientos reservados. */
public class BilleteGrupo extends Billete {

    final int personas;

    BilleteGrupo(String origen, String destino, int personas) {
        if (personas < 10) {
            throw new IllegalArgumentException("Un grupo son 10 personas o más");
        }
        super(origen, destino);
        this.personas = personas;
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿En qué se distingue un constructor de un método?</summary>

Se llama como la clase y no tiene tipo de retorno.

</details>

<details class="aviso pregunta">
<summary>Añades un constructor con parámetros y <code>new Billete()</code> deja de compilar. ¿Por qué?</summary>

El constructor predeterminado solo existe si no escribes ninguno.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace <code>this(origen, destino, 0);</code>?</summary>

Llama a otro constructor de la misma clase.

</details>

<details class="aviso pregunta">
<summary>¿Dónde puede recibir su valor un campo <code>final</code> que no es <code>static</code>?</summary>

Al declararlo o en el constructor. También en un bloque de inicialización, que verás en el capítulo 13.

</details>

<details class="aviso pregunta">
<summary>Tu constructor no llama a <code>super(…)</code>. ¿Qué hace el compilador?</summary>

Pone `super()` al principio. Si la superclase no tiene uno sin parámetros, no compila.

</details>

<details class="aviso pregunta">
<summary>¿Se puede escribir un <code>if</code> antes de <code>super(…)</code>?</summary>

En Java 25, sí. En Java 21, el del examen, no compila.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `Billete(String o) { … }` | Prepara el objeto |
| `this(o, 0);` | Llama a otro constructor |
| `super(o);` | Llama al de la clase padre |
| `final String origen;` | Se da una sola vez |
| `if (…) throw …; super()` | Comprobar antes (25) |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Proporcionar constructores para tus clases](https://dev.java/learn/language/oop/classes-objects/defining-constructors/)
- [Crear y usar objetos](https://dev.java/learn/language/oop/classes-objects/creating-objects/)
- [Más sobre las clases](https://dev.java/learn/language/oop/classes-objects/more-on-classes/)
- [JEP 513: Cuerpos de constructor flexibles](https://openjdk.org/jeps/513)
- En inglés, [JLS 8.8](https://docs.oracle.com/javase/specs/jls/se25/html/jls-8.html#jls-8.8), los constructores (el predeterminado, 8.8.9, y las llamadas a otros, 8.8.7), y [JLS 8.3.1.2](https://docs.oracle.com/javase/specs/jls/se25/html/jls-8.html#jls-8.3.1.2), los campos `final`.
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
