---
title: "Decidir"
description: "Ejecutar una cosa u otra con if y switch: las llaves, el orden de las condiciones, el switch de dos puntos y el de flecha, que da un valor y no deja casos sin cubrir."
sidebar: {"order": 5, "label": "05 · Decidir", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Escribir un `if` con varias ramas y en qué orden ponerlas.
- Por qué conviene poner siempre las llaves.
- Usar `switch` para elegir entre valores concretos.
- La diferencia entre `case 1:` y `case 1 ->`.
- Obtener un valor de un `switch`, y qué te garantiza el compilador.

</div>

## `if` y `else`

```java
if (edad < 18) {
    IO.println("Entrada reducida");
} else {
    IO.println("Entrada normal");
}
```

Entre los paréntesis va una condición, que tiene que ser `boolean`. El `else` es opcional.

Con más de dos opciones, se encadenan:

```java
if (edad < 7) {
    sala = "infantil";
} else if (edad < 18) {
    sala = "juvenil";
} else {
    sala = "adultos";
}
```

Se ejecuta **solo la primera** rama que se cumple; las demás ni se miran. Por eso la segunda no necesita decir `edad >= 7 && edad < 18`: si ha llegado ahí, ya se sabe que tiene 7 o más.

<div class="aviso ojo">
<p class="aviso-titulo">Pregunta primero por lo más estricto</p>

El orden importa. Si la primera pregunta es `edad < 18`, un niño de 3 años entra por ella y nunca llega a «infantil». Compila y no avisa: ve de lo más estricto a lo más general.

</div>

### Las llaves

Si la rama tiene una sola sentencia, las llaves se pueden quitar. Es una mala idea:

```java
if (abierto)
    IO.println("Pasa");
    IO.println("Que disfrutes de la película");   // se ejecuta siempre
```

Sin llaves, el `if` solo manda sobre la primera línea. Java no mira la sangría, el espacio de la izquierda. Ponlas siempre.

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>;</code> tras la condición deja el <code>if</code> vacío</p>

Un punto y coma detrás de la condición deja el `if` vacío, y el bloque se ejecuta siempre:

```java
if (abierto); {
    IO.println("Pasa");   // sale aunque esté cerrado
}
```

</div>

Sin llaves hay otra duda clásica del examen: ¿de quién es un `else` cuando hay dos `if`? **Del más cercano**, diga lo que diga la sangría:

```java
if (abierto)
    if (lleno)
        IO.println("No quedan entradas");
else
    IO.println("Cerrado");   // es del segundo if: sale si está abierto y no lleno
```

## `switch`: elegir entre valores

Cuando comparas la misma variable con varios valores concretos, `switch` se lee mejor que una cadena de `if`. La forma moderna usa flechas:

```java
switch (dia) {
    case "miércoles" -> IO.println("Día del espectador");
    case "sábado", "domingo" -> IO.println("Fin de semana");
    default -> IO.println("Día normal");
}
```

- Lo que se compara, `dia`, es el **selector**.
- Cada `case` lleva un valor o varios, separados por comas.
- `default` es para todo lo demás.

| Tipo del selector | ¿Vale? |
|---|---|
| `int`, `short`, `byte`, `char` | ✅ |
| Sus versiones objeto: `Integer`, `Character`… | ✅ |
| `String` | ✅ |
| Un `enum` | ✅ |
| `long`, `float`, `double`, `boolean` | — |

Los valores de los `case` tienen que ser **constantes** (un literal, o una variable `final` que vale uno) y no se pueden repetir. Con `String` cuentan las mayúsculas y las tildes: `"Sábado"` no es `"sábado"`. Para rangos, como «menor de 7», usa `if`.

<div class="aviso info">
<p class="aviso-titulo">Qué es un enum</p>

Un tipo con una lista cerrada de valores, cada uno con su nombre: `enum Talla { S, M, L }`. Una variable de tipo `Talla` solo puede ser `S`, `M`, `L` o `null`. Se estudian en el curso de objetos; aquí basta con saber que `switch` los entiende.

</div>

<div class="aviso info">
<p class="aviso-titulo">En otro curso</p>

Desde Java 21, un `switch` también puede preguntar de qué tipo es un objeto. Se llama *pattern matching*, entra en el examen y tiene su propio curso.

</div>

## El `switch` de dos puntos

Es el original, y lo verás en mucho código y en el examen. `break` es la orden que sale del `switch`. Entra por el `case` que coincide y **sigue hacia abajo hasta un `break`**, aunque pase por otros `case`:

```java
int n = 2;
switch (n) {
    case 1:
        IO.println("uno");
    case 2:
        IO.println("dos");
    case 3:
        IO.println("tres");
        break;
    default:
        IO.println("otro");
}
```

```text
dos
tres
```

Ese «seguir hacia abajo» se llama ***fall through***. Casi siempre es un `break` olvidado. A veces se hace a propósito: cuando cada nivel incluye lo de los niveles de abajo.

`default` puede ir en cualquier sitio, no solo al final, y también continúa hacia abajo si no lleva `break`.

<div class="aviso ojo">
<p class="aviso-titulo">Dos ramas no pueden repetir el nombre de una variable</p>

Todo el `switch` de dos puntos es un solo bloque, así que dos ramas no pueden declarar una variable con el mismo nombre:

```text
error: variable x is already defined in method main()
```

Se arregla poniendo llaves a cada rama: `case 1: { int x = 1; break; }`.

</div>

| Qué | Dos puntos | Flecha |
|---|---|---|
| Sigue hacia abajo | ✅ | — |
| Necesita `break` | ✅ | — |
| Desde | Java 1.0 | Java 14 |

No se pueden mezclar en el mismo `switch`: `different case kinds used in the switch`.

## Un `switch` que da un valor

Muchas veces solo quieres elegir un valor. `switch` puede ser una **expresión**, es decir, algo que vale algo:

```java
int precio = switch (dia) {
    case "miércoles" -> 4;
    case "viernes", "sábado", "domingo" -> 9;
    default -> 6;
};
```

Fíjate en el `;` del final: cierra la asignación. También se puede devolver directamente, con `return switch (dia) { … };`.

Si una rama necesita varios pasos, lleva un bloque, y el valor se da con `yield`:

```java
int dePago = switch (tarifa) {
    case 'I' -> 0;
    case 'G' -> {
        int gratis = entradas / 10;
        yield entradas - gratis;
    }
    default -> entradas;
};
```

`return` no sirve ahí: saldría del método entero, y el compilador lo prohíbe (`attempt to return out of a switch expression`).

### Tiene que cubrirlo todo

Una expresión siempre tiene que valer algo, así que el compilador exige que ningún valor se quede sin rama. Se dice que es **exhaustiva**. Sin `default`:

```text
error: the switch expression does not cover all possible input values
```

Con `int`, `char` o `String` hace falta un `default`. Con un `enum` basta con cubrir todos sus valores.

<div class="aviso consejo">
<p class="aviso-titulo">Con un enum, mejor sin default</p>

Si cubres todos sus valores y un día se añade otro, el código deja de compilar y te dice dónde falta. Si el `switch` no se vuelve a compilar, falla al ejecutarse con una `MatchException`. Con un `default`, no te enterarías.

</div>

Un `switch` que solo ejecuta cosas, como los del principio, no tiene esa obligación: si nada coincide y no hay `default`, no hace nada. La excepción es que lleve un `case null` (lo tienes justo debajo): entonces también tiene que cubrirlo todo.

## `null` en un `switch`

<div class="aviso ojo">
<p class="aviso-titulo"><code>default</code> no recoge el <code>null</code></p>

Si el selector es `null`, el programa falla. **`default` no lo recoge**:

```text
java.lang.NullPointerException: Cannot invoke "String.hashCode()" because "dia" is null
```

El mensaje cambia con el tipo del selector: este es el de un `String`.

</div>

Desde Java 21 puedes tratarlo como un caso más, solo o junto con `default`:

```java
int precio = switch (dia) {
    case "miércoles" -> 4;
    case null, default -> 0;
};
```

## Cuál usar

| Quieres | Usa |
|---|---|
| Elegir entre dos valores cortos | `? :` |
| Comprobar rangos o condiciones distintas | `if` |
| Comparar con valores concretos | `switch` con flechas |
| Obtener un valor de ellos | Expresión `switch` |

## Práctica

Un cine: a qué sala va cada edad, cuánto cuesta cada día y qué ventajas tiene cada socio.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java` la clase `Cine`, en el paquete `dev.javacadabra.practicas.fundamentos.cap05`. Todos los métodos son `static`.
- [ ] `String sala(int edad)`, con `if`: `"infantil"` hasta los 6 años, `"juvenil"` de 7 a 17 y `"adultos"` desde los 18. Con una edad negativa, `"edad no válida"`.
- [ ] `int precio(String dia)`, con una expresión `switch`. Los días van en minúsculas y con tilde. Con cualquier otro texto, y también con `null`, devuelve 0.

  | Días | Precio |
  |---|---|
  | lunes, martes y jueves | 6 |
  | miércoles | 4 |
  | viernes, sábado y domingo | 9 |

- [ ] `int entradasDePago(char tarifa, int entradas)`, con otra expresión `switch`. Con `'I'` (invitación) no se paga ninguna. Con `'G'` (grupo), una de cada 10 es gratis: de 25 se pagan 23. Usa un bloque con `yield`. Con cualquier otra tarifa se pagan todas.
- [ ] `String ventajas(int nivel)`, con un `switch` de dos puntos **sin** `break`. Cada nivel de socio tiene lo suyo y lo de los niveles de abajo. Empieza con `String lista = "";` y ve añadiendo con `+=`; cada palabra lleva un espacio detrás, menos `palomitas`, que va la última:

  | Nivel | Resultado |
  |---|---|
  | 3 | `"estreno butaca palomitas"` |
  | 2 | `"butaca palomitas"` |
  | 1 | `"palomitas"` |
  | Otro | `""` |

- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

```java
package dev.javacadabra.practicas.fundamentos.cap05;

/** Un cine: a qué sala va cada edad, cuánto cuesta cada día y qué ventajas tiene cada socio. */
public class Cine {

    static String sala(int edad) {
        if (edad < 0) {
            return "edad no válida";
        } else if (edad < 7) {
            return "infantil";
        } else if (edad < 18) {
            return "juvenil";
        } else {
            return "adultos";
        }
    }

    static int precio(String dia) {
        return switch (dia) {
            case "lunes", "martes", "jueves" -> 6;
            case "miércoles" -> 4;
            case "viernes", "sábado", "domingo" -> 9;
            case null, default -> 0;
        };
    }

    static int entradasDePago(char tarifa, int entradas) {
        return switch (tarifa) {
            case 'I' -> 0;
            case 'G' -> {
                int gratis = entradas / 10;
                yield entradas - gratis;
            }
            default -> entradas;
        };
    }

    static String ventajas(int nivel) {
        String lista = "";
        switch (nivel) {
            case 3:
                lista += "estreno ";
            case 2:
                lista += "butaca ";
            case 1:
                lista += "palomitas";
        }
        return lista;
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>En una cadena <code>if … else if … else</code>, ¿cuántas ramas se ejecutan?</summary>

Una como mucho: la primera que se cumple. Si hay `else` final, siempre una.

</details>

<details class="aviso pregunta">
<summary>Un <code>switch</code> de dos puntos entra en <code>case 2:</code> y esa rama no tiene <code>break</code>. ¿Qué pasa?</summary>

Sigue con la rama siguiente, sin mirar su valor, hasta un `break` o el final.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no compila <code>int p = switch (dia) { case &quot;lunes&quot; -&gt; 6; };</code>?</summary>

No cubre los demás textos: la expresión no sabría qué valer. Falta un `default`.

</details>

<details class="aviso pregunta">
<summary>¿Recoge <code>default</code> un selector <code>null</code>?</summary>

No. Lanza `NullPointerException`, salvo que haya un `case null`.

</details>

<details class="aviso pregunta">
<summary>¿Puedes usar un <code>long</code> como selector?</summary>

No. Tampoco `float`, `double` ni `boolean`.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>yield</code> y <code>return</code> dentro de un <code>switch</code>?</summary>

`yield` da el valor de la expresión `switch` y el método sigue. `return` termina el método, y dentro de una expresión `switch` no se permite.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `else if (cond) { … }` | Otra condición |
| `case 1, 2 -> …;` | Varios valores, sin caída |
| `case 1: … break;` | Sin break, sigue |
| `x = switch (d) { … };` | Da un valor |
| `-> { …; yield v; }` | Valor de un bloque |
| `case null, default ->` | También recoge null |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Sentencias de control de flujo](https://dev.java/learn/language/constructs/basics/controlling-flow/)
- [Bifurcar con sentencias switch](https://dev.java/learn/language/constructs/basics/switch-statement/)
- [Bifurcar con expresiones switch](https://dev.java/learn/language/constructs/basics/switch-expression/)
- [JEP 361: Expresiones switch](https://openjdk.org/jeps/361)
- En inglés, [JLS 14](https://docs.oracle.com/javase/specs/jls/se25/html/jls-14.html): el `else` colgante (14.5) y los bloques `switch` (14.11.1), y el [JEP 441](https://openjdk.org/jeps/441), que añade `case null` en Java 21.
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
