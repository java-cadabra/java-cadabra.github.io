---
title: "Métodos, campos y reglas generales"
description: "Reglas sobre lo que hay dentro de las clases: methods(), fields() y callMethod, y las reglas de codificación ya hechas de GeneralCodingRules, como prohibir la inyección en campos o la salida por consola."
sidebar: {"order": 4, "label": "04 · Métodos, campos y reglas generales", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Escribir reglas sobre métodos y campos, no solo sobre clases.
- Elegir los miembros de unas clases concretas.
- Prohibir una llamada concreta, como `LocalDate.now()`.
- Usar las reglas de codificación que ArchUnit ya trae hechas.

</div>

## De la clase a sus miembros

Hasta ahora cada regla hablaba de clases enteras. A veces lo que importa está dentro: un método sin anotación, un campo público, una llamada que no debería estar ahí.

<div class="aviso info">
<p class="aviso-titulo">Qué es un miembro</p>

Es todo lo que se declara dentro de una clase: sus campos, sus métodos y sus constructores.

</div>

Para eso, la regla empieza de otra forma:

| Inicio | Prohibir | De qué habla |
|---|---|---|
| `classes()` | `noClasses()` | Clases |
| `methods()` | `noMethods()` | Métodos |
| `fields()` | `noFields()` | Campos |
| `constructors()` | `noConstructors()` | Constructores |
| `members()` | `noMembers()` | Todo lo anterior, menos las clases |

El resto de la frase se construye igual, con `that()` y `should()`:

```java
methods()
    .that().arePublic()
    .and().areDeclaredInClassesThat().resideInAPackage("..controller..")
    .should().beAnnotatedWith(Secured.class)
```

La pieza nueva es **`areDeclaredInClassesThat()`**: pasa del miembro a su clase. A partir de ahí valen los filtros de los capítulos 02 y 03, por paquete, por nombre o por anotación.

<pre class="mermaid">flowchart LR
  A[&quot;methods()&quot;] --&gt; B[&quot;arePublic()&quot;]
  B --&gt;|areDeclaredInClassesThat| C[&quot;resideInAPackage(…)&quot;]
  C --&gt; D[&quot;should()…&quot;]</pre>

*Primero se filtra el método y después la clase en la que está.*

En la clínica sirve, por ejemplo, para exigir que cada método público de un controlador tenga su ruta:

```java
methods().that().arePublic()
    .and().areDeclaredInClassesThat().areAnnotatedWith(RestController.class)
    .should().beMetaAnnotatedWith(RequestMapping.class)
```

Es `beMetaAnnotatedWith` porque `@GetMapping` y `@PostMapping` llevan `@RequestMapping` dentro, como viste en el capítulo 03.

## Campos

```java
fields().that().areDeclaredInClassesThat().resideInAPackage("..dominio.modelo..")
    .should().bePrivate()
```

Parece correcta, pero en la clínica encuentra 7 infracciones que no lo son:

```text
Field <dev.javacadabra.clinica.dominio.modelo.Especie.AVE> does not have modifier PRIVATE in (Especie.java:0)
```

<div class="aviso ojo">
<p class="aviso-titulo">Los valores de un <code>enum</code> también son campos</p>

Los valores de un `enum` son campos. `AVE`, en `enum Especie`, se compila como un campo `public static final`. Lo mismo pasa con las constantes. Para quedarte solo con los datos de cada objeto, añade `.and().areNotStatic()`.

</div>

## Prohibir una llamada

El dominio no debería mirar el reloj. En `Visita`, por ejemplo, la hora actual llega como parámetro, y así los tests pueden fijar la que quieran. Para protegerlo hay que prohibir una llamada concreta:

```java
noClasses().that().resideInAPackage("..dominio..")
    .should().callMethod(LocalDate.class, "now")
```

`callMethod` recibe la clase, el nombre del método y los tipos de sus parámetros. Aquí no hay ninguno, así que solo prohíbe `now()` sin parámetros. `LocalDate.now(reloj)`, que recibe un `Clock` (el reloj de Java, que en un test se puede dejar parado), es otro método y se sigue pudiendo usar.

Para prohibir también `LocalDateTime.now()` se encadena con `orShould()`.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>noClasses()</code>, para prohibir las dos cosas, <code>orShould()</code></p>

Con `noClasses()`, las combinaciones se leen al revés que en el capítulo 03. «Ninguna clase debe hacer A **o** B» prohíbe las dos cosas: es `orShould()`. Con `andShould()` solo fallaría la clase que hiciera A **y** B a la vez.

</div>

<div class="aviso ojo">
<p class="aviso-titulo"><code>callMethod</code> no ve las referencias a métodos</p>

`callMethod` ve las llamadas, también dentro de una lambda (`() -> LocalDate.now()`), pero **no las referencias a métodos** (`LocalDate::now`). Una clase del dominio que la use pasaría sin avisar.

</div>

## Reglas ya hechas

Algunas reglas se repiten en todos los proyectos, y ArchUnit las trae escritas en la clase `GeneralCodingRules`, del paquete `com.tngtech.archunit.library`:

| Constante | Qué prohíbe |
|---|---|
| `NO_CLASSES_SHOULD_USE_FIELD_INJECTION` | Inyectar en campos |
| `NO_CLASSES_SHOULD_ACCESS_STANDARD_STREAMS` | `System.out` y `System.err` |
| `NO_CLASSES_SHOULD_THROW_GENERIC_EXCEPTIONS` | Crear excepciones genéricas, como `new RuntimeException()` |
| `NO_CLASSES_SHOULD_USE_JAVA_UTIL_LOGGING` | `java.util.logging` |
| `NO_CLASSES_SHOULD_USE_JODATIME` | Joda-Time, en lugar de `java.time` |

Son objetos `ArchRule` normales: se guardan en un campo con `@ArchTest` y admiten `because`.

```java
@ArchTest
static final ArchRule sin_java_util_logging = NO_CLASSES_SHOULD_USE_JAVA_UTIL_LOGGING;
```

<div class="aviso info">
<p class="aviso-titulo">Por qué evitar la inyección en campos</p>

Con `@Autowired` en un campo, la clase no dice qué necesita para funcionar: puedes crearla con `new` y fallará más tarde, con un `NullPointerException`. Con un constructor, sus dependencias están a la vista, el campo puede ser `final` y en un test se pasan sin Spring.

</div>

La de los campos no solo busca `@Autowired`: también marca `@Value`. Y la de la consola incluye `printStackTrace()`, porque escribe en la salida de errores.

<div class="aviso info">
<p class="aviso-titulo">En clinica-veterinaria</p>

Hay dos fallos de este tipo. `MascotaController` recibe su caso de uso en un campo, y `Mascota` calcula la edad preguntando la fecha al sistema:

```text
Field <dev.javacadabra.clinica.infraestructura.adaptador.entrada.rest.MascotaController.registrarMascota> is annotated with @Autowired in (MascotaController.java:0)

Method <dev.javacadabra.clinica.dominio.modelo.Mascota.getEdad()> calls method <java.time.LocalDate.now()> in (Mascota.java:55)
```

El segundo es difícil de ver al revisar el código: compila, funciona y da la edad correcta. El problema llegaría al probarlo: un test que comprobara la edad dejaría de pasar en el siguiente cumpleaños de la mascota.

</div>

## Práctica

Sigues en la rama `tutorial/archunit`. Dos reglas ya están hechas y dos las escribes tú.

- [ ] Declara `sin_inyeccion_en_campos` con la regla `NO_CLASSES_SHOULD_USE_FIELD_INJECTION` (importación estática desde `GeneralCodingRules`).
- [ ] Declara `sin_salida_por_consola` con `NO_CLASSES_SHOULD_ACCESS_STANDARD_STREAMS` y explica el motivo con `because`: los mensajes se escriben con SLF4J, la biblioteca de logs que trae Spring Boot.
- [ ] Escribe `el_dominio_no_mira_el_reloj`: ninguna clase de `..dominio..` debe llamar a `LocalDate.now()` ni a `LocalDateTime.now()`.
- [ ] Escribe `los_campos_del_modelo_son_privados`: los campos de las clases de `..dominio.modelo..` que no sean estáticos deben ser privados.
- [ ] Ejecuta `./mvnw test`: fallan dos reglas, con una infracción cada una.
- [ ] Arregla `MascotaController`: campo `private final`, un constructor que lo reciba, y fuera `@Autowired` y su `import`.
- [ ] Arregla `Mascota`: haz que `getEdad` reciba la fecha de hoy (`getEdad(LocalDate hoy)`), como hace `Visita`.
- [ ] Ejecuta `./mvnw test`: todo en verde, con 17 tests.
- [ ] Las otras dos reglas no han fallado nunca. Pruébalas: pon un `System.out.println` en `VisitaServicio` y quita el `private` de un campo de `Visita`, mira los mensajes y deshaz los cambios.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `ArquitecturaTest.java`, los `import` nuevos:

```java
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.fields;
import static com.tngtech.archunit.library.GeneralCodingRules.NO_CLASSES_SHOULD_ACCESS_STANDARD_STREAMS;
import static com.tngtech.archunit.library.GeneralCodingRules.NO_CLASSES_SHOULD_USE_FIELD_INJECTION;

import java.time.LocalDate;
import java.time.LocalDateTime;
```

Y las cuatro reglas:

```java
@ArchTest
static final ArchRule sin_inyeccion_en_campos = NO_CLASSES_SHOULD_USE_FIELD_INJECTION;

@ArchTest
static final ArchRule sin_salida_por_consola = NO_CLASSES_SHOULD_ACCESS_STANDARD_STREAMS
        .because("usamos SLF4J");

@ArchTest
static final ArchRule el_dominio_no_mira_el_reloj = noClasses()
        .that().resideInAPackage("..dominio..")
        .should().callMethod(LocalDate.class, "now")
        .orShould().callMethod(LocalDateTime.class, "now")
        .because("la hora actual llega como parámetro");

@ArchTest
static final ArchRule los_campos_del_modelo_son_privados = fields()
        .that().areDeclaredInClassesThat().resideInAPackage("..dominio.modelo..")
        .and().areNotStatic()
        .should().bePrivate();
```

En `MascotaController`:

```java
private final RegistrarMascotaCasoUso registrarMascota;

public MascotaController(RegistrarMascotaCasoUso registrarMascota) {
    this.registrarMascota = registrarMascota;
}
```

Y en `Mascota`:

```java
/** Años cumplidos. La fecha de hoy llega de fuera, como en {@link Visita}. */
public int getEdad(LocalDate hoy) {
    return Period.between(fechaNacimiento, hoy).getYears();
}
```

Con un solo constructor, Spring lo usa sin necesidad de `@Autowired`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Para qué sirve <code>areDeclaredInClassesThat()</code>?</summary>

Para elegir miembros según la clase en la que están: su paquete, su nombre o sus anotaciones.

</details>

<details class="aviso pregunta">
<summary>Una regla exige que los campos del modelo sean privados y marca los valores de un <code>enum</code>. ¿Por qué?</summary>

Porque cada valor de un `enum` es un campo `public static final`. Se dejan fuera con `.and().areNotStatic()`.

</details>

<details class="aviso pregunta">
<summary>¿Prohíbe <code>callMethod(LocalDate.class, &quot;now&quot;)</code> la llamada <code>LocalDate.now(reloj)</code>?</summary>

No. Sin más parámetros, solo se refiere a `now()`. La que recibe un `Clock` es otro método.

</details>

<details class="aviso pregunta">
<summary>Con <code>noClasses()</code>, ¿cómo prohíbes dos cosas en la misma regla?</summary>

Con `orShould()`: ninguna clase debe hacer la primera **o** la segunda. Con `andShould()` solo fallaría quien hiciera las dos.

</details>

<details class="aviso pregunta">
<summary>¿Qué tiene de malo <code>@Autowired</code> en un campo?</summary>

Que esconde lo que la clase necesita, impide que el campo sea `final` y complica crearla en un test. Se cambia por un constructor.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/comunes/04-chuleta.svg" alt="Lo que añade el capítulo 04 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `methods()` · `fields()` | Regla sobre miembros |
| `areDeclaredInClasses…` | Según su clase |
| `areNotStatic()` | Sin enum ni constantes |
| `callMethod(X.class, "m")` | Llama a ese método |
| `NO_CLASSES_SHOULD_…` | Reglas ya hechas |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [La Lang API](https://www.archunit.org/userguide/html/000_Index.html#_the_lang_api) (componer reglas sobre miembros)
- [La Library API](https://www.archunit.org/userguide/html/000_Index.html#_the_library_api) (reglas generales de codificación)
- Comprobado con ArchUnit 1.5.1 en la clínica, porque la guía no lo dice: los nombres de las constantes, `callMethod` en una regla y lo que no ve, los campos de los `enum`, `@Value`, `printStackTrace()` y los mensajes.

</details>
