---
title: "Importación y clases que faltan"
description: "Decidir qué clases lee ArchUnit con ImportOption, escribir reglas sobre los propios tests y entender qué pasa con las clases que no se han importado."
sidebar: {"order": 12, "label": "12 · Importación y clases que faltan", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Importar clases con `ClassFileImporter`, sin JUnit.
- Escribir tu propia opción de importación.
- Poner reglas a tus tests.
- Saber qué hace ArchUnit con una clase que no ha importado.

</div>

## Importar a mano

`@AnalyzeClasses` usa por debajo `ClassFileImporter`, y tú también puedes usarlo. Es útil para explorar o para usar ArchUnit con otra herramienta de tests:

```java
JavaClasses clases = new ClassFileImporter()
        .withImportOption(ImportOption.Predefined.DO_NOT_INCLUDE_TESTS)
        .importPackages("dev.javacadabra.clinica");

regla.check(clases);
```

| Método | Qué lee |
|---|---|
| `importPackages("…")` | Un paquete y los de dentro |
| `importClasses(A.class, …)` | Clases concretas |
| `importPath("…")` | Una carpeta cualquiera |
| `importClasspath()` | Todo |

ArchUnit **lee** los `.class`, no ejecuta nada. Por eso puede analizar una carpeta compilada de otro proyecto.

## Elegir con una opción

Una `ImportOption` decide, archivo por archivo, si se lee. Hay algunas hechas:

| En `@AnalyzeClasses` | Deja |
|---|---|
| `DoNotIncludeTests.class` | Solo producción |
| `OnlyIncludeTests.class` | Solo tests |
| `DoNotIncludeJars.class` | Sin las bibliotecas |

Y la tuya es una clase con un método:

```java
class SinReglas implements ImportOption {

    @Override
    public boolean includes(Location ubicacion) {
        return !ubicacion.contains("Reglas");
    }
}
```

`Location` es la ruta del archivo, no el nombre del paquete. `contains` busca ese texto en cualquier parte de la ruta, también en las carpetas de fuera del proyecto: elige algo que no pueda aparecer ahí por casualidad.

Si pones varias opciones, una clase entra solo si **todas** la aceptan.

<div class="aviso info">
<p class="aviso-titulo">¿Opción de importación o <code>that()</code>?</p>

Si una sola regla no debe mirar unas clases, usa `that()`. Si ninguna debe verlas, como el código generado, usa una opción: así ni se leen.

</div>

## Reglas para los tests

Los tests también tienen normas. Por ejemplo, Maven solo ejecuta las clases con ciertos nombres: si alguien crea `VisitaPruebas`, sus tests no se lanzan nunca y nadie se entera. Una regla lo avisa.

Va en otra clase, porque necesita otro `@AnalyzeClasses`:

```java
@AnalyzeClasses(packagesOf = ClinicaApplication.class,
        importOptions = {OnlyIncludeTests.class, LosTestsTest.SinReglas.class})
class LosTestsTest { … }
```

`SinReglas` hace falta porque los grupos del capítulo 09, como `ReglasDeCapas`, están junto a los tests y no son tests.

## Las clases que faltan

La clínica usa `String`, `@Service` o `RuntimeException`, y no están en el paquete que importas. ¿Qué sabe ArchUnit de ellas?

<pre class="mermaid">flowchart LR
  A[&quot;Clase que no está en la importación&quot;] --&gt; B{&quot;¿Está en el classpath?&quot;}
  B --&gt;|Sí| C[&quot;La lee entera&quot;]
  B --&gt;|No, o búsqueda apagada| D[&quot;Crea un stub&quot;]</pre>

*Por defecto la busca entre las bibliotecas del proyecto.*

<div class="aviso info">
<p class="aviso-titulo">Qué es un stub aquí</p>

Una clase de relleno. ArchUnit conoce su nombre, porque lo ha visto en tu código, pero no sabe de quién hereda ni qué anotaciones lleva.

</div>

La búsqueda cuesta algo de tiempo, y se puede apagar en `archunit.properties`:

```properties
resolveMissingDependenciesFromClassPath=false
```

Con ella apagada, ArchUnit sabe menos de la clínica:

- `@Service` ya no cuenta como `@Component`: nadie ha mirado qué lleva dentro. Una regla con `areMetaAnnotatedWith(Component.class)` no vería los servicios.
- `HoraOcupadaExcepcion` hereda de `RuntimeException`, y ahí se corta. ArchUnit ya no sabe que `RuntimeException` es una `Exception`.

<div class="aviso ojo">
<p class="aviso-titulo">Una regla puede dejar de proteger sin fallar</p>

Si una regla con `noClasses()` depende de una herencia o de una anotación que ya no se ve, puede quedarse en verde. Apaga la búsqueda solo si el tiempo es un problema de verdad.

</div>

Hay un punto medio: buscar solo en unos paquetes.

```properties
classResolver=com.tngtech.archunit.core.importer.resolvers.SelectedClassResolverFromClasspath
classResolver.args=org.springframework,java.lang
```

Con `java.lang` en la lista, ArchUnit vuelve a saber que `RuntimeException` es una `Exception`.

## Práctica

- [ ] Crea `LosTestsTest` junto a `ArquitecturaTest`. De momento, solo con `OnlyIncludeTests`.
- [ ] Escribe `los_tests_acaban_en_test`: los nombres acaban en `Test` o en `Tests`. Explica el motivo con `because`.
- [ ] Lánzala: marca tus grupos de reglas. Escribe dentro la opción `SinReglas` y añádela.
- [ ] Escribe `el_dominio_se_prueba_sin_spring`: los tests de `..dominio..` no dependen de `org.springframework..`.
- [ ] Ejecuta `./mvnw test`: todo en verde, con 26 tests.
- [ ] Lanza los tests con la búsqueda apagada, y busca qué regla falla y por qué:

  ```bash
  ./mvnw test -Darchunit.resolveMissingDependenciesFromClassPath=false
  ```

- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`LosTestsTest.java`:

```java
package dev.javacadabra.clinica;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.classes;
import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;

import com.tngtech.archunit.core.importer.ImportOption;
import com.tngtech.archunit.core.importer.ImportOption.OnlyIncludeTests;
import com.tngtech.archunit.core.importer.Location;
import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchRule;

@AnalyzeClasses(packagesOf = ClinicaApplication.class,
        importOptions = {OnlyIncludeTests.class, LosTestsTest.SinReglas.class})
class LosTestsTest {

    /** Deja fuera las clases que solo agrupan reglas, como ReglasDeCapas. */
    static class SinReglas implements ImportOption {

        @Override
        public boolean includes(Location ubicacion) {
            return !ubicacion.contains("Reglas");
        }
    }

    @ArchTest
    static final ArchRule los_tests_acaban_en_test = classes()
            .should().haveSimpleNameEndingWith("Test")
            .orShould().haveSimpleNameEndingWith("Tests")
            .because("Maven no ejecuta los que se llaman de otra forma");

    @ArchTest
    static final ArchRule el_dominio_se_prueba_sin_spring = noClasses()
            .that().resideInAPackage("..dominio..")
            .should().dependOnClassesThat().resideInAPackage("org.springframework..");
}
```

Con la búsqueda apagada falla `las_excepciones_se_llaman_excepcion`, con `failed to check any classes`. Busca clases que sean `Exception`, y para ArchUnit ya no hay ninguna. Aquí avisa porque la regla se queda sin clases. Otras no tendrían esa suerte.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Ejecuta ArchUnit el código que analiza?</summary>

No. Lee los archivos `.class`, y por eso puede analizar cualquier carpeta compilada.

</details>

<details class="aviso pregunta">
<summary>¿Por qué las reglas sobre los tests van en otra clase?</summary>

Porque necesitan otro `@AnalyzeClasses`: el normal deja los tests fuera.

</details>

<details class="aviso pregunta">
<summary>¿Qué mira el <code>contains(…)</code> de una <code>Location</code>?</summary>

La ruta completa del archivo. No es el nombre del paquete.

</details>

<details class="aviso pregunta">
<summary>¿Qué sabe ArchUnit de una clase que es un stub?</summary>

Su nombre y poco más. No sabe de quién hereda ni qué anotaciones tiene.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/comunes/12-chuleta.svg" alt="Lo que añade el capítulo 12 a la chuleta" width="700" height="223" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `new ClassFileImporter()` | Importa sin JUnit |
| `OnlyIncludeTests.class` | Solo los tests |
| `ImportOption.includes(…)` | Tu propio filtro |
| `resolveMissing…=false` | No busca fuera |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [La Core API](https://www.archunit.org/userguide/html/000_Index.html#_the_core_api) (importación y clases que faltan)
- [Configuración avanzada](https://www.archunit.org/userguide/html/000_Index.html#_advanced_configuration) (comportamiento de la resolución)
- Comprobado con ArchUnit 1.5.1 en la clínica, porque la guía no lo dice: `OnlyIncludeTests`, las opciones combinadas y qué reglas cambian con la búsqueda apagada.

</details>
