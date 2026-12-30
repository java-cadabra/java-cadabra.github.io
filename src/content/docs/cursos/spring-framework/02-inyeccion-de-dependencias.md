---
title: "Inyección de dependencias"
description: "Cómo se pasan a cada bean las dependencias que necesita, por constructor las obligatorias y por setter las opcionales, y cómo se lee y se rompe una dependencia circular."
sidebar: {"order": 2, "label": "02 · Inyección de dependencias", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Pasar por el constructor lo que una clase necesita siempre.
- Dejar para un setter lo que es opcional, con un valor por defecto.
- Por qué un número o un texto suelto no se piden como parámetro.
- Reconocer el error de una dependencia circular y leer qué beans la forman.
- Romper el ciclo sacando a otra clase lo que las dos comparten.

</div>

## Dos formas de recibir una dependencia

En el capítulo 01, el contenedor creaba los objetos y les pasaba lo que necesitaban por el constructor. Hay otra forma: llamar a un método después de crearlos. La diferencia importa, porque dice si la clase puede funcionar sin esa dependencia.

Los ejemplos de esta explicación son de la farmacia de la clínica, que no está en tu proyecto. Tiene dos dependencias: `Existencias`, que sabe cuántas cajas quedan, y `Etiquetas`, que escribe el texto de cada caja.

## Por constructor, lo que hace falta siempre

Sin existencias, la farmacia no puede trabajar. Las pide en el constructor:

```java
public class Farmacia {

    private final Existencias existencias;

    public Farmacia(Existencias existencias) {
        this.existencias = existencias;
    }
}
```

Con esto ganas tres cosas:

- **No se puede olvidar.** `new Farmacia()` no compila.
- **No cambia.** El campo es `final`: se le da valor una vez, en el constructor.
- **Está completa desde el principio.** Nadie recibe una `Farmacia` a medio montar.

Es la forma que recomienda el equipo de Spring, y la que debes usar si no tienes un motivo para otra.

<div class="aviso consejo">
<p class="aviso-titulo">Un constructor con siete parámetros te está avisando</p>

Una clase que necesita tantas cosas suele hacer demasiadas. En lugar de buscar otra forma de pasárselas, divídela.

</div>

## Por setter, lo opcional

Un **setter** es un método que da valor a un campo, como `setEtiquetas`. Sirve para lo que la clase puede no recibir, porque ya tiene un valor razonable:

```java
public class Farmacia {

    private final Existencias existencias;
    private Etiquetas etiquetas = medicamento -> medicamento;

    public Farmacia(Existencias existencias) {
        this.existencias = existencias;
    }

    public void setEtiquetas(Etiquetas etiquetas) {
        this.etiquetas = etiquetas;
    }
}
```

`Etiquetas` es una interfaz con un solo método, `String texto(String medicamento)`, así que el valor por defecto se puede escribir con una lambda: la etiqueta es el nombre del medicamento, sin más. Quien quiera otra cosa llama a `setEtiquetas`.

En la clase de configuración, el método `@Bean` crea el objeto, llama al setter y lo devuelve ya terminado:

```java
@Bean
public Farmacia farmacia(Existencias existencias, Etiquetas etiquetas) {
    Farmacia farmacia = new Farmacia(existencias);
    farmacia.setEtiquetas(etiquetas);
    return farmacia;
}
```

Para Spring, los dos parámetros son iguales: busca un bean de cada tipo y te los pasa. Eres tú quien decide, dentro del método, cuál va al constructor y cuál al setter.

| | Constructor | Setter |
|---|:---:|:---:|
| Dependencia obligatoria | ✅ | — |
| Dependencia opcional | — | ✅ |
| Campo `final` | ✅ | — |
| Se puede cambiar después | — | ✅ |
| Olvidarla no compila | ✅ | — |

<div class="aviso ojo">
<p class="aviso-titulo">Si olvidas llamar al setter, nadie te avisa</p>

El programa compila y el contenedor arranca, aunque el bean `etiquetas` exista. La farmacia usa el valor por defecto. Y si el campo no tuviera ninguno, saldría un `NullPointerException` más tarde, al usarlo. Por eso una dependencia obligatoria no va en un setter.

</div>

<div class="aviso info">
<p class="aviso-titulo">También verás <code>@Autowired</code> en un campo</p>

Es una tercera forma: Spring rellena el campo directamente, sin constructor ni setter. Es corta, pero el campo no puede ser `final` y sin Spring no hay forma cómoda de darle valor en un test. `@Autowired` se ve en el capítulo 03.

</div>

## Los números y los textos no se inyectan así

Spring busca los parámetros de un método `@Bean` **entre los beans**, por su tipo. Un `int` o un `String` no suelen ser beans, así que este método, que quiere recibir el mínimo de cajas que debe haber, no funciona:

```java
@Bean
public Existencias existencias(int minimo) {
    return new ExistenciasEnMemoria(minimo);
}
```

El contenedor no arranca, con el mismo error que cuando falta un bean:

```text
No qualifying bean of type 'int' available
```

Escribe el valor dentro del método: `new ExistenciasEnMemoria(5)`. Para sacarlo del código a un archivo de propiedades está el capítulo 07.

## Dependencias circulares

La consulta receta medicamentos, y pregunta a la farmacia si quedan. La farmacia calcula la dosis, y pregunta a la consulta cuánto pesa el animal. Cada una pide a la otra en el constructor:

```java
@Bean
public Consulta consulta(Farmacia farmacia) {
    return new Consulta(farmacia);
}

@Bean
public Farmacia farmacia(Consulta consulta) {
    return new Farmacia(consulta);
}
```

Para crear `consulta` hace falta `farmacia`, y para crear `farmacia` hace falta `consulta`. No hay por dónde empezar. Es una **dependencia circular**, y el contenedor no arranca. El mensaje, partido en líneas:

```text
Error creating bean with name 'consulta' defined in dev.javacadabra.clinica.ClinicaConfig:
Unsatisfied dependency expressed through method 'consulta' parameter 0:
Error creating bean with name 'farmacia' defined in dev.javacadabra.clinica.ClinicaConfig:
Unsatisfied dependency expressed through method 'farmacia' parameter 0:
Error creating bean with name 'consulta': Requested bean is currently in creation:
Is there an unresolvable circular reference or an asynchronous initialization dependency?
```

Se lee de arriba abajo, siguiendo los nombres: `consulta` pide `farmacia`, que pide `consulta`. El primero y el último son el mismo: ese es el ciclo. La pista que lo distingue de otros errores es `Requested bean is currently in creation`.

## Romper el ciclo

Un ciclo suele decir que algo está en la clase equivocada. La farmacia no necesita la consulta: necesita **el peso**. Si el peso sale a una clase propia, `Historial`, las dos la usan y ninguna depende de la otra en círculo:

<pre class="mermaid">flowchart LR
  C[&quot;Consulta&quot;] -- &quot;¿quedan cajas?&quot; --&gt; F[&quot;Farmacia&quot;]
  F -- &quot;¿cuánto pesa?&quot; --&gt; C</pre>

*Antes: cada una necesita a la otra.*

<pre class="mermaid">flowchart LR
  C[&quot;Consulta&quot;] -- &quot;¿quedan cajas?&quot; --&gt; F[&quot;Farmacia&quot;]
  F -- &quot;¿cuánto pesa?&quot; --&gt; H[&quot;Historial&quot;]
  C --&gt; H</pre>

*Después: la farmacia pide lo que de verdad necesita, y el círculo se abre.*

Para encontrar qué sacar, mira **qué método de la otra usa cada clase**. Aquí, la farmacia solo usa el del peso: ese método, con sus datos, es el que se va a la clase nueva.

<div class="aviso ojo">
<p class="aviso-titulo">Los setters esconden el ciclo, no lo arreglan</p>

Spring puede montar un ciclo si es él quien llama a los setters, con el `@Autowired` del capítulo 03: crea los dos objetos y los conecta después. La documentación lo permite, pero no lo recomienda, porque uno de los dos se entrega sin terminar.

En tu clase de configuración no basta con cambiar el constructor por el setter: si los dos métodos `@Bean` siguen pidiéndose por parámetro, el error es el mismo. Y **Spring Boot no admite ciclos** si no lo activas a propósito, tampoco con setters.

</div>

## Práctica

La clínica va a recordar la primera vacuna al dar de alta a la mascota, y a decir en el aviso a qué horas abre. Por el camino vas a crear un ciclo y a romperlo.

- [ ] Abre el proyecto, con la práctica del capítulo 01 terminada. Si no la hiciste, copia su solución.

**El recordatorio, al registrar**

- [ ] `Recepcion` recibe también `Recordatorios` en el constructor, después de `Mascotas`. En `registrar`, después de guardar la mascota, llama a `recordarVacuna` con su chip.
- [ ] Adapta el método `recepcion` de `ClinicaConfig`. En el `main` de `Clinica`, quita `Recordatorios` y la llamada a `recordarVacuna`: ya la hace `registrar`.
- [ ] Ejecuta la clínica. Tiene que salir un solo aviso:

  ```bash
  mvn -q compile exec:java
  ```

  ```text
  Aviso al 600 111 222: a Luna le toca la vacuna
  ```

**El ciclo**

- [ ] Añade a `Recepcion` el método `public String horario()`, que devuelve `"de 9 a 20 h"`.
- [ ] `Recordatorios` recibe `Recepcion` como tercer parámetro del constructor, y añade `" (" + recepcion.horario() + ")"` al final del texto. Adapta `ClinicaConfig` y ejecuta: el contenedor no arranca. Busca en el error los dos beans del ciclo.
- [ ] Rómpelo. Crea `public record Horario(int apertura, int cierre)`, con un método `texto()` que devuelve `"de 9 a 20 h"` a partir de sus dos números, y un bean `horario` que abre a las 9 y cierra a las 20. `Recordatorios` recibe `Horario` en lugar de `Recepcion`, y `Recepcion` se queda sin el método `horario()`. Adapta `ClinicaConfig`.
- [ ] Adapta `RecordatoriosTest`, que ya no compila: pásale `new Horario(9, 20)` y espera el texto `600 111 222: a Luna le toca la vacuna (de 9 a 20 h)`. Si los tests pasan, esta orden no escribe nada:

  ```bash
  mvn -q test
  ```

- [ ] Ejecuta la clínica, que ya vuelve a arrancar:

  ```text
  Aviso al 600 111 222: a Luna le toca la vacuna (de 9 a 20 h)
  ```

**El texto, opcional**

- [ ] Crea la interfaz `Plantilla`, con el método `String vacuna(Mascota mascota)`.
- [ ] En `Recordatorios`, añade un campo `plantilla` con el texto de siempre como valor por defecto (`a Luna le toca la vacuna`, sin el horario) y el método `setPlantilla`. `recordarVacuna` lo usa para escribir el texto, y le añade el horario.
- [ ] Declara un bean `plantilla` que escriba `te esperamos con Luna para su vacuna`, con el nombre de cada mascota, y pásalo a `Recordatorios` con el setter.
- [ ] Ejecuta la clínica. Tiene que salir:

  ```text
  Aviso al 600 111 222: te esperamos con Luna para su vacuna (de 9 a 20 h)
  ```

- [ ] Ejecuta `mvn test`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

`pom.xml`, `Mascota`, `Mascotas`, `MascotasEnMemoria`, `Avisos` y `AvisosPorConsola` no cambian.

`Horario.java`:

```java
package dev.javacadabra.clinica;

/** Las horas a las que abre y cierra la clínica. */
public record Horario(int apertura, int cierre) {

    public String texto() {
        return "de " + apertura + " a " + cierre + " h";
    }
}
```

`Plantilla.java`:

```java
package dev.javacadabra.clinica;

/** Escribe el texto de un recordatorio. */
public interface Plantilla {

    String vacuna(Mascota mascota);
}
```

`Recepcion.java`:

```java
package dev.javacadabra.clinica;

/** Da de alta a las mascotas que llegan a la clínica y recuerda su primera vacuna. */
public class Recepcion {

    private final Mascotas mascotas;
    private final Recordatorios recordatorios;

    public Recepcion(Mascotas mascotas, Recordatorios recordatorios) {
        this.mascotas = mascotas;
        this.recordatorios = recordatorios;
    }

    public void registrar(String chip, String nombre, String telefono) {
        mascotas.guardar(new Mascota(chip, nombre, telefono));
        recordatorios.recordarVacuna(chip);
    }
}
```

`Recordatorios.java`:

```java
package dev.javacadabra.clinica;

/** Recuerda las vacunas a quien cuida de cada mascota. */
public class Recordatorios {

    private final Mascotas mascotas;
    private final Avisos avisos;
    private final Horario horario;
    private Plantilla plantilla = mascota -> "a " + mascota.nombre() + " le toca la vacuna";

    public Recordatorios(Mascotas mascotas, Avisos avisos, Horario horario) {
        this.mascotas = mascotas;
        this.avisos = avisos;
        this.horario = horario;
    }

    /** Cambia el texto del recordatorio. Si no se llama, se usa el de siempre. */
    public void setPlantilla(Plantilla plantilla) {
        this.plantilla = plantilla;
    }

    public void recordarVacuna(String chip) {
        Mascota mascota = mascotas.buscar(chip)
                .orElseThrow(() -> new IllegalArgumentException("No hay ninguna mascota con el chip " + chip));
        avisos.enviar(mascota.telefono(), plantilla.vacuna(mascota) + " (" + horario.texto() + ")");
    }
}
```

`ClinicaConfig.java`:

```java
package dev.javacadabra.clinica;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/** Dice a Spring qué objetos tiene la clínica y qué necesita cada uno. */
@Configuration
public class ClinicaConfig {

    @Bean
    public Mascotas mascotas() {
        return new MascotasEnMemoria();
    }

    @Bean
    public Avisos avisos() {
        return new AvisosPorConsola();
    }

    @Bean
    public Horario horario() {
        return new Horario(9, 20);
    }

    @Bean
    public Plantilla plantilla() {
        return mascota -> "te esperamos con " + mascota.nombre() + " para su vacuna";
    }

    @Bean
    public Recepcion recepcion(Mascotas mascotas, Recordatorios recordatorios) {
        return new Recepcion(mascotas, recordatorios);
    }

    @Bean
    public Recordatorios recordatorios(Mascotas mascotas, Avisos avisos, Horario horario, Plantilla plantilla) {
        Recordatorios recordatorios = new Recordatorios(mascotas, avisos, horario);
        recordatorios.setPlantilla(plantilla);
        return recordatorios;
    }
}
```

`Clinica.java`:

```java
package dev.javacadabra.clinica;

import org.springframework.context.annotation.AnnotationConfigApplicationContext;

/** Arranca la clínica: crea el contenedor, le pide los objetos y los usa. */
public class Clinica {

    public static void main(String[] args) {
        try (var contexto = new AnnotationConfigApplicationContext(ClinicaConfig.class)) {
            Recepcion recepcion = contexto.getBean(Recepcion.class);

            recepcion.registrar("724-01", "Luna", "600 111 222");
        }
    }
}
```

`RecordatoriosTest.java`:

```java
package dev.javacadabra.clinica;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatIllegalArgumentException;

import java.util.ArrayList;
import java.util.List;
import org.junit.jupiter.api.Test;

/** Prueba la clase sin Spring: como recibe sus dependencias, basta con pasarle unas de prueba. */
class RecordatoriosTest {

    private final Mascotas mascotas = new MascotasEnMemoria();
    private final List<String> enviados = new ArrayList<>();
    private final Recordatorios recordatorios = new Recordatorios(
            mascotas, (telefono, texto) -> enviados.add(telefono + ": " + texto), new Horario(9, 20));

    @Test
    void avisaAQuienCuidaDeLaMascota() {
        mascotas.guardar(new Mascota("724-01", "Luna", "600 111 222"));

        recordatorios.recordarVacuna("724-01");

        assertThat(enviados).containsExactly("600 111 222: a Luna le toca la vacuna (de 9 a 20 h)");
    }

    @Test
    void fallaSiNoConoceElChip() {
        assertThatIllegalArgumentException().isThrownBy(() -> recordatorios.recordarVacuna("724-99"))
                .withMessageContaining("724-99");
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué va en el constructor y qué en un setter?</summary>

En el constructor, lo que la clase necesita siempre. En un setter, lo opcional: aquello para lo que la clase ya tiene un valor por defecto razonable.

</details>

<details class="aviso pregunta">
<summary>En <code>Recordatorios</code>, ¿por qué <code>horario</code> es <code>final</code> y <code>plantilla</code> no?</summary>

`horario` se recibe en el constructor y no cambia. `plantilla` tiene un valor por defecto que `setPlantilla` sustituye después, y un campo `final` no admite un segundo valor.

</details>

<details class="aviso pregunta">
<summary>Declaras el bean <code>plantilla</code>, pero no llamas a <code>setPlantilla</code>. ¿Qué pasa?</summary>

El contenedor arranca sin errores y los avisos salen con el texto por defecto. Declarar un bean no lo conecta con nadie.

</details>

<details class="aviso pregunta">
<summary>En <code>ClinicaConfig</code>, ¿por qué el método <code>horario()</code> no recibe las horas como parámetros <code>int</code>?</summary>

Porque Spring buscaría un bean de tipo `int` y no hay ninguno. Los valores sueltos se escriben dentro del método.

</details>

<details class="aviso pregunta">
<summary>¿Qué parte del error dice que hay un ciclo?</summary>

`Requested bean is currently in creation`. Los nombres de los beans anteriores dicen cuáles lo forman: el primero se repite al final.

</details>

<details class="aviso pregunta">
<summary>¿Por qué crear <code>Horario</code> es mejor que pasar <code>Recepcion</code> por un setter?</summary>

Porque `Recordatorios` no necesita la recepción, solo el horario. Con el setter, las dos clases seguirían dependiendo una de otra. Con `Horario`, el ciclo desaparece, y en el test basta con `new Horario(9, 20)`.

</details>

## Para la chuleta

<img src="/img/cursos/spring-framework/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `Clase(Tipo t)` | Pide lo obligatorio |
| `private final Tipo t;` | Dependencia que no cambia |
| `setTipo(Tipo t)` | Recibe lo opcional |
| `Tipo t = porDefecto;` | Valor si falta el setter |
| `…currently in creation` | Error: hay un ciclo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Inyección de dependencias](https://docs.spring.io/spring-framework/reference/core/beans/dependencies/factory-collaborators.html)
- [Conectar colaboradores automáticamente](https://docs.spring.io/spring-framework/reference/core/beans/dependencies/factory-autowire.html)
- [`SpringApplication.setAllowCircularReferences`](https://github.com/spring-projects/spring-boot/blob/v4.2.1/core/spring-boot/src/main/java/org/springframework/boot/SpringApplication.java), en Spring Boot 4.2.1: por defecto, `false`.
- Comprobado con Spring Framework 7.1.1 y el JDK 25: los mensajes de error, las salidas y el ciclo con setters.

</details>
