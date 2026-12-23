---
title: "Paquetes y acceso"
description: "Organizar las clases en paquetes e importarlas, decidir qué ve cada una, hasta dónde llega una variable y cómo hacer un objeto que nadie pueda cambiar."
sidebar: {"order": 11, "label": "11 · Paquetes y acceso", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Poner una clase en un paquete y usarla desde otro.
- Qué importa `import`, qué no y qué hacer si dos clases se llaman igual.
- Elegir entre `private`, nada, `protected` y `public`.
- Hasta dónde llega una variable.
- Hacer una clase inmutable, con copias de lo que se pueda cambiar.

</div>

## Paquetes

Un **paquete** agrupa clases relacionadas y evita que choquen los nombres. Se dice al principio del archivo; antes solo puede haber comentarios:

```java
package dev.javacadabra.hotel;

public class Habitacion { … }
```

El nombre completo de la clase es `dev.javacadabra.hotel.Habitacion`. Por convención, los paquetes van en minúsculas y empiezan por un dominio de internet al revés, y el archivo va en carpetas iguales: `dev/javacadabra/hotel/Habitacion.java`.

`hotel.cocina` es un subpaquete de `hotel` solo por el nombre. Para importar y para el acceso son **dos paquetes distintos**.

Sin `package`, la clase queda en el paquete sin nombre. Vale para probar algo; una clase con paquete no puede usarla.

## `import`

Las clases del mismo paquete y las de `java.lang` (`String`, `Math`, `IO`…) se usan sin más. Para las demás, el nombre completo o un `import`:

```java
import java.util.ArrayList;   // una clase
import java.util.*;           // todas las de java.util
```

`import` no copia ni carga nada: solo te deja escribir el nombre corto. Si se te olvida, sale `cannot find symbol`.

<div class="aviso ojo">
<p class="aviso-titulo">Ojo</p>

El asterisco no entra en otros paquetes: `import java.util.*;` no trae `java.util.concurrent`.

</div>

El orden en el archivo es fijo: `package`, los `import` y las clases.

### Dos clases con el mismo nombre

`Date` está en `java.util` y en `java.sql`. Si importas los dos paquetes con asterisco, no hay error hasta que la usas:

```text
error: reference to Date is ambiguous
```

El `import` de una clase concreta gana al del asterisco. Si necesitas las dos en el mismo archivo, importa una y escribe la otra con su nombre completo, `java.sql.Date`.

### `import static`

Trae campos y métodos `static`, para no repetir el nombre de la clase:

```java
import static java.lang.Math.max;

int mayor = max(3, 5);   // en vez de Math.max
```

Se escribe en ese orden: `static import` no compila. Úsalo poco, porque quien lee no ve de dónde sale `max`.

<div class="aviso info">
<p class="aviso-titulo">Más allá del examen 1Z0-830</p>

Desde **Java 25**, `import module java.base;` trae de una vez todos los paquetes que ofrece un **módulo**, un grupo de paquetes. `java.base` incluye `java.util`, `java.io` y muchos más. En un archivo compacto ya está hecho, y por eso allí no importas nada de `java.base`.

</div>

## Quién puede ver qué

Hay cuatro niveles de acceso, y tres palabras: el cuarto es no poner nada, y se llama acceso **de paquete**.

| Modificador | Su clase | Su paquete | Subclases de fuera | Todos |
|---|---|---|---|---|
| `private` | ✅ | — | — | — |
| (nada) | ✅ | ✅ | — | — |
| `protected` | ✅ | ✅ | ✅ | — |
| `public` | ✅ | ✅ | ✅ | ✅ |

Valen para campos, métodos y constructores. Una clase que no está dentro de otra solo puede ser `public` o de paquete.

Cuando no se puede, el compilador dice por qué:

```text
error: numero has private access in Habitacion
error: Limpieza is not public in hotel; cannot be accessed from outside package
```

Tres detalles que caen en el examen:

- `private` es por **clase**, no por objeto. Una habitación puede leer los campos `private` de otra habitación.
- Un miembro (un campo o un método) `public` de una clase que no es `public` no se puede usar desde otro paquete, salvo que lo herede una clase `public`: primero hay que poder ver la clase.
- Desde otro paquete, una subclase llega a lo `protected` que ha heredado, pero no a través de un objeto de la superclase. Si `Suite` hereda de `Habitacion`, puede usar `precio` y `otraSuite.precio`, no `otraHabitacion.precio`. Lo `protected static` no tiene ese límite.

<div class="aviso info">
<p class="aviso-titulo">Qué es encapsular</p>

Esconder los datos y ofrecer métodos para usarlos. Si `ocupada` es `private`, solo cambia por donde tú digas, y nadie puede dejar la habitación en un estado absurdo.

</div>

```java
public class Habitacion {

    private boolean ocupada;

    public boolean isOcupada() {
        return ocupada;
    }

    public boolean reservar() {
        if (ocupada) {
            return false;
        }
        ocupada = true;
        return true;
    }
}
```

Un método que devuelve un campo es un **getter**: `getNumero()`, o `isOcupada()` si es `boolean`. El que lo cambia es un **setter**, `setNumero(…)`. No los escribas todos por costumbre: `reservar()` dice más que `setOcupada(true)`, y además comprueba.

La regla es sencilla: **`private` mientras no haya un motivo** para abrir. Los campos, siempre, menos las constantes.

## Hasta dónde llega una variable

El **ámbito** de una variable es la zona del código donde existe su nombre:

| Variable | Existe |
|---|---|
| Local | Desde que se declara hasta el final de su bloque `{ }` |
| De un `for` | Solo en ese `for` |
| Parámetro | Todo el método |
| Campo | Toda la clase |

```java
if (libre) {
    int precio = 60;
}
IO.println(precio);   // no compila: cannot find symbol
```

Una variable local no puede repetir el nombre de otra local o de un parámetro que siga vivo (`variable precio is already defined`). El de un **campo**, sí: lo tapa, y para llegar al campo se usa `this.precio`.

Declara cada variable lo más tarde y lo más adentro que puedas.

## Objetos que no cambian

Un objeto **inmutable** no cambia después de crearlo. Se puede compartir sin miedo: nadie te lo va a modificar. `String` lo es.

Receta para una clase inmutable:

1. La clase, `final`: nadie puede hacer una subclase que se comporte de otra manera.
2. Los campos, `private final`.
3. Ningún método que cambie los datos.
4. **Copias** de lo que se pueda cambiar desde fuera, como un array.

El cuarto se olvida mucho. `final` impide cambiar de array, no cambiar lo que hay dentro:

```java
final class Factura {

    private final int[] noches;

    Factura(int[] noches) {
        this.noches = noches;   // mal: es el array de quien llama
    }
}
```

```java
int[] precios = {60, 70};
Factura factura = new Factura(precios);
precios[0] = 0;   // acaba de cambiar la factura
```

Se arregla guardando una copia, y devolviendo otra en el getter:

```java
Factura(int[] noches) {
    this.noches = Arrays.copyOf(noches, noches.length);
}

int[] getNoches() {
    return Arrays.copyOf(noches, noches.length);
}
```

Se llaman **copias defensivas**. Con campos `int` o `String` no hacen falta.

¿Y si necesitas «cambiar» algo? El método devuelve **un objeto nuevo** con el cambio y deja el primero igual, como hace `toUpperCase()` en `String`.

<div class="aviso info">
<p class="aviso-titulo">En otro curso</p>

Los `record` escriben casi todo esto por ti: `record Factura(String cliente, int total) { }`. Entran en el examen y se ven en el curso de objetos. Las copias defensivas las sigues poniendo tú.

</div>

## Práctica

Un hotel y su recepción, en dos paquetes: la recepción solo ve lo que el hotel hace público.

- [ ] En el proyecto Maven del capítulo 01, o en uno vacío con Java 25, crea en `src/main/java` el paquete `dev.javacadabra.practicas.fundamentos.cap11.hotel`. Las cuatro primeras clases van ahí.
- [ ] `Hotel`, `public final`: la constante `public` `NOMBRE`, con `"Hotel Mirador"`, y un constructor `private` y vacío, para que nadie cree objetos.
- [ ] `Habitacion`, `public`:
  - Campos `private`: `int numero`, que no cambia, y `boolean ocupada`.
  - Un constructor `public` con el número.
  - Métodos `public`: `getNumero()`, `isOcupada()`, `boolean reservar()` y `void liberar()`. `reservar()` devuelve `false` si ya estaba ocupada; si no, la ocupa y devuelve `true`.
- [ ] `Limpieza`, que solo se vea en su paquete, con `static boolean puedeEntrar(Habitacion habitacion)`: si está libre.
- [ ] `Factura`, `public` e **inmutable**:
  - Un constructor `public` con `String cliente` e `int[] noches`, el precio de cada noche.
  - Métodos `public`: `getCliente()`, `getNoches()`, `int total()` y `Factura conNoche(int precio)`, que devuelve otra factura con una noche más.
- [ ] En el paquete `….cap11.recepcion`, la clase `public` `Recepcion`, con `public static String resumen(Factura factura)`. Con dos noches de 60 y 70, devuelve `"Hotel Mirador: Ana, 130 €"`. Trae el nombre del hotel con `import static`.
- [ ] Prueba a usar `Limpieza` desde `Recepcion`, lee el error y bórralo.
- [ ] Comprueba que sale lo que pide la práctica (a los métodos sin `main`, llámalos desde uno). Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

`hotel/Hotel.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap11.hotel;

/** Los datos fijos del hotel. No se crean objetos de esta clase. */
public final class Hotel {

    public static final String NOMBRE = "Hotel Mirador";

    private Hotel() {
    }
}
```

`hotel/Habitacion.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap11.hotel;

/** Una habitación, que solo cambia de estado con sus propios métodos. */
public class Habitacion {

    private final int numero;
    private boolean ocupada;

    public Habitacion(int numero) {
        this.numero = numero;
    }

    public int getNumero() {
        return numero;
    }

    public boolean isOcupada() {
        return ocupada;
    }

    public boolean reservar() {
        if (ocupada) {
            return false;
        }
        ocupada = true;
        return true;
    }

    public void liberar() {
        ocupada = false;
    }
}
```

`hotel/Limpieza.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap11.hotel;

/** El servicio de limpieza: es cosa del hotel y no se ve desde fuera. */
class Limpieza {

    static boolean puedeEntrar(Habitacion habitacion) {
        return !habitacion.isOcupada();
    }
}
```

`hotel/Factura.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap11.hotel;

import java.util.Arrays;

/** Una factura inmutable: el cliente y el precio de cada noche. */
public final class Factura {

    private final String cliente;
    private final int[] noches;

    public Factura(String cliente, int[] noches) {
        this.cliente = cliente;
        this.noches = Arrays.copyOf(noches, noches.length);
    }

    public String getCliente() {
        return cliente;
    }

    public int[] getNoches() {
        return Arrays.copyOf(noches, noches.length);
    }

    public int total() {
        int suma = 0;
        for (int precio : noches) {
            suma += precio;
        }
        return suma;
    }

    public Factura conNoche(int precio) {
        int[] mas = Arrays.copyOf(noches, noches.length + 1);
        mas[noches.length] = precio;
        return new Factura(cliente, mas);
    }
}
```

`recepcion/Recepcion.java`:

```java
package dev.javacadabra.practicas.fundamentos.cap11.recepcion;

import static dev.javacadabra.practicas.fundamentos.cap11.hotel.Hotel.NOMBRE;

import dev.javacadabra.practicas.fundamentos.cap11.hotel.Factura;

/** La recepción, en otro paquete: solo ve lo que el hotel hace público. */
public class Recepcion {

    public static String resumen(Factura factura) {
        return NOMBRE + ": " + factura.getCliente() + ", " + factura.total() + " €";
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Trae <code>import java.util.*;</code> las clases de <code>java.util.concurrent</code>?</summary>

No. El asterisco solo vale para ese paquete.

</details>

<details class="aviso pregunta">
<summary>Un campo no lleva modificador de acceso. ¿Quién lo ve?</summary>

Su clase y las de su mismo paquete.

</details>

<details class="aviso pregunta">
<summary>¿Puede una habitación leer un campo <code>private</code> de otra habitación?</summary>

Sí. `private` es por clase, no por objeto.

</details>

<details class="aviso pregunta">
<summary>¿Puede ser <code>private</code> una clase que no está dentro de otra?</summary>

No. Solo `public` o de paquete (`modifier private not allowed here`).

</details>

<details class="aviso pregunta">
<summary>Una clase tiene un campo <code>private final int[] datos</code> y un getter que lo devuelve. ¿Es inmutable?</summary>

No. Quien recibe el array puede cambiar lo que hay dentro. Falta devolver una copia, y guardar otra en el constructor.

</details>

<details class="aviso pregunta">
<summary>¿Puede una variable local llamarse como un campo?</summary>

Sí, y lo tapa. Al campo se llega con `this.`.

</details>

## Para la chuleta

<img src="/img/cursos/java-fundamentos/comunes/11-chuleta.svg" alt="Lo que añade el capítulo 11 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `package dev.hotel;` | Al principio del archivo |
| `import java.util.List;` | Usar el nombre corto |
| `import static …Math.max;` | Traer algo static |
| `private` | Solo su clase |
| `(nada)` | Su paquete |
| `protected` | Su paquete y subclases |
| `public` | Todos |
| `private final int[] n;` | No protege el contenido |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Más sobre las clases](https://dev.java/learn/language/oop/classes-objects/more-on-classes/)
- [Crear clases](https://dev.java/learn/language/oop/classes-objects/creating-classes/)
- En inglés, [JLS 6](https://docs.oracle.com/javase/specs/jls/se25/html/jls-6.html), el ámbito (6.3), los nombres que tapan a otros (6.4) y el acceso (6.6, con los detalles de `protected` en 6.6.2); [JLS 7](https://docs.oracle.com/javase/specs/jls/se25/html/jls-7.html), los paquetes y los `import`, y el [JEP 511](https://openjdk.org/jeps/511), que añade `import module` en Java 25.
- Comprobado con el JDK 25.0.3: los mensajes de error y las salidas de los ejemplos.

</details>
