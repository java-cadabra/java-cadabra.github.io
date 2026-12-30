---
title: "Primeros pasos con Spring"
description: "Qué problema resuelve el contenedor de Spring, cómo se le describen los objetos con @Configuration y @Bean, y cómo se arranca y se usa desde un main, sin Spring Boot."
sidebar: {"order": 1, "label": "01 · Primeros pasos con Spring", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué problema resuelve Spring y qué es su contenedor.
- Describir los objetos de una aplicación con `@Configuration` y `@Bean`.
- Arrancar el contenedor desde un `main` y pedirle objetos.
- Por qué dos clases reciben el mismo objeto sin que tú lo repartas.
- Leer el error que sale cuando falta un bean.

</div>

## El problema: alguien tiene que conectar los objetos

La clínica veterinaria de este curso tiene dos servicios. `Recepcion` da de alta mascotas y `Recordatorios` avisa de sus vacunas. Los dos necesitan el fichero de mascotas, `Mascotas`, y lo reciben por el constructor:

```java
public class Recordatorios {

    private final Mascotas mascotas;
    private final Avisos avisos;

    public Recordatorios(Mascotas mascotas, Avisos avisos) {
        this.mascotas = mascotas;
        this.avisos = avisos;
    }
```

Lo que una clase necesita para trabajar son sus **dependencias**. `Recordatorios` tiene dos, y no sabe de dónde salen: `Mascotas` y `Avisos` son interfaces, y otro le da los objetos ya hechos. Eso es bueno, porque en un test puedes darle unos de prueba.

Pero ese «otro» hay que escribirlo. Aquí es el `main`:

```java
Recepcion recepcion = new Recepcion(new MascotasEnMemoria());
Recordatorios recordatorios = new Recordatorios(new MascotasEnMemoria(), new AvisosPorConsola());

recepcion.registrar("724-01", "Luna", "600 111 222");
recordatorios.recordarVacuna("724-01");
```

Compila, y falla al ejecutarse:

```text
No hay ninguna mascota con el chip 724-01
```

Hay **dos ficheros**, uno por cada `new MascotasEnMemoria()`. Luna está en el de `Recepcion`, y `Recordatorios` busca en el suyo, que está vacío.

<pre class="mermaid">flowchart LR
  R[&quot;Recepcion&quot;] --&gt; M1[&quot;MascotasEnMemoria&lt;br&gt;con Luna&quot;]
  A[&quot;Recordatorios&quot;] --&gt; M2[&quot;MascotasEnMemoria&lt;br&gt;vacío&quot;]
  A --&gt; C[&quot;AvisosPorConsola&quot;]</pre>

*Con dos `new`, cada servicio tiene su propio fichero.*

Se arregla creando uno solo y pasándolo a los dos. Con cuatro objetos es fácil. Con cien, ese código es largo, hay que escribirlo en el orden correcto y un despiste como este no lo detecta el compilador. Ese trabajo es el que hace Spring.

## Qué hace Spring

Tú describes qué objetos hay y qué necesita cada uno. Spring los crea, los conecta y te los da ya montados. La pieza que lo hace se llama **contenedor**, y cada objeto que gestiona es un **bean**.

<img src="/img/cursos/spring-framework/01-primeros-pasos/oficial-container-magic.png" alt="Tus clases y los metadatos de configuración entran en el contenedor de Spring, y sale un sistema configurado y listo para usar" width="380" height="226" loading="lazy" />

*Entran tus clases (Your Business Objects) y su descripción (Configuration Metadata); sale el sistema listo para usar. Imagen de la documentación oficial de Spring.*

<div class="aviso info">
<p class="aviso-titulo">Qué son la inversión de control y la inyección de dependencias</p>

Lo normal es que una clase cree o busque lo que necesita. Aquí es al revés: lo recibe de fuera. A ese cambio se le llama **inversión de control** (IoC, por sus siglas en inglés). La **inyección de dependencias** (DI) es la forma en que lo hace Spring: el contenedor crea el objeto y le pasa sus dependencias, por ejemplo en el constructor. `Recordatorios` ya está escrita así, sin Spring.

</div>

No todo es un bean. Lo son los servicios, los que guardan datos o los que envían avisos. `Mascota`, no: hay una por cada animal, y las crea tu código cuando hacen falta.

## Añadir Spring al proyecto

Con una dependencia basta. `spring-context` trae el contenedor y, detrás, los demás módulos que necesita, como `spring-core` y `spring-beans`.

<div class="pestanas">

<p class="pestana-titulo">Maven (pom.xml)</p>

En `<dependencies>`:

```xml
<dependency>
    <groupId>org.springframework</groupId>
    <artifactId>spring-context</artifactId>
    <version>7.1.1</version>
</dependency>
```

<p class="pestana-titulo">Gradle (build.gradle)</p>

```groovy
dependencies {
    implementation("org.springframework:spring-context:7.1.1")
}
```

</div>

<!-- /pestañas -->

<div class="aviso info">
<p class="aviso-titulo">¿Y Spring Boot?</p>

Spring Boot va **encima** de Spring Framework: el contenedor es el mismo, pero lo arranca él y tú no lo ves. En este curso lo arrancas tú, para saber qué pasa cuando lo hace Boot. Spring Boot 4.2.1 usa esta misma versión, la 7.1.1.

</div>

## Describir los objetos: `@Configuration` y `@Bean`

La descripción se escribe en una clase normal de Java con dos anotaciones:

```java
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class ClinicaConfig {

    @Bean
    public Mascotas mascotas() {
        return new MascotasEnMemoria();
    }

    @Bean
    public Recepcion recepcion(Mascotas mascotas) {
        return new Recepcion(mascotas);
    }
}
```

| Pieza | Qué le dice a Spring |
|---|---|
| `@Configuration` | Esta clase describe beans |
| `@Bean` | Lo que devuelve este método es un bean |
| `mascotas`, el método | El nombre del bean |
| `Mascotas`, lo que devuelve | Su tipo |
| `Mascotas mascotas`, el parámetro | Lo que necesita para crearse |

El parámetro es la clave. A `recepcion(…)` no la llamas tú: la llama Spring, y le pasa el bean de tipo `Mascotas`. Por eso no hay que ordenar nada: si `recepcion` necesita `mascotas`, Spring crea antes `mascotas`.

Las clases `Recepcion` y `MascotasEnMemoria` no cambian ni saben que existe Spring. Toda la relación está en `ClinicaConfig`.

<div class="aviso info">
<p class="aviso-titulo">También verás la configuración en XML</p>

Durante años los beans se escribieron en archivos XML, con una etiqueta `<bean>` por objeto. Sigue funcionando y lo encontrarás en proyectos antiguos. `@Bean` hace el mismo papel que esa etiqueta, y es lo que usa este curso.

</div>

## Arrancar el contenedor

El contenedor es un objeto más. En una aplicación sin web se crea así:

```java
try (var contexto = new AnnotationConfigApplicationContext(ClinicaConfig.class)) {
    Recepcion recepcion = contexto.getBean(Recepcion.class);
    recepcion.registrar("724-01", "Luna", "600 111 222");
}
```

- **`AnnotationConfigApplicationContext`** es el contenedor que lee clases con anotaciones. Está en el mismo paquete que `@Bean`: `org.springframework.context.annotation`. En su constructor va la clase de configuración, y al acabar esa línea los beans de este capítulo ya están creados.
- **`getBean(Recepcion.class)`** pide un bean por su tipo.
- **`try (…)`** cierra el contenedor al salir. Después de cerrarlo ya no da beans.

<div class="aviso info">
<p class="aviso-titulo">Qué es un <code>ApplicationContext</code></p>

Es la interfaz que representa el contenedor de Spring, y `AnnotationConfigApplicationContext` es una de sus implementaciones. Por eso en los ejemplos la variable se llama `context`, `ctx` o `contexto`, y la gente dice «el contexto» para hablar del contenedor.

</div>

Un bean se puede pedir de tres formas:

| Llamada | Qué devuelve |
|---|---|
| `getBean(Mascotas.class)` | El bean de ese tipo |
| `getBean("mascotas")` | El que se llama así, como `Object` |
| `getBean("mascotas", Mascotas.class)` | El que se llama así, con su tipo |

<div class="aviso ojo">
<p class="aviso-titulo"><code>getBean</code> es para arrancar, no para tus clases</p>

Se llama en el `main`, para tener los primeros objetos. Si `Recordatorios` llamara a `getBean` para buscar sus `Mascotas`, dependería de Spring y no podrías probarla sin él. Lo que una clase necesita lo recibe en el constructor.

</div>

## Un solo objeto para todos

Este código pide el mismo bean dos veces:

```java
Mascotas una = contexto.getBean(Mascotas.class);
Mascotas otra = contexto.getBean(Mascotas.class);
IO.println(una == otra);
```

```text
true
```

Es el mismo objeto. Si no dices otra cosa, Spring crea **uno por bean** y da siempre ese: a ti y a todos los que lo pidan por parámetro. Se llama bean **singleton**. Así desaparece el error del principio:

<pre class="mermaid">flowchart LR
  subgraph S[&quot;Contenedor de Spring&quot;]
    R[&quot;recepcion&quot;] --&gt; M[&quot;mascotas&lt;br&gt;con Luna&quot;]
    A[&quot;recordatorios&quot;] --&gt; M
    A --&gt; C[&quot;avisos&quot;]
  end</pre>

*Un único bean `mascotas`, compartido por los dos servicios.*

<div class="aviso ojo">
<p class="aviso-titulo">Un <code>new</code> dentro de otro <code>@Bean</code> crea un objeto que Spring no conoce</p>

Este método compila y arranca, pero trae de vuelta el error del principio:

```java
@Bean
public Recepcion recepcion() {
    return new Recepcion(new MascotasEnMemoria());
}
```

Ese `MascotasEnMemoria` no es un bean, así que nadie más lo comparte. Pide `Mascotas` como parámetro.

</div>

## Cuando algo falta

Los beans se crean al arrancar, así que un hueco en la configuración se ve en ese momento y no a media tarde, cuando alguien pide un recordatorio.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>@Bean</code>, Spring no ve el método</p>

Si olvidas `@Bean` encima de `avisos()`, el contenedor no arranca. El mensaje, partido en líneas:

```text
Error creating bean with name 'recordatorios' defined in dev.javacadabra.clinica.ClinicaConfig:
Unsatisfied dependency expressed through method 'recordatorios' parameter 1:
No qualifying bean of type 'dev.javacadabra.clinica.Avisos' available:
expected at least 1 bean which qualifies as autowire candidate. Dependency annotations: {}
```

Se lee en tres pasos: qué bean no se ha podido crear (`recordatorios`), qué parámetro ha fallado (el 1, que es el segundo, porque se cuentan desde 0) y qué tipo falta (`Avisos`).

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Ni la clase puede ser <code>final</code> ni el método <code>private</code> o <code>final</code></p>

Al arrancar, Spring crea una subclase de tu clase de configuración. Con `final` o `private` no puede, y el contenedor no arranca:

```text
@Configuration class 'ClinicaConfig' may not be final. Remove the final modifier to continue.
```

```text
@Bean method 'avisos' must not be private or final; change the method's modifiers to continue.
```

Para qué sirve esa subclase se ve en el capítulo 06.

</div>

## Práctica

La clínica ya funciona a medias: está escrita en Java normal, con el error de los dos ficheros. Vas a arreglarlo dejando que Spring conecte los objetos.

- [ ] Crea una carpeta con los archivos de «El código de partida», que está debajo de esta lista.
- [ ] Ejecuta la clínica y lee el error. Desde el IDE, lanza el `main` de `Clinica`; desde la terminal:

  ```bash
  mvn -q compile exec:java
  ```

- [ ] Añade `spring-context` 7.1.1 al `pom.xml`.
- [ ] Crea la clase `ClinicaConfig` en el paquete `dev.javacadabra.clinica`, con `@Configuration` y cuatro beans: `mascotas`, `avisos`, `recepcion` y `recordatorios`. Los dos últimos reciben lo que necesitan por parámetro.
- [ ] Cambia el `main` de `Clinica`: crea el contenedor en un `try`, pídele `Recepcion` y `Recordatorios`, y deja igual las dos últimas líneas. No puede quedar ningún `new` de las clases de la clínica.
- [ ] Ejecútala otra vez. Tiene que salir:

  ```text
  Aviso al 600 111 222: a Luna le toca la vacuna
  ```

- [ ] Quita el `@Bean` de `avisos()`, ejecútala, busca en el error el bean, el parámetro y el tipo, y vuelve a ponerlo.
- [ ] Ejecuta `mvn test`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>El código de partida</summary>

Crea cada archivo en la ruta indicada, dentro de una carpeta nueva.

`pom.xml`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.javacadabra</groupId>
    <artifactId>clinica-spring</artifactId>
    <version>1.0.0</version>
    <name>Clínica veterinaria con Spring Framework</name>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        <exec.mainClass>dev.javacadabra.clinica.Clinica</exec.mainClass>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>6.1.3</version>
            <scope>test</scope>
        </dependency>
        <dependency>
            <groupId>org.assertj</groupId>
            <artifactId>assertj-core</artifactId>
            <version>3.27.7</version>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.14.1</version>
            </plugin>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-surefire-plugin</artifactId>
                <version>3.7.0</version>
            </plugin>
            <plugin>
                <groupId>org.codehaus.mojo</groupId>
                <artifactId>exec-maven-plugin</artifactId>
                <version>3.8.0</version>
            </plugin>
        </plugins>
    </build>
</project>
```

`src/main/java/dev/javacadabra/clinica/Mascota.java`:

```java
package dev.javacadabra.clinica;

/** Una mascota de la clínica, con el teléfono de quien la cuida. */
public record Mascota(String chip, String nombre, String telefono) {
}
```

`src/main/java/dev/javacadabra/clinica/Mascotas.java`:

```java
package dev.javacadabra.clinica;

import java.util.Optional;

/** El fichero de mascotas de la clínica. */
public interface Mascotas {

    void guardar(Mascota mascota);

    Optional<Mascota> buscar(String chip);
}
```

`src/main/java/dev/javacadabra/clinica/MascotasEnMemoria.java`:

```java
package dev.javacadabra.clinica;

import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

/** Guarda las mascotas en un mapa: se pierden al cerrar el programa. */
public class MascotasEnMemoria implements Mascotas {

    private final Map<String, Mascota> porChip = new HashMap<>();

    @Override
    public void guardar(Mascota mascota) {
        porChip.put(mascota.chip(), mascota);
    }

    @Override
    public Optional<Mascota> buscar(String chip) {
        return Optional.ofNullable(porChip.get(chip));
    }
}
```

`src/main/java/dev/javacadabra/clinica/Avisos.java`:

```java
package dev.javacadabra.clinica;

/** Envía avisos a quien cuida de una mascota. */
public interface Avisos {

    void enviar(String telefono, String texto);
}
```

`src/main/java/dev/javacadabra/clinica/AvisosPorConsola.java`:

```java
package dev.javacadabra.clinica;

/** Escribe el aviso en la consola, en lugar de enviarlo. */
public class AvisosPorConsola implements Avisos {

    @Override
    public void enviar(String telefono, String texto) {
        IO.println("Aviso al " + telefono + ": " + texto);
    }
}
```

`src/main/java/dev/javacadabra/clinica/Recepcion.java`:

```java
package dev.javacadabra.clinica;

/** Da de alta a las mascotas que llegan a la clínica. */
public class Recepcion {

    private final Mascotas mascotas;

    public Recepcion(Mascotas mascotas) {
        this.mascotas = mascotas;
    }

    public void registrar(String chip, String nombre, String telefono) {
        mascotas.guardar(new Mascota(chip, nombre, telefono));
    }
}
```

`src/main/java/dev/javacadabra/clinica/Recordatorios.java`:

```java
package dev.javacadabra.clinica;

/** Recuerda las vacunas a quien cuida de cada mascota. */
public class Recordatorios {

    private final Mascotas mascotas;
    private final Avisos avisos;

    public Recordatorios(Mascotas mascotas, Avisos avisos) {
        this.mascotas = mascotas;
        this.avisos = avisos;
    }

    public void recordarVacuna(String chip) {
        Mascota mascota = mascotas.buscar(chip)
                .orElseThrow(() -> new IllegalArgumentException("No hay ninguna mascota con el chip " + chip));
        avisos.enviar(mascota.telefono(), "a " + mascota.nombre() + " le toca la vacuna");
    }
}
```

`src/main/java/dev/javacadabra/clinica/Clinica.java`:

```java
package dev.javacadabra.clinica;

/** Arranca la clínica: crea los objetos, los conecta y los usa. */
public class Clinica {

    public static void main(String[] args) {
        Recepcion recepcion = new Recepcion(new MascotasEnMemoria());
        Recordatorios recordatorios = new Recordatorios(new MascotasEnMemoria(), new AvisosPorConsola());

        recepcion.registrar("724-01", "Luna", "600 111 222");
        recordatorios.recordarVacuna("724-01");
    }
}
```

`src/test/java/dev/javacadabra/clinica/RecordatoriosTest.java`:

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
    private final Recordatorios recordatorios = new Recordatorios(mascotas, (telefono, texto) -> enviados.add(telefono + ": " + texto));

    @Test
    void avisaAQuienCuidaDeLaMascota() {
        mascotas.guardar(new Mascota("724-01", "Luna", "600 111 222"));

        recordatorios.recordarVacuna("724-01");

        assertThat(enviados).containsExactly("600 111 222: a Luna le toca la vacuna");
    }

    @Test
    void fallaSiNoConoceElChip() {
        assertThatIllegalArgumentException().isThrownBy(() -> recordatorios.recordarVacuna("724-99"))
                .withMessageContaining("724-99");
    }
}
```

</details>

<details class="aviso ejemplo">
<summary>Solución</summary>

En `pom.xml`, dentro de `<dependencies>`:

```xml
<dependency>
    <groupId>org.springframework</groupId>
    <artifactId>spring-context</artifactId>
    <version>7.1.1</version>
</dependency>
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
    public Recepcion recepcion(Mascotas mascotas) {
        return new Recepcion(mascotas);
    }

    @Bean
    public Recordatorios recordatorios(Mascotas mascotas, Avisos avisos) {
        return new Recordatorios(mascotas, avisos);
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
            Recordatorios recordatorios = contexto.getBean(Recordatorios.class);

            recepcion.registrar("724-01", "Luna", "600 111 222");
            recordatorios.recordarVacuna("724-01");
        }
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué es un bean?</summary>

Un objeto que crea, conecta y gestiona el contenedor de Spring. Los demás objetos de tu aplicación, como cada `Mascota`, son objetos normales.

</details>

<details class="aviso pregunta">
<summary>¿Qué cambia en <code>Recordatorios</code> al pasar a Spring?</summary>

Nada. Ya recibía sus dependencias por el constructor. Lo que cambia es quién llama a ese constructor: antes el `main`, ahora el método `recordatorios` de `ClinicaConfig`, que lo ejecuta Spring.

</details>

<details class="aviso pregunta">
<summary>¿De dónde sale el nombre de un bean declarado con <code>@Bean</code>?</summary>

Del nombre del método. `public Mascotas mascotas()` declara un bean llamado `mascotas`.

</details>

<details class="aviso pregunta">
<summary>Dos métodos <code>@Bean</code> tienen un parámetro de tipo <code>Mascotas</code>. ¿Cuántos objetos <code>Mascotas</code> se crean?</summary>

Uno. Los beans son singleton si no dices otra cosa, y los dos métodos reciben el mismo.

</details>

<details class="aviso pregunta">
<summary>El error dice <code>parameter 1</code>. ¿Qué parámetro es?</summary>

El segundo: se cuentan desde 0.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no llamar a <code>getBean</code> dentro de <code>Recepcion</code>?</summary>

Porque `Recepcion` dependería de Spring y no se podría usar ni probar sin él. Es mejor que reciba `Mascotas` en el constructor.

</details>

## Para la chuleta

<img src="/img/cursos/spring-framework/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="223" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `…Context(Config.class)` | Arranca el contenedor |
| `getBean(Tipo.class)` | Pide un bean por tipo |
| `getBean("nombre")` | Pide un bean por nombre |
| `try (var ctx = …)` | Cierra el contenedor |
| `@Configuration` | La clase describe beans |
| `@Bean` | El método crea un bean |
| `nombreDelMetodo()` | Es el nombre del bean |
| `metodo(Tipo t)` | Pide otro bean |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Introducción al contenedor de IoC y a los beans](https://docs.spring.io/spring-framework/reference/core/beans/introduction.html)
- [Visión general del contenedor](https://docs.spring.io/spring-framework/reference/core/beans/basics.html)
- [Conceptos básicos: `@Bean` y `@Configuration`](https://docs.spring.io/spring-framework/reference/core/beans/java/basic-concepts.html)
- [Crear el contenedor con `AnnotationConfigApplicationContext`](https://docs.spring.io/spring-framework/reference/core/beans/java/instantiating-container.html)
- Comprobado con Spring Framework 7.1.1 y el JDK 25.0.3: los mensajes de error, las salidas y los módulos que trae `spring-context`.

</details>
