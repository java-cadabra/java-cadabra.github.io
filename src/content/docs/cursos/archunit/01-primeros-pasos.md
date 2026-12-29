---
title: "Primeros pasos con ArchUnit"
description: "Qué es ArchUnit, la dependencia para JUnit 6, la primera regla con @AnalyzeClasses y @ArchTest, y cómo se lee un fallo."
sidebar: {"order": 1, "label": "01 · Primeros pasos con ArchUnit"}
---

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué comprueba ArchUnit y de dónde saca la información.
- Qué dependencia añadir a un proyecto con JUnit 6.
- Escribir una regla con `@AnalyzeClasses` y `@ArchTest`.
- Leer el mensaje de una regla que falla.
- Reconocer una regla que no comprueba nada.

</div>

## Qué es ArchUnit

ArchUnit es una biblioteca gratuita para **comprobar la arquitectura de tu código Java con tests**. Comprueba, por ejemplo, las dependencias entre paquetes y clases, las capas o los ciclos.

Piensa en `clinica-veterinaria`, el proyecto de las prácticas: una aplicación pequeña que registra mascotas y programa visitas. Su README dice que las dependencias van hacia dentro: infraestructura → aplicación → dominio. Pero eso es solo una frase: si mañana alguien usa un controlador desde el dominio, el código compila y los tests siguen en verde. Con ArchUnit esa frase se convierte en un test que falla.

<a class="ampliar" href="/img/cursos/archunit/01-primeros-pasos/arquitectura.png"><img src="/img/cursos/archunit/01-primeros-pasos/arquitectura.png" alt="Arquitectura hexagonal de la clínica: la API REST, la persistencia y el laboratorio dependen de la aplicación y del dominio" width="560" height="355" loading="lazy" /></a>

*La arquitectura de la clínica. En este capítulo protegerás el dominio: nada de lo que hay dentro puede mirar hacia fuera.*

## Cómo funciona

ArchUnit no lee tus archivos `.java`. Importa las clases ya compiladas y construye con ellas una estructura de objetos Java que las reglas pueden consultar.

<pre class="mermaid">flowchart LR
  A[&quot;Archivos .java&quot;] --&gt;|compilar| B[&quot;Archivos .class&quot;]
  B --&gt;|importar| C[&quot;JavaClasses&quot;]
  C --&gt; D[&quot;Regla&quot;]
  D --&gt; E[&quot;Pasa, o lista de infracciones&quot;]</pre>

*De tu código a la regla: ArchUnit trabaja sobre el resultado de la compilación. `JavaClasses` es el conjunto de clases importadas con el que se evalúan las reglas.*

<div class="aviso info">
<p class="aviso-titulo">Qué es el bytecode</p>

Es lo que genera el compilador de Java en los archivos `.class`: las instrucciones que ejecuta la JVM. Guarda qué clases, métodos y campos hay y a quién llama cada uno, que es justo lo que necesita ArchUnit.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">ArchUnit tiene que entender tu versión de Java</p>

ArchUnit tiene que entender los archivos `.class` de tu versión de Java. La 1.3.0, por ejemplo, no lee los de Java 25: avisa en el registro y sigue sin esas clases (comprobado en `sistema-reservas-viaje`, donde importó 0):

```text
java.lang.IllegalArgumentException: Unsupported class file major version 69
```

La 69 es Java 25. Se arregla usando una versión más reciente de ArchUnit; la 1.5.1 de este tutorial sí los lee.

</div>

Se divide en tres capas, de abajo arriba:

| Capa | Para qué sirve | Se ve en |
|---|---|---|
| Core | Importar las clases y consultarlas | 10 y 12 |
| Lang | Escribir reglas que se leen como frases | 01 a 04 |
| Library | Reglas complejas ya hechas, como una arquitectura en capas | 05 a 08 |

## La dependencia

El artefacto depende de tu versión de JUnit:

| Artefacto | Cuándo |
|---|---|
| `archunit-junit6` | JUnit 6 |
| `archunit-junit5` | JUnit 5 |
| `archunit` | Otro framework de tests |

La clínica usa Spring Boot 4.2, que trae JUnit 6. Con Maven:

```xml
<dependency>
    <groupId>com.tngtech.archunit</groupId>
    <artifactId>archunit-junit6</artifactId>
    <version>1.5.1</version>
    <scope>test</scope>
</dependency>
```

Con esa basta: incluye la API para escribir los tests y el motor que los ejecuta.

## La primera regla

```java
@AnalyzeClasses(packages = "com.mycompany.myapp")
public class MyArchitectureTest {

    @ArchTest
    public static final ArchRule myRule = classes()
        .that().resideInAPackage("..service..")
        .should().onlyBeAccessed().byAnyPackage("..controller..", "..service..");

}
```

Es el ejemplo de la guía, y tiene tres piezas:

