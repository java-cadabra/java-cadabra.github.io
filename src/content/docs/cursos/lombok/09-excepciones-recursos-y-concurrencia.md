---
title: "Excepciones, recursos y concurrencia"
description: "@SneakyThrows y @Cleanup con cuidado, @Locked y @Synchronized para proteger datos entre hilos, y @Getter(lazy = true) para calcular algo una sola vez."
sidebar: {"order": 9, "label": "09 · Excepciones, recursos y concurrencia", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué hace `@SneakyThrows` y en qué dos casos tiene sentido.
- Por qué `try`-with-resources es mejor que `@Cleanup`.
- Proteger datos que usan varios hilos con `@Locked`.
- Cuándo usar el lock de lectura y cuándo el de escritura.
- Calcular algo costoso una sola vez con `@Getter(lazy = true)`.

</div>

Son anotaciones para casos concretos. No las usarás a diario, pero conviene reconocerlas.

## `@SneakyThrows`: no declarar una excepción

<div class="aviso info">
<p class="aviso-titulo">Excepciones comprobadas y no comprobadas</p>

Java te obliga a capturar o declarar las **comprobadas**, como `IOException`. Las **no comprobadas**, las que heredan de `RuntimeException`, no. Esa obligación es solo del compilador: al ejecutar, las dos se lanzan igual.

</div>

`@SneakyThrows` engaña al compilador para que un método lance una excepción comprobada sin decirlo:

```java
@SneakyThrows(IOException.class)
private static Map<String, BigDecimal> leer() {
    // código que puede lanzar IOException
}
```

La excepción **no se envuelve ni se cambia**: sale una `IOException` tal cual. Lombok no la esconde, solo quita la obligación de declararla.

La guía le ve sentido en dos casos:

- **Una interfaz demasiado estricta**, como `Runnable`, cuyo `run()` no deja declarar nada.
- **Una excepción imposible**, como la de `new String(bytes, "UTF-8")`: Java te obliga a pensar en que UTF-8 no exista, y siempre existe.

<div class="aviso ojo">
<p class="aviso-titulo">Después no puedes capturarla</p>

Como el método no la declara, el compilador no te deja escribir su `catch`:

```text
exception IOException is never thrown in body of corresponding try statement
```

Si alguien tiene que reaccionar a ese error, no uses `@SneakyThrows`: declara la excepción o conviértela en una tuya, como `LaboratorioNoDisponibleExcepcion`.

</div>

El mismo mensaje sale si indicas una excepción que el método no puede lanzar. Indicarla siempre, en vez de dejar `@SneakyThrows` a secas, evita que se cuelen otras.

## `@Cleanup`: cerrar un recurso

`@Cleanup` delante de una variable local llama a su `close()` al salir del bloque:

```java
@Cleanup InputStream entrada = new FileInputStream("tarifas.csv");
```

**Usa `try`-with-resources**, que es de Java y hace lo mismo mejor. La diferencia se ve cuando fallan el código y también el cierre:

| | Qué error te llega |
|---|---|
| `@Cleanup` | El del cierre; el original se pierde |
| `try`-with-resources | El original, con el del cierre añadido |

`@Cleanup` solo gana si el recurso no es `AutoCloseable`: llama a su `close()` o al método que le digas, como `@Cleanup("dispose")`.

## `@Locked`: varios hilos a la vez

En una aplicación web, cada petición va en un hilo, y todos comparten los mismos beans. Si un bean guarda datos que cambian, hay que protegerlos.

<div class="aviso info">
<p class="aviso-titulo">Qué es un lock</p>

Es un cerrojo: el hilo que lo tiene pasa, y los demás esperan a que lo suelte. Java trae `synchronized` y, en `java.util.concurrent.locks`, clases como `ReentrantLock`.

</div>

`@Locked` rodea el método: coge el lock al entrar y lo suelta al salir, también si hay una excepción. El campo del lock lo crea Lombok.

```java
@Locked
public void llega(String mascota) {
    mascotas.addLast(mascota);
}
```

Cuando hay más lecturas que cambios, conviene distinguirlas:

| Anotación | Para | Quién espera |
|---|---|---|
| `@Locked.Read` | mirar | solo los que cambian |
| `@Locked.Write` | cambiar | todos |

Así, muchos hilos pueden leer a la vez, y quien cambia algo lo hace solo.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>@Locked.Read</code> en un método que cambia datos, se pierden</p>

El lock de lectura deja pasar a varios a la vez. Medido en la clínica, con 5000 hilos que añaden una mascota cada uno y la anotación equivocada en `llega`: quedaron 2530. No sale ningún error.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">No mezcles <code>@Locked</code> con <code>@Locked.Read</code> y <code>@Locked.Write</code></p>

Usan locks de tipos distintos y, por defecto, el mismo campo. No compila, y esta vez el mensaje lo explica:

```text
Expected field $lock to be of type java.util.concurrent.locks.ReadWriteLock but got type java.util.concurrent.locks.Lock. Did you mix @Locked with @Locked.Read/Write on the same generated field?
```

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Basta un método sin proteger</p>

El lock solo sirve si **todos** los métodos que tocan esos datos lo usan. Y solo protege dentro de cada llamada: entre un `cuantas()` y el `llamarSiguiente()` de después, otro hilo puede haberse adelantado.

</div>

### `@Synchronized`

Es lo mismo con el `synchronized` de siempre, pero sobre un campo privado en vez de sobre `this`. Así, ningún código de fuera puede coger tu mismo lock.

La guía recomienda **`@Locked` si usas hilos virtuales**. En código nuevo, elige `@Locked`.

En las dos puedes indicar tu propio campo, como `@Locked("cerrojo")`, pero tienes que declararlo tú: si no existe, el error es `The field cerrojo does not exist.`

## `@Getter(lazy = true)`: calcular una vez

Hay datos que cuesta conseguir y que quizá nadie pida. Con `lazy = true` se calculan **la primera vez que se llama al getter** y se guardan:

```java
@Getter(lazy = true)
private final Map<String, BigDecimal> tarifas = leer();
```

El campo tiene que ser `private final` y llevar su valor puesto. Si falta una de las dos cosas, no compila:

```text
'lazy' requires the field to be private and final.
'lazy' requires field initialization.
```

Aunque lo pidan varios hilos a la vez, se calcula una sola vez, y lo mismo si el resultado es `null`.

<div class="aviso ojo">
<p class="aviso-titulo">Dentro de la clase, usa también el getter</p>

Lombok cambia el tipo del campo por un `AtomicReference`, una caja donde guarda el resultado. Escribe siempre `getTarifas()`, nunca `tarifas`.

</div>

## Práctica

Vas a leer los precios de la clínica desde un archivo y a crear una sala de espera que usan varios hilos.

- [ ] Crea `src/main/resources/tarifas.csv` con tres líneas: `consulta;30.00`, `vacuna;25.50` y `analitica;42.00`.
- [ ] En `infraestructura.adaptador.salida.tarifas`, crea `Tarifario`, un `@Component` con el campo `Map<String, BigDecimal> tarifas`, que se calcula una sola vez llamando a `leer()`.
- [ ] Escribe `leer()`, `private static`: abre `/tarifas.csv` con `Tarifario.class.getResourceAsStream(…)` en un `try`-with-resources y devuelve el mapa. No declares ni captures la `IOException`.
- [ ] En `infraestructura.adaptador.salida.espera`, crea `SalaDeEspera`, un `@Component` con un `Deque<String>` y tres métodos: `void llega(String mascota)`, que añade al final; `String llamarSiguiente()`, que saca la primera; e `int cuantas()`.
- [ ] Protege los tres métodos con el lock que le toca a cada uno.
- [ ] Ejecuta `./mvnw clean test`: 6 en verde.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`tarifas.csv`:

```text
consulta;30.00
vacuna;25.50
analitica;42.00
```

`Tarifario.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.tarifas;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.stream.Collectors;

import org.springframework.stereotype.Component;

import lombok.Getter;
import lombok.SneakyThrows;

/** Los precios de la clínica, leídos de tarifas.csv la primera vez que se piden. */
@Component
public class Tarifario {

    @Getter(lazy = true)
    private final Map<String, BigDecimal> tarifas = leer();

    @SneakyThrows(IOException.class)
    private static Map<String, BigDecimal> leer() {
        try (var lector = new BufferedReader(new InputStreamReader(
                Tarifario.class.getResourceAsStream("/tarifas.csv"), StandardCharsets.UTF_8))) {
            return lector.lines()
                    .map(linea -> linea.split(";"))
                    .collect(Collectors.toUnmodifiableMap(partes -> partes[0], partes -> new BigDecimal(partes[1])));
        }
    }
}
```

`SalaDeEspera.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.espera;

import java.util.ArrayDeque;
import java.util.Deque;

import org.springframework.stereotype.Component;

import lombok.Locked;

/** Las mascotas que esperan, por orden de llegada. La usan varios hilos a la vez. */
@Component
public class SalaDeEspera {

    private final Deque<String> mascotas = new ArrayDeque<>();

    @Locked.Write
    public void llega(String mascota) {
        mascotas.addLast(mascota);
    }

    @Locked.Write
    public String llamarSiguiente() {
        return mascotas.pollFirst();
    }

    @Locked.Read
    public int cuantas() {
        return mascotas.size();
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué excepción sale de un método con <code>@SneakyThrows</code> que lanza una <code>IOException</code>?</summary>

La misma `IOException`, sin envolver.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo no deberías usarla?</summary>

Cuando alguien tenga que capturar esa excepción: el compilador no le dejará.

</details>

<details class="aviso pregunta">
<summary>El código falla y, al cerrar, falla también el recurso. ¿Qué diferencia hay entre <code>@Cleanup</code> y <code>try</code>-with-resources?</summary>

Con `@Cleanup` pierdes el error original. Con `try`-with-resources te llega el original, y el del cierre va añadido.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>llamarSiguiente()</code> lleva el lock de escritura, si «lee» la primera?</summary>

Porque también la saca de la cola: cambia los datos.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo se lee <code>tarifas.csv</code>?</summary>

La primera vez que alguien llama a `getTarifas()`. Después se devuelve siempre el mismo mapa.

</details>

## Para la chuleta

<img src="/img/cursos/lombok/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@SneakyThrows` | No declara la excepción |
| `@Cleanup` | Cierra al salir |
| `@Locked` | Un hilo cada vez |
| `@Locked.Read` | Varios leen a la vez |
| `@Locked.Write` | Cambia uno solo |
| `@Synchronized` | Lock de siempre, privado |
| `@Getter(lazy = true)` | Se calcula una vez |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [@SneakyThrows](https://projectlombok.org/features/SneakyThrows)
- [@Cleanup](https://projectlombok.org/features/Cleanup)
- [@Locked](https://projectlombok.org/features/Locked)
- [@Synchronized](https://projectlombok.org/features/Synchronized)
- [@Getter(lazy=true)](https://projectlombok.org/features/GetterLazy)
- Comprobado con Lombok 1.18.48 en la clínica, porque la documentación no lo dice: los mensajes, lo que hace `try`-with-resources cuando fallan el código y el cierre, y las mascotas que se pierden con el lock equivocado. Que `@Cleanup` pierde el error original sí lo dice la guía; preferir `try`-with-resources es consejo de este curso.

</details>
