---
title: "Clases anidadas"
description: "Una clase dentro de otra: estáticas, internas, locales y anónimas, qué ve cada una de la clase de fuera y cuál elegir."
sidebar: {"order": 12, "label": "12 · Clases anidadas", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Los cuatro tipos de clase anidada y cuándo sirve cada uno.
- Crear un objeto de una clase interna desde fuera.
- Qué ve una clase anidada de la que la contiene.
- Por qué una variable local usada dentro no puede cambiar.
- Escribir una clase anónima.

</div>

## Una clase dentro de otra

Si una clase solo tiene sentido junto a otra, puede ir dentro de ella. Así quedan juntas y, si quieres, la escondes: a diferencia de una clase normal, puede ser `private`.

| Tipo | Dónde se escribe | ¿Ligada a un objeto de fuera? |
|---|---|---|
| Estática | En la clase, con `static` | — |
| Interna | En la clase, sin `static` | ✅ |
| Local | En un método | ✅ |
| Anónima | En una expresión | ✅ |

Las tres últimas se llaman **clases internas**. Un `record`, un `enum` o una interfaz dentro de una clase son siempre estáticos, aunque no lo escribas. Las locales y las anónimas, si están en un método `static`, no tienen objeto de fuera.

## Estática: va por libre

```java
class Barco {

    private String nombre = "Estrella";

    static class Bote {
        int plazas = 8;
    }
}
```

`Bote` es una clase normal que vive dentro de `Barco`. Se crea sin ningún barco:

```java
Barco.Bote bote = new Barco.Bote();
```

Desde dentro de `Barco` basta con `new Bote()`. Como no hay barco, `Bote` no puede usar a secas lo de instancia:

```text
error: non-static variable nombre cannot be referenced from a static context
```

## Interna: pertenece a un objeto

Sin `static`, cada objeto de dentro está unido a uno de fuera y usa sus campos y métodos directamente, también los `private`:

```java
class Barco {

    private String nombre = "Estrella";

    class Camarote {
        int numero = 1;

        String etiqueta() {
            return nombre + " " + numero;   // el nombre de su barco
        }
    }
}
```

Desde fuera, el camarote se crea **a partir de un barco**, con una sintaxis que solo se ve aquí:

```java
Barco barco = new Barco();
Barco.Camarote camarote = barco.new Camarote();
IO.println(camarote.etiqueta());   // Estrella 1
```

<div class="aviso ojo">
<p class="aviso-titulo">Un objeto interno necesita uno de la clase de fuera</p>

`new Barco.Camarote()` no compila si no hay un barco del que colgarlo:

```text
error: an enclosing instance that contains Barco.Camarote is required
```

Dentro de un método `static` de `Barco` (el `main` clásico, por ejemplo), `new Camarote()` falla con otro mensaje: `non-static variable this cannot be referenced from a static context`.

</div>

La clase de fuera y las de dentro se ven entre ellas todo lo `private`. Aun así, para leer un campo de otro objeto necesitas una referencia a él: `bote.plazas`.

### Mismo nombre dentro y fuera

Si un nombre se repite, gana el más cercano. A los demás se llega así:

```java
class Barco {
    String nombre = "Estrella";

    class Camarote {
        String nombre = "Suite";

        void ver(String nombre) {
            IO.println(nombre);              // el parámetro
            IO.println(this.nombre);         // Suite
            IO.println(Barco.this.nombre);   // Estrella
        }
    }
}
```

`Barco.this` es el objeto de fuera.

## Local: dentro de un método

Se declara en un bloque y solo existe en él. No lleva `public`, `private` ni `static`:

```java
String billete(String pasajero) {
    int cubierta = 3;

    class Billete {
        String texto() {
            return pasajero + ", cubierta " + cubierta;
        }
    }

    return new Billete().texto();
}
```

Puede usar las variables locales y los parámetros del método, pero solo si **no cambian nunca** después de recibir su valor. Se dice que son *efectivamente `final`*: podrías escribirles `final` y todo seguiría compilando. Si añades `cubierta = 4;` en cualquier punto del método:

```text
error: local variables referenced from an inner class must be final or effectively final
```

El motivo es que el objeto guarda una **copia** del valor, porque puede seguir vivo cuando el método ya ha terminado. A los campos no les pasa: se leen del objeto de fuera y pueden cambiar.

## Anónima: sin nombre y de un solo uso

<div class="aviso info">
<p class="aviso-titulo">Qué es una interfaz</p>

Una **interfaz** dice qué métodos tiene que tener una clase, sin decir cómo. `interface Aviso { String texto(); }` se lee «un aviso es cualquier cosa que sepa dar un texto». Una clase la cumple con `implements Aviso` y escribiendo ese método, que tiene que ser `public`. Se estudian en el curso de objetos.

</div>

Una clase anónima se declara y se crea a la vez:

```java
Aviso salida = new Aviso() {
    @Override
    public String texto() {
        return "Zarpa a las 9";
    }
};
IO.println(salida.texto());   // Zarpa a las 9
```

No es un `new` de la interfaz, que no se puede crear: entre las llaves va el cuerpo de una clase nueva que la cumple. También puede partir de una clase, y entonces los paréntesis llevan los argumentos de su constructor.

- El `;` del final cierra la asignación.
- No puede tener constructores, porque no tiene nombre.
- Con las variables locales sigue la misma regla que las locales.

<div class="aviso info">
<p class="aviso-titulo">Qué es @Override</p>

Una anotación, una marca para el compilador: «este método cumple o sustituye uno que ya existe». Si te equivocas en el nombre, no compila. No es obligatoria, pero conviene.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">El método de la interfaz tiene que ser <code>public</code></p>

Si olvidas el `public` del método, no compila: los métodos de una interfaz son `public` aunque no lo ponga, y no puedes dar menos acceso.

```text
error: texto() in <anonymous Prueba$1> cannot implement texto() in Aviso
  attempting to assign weaker access privileges; was public
```

</div>

Si la interfaz tiene **un solo método** por escribir, hoy se usa casi siempre una **lambda**, que hace lo mismo en una línea: `Aviso salida = () -> "Zarpa a las 9";`. Tiene su propio curso.

## Miembros `static` en una clase interna

Desde **Java 16**, las clases internas, locales y anónimas pueden tener campos y métodos `static`. Antes solo podían tener constantes, y es lo que todavía dicen muchos libros y tutoriales. En el examen, que es de Java 21, compila.

## Cuál usar

| Necesitas | Usa |
|---|---|
| Agrupar una clase auxiliar con la suya | Estática |
| Usar los datos del objeto de fuera | Interna |
| Una clase que solo usa un método | Local |
| Una única implementación, ahí mismo | Anónima o lambda |

En la duda, **estática**. Una interna que usa algo de fuera guarda una referencia a ese objeto, y eso puede mantenerlo en memoria más de la cuenta, como verás en el capítulo 13.

## Práctica

Una línea de metro: sus trenes, su horario y sus avisos.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java`, en el paquete `dev.javacadabra.practicas.fundamentos.cap12`, la interfaz `Aviso`, en `Aviso.java`:

  ```java
  public interface Aviso {

      String texto();
  }
  ```

- [ ] En el mismo paquete, crea la clase `Linea`, con `String nombre`, que recibe en el constructor, e `int viajeros`. Escribe `int getViajeros()`.
- [ ] Dentro de `Linea`, la clase interna `Tren`. Su constructor recibe `int numero`.
  - `String rotulo()`: el nombre de su línea y el número. Con la línea `"L1"` y el tren 7, `"L1, tren 7"`.
  - `void subir(int personas)`: las suma a los viajeros **de la línea**.
- [ ] También dentro, la clase estática `Horario`. Su constructor recibe `int apertura` e `int cierre`, dos horas en punto (la de cierre, siempre mayor). `boolean abierto(int hora)` dice si está abierto: con `new Horario(6, 23)`, a las 6 sí y a las 23 ya no.
- [ ] En `Linea`, `Aviso avisoDeCierre(int hora)`: devuelve un aviso hecho con una **clase anónima**. Con `"L1"` y 23, su texto es `"L1 cierra a las 23"`.
- [ ] Repasa que todos los campos, también los de `Tren` y `Horario`, sean `private`.
- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

`Aviso.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap12;

/** Un aviso para los viajeros. */
public interface Aviso {

    String texto();
}
```

`Linea.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap12;

/** Una línea de metro, con sus trenes, su horario y sus avisos. */
public class Linea {

    private final String nombre;
    private int viajeros;

    Linea(String nombre) {
        this.nombre = nombre;
    }

    int getViajeros() {
        return viajeros;
    }

    Aviso avisoDeCierre(int hora) {
        return new Aviso() {
            @Override
            public String texto() {
                return nombre + " cierra a las " + hora;
            }
        };
    }

    class Tren {

        private final int numero;

        Tren(int numero) {
            this.numero = numero;
        }

        String rotulo() {
            return nombre + ", tren " + numero;
        }

        void subir(int personas) {
            viajeros += personas;
        }
    }

    static class Horario {

        private final int apertura;
        private final int cierre;

        Horario(int apertura, int cierre) {
            this.apertura = apertura;
            this.cierre = cierre;
        }

        boolean abierto(int hora) {
            return hora >= apertura && hora < cierre;
        }
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre una clase anidada estática y una interna?</summary>

La interna está unida a un objeto de la clase de fuera y usa sus campos a secas. La estática, no.

</details>

<details class="aviso pregunta">
<summary>¿Cómo creas desde otra clase un <code>Camarote</code>, clase interna de <code>Barco</code>?</summary>

Con un barco delante: `barco.new Camarote()`.

</details>

<details class="aviso pregunta">
<summary>¿Y un <code>Bote</code>, que es <code>static</code>?</summary>

`new Barco.Bote()`.

</details>

<details class="aviso pregunta">
<summary>Una clase local usa la variable <code>n</code> del método. ¿Puedes hacer <code>n++</code> más abajo?</summary>

No. Tiene que ser `final` o no cambiar nunca.

</details>

<details class="aviso pregunta">
<summary>Desde una clase interna, ¿cómo llegas a un campo de fuera que se llama igual que uno tuyo?</summary>

Con `Barco.this.nombre`.

</details>

<details class="aviso pregunta">
<summary>¿Puede una clase anónima tener un constructor?</summary>

No, porque no tiene nombre.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/12-chuleta.svg" alt="Lo que añade el capítulo 12 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `static class Bote { … }` | Va por libre |
| `new Barco.Bote()` | Crear una estática |
| `class Camarote { … }` | Unida a un barco |
| `barco.new Camarote()` | Crear una interna |
| `Barco.this.nombre` | Campo del de fuera |
| `new Aviso() { … };` | Clase anónima |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Clases anidadas](https://dev.java/learn/language/oop/classes-objects/nested-classes/)
- En inglés, [JLS 8.1.3](https://docs.oracle.com/javase/specs/jls/se25/html/jls-8.html#jls-8.1.3), las clases internas y su objeto de fuera; [JLS 14.3](https://docs.oracle.com/javase/specs/jls/se25/html/jls-14.html#jls-14.3), las locales; [JLS 15.9.5](https://docs.oracle.com/javase/specs/jls/se25/html/jls-15.html#jls-15.9.5), las anónimas, y el [JEP 395](https://openjdk.org/jeps/395), que permite los miembros `static` en Java 16. La página de dev.java aún cuenta la regla anterior.
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