- **`@AnalyzeClasses`** dice qué clases se importan: las de ese paquete y sus subpaquetes.
- **`@ArchTest`** marca cada regla. Lo normal es ponerla en un **campo**: no hay que llamar a nada, JUnit la encuentra y la evalúa. (También vale en un método que reciba las clases importadas; se ve en el capítulo 09.)
- **`ArchRule`** es la regla. Se lee como una frase: «las clases que están en un paquete `service` solo deben ser accedidas desde `controller` o `service`».

<div class="aviso info">
<p class="aviso-titulo">Qué es una API fluida</p>

Es una API en la que cada método devuelve un objeto con el que seguir encadenando llamadas, como los `Stream` de Java: `lista.stream().filter(…).map(…)`. En ArchUnit el editor te va proponiendo cómo puede seguir la frase.

</div>

Hay nombres muy comunes, así que fíjate en los `import` que te propone el editor. Son estos:

```java
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.classes;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchRule;
```

Toda regla sigue el mismo esquema:

| Parte | Qué dice | Ejemplo |
|---|---|---|
| Inicio | Si la regla obliga o prohíbe | `classes()` · `noClasses()` |
| `that()` | De qué clases habla | `resideInAPackage("..service..")` |
| `should()` | Qué deben cumplir | `onlyBeAccessed()…` |

`noClasses()` es la forma natural de prohibir: «**ninguna** clase de A debe depender de B». Los dos puntos de `"..service.."` significan «cualquier número de paquetes»; los patrones se ven a fondo en el capítulo 02.

<div class="aviso ojo">
<p class="aviso-titulo">Sin <code>@ArchTest</code>, la regla no se ejecuta</p>

Si se te olvida `@ArchTest`, la regla no se ejecuta y nadie te avisa: `./mvnw test` acaba en `BUILD SUCCESS`. Cuando escribas una regla, comprueba que el número de tests ha subido.

</div>

### Dejar fuera los tests

`@AnalyzeClasses` importa también las clases de test que estén en ese paquete. Un test del dominio puede usar una clase de infraestructura sin que sea un problema, así que lo normal es excluirlos:

```java
@AnalyzeClasses(packages = "com.mycompany.myapp", importOptions = DoNotIncludeTests.class)
```

Se importa con `import com.tngtech.archunit.core.importer.ImportOption.DoNotIncludeTests;`.

### Sin el soporte de JUnit

La misma regla se puede escribir en un test normal. Así se ve qué hacen por ti las anotaciones:

```java
@Test
public void Services_should_only_be_accessed_by_Controllers() {
    JavaClasses importedClasses = new ClassFileImporter().importPackages("com.mycompany.myapp");

    ArchRule myRule = classes()
        .that().resideInAPackage("..service..")
        .should().onlyBeAccessed().byAnyPackage("..controller..", "..service..");

    myRule.check(importedClasses);
}
```

Son los tres pasos: **importar** las clases, **definir** la regla y **comprobarla** con `check`. Con las anotaciones te ahorras el primero y el último, y además las clases importadas se guardan en una caché que comparten los tests.

## Leer un fallo

Si a `Visita`, que es del dominio, le añades un campo de tipo `VisitaDTO`, que es de la aplicación, la regla de la práctica falla así:

```text
Architecture Violation [Priority: MEDIUM] - Rule 'no classes that reside in a package '..dominio..' should depend on classes that reside in any package ['..aplicacion..', '..infraestructura..']' was violated (1 times):
Field <dev.javacadabra.clinica.dominio.modelo.Visita.dto> has type <dev.javacadabra.clinica.aplicacion.dto.VisitaDTO> in (Visita.java:0)
```

- **La regla**, en inglés y casi como la escribiste. ArchUnit crea el texto a partir del código.
- **La prioridad**, `MEDIUM`: de momento puedes ignorarla.
- **Cuántas infracciones** hay: `was violated (1 times)`.
- **Una línea por infracción**, con quién incumple, qué hace y dónde. Para los campos sale la línea 0; para las llamadas a métodos, la línea exacta.

<div class="aviso ojo">
<p class="aviso-titulo">Un paquete mal escrito en <code>that()</code> hace fallar la regla</p>

Si te equivocas en el paquete del `that()` (aquí, `..domino..`), la regla no encuentra ninguna clase. ArchUnit lo trata como un fallo, para que no tengas una regla que no comprueba nada:

```text
Rule 'no classes that reside in a package '..domino..' should depend on …' failed to check any classes.
```

Se arregla corrigiendo el paquete. El mensaje propone `allowEmptyShould(true)`, pero eso es para cuando de verdad puede no haber clases.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un paquete mal escrito en <code>should()</code> no se nota</p>

Esa protección solo cubre el `that()`. Si la errata está en el `should()` (prohíbes depender de `..infraestrutura..`), la regla pasa siempre: nadie depende de un paquete que no existe. Por eso conviene **ver fallar cada regla una vez** antes de fiarse de ella.

</div>

## Práctica

Vas a convertir en un test la primera frase del README de la clínica: el dominio no depende de nada de fuera.

