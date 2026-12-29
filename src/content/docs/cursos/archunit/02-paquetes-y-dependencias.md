---
title: "Paquetes y dependencias"
description: "Patrones de paquete con .., * y alternativas, reglas sobre quién depende de quién (de salida y de entrada), prohibir frente a permitir, y cómo explicar el motivo de una regla."
sidebar: {"order": 2, "label": "02 · Paquetes y dependencias", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Escribir patrones de paquete con `..`, `*` y alternativas.
- Decir de qué puede depender una clase, y quién puede depender de ella.
- Elegir entre prohibir lo malo y permitir solo lo bueno.
- Distinguir `dependOn` de `access`.
- Explicar el motivo de una regla con `because`.

</div>

## Los patrones de paquete

Casi todas las reglas empiezan diciendo **en qué paquete** están las clases. Para eso se usan estos comodines:

| Patrón | Coincide con |
|---|---|
| `*` | Un segmento, exactamente |
| `..` | Cualquier número de segmentos, también ninguno |
| `[a\|b]` | `a` o `b` |

Un **segmento** es cada trozo entre puntos: `dev.javacadabra.clinica` tiene tres. Con los paquetes de la clínica:

| Patrón | `…clinica.dominio` | `…clinica.dominio.modelo` | `…clinica.aplicacion.dto` |
|---|:-:|:-:|:-:|
| `..dominio` | ✅ | — | — |
| `..dominio..` | ✅ | ✅ | — |
| `..clinica.*` | ✅ | — | — |
| `..clinica..` | ✅ | ✅ | ✅ |
| `..[modelo\|dto]..` | — | ✅ | ✅ |

Lo habitual es `..nombre..`: ese paquete y todo lo que cuelga de él, esté donde esté.

Se usan en dos métodos: `resideInAPackage("…")`, con un patrón, y `resideInAnyPackage("…", "…")`, con varios.

<div class="aviso info">
<p class="aviso-titulo">Los paréntesis</p>

También existen `(*)` y `(**)`, que además de coincidir **capturan** el texto. Sirven para dividir el código en *slices* (porciones, por ejemplo una por cada área del dominio) y se ven en el capítulo 07.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">El patrón busca paquetes, no clases</p>

El patrón se compara con el **paquete**, no con el nombre de la clase. `..Visita` no encuentra la clase `Visita`, porque `Visita` no es un paquete. Para buscar por nombre de clase hay otros métodos, como `haveSimpleName("Visita")` (capítulo 03).

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Sin los dos puntos finales, la regla no protege nada</p>

No te dejes los dos puntos del final. Con `resideInAPackage("org.springframework")` solo miras ese paquete exacto, y las anotaciones de Spring están más abajo, como `org.springframework.stereotype`. Una regla que prohíba `"org.springframework"` sale **en verde sin proteger nada**. Lo correcto es `"org.springframework.."`.

</div>

## De quién depende una clase

La regla más común prohíbe que un paquete dependa de otro:

```java
noClasses().that().resideInAPackage("..source..")
    .should().dependOnClassesThat().resideInAPackage("..foo..")
```

<img src="/img/cursos/archunit/02-paquetes-y-dependencias/oficial-package-deps-no-access.svg" alt="El paquete source puede depender de target, pero no de foo" width="420" loading="lazy" />

*Diagrama de la guía oficial: `source` puede depender de `target` (verde), pero no de `foo` (rojo).*

### Prohibir o permitir

Hay dos formas de proteger un paquete:

| Forma | Cómo se escribe | Qué pasa con una biblioteca nueva |
|---|---|---|
| Prohibir lo malo | `noClasses()…dependOnClassesThat()` | Pasa, si no está en la lista |
| Permitir lo bueno | `classes()…onlyDependOnClassesThat()` | Falla, hasta que la añadas |

La segunda es más estricta. Si prohíbes Spring en el dominio, mañana alguien puede usar ahí una biblioteca de JSON y la regla seguirá en verde. Si solo permites Java y el propio dominio, cualquier otra cosa falla:

```java
classes().that().resideInAPackage("..dominio.modelo..")
    .should().onlyDependOnClassesThat().resideInAnyPackage("java..", "..clinica.dominio..")
```

<div class="aviso ojo">
<p class="aviso-titulo">Al permitir, incluye siempre <code>&quot;java..&quot;</code></p>

Al permitir, incluye siempre `"java.."`. Todas las clases heredan de `Object`, los `record` de `Record` y los `enum` de `Enum`. Sin ese paquete, en la clínica salen 92 infracciones como esta:

```text
Class <dev.javacadabra.clinica.dominio.modelo.Especie> extends class <java.lang.Enum> in (Especie.java:0)
```

</div>

Las dos formas son compatibles. Una prohibición concreta da un mensaje más claro («el dominio no debe usar Spring»); la lista de lo permitido cubre lo que no habías previsto.

## Quién depende de una clase

La misma idea, vista desde el otro lado: no de qué depende un paquete, sino **quién puede usarlo**.

```java
classes().that().resideInAPackage("..foo..")
    .should().onlyHaveDependentClassesThat().resideInAnyPackage("..source.one..", "..foo..")
```

<img src="/img/cursos/archunit/02-paquetes-y-dependencias/oficial-package-deps-only-access.svg" alt="Solo source.one puede depender de foo; source.two y source.any no" width="420" loading="lazy" />

*Diagrama de la guía oficial: solo `source.one` puede depender de `foo`.*

El propio paquete `..foo..` está en la lista porque sus clases también se usan entre ellas.

<div class="aviso ojo">
<p class="aviso-titulo">Dos nombres parecidos que dicen lo contrario</p>

Los dos nombres se parecen mucho y dicen lo contrario:
- `onlyDependOnClassesThat()`: de quién dependo **yo**.
- `onlyHaveDependentClassesThat()`: quién depende **de mí**.

</div>

## `dependOn` o `access`

Verás reglas con `accessClassesThat()` y `onlyBeAccessed()`, como la del capítulo 01. No miran lo mismo que `dependOnClassesThat()`:

| La clase… | `access` | `dependOn` |
|---|:-:|:-:|
| llama a un método o a un constructor de otra | ✅ | ✅ |
| lee o cambia un campo de otra | ✅ | ✅ |
| solo declara un campo de ese tipo, sin usarlo | — | ✅ |

Para proteger capas usa `dependOn`: con `access`, una clase del dominio con un campo de tipo `ClienteHttp` pasaría sin avisar mientras no lo use.

## Combinar y explicar

Con `or()` y `orShould()` se unen condiciones en una sola regla:

```java
noClasses()
    .that().resideInAPackage("..service..")
    .or().resideInAPackage("..persistence..")
    .should().accessClassesThat().resideInAPackage("..controller..")
    .orShould().accessClassesThat().resideInAPackage("..ui..")
```

Quien vea fallar la regla dentro de un año agradecerá saber **por qué** existe. La guía recomienda documentarlo cuando no sea de conocimiento general:

| Método | Qué hace con el texto de la regla |
|---|---|
| `because("…")` | Añade el motivo al final |
| `as("…")` | Lo sustituye por el tuyo |

Con `because`, el motivo sale en el propio fallo.

<div class="aviso info">
<p class="aviso-titulo">En clinica-veterinaria</p>

`Propietario` es un `record` del dominio que valida su nombre y su teléfono. Alguien usó para ello una utilidad de Spring, `StringUtils.hasText`. Es cómodo y parece inofensivo, pero ahora el dominio no compila sin Spring. La práctica lo descubre:

```text
Rule 'no classes that reside in a package '..dominio..' should depend on classes that reside in a package 'org.springframework..', because el dominio tiene que funcionar igual con otro framework' was violated (2 times):
Constructor <dev.javacadabra.clinica.dominio.modelo.Propietario.<init>(java.lang.String, java.lang.String, java.lang.String)> calls method <org.springframework.util.StringUtils.hasText(java.lang.String)> in (Propietario.java:9)
```

`<init>` es como llama el bytecode a un constructor.

</div>

## Práctica

Sigues en la rama `tutorial/archunit`, con la clase `ArquitecturaTest` del capítulo 01. Añades tres reglas y arreglas el primer fallo de la clínica.

- [ ] Escribe `dominio_sin_spring`: ninguna clase de `..dominio..` debe depender de clases de Spring. Termina la regla con `because` y tu motivo.
- [ ] Ejecuta `./mvnw test`: la regla falla con dos infracciones. Localiza en el mensaje la clase y las líneas.
- [ ] Arregla `Propietario`: cambia cada `!StringUtils.hasText(x)` por `x == null || x.isBlank()` y quita el `import`.
- [ ] Escribe `modelo_solo_usa_java_y_dominio`: las clases de `..dominio.modelo..` solo deben depender de `java..` y de `..clinica.dominio..`.
- [ ] Escribe `solo_rest_usa_los_controladores`: de las clases de `..entrada.rest..` solo deben depender clases de ese mismo paquete.
- [ ] Ejecuta `./mvnw test`: todo en verde, con 10 tests.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`ArquitecturaTest.java`:

```java
package dev.javacadabra.clinica;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.classes;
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

    @ArchTest
    static final ArchRule dominio_sin_spring = noClasses()
            .that().resideInAPackage("..dominio..")
            .should().dependOnClassesThat().resideInAPackage("org.springframework..")
            .because("el dominio tiene que funcionar igual con otro framework");

    @ArchTest
    static final ArchRule modelo_solo_usa_java_y_dominio = classes()
            .that().resideInAPackage("..dominio.modelo..")
            .should().onlyDependOnClassesThat().resideInAnyPackage("java..", "..clinica.dominio..");

    @ArchTest
    static final ArchRule solo_rest_usa_los_controladores = classes()
            .that().resideInAPackage("..entrada.rest..")
            .should().onlyHaveDependentClassesThat().resideInAPackage("..entrada.rest..");
}
```

Y `Propietario.java`:

```java
package dev.javacadabra.clinica.dominio.modelo;

/** Objeto de valor: los datos de contacto de la persona responsable de una mascota. */
public record Propietario(String nombre, String telefono, String email) {

    public Propietario {
        if (nombre == null || nombre.isBlank()) {
            throw new IllegalArgumentException("El nombre del propietario es obligatorio");
        }
        if (telefono == null || telefono.isBlank()) {
            throw new IllegalArgumentException("El teléfono del propietario es obligatorio");
        }
    }
}
```

`dominio_sin_spring` mira todo el dominio; `modelo_solo_usa_java_y_dominio`, solo `modelo`, pero es más estricta: también fallaría con un `Logger` de SLF4J.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>..dominio</code> y <code>..dominio..</code>?</summary>

`..dominio` solo coincide con paquetes que **terminan** en `dominio`. `..dominio..` incluye también sus subpaquetes.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>&quot;org.springframework&quot;</code>, sin puntos al final, es un error peligroso?</summary>

Porque solo coincide con ese paquete exacto. La regla sale en verde aunque el dominio use `org.springframework.stereotype` o `org.springframework.util`.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo conviene permitir (<code>onlyDependOnClassesThat</code>) en vez de prohibir?</summary>

Cuando el paquete tiene que quedar limpio de cualquier biblioteca, también de las que aún no conoces. A cambio, hay que ampliar la lista cuando se acepta una nueva.

</details>

<details class="aviso pregunta">
<summary>¿Cómo dices que solo la infraestructura puede usar un paquete?</summary>

Con `onlyHaveDependentClassesThat().resideInAnyPackage(…)`, e incluyendo en la lista el propio paquete.

</details>

<details class="aviso pregunta">
<summary>Una clase tiene un campo de un tipo prohibido, pero no lo usa. ¿Lo ve <code>accessClassesThat()</code>?</summary>

No. Lo ve `dependOnClassesThat()`.

</details>

<details class="aviso pregunta">
<summary>¿En qué se diferencian <code>because</code> y <code>as</code>?</summary>

`because` añade el motivo al texto de la regla. `as` sustituye el texto entero.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="343" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `..dominio..` | Paquete y sus subpaquetes |
| `..dominio` | Solo si termina así |
| `clinica.*` | Un segmento más |
| `..[a\|b]..` | Uno u otro |
| `resideInAnyPackage(…)` | Admite varios patrones |
| `dependOnClassesThat()` | Depende de |
| `onlyDependOnClasses…` | Solo depende de |
| `onlyHaveDependent…` | Solo la usan |
| `accessClassesThat()` | Llama o usa campos |
| `.because("…")` | Añade el motivo |
| `.as("…")` | Cambia el texto |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Qué comprobar](https://www.archunit.org/userguide/html/000_Index.html#_what_to_check)
- [La Core API](https://www.archunit.org/userguide/html/000_Index.html#_the_core_api) (identificadores de paquete)
- [La Lang API](https://www.archunit.org/userguide/html/000_Index.html#_the_lang_api) (componer reglas y controlar su texto)
- [Primeros pasos](https://www.archunit.org/userguide/html/000_Index.html#_getting_started) (`onlyBeAccessed`)
- Comprobado con ArchUnit 1.5.1 en la clínica, porque la guía no lo dice: la diferencia entre `access` y `dependOn` con un campo, la regla en verde con `"org.springframework"`, las 92 infracciones sin `java..` y los mensajes.

</details>
