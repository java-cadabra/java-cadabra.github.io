---
title: "Nombres, anotaciones y herencia"
description: "Reglas sobre cómo se llaman las clases, qué anotaciones llevan y de quién heredan: haveSimpleNameEndingWith, areAnnotatedWith, areMetaAnnotatedWith, areAssignableTo e implement, y cómo combinarlas con and y andShould."
sidebar: {"order": 3, "label": "03 · Nombres, anotaciones y herencia", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Elegir clases por su nombre, por sus anotaciones o por lo que heredan.
- Distinguir el nombre simple del nombre completo.
- Saber cuándo usar `implement` y cuándo `areAssignableTo`.
- Encontrar anotaciones que están dentro de otras.
- Exigir dos cosas a la vez con `andShould`.

</div>

## Una convención también es arquitectura

En el capítulo 02 las reglas hablaban de **dónde** está una clase. Las de este hablan de **qué es**: cómo se llama, qué anotaciones lleva y de quién hereda.

Casi todos los equipos tienen acuerdos de este tipo: las excepciones terminan en `Excepcion`, los controladores van en el paquete `rest`… Nadie los discute, pero tampoco los comprueba nadie, y en cuanto hay prisa aparece la primera excepción a la norma.

Casi todos los métodos de este capítulo existen en dos formas. En `that()` **eligen** clases; en `should()` **exigen**:

| Para elegir, en `that()` | Para exigir, en `should()` |
|---|---|
| `haveSimpleNameEndingWith("…")` | `haveSimpleNameEndingWith("…")` |
| `areAnnotatedWith(X.class)` | `beAnnotatedWith(X.class)` |
| `areAssignableTo(X.class)` | `beAssignableTo(X.class)` |
| `implement(X.class)` | `implement(X.class)` |
| `areInterfaces()` | `beInterfaces()` |

El truco para recordarlo es leer la frase: «clases que **están** anotadas» (`are`), «deben **estar** anotadas» (`be`).

## Por su nombre

```java
classes().that().haveSimpleNameStartingWith("Foo")
    .should().resideInAPackage("com.foo")
```

El **nombre simple** es el de la clase, sin el paquete. Con `dev.javacadabra.clinica.dominio.modelo.Visita`, el nombre simple es `Visita`.

| Método | Qué mira | Qué admite |
|---|---|---|
| `haveSimpleName("Visita")` | Nombre simple | El texto exacto |
| `haveSimpleNameStartingWith("Visita")` | Nombre simple | El principio |
| `haveSimpleNameEndingWith("Controller")` | Nombre simple | El final |
| `haveSimpleNameContaining("Repositorio")` | Nombre simple | Cualquier parte |
| `haveNameMatching(".*Bar")` | Nombre **completo** | Una expresión regular |

<div class="aviso ojo">
<p class="aviso-titulo"><code>haveNameMatching</code> compara el nombre completo</p>

`haveNameMatching` compara el nombre **completo**, con el paquete delante, y tiene que coincidir entero. En `that()`, `haveNameMatching("Visita")` no encuentra la clase `Visita`, y la regla falla con `failed to check any classes`. Con `".*Visita"` sí la encuentra, pero también `EstadoVisita`. Para una sola clase, usa mejor `haveSimpleName("Visita")`.

</div>

## Por sus anotaciones

```java
classes().that().areAnnotatedWith(RestController.class)
    .should().resideInAPackage("..entrada.rest..")
```

Solo mira las anotaciones que están escritas **en la propia clase**. Y en Spring eso se queda corto: `@Service`, `@Repository` y `@RestController` también convierten la clase en un componente, aunque no pongas `@Component`.

<div class="aviso info">
<p class="aviso-titulo">Qué es una metaanotación</p>

Es una anotación puesta sobre otra anotación. En el código de Spring, `@Service` lleva encima `@Component`; por eso una clase con `@Service` también es un componente.

</div>

Para seguir esa cadena está `areMetaAnnotatedWith`. En la clínica:

| Regla | Clases que encuentra |
|---|---|
| `areAnnotatedWith(Component.class)` | 3: las que llevan `@Component` escrito |
| `areMetaAnnotatedWith(Component.class)` | 12: además, servicios, controladores, repositorios… |

<div class="aviso ojo">
<p class="aviso-titulo">ArchUnit no ve anotaciones como <code>@Override</code></p>

Algunas anotaciones desaparecen al compilar, como `@Override`, y ArchUnit solo ve los archivos `.class`. Si usas una de ellas, la regla falla al crearse, y entonces **no se ejecuta ninguna** de las de la clase. Maven solo enseña `TestEngine with ID 'archunit' failed to discover tests`; la causa queda en un archivo `.dump`, dentro de `target/surefire-reports`:

```text
Annotation type java.lang.Override has @Retention(SOURCE), thus the information is gone after compile. So checking this with ArchUnit is useless.
```

`@Retention` indica hasta dónde llega una anotación: con `SOURCE`, solo hasta el código fuente.

</div>

## Por lo que heredan

```java
classes().that().implement(Connection.class)
    .should().haveSimpleNameEndingWith("Connection")
```

<img src="/img/cursos/archunit/03-nombres-anotaciones-y-herencia/oficial-inheritance-naming-check.svg" alt="HtmlConnection y FtpConnection implementan Connection con un nombre correcto; SshThing también la implementa, pero su nombre no termina en Connection" width="480" loading="lazy" />

*Diagrama de la guía oficial: `SshThing` implementa `Connection`, pero no termina en «Connection».*

Hay dos métodos parecidos. La diferencia se ve con `VisitaRepositorio`, la interfaz del dominio:

| Método | Qué encuentra en la clínica |
|---|---|
| `implement(VisitaRepositorio.class)` | Solo `VisitaRepositorioEnMemoria` |
| `areAssignableTo(VisitaRepositorio.class)` | `VisitaRepositorioEnMemoria` y **la propia interfaz** |

- **`implement`** es para interfaces: quién las implementa.
- **`areAssignableTo`** vale también para clases: quién se puede guardar en una variable de ese tipo. Incluye la propia clase y todas las que heredan de ella, aunque sea a través de otra.

Esto último es justo lo que hace falta con las excepciones: `areAssignableTo(Exception.class)` las alcanza todas, también las que heredan de otra excepción tuya.

## Combinar condiciones

En el capítulo 02 viste `or()` y `orShould()`. Sus parejas son `and()`, para afinar qué clases eliges, y `andShould()`, para exigir más de una cosa:

```java
classes().that().areInterfaces()
    .and().resideInAPackage("..puerto.salida..")
    .should().haveSimpleNameEndingWith("Puerto")
```

Con `andShould()` se comprueban todas las condiciones, y si una clase incumple dos, salen dos infracciones.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>classes()</code>, para exigir las dos cosas, <code>andShould()</code></p>

Con `classes()`, no confundas `andShould()` con `orShould()`. «Debe estar en `rest` **o** terminar en `Controller`» da por bueno un controlador en cualquier paquete con tal de que el nombre acabe bien. Si quieres las dos cosas, es `andShould()`.

</div>

<div class="aviso info">
<p class="aviso-titulo">En clinica-veterinaria</p>

Las excepciones del dominio terminan en `Excepcion`… menos una. `HoraOcupada` no extiende directamente `RuntimeException`, sino `VisitaNoPermitidaExcepcion`, así que a simple vista no parece una excepción:

```text
Rule 'classes that are assignable to java.lang.Exception should have simple name ending with 'Excepcion'' was violated (1 times):
Class <dev.javacadabra.clinica.dominio.excepcion.HoraOcupada> does not have simple name ending with 'Excepcion' in (HoraOcupada.java:0)
```

</div>

## Práctica

Sigues en la rama `tutorial/archunit`. Conviertes en reglas tres acuerdos de la clínica y arreglas la clase que se salta uno.

- [ ] Escribe `las_excepciones_se_llaman_excepcion`: las clases asignables a `Exception` deben tener un nombre simple que termine en `Excepcion`.
- [ ] Ejecuta `./mvnw test` y comprueba que la regla encuentra `HoraOcupada`.
- [ ] Cambia el nombre de la clase a `HoraOcupadaExcepcion` **desde el editor** (en IntelliJ IDEA, Mayús+F6), para que cambie también en `VisitaServicio`.
- [ ] Escribe `los_controladores_estan_en_rest`: las clases anotadas con `RestController` deben estar en `..entrada.rest..` **y** terminar en `Controller`. Necesitas el `import` de `RestController`.
- [ ] Escribe `los_casos_de_uso_son_interfaces`: las clases de `..puerto.entrada..` deben ser interfaces **y** terminar en `CasoUso`.
- [ ] Estas dos salen en verde a la primera, así que míralas fallar: cambia un momento `"Controller"` por `"Controlador"` y `"CasoUso"` por `"Puerto"`, lee los mensajes y déjalo como estaba.
- [ ] Ejecuta `./mvnw test`: todo en verde, con 13 tests.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `ArquitecturaTest.java`, el `import` de la anotación:

```java
import org.springframework.web.bind.annotation.RestController;
```

Y las tres reglas, debajo de las que ya tenías:

```java
@ArchTest
static final ArchRule las_excepciones_se_llaman_excepcion = classes()
        .that().areAssignableTo(Exception.class)
        .should().haveSimpleNameEndingWith("Excepcion");

@ArchTest
static final ArchRule los_controladores_estan_en_rest = classes()
        .that().areAnnotatedWith(RestController.class)
        .should().resideInAPackage("..entrada.rest..")
        .andShould().haveSimpleNameEndingWith("Controller");

@ArchTest
static final ArchRule los_casos_de_uso_son_interfaces = classes()
        .that().resideInAPackage("..puerto.entrada..")
        .should().beInterfaces()
        .andShould().haveSimpleNameEndingWith("CasoUso");
```

`HoraOcupadaExcepcion.java`:

```java
package dev.javacadabra.clinica.dominio.excepcion;

public class HoraOcupadaExcepcion extends VisitaNoPermitidaExcepcion {

    public HoraOcupadaExcepcion(String veterinario) {
        super(veterinario + " ya tiene una visita a esa hora");
    }
}
```

En `VisitaServicio` cambian el `import` y la línea que la lanza; si renombras desde el editor, se actualizan solos.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué <code>haveNameMatching(&quot;Visita&quot;)</code> no encuentra la clase <code>Visita</code>?</summary>

Porque compara el nombre completo, con el paquete. Con `".*Visita"` saldría, junto con `EstadoVisita`; para esa clase sola, `haveSimpleName("Visita")`.

</details>

<details class="aviso pregunta">
<summary>Una clase lleva <code>@Service</code>. ¿La encuentra <code>areAnnotatedWith(Component.class)</code>?</summary>

No: solo mira las anotaciones escritas en la clase. La encuentra `areMetaAnnotatedWith(Component.class)`, porque `@Service` lleva `@Component`.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>implement</code> y <code>areAssignableTo</code> con una interfaz?</summary>

`implement` encuentra solo las clases que la implementan. `areAssignableTo` incluye también la propia interfaz.

</details>

<details class="aviso pregunta">
<summary>¿Puedes comprobar con ArchUnit que los métodos llevan <code>@Override</code>?</summary>

No. Esa anotación desaparece al compilar y no llega al archivo `.class`.

</details>

<details class="aviso pregunta">
<summary>Quieres que los controladores estén en <code>rest</code> y terminen en <code>Controller</code>. ¿<code>andShould</code> u <code>orShould</code>?</summary>

`andShould`: tienen que cumplir las dos cosas. Con `orShould` bastaría una.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="343" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `haveSimpleName…` | Nombre sin paquete |
| `haveNameMatching(…)` | Regex, nombre completo |
| `areAnnotatedWith(…)` | Anotación directa |
| `areMetaAnnotatedWith(…)` | O dentro de otra |
| `implement(…)` | Implementa la interfaz |
| `areAssignableTo(…)` | Es o hereda de |
| `.andShould()…` | Exige además |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Qué comprobar](https://www.archunit.org/userguide/html/000_Index.html#_what_to_check) (pertenencia a paquetes, herencia y anotaciones)
- [La Lang API](https://www.archunit.org/userguide/html/000_Index.html#_the_lang_api) (combinar predicados y condiciones)
- Comprobado con ArchUnit 1.5.1 en la clínica, porque la guía no lo dice: las clases que encuentra cada método, las metaanotaciones, qué pasa con `@Override`, `andShould()` y los mensajes.

</details>