- [ ] Clona [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales), ábrelo y cambia a la rama del tutorial: `git switch tutorial/archunit`.
- [ ] Añade al `pom.xml` la dependencia `archunit-junit6`, versión 1.5.1, con ámbito `test`.
- [ ] Crea la clase `ArquitecturaTest` en `src/test/java/dev/javacadabra/clinica/`.
- [ ] Haz que analice el paquete `dev.javacadabra.clinica` y deje fuera los tests.
- [ ] Escribe la regla `dominio_no_depende_de_fuera`: ninguna clase de `..dominio..` debe depender de clases que estén en `..aplicacion..` o en `..infraestructura..`. Para el `should()` usa `dependOnClassesThat().resideInAnyPackage(…)`, que admite varios paquetes.
- [ ] Ejecuta `./mvnw test`: tiene que estar en verde, con un test más que antes (7 en vez de 6).
- [ ] Mírala fallar: añade a `Visita` el campo `private dev.javacadabra.clinica.aplicacion.dto.VisitaDTO dto;`, vuelve a ejecutar los tests y lee el mensaje. Después borra el campo.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En el `pom.xml`, dentro de `<dependencies>`:

```xml
<dependency>
    <groupId>com.tngtech.archunit</groupId>
    <artifactId>archunit-junit6</artifactId>
    <version>1.5.1</version>
    <scope>test</scope>
</dependency>
```

Y `src/test/java/dev/javacadabra/clinica/ArquitecturaTest.java`:

```java
package dev.javacadabra.clinica;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

import com.tngtech.archunit.core.importer.ImportOption.DoNotIncludeTests;
import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchRule;

@AnalyzeClasses(packages = "dev.javacadabra.clinica", importOptions = DoNotIncludeTests.class)
class ArquitecturaTest {

    @ArchTest
    static final ArchRule dominio_no_depende_de_fuera = noClasses()
            .that().resideInAPackage("..dominio..")
            .should().dependOnClassesThat().resideInAnyPackage("..aplicacion..", "..infraestructura..");
}
```

`dependOnClassesThat()` se fija en cualquier dependencia: un campo, un parámetro, una llamada, una anotación. En el capítulo 02 se compara con `accessClassesThat()`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Sobre qué trabaja ArchUnit: los archivos <code>.java</code> o los <code>.class</code>?</summary>

Sobre los `.class`. Importa el bytecode y lo convierte en objetos `JavaClass`, agrupados en `JavaClasses`.

</details>

<details class="aviso pregunta">
<summary>¿Qué artefacto hace falta en un proyecto con JUnit 6?</summary>

`com.tngtech.archunit:archunit-junit6`, con ámbito `test`. Incluye la API y el motor.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace <code>@AnalyzeClasses</code> y qué hace <code>@ArchTest</code>?</summary>

`@AnalyzeClasses` dice qué clases se importan. `@ArchTest` marca cada regla para que JUnit la evalúe con esas clases.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo usas <code>noClasses()</code> en vez de <code>classes()</code>?</summary>

Cuando la regla prohíbe algo: ninguna de las clases del `that()` debe cumplir el `should()`.

</details>

<details class="aviso pregunta">
<summary>Una regla dice «failed to check any classes». ¿Qué ha pasado?</summary>

Que ninguna clase importada cumple el `that()`, casi siempre por un paquete mal escrito. ArchUnit lo da por fallo para que no haya reglas que no comprueban nada.

</details>

<details class="aviso pregunta">
<summary>Tu regla sale en verde a la primera. ¿Puedes fiarte?</summary>

Todavía no. Puede tener una errata en el `should()`, o faltarle `@ArchTest`. Rompe el código a propósito y comprueba que falla.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/01-primeros-pasos/chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="223" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `archunit-junit6` | Dependencia para JUnit 6 |
| `@AnalyzeClasses(…)` | Qué clases se importan |
| `DoNotIncludeTests` | Deja fuera los tests |
| `@ArchTest` | Marca una regla |
| `classes().that()…` | Regla que obliga |
| `noClasses().that()…` | Regla que prohíbe |
| `.should()…` | Qué deben cumplir |
| `regla.check(clases)` | Comprueba sin anotaciones |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Introducción](https://www.archunit.org/userguide/html/000_Index.html#_introduction)
- [Instalación](https://www.archunit.org/userguide/html/000_Index.html#_installation)
- [Primeros pasos](https://www.archunit.org/userguide/html/000_Index.html#_getting_started)
- [Ideas y conceptos](https://www.archunit.org/userguide/html/000_Index.html#_ideas_and_concepts)
- [Soporte de JUnit](https://www.archunit.org/userguide/html/000_Index.html#_junit_support) (opciones de importación y caché)
- [Configuración avanzada](https://www.archunit.org/userguide/html/000_Index.html#_advanced_configuration) (`should` vacío)
- Comprobado con ArchUnit 1.5.1 en la clínica, porque la guía no lo dice: los `import`, los mensajes de error, qué cuenta como dependencia, la regla sin `@ArchTest`, la errata en el `should()` y el fallo de la 1.3.0 con Java 25.

</details>
