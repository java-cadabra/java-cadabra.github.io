---
title: "JUnit y configuración"
description: "Organizar las reglas en grupos con ArchTests, saltarlas con @ArchIgnore, lanzar solo algunas y entender la caché y archunit.properties."
sidebar: {"order": 9, "label": "09 · JUnit y configuración", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Repartir las reglas en varias clases y reunirlas en un test.
- Lanzar solo una regla, o saltarte una.
- Elegir qué clases se analizan.
- Saber qué se guarda en la caché.

</div>

## Una clase que ya no cabe

`ArquitecturaTest` tiene ya 16 reglas de temas muy distintos. ArchUnit deja repartirlas en clases normales y reunirlas desde el test:

```java
class ReglasDelDominio {

    @ArchTest
    static final ArchRule dominio_sin_spring = …
}

@AnalyzeClasses(packagesOf = ClinicaApplication.class, importOptions = DoNotIncludeTests.class)
class ArquitecturaTest {

    @ArchTest
    static final ArchTests dominio = ArchTests.in(ReglasDelDominio.class);
}
```

- La clase del grupo **no lleva** `@AnalyzeClasses`: usa las clases que importa quien la reúne.
- Sus campos sí llevan `@ArchTest`.
- El campo que los reúne es de tipo `ArchTests` y también lleva `@ArchTest`.

Así las mismas reglas valen para varios módulos o proyectos: cada uno tiene su `@AnalyzeClasses` y comparte los grupos.

<div class="aviso ojo">
<p class="aviso-titulo">Un grupo que nadie reúne no se ejecuta</p>

Si creas `ReglasDeNombres` y olvidas el campo `ArchTests`, sus reglas dejan de comprobarse y el build sigue en verde. Al repartir, el **número de tests** tiene que ser el mismo antes y después.

</div>

## Qué clases se analizan

| En `@AnalyzeClasses` | Qué importa |
|---|---|
| Nada | El paquete del test |
| `packages = "com.app"` | Ese paquete, escrito a mano |
| `packagesOf = App.class` | El paquete de esa clase |
| `classes = {A.class, B.class}` | Esas clases |
| `wholeClasspath = true` | Todo, con las bibliotecas |

`packagesOf` es la más cómoda: si alguien mueve el paquete con el IDE, el test se actualiza.

Si varios tests usan la misma configuración, se guarda en una anotación propia: `@AnalyzeClasses` se puede poner **encima de otra anotación**.

```java
@Retention(RetentionPolicy.RUNTIME)
@AnalyzeClasses(packagesOf = ClinicaApplication.class, importOptions = DoNotIncludeTests.class)
@interface AnalizaLaClinica {}
```

## La caché

Leer las clases es lo que más tarda. Por eso ArchUnit las guarda: si otro test pide **exactamente lo mismo**, no las vuelve a leer. No tienes que hacer nada, salvo pedir lo mismo de la misma forma.

Si un test importa muchas clases que nadie más va a usar, `cacheMode = CacheMode.PER_CLASS` las descarta al terminar y libera la memoria.

## Saltarse una regla

```java
@ArchTest
@ArchIgnore(reason = "hasta quitar StringUtils de Propietario")
static final ArchRule dominio_sin_spring = …
```

El test cuenta como omitido y el motivo sale en el informe. En un campo `ArchTests`, se omite el grupo entero.

<div class="aviso ojo">
<p class="aviso-titulo"><code>@Disabled</code>, de JUnit, no sirve</p>

ArchUnit no la tiene en cuenta. Y sobre un campo ni siquiera compila. La suya es `@ArchIgnore`.

</div>

Antes de saltarte una regla piensa si no te conviene congelarla, como en el capítulo 08: congelada sigue vigilando lo nuevo, y omitida no vigila nada.

## Lanzar solo una

El `-Dtest=Clase#metodo` de Maven no filtra las reglas, porque son campos: se ejecutan todas. ArchUnit tiene su propio filtro:

```bash
./mvnw test -Dtest=ArquitecturaTest -Darchunit.junit.testFilter=dominio_sin_spring
```

Admite varios nombres separados por comas.

<div class="aviso ojo">
<p class="aviso-titulo">Un nombre mal escrito termina en verde</p>

Si ninguna regla se llama así, se ejecutan **0 tests** y Maven dice `BUILD SUCCESS`. Lo mismo pasa si pones el nombre de un grupo. Mira siempre la línea `Tests run`.

</div>

## Otras propiedades útiles

En el `archunit.properties` del capítulo 08 caben más cosas:

| Propiedad | Para qué |
|---|---|
| `junit.displayName.replaceUnderscoresBySpaces=true` | Nombres sin guiones bajos |
| `archRule.failOnEmptyShould=false` | Permitir reglas sin clases |
| `cycles.maxNumberToDetect=50` | Enseñar menos ciclos |

<div class="aviso ojo">
<p class="aviso-titulo">No apagues <code>failOnEmptyShould</code> para todas</p>

Es la protección que hace fallar una regla con el paquete mal escrito. Si una regla concreta puede quedarse sin clases, ponle `.allowEmptyShould(true)` solo a ella.

</div>

## Práctica

- [ ] Ejecuta `./mvnw test` y apunta cuántos tests hay: 22.
- [ ] Crea cuatro clases junto a `ArquitecturaTest` y **mueve** las reglas:

| Clase | Reglas |
|---|---|
| `ReglasDelDominio` | Las tres del dominio y el modelo, el reloj y los campos privados |
| `ReglasDeNombres` | Excepciones, controladores y casos de uso |
| `ReglasDeCodigo` | Inyección en campos y consola |
| `ReglasDeCapas` | Quién usa los controladores, capas, cebolla, ciclos, adaptadores y Spring en la aplicación |

- [ ] Deja en `ArquitecturaTest` solo cuatro campos `ArchTests`. Cambia `packages` por `packagesOf` si aún no lo usas.
- [ ] Ejecuta `./mvnw test`: tienen que seguir siendo 22, en verde. El almacén no cambia, porque el texto de la regla congelada es el mismo.
- [ ] Activa los nombres sin guiones bajos y mira cómo salen en tu IDE.
- [ ] Lanza solo `dominio_sin_spring`. Después escribe mal el nombre a propósito y mira la línea `Tests run`.
- [ ] Pon `@ArchIgnore` a una regla, lanza los tests, busca `Skipped: 1` y deshazlo.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`ArquitecturaTest.java` entero:

```java
package dev.javacadabra.clinica;

import com.tngtech.archunit.core.importer.ImportOption.DoNotIncludeTests;
import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.junit.ArchTests;

@AnalyzeClasses(packagesOf = ClinicaApplication.class, importOptions = DoNotIncludeTests.class)
class ArquitecturaTest {

    @ArchTest
    static final ArchTests dominio = ArchTests.in(ReglasDelDominio.class);

    @ArchTest
    static final ArchTests nombres = ArchTests.in(ReglasDeNombres.class);

    @ArchTest
    static final ArchTests codigo = ArchTests.in(ReglasDeCodigo.class);

    @ArchTest
    static final ArchTests capas = ArchTests.in(ReglasDeCapas.class);
}
```

Un grupo de ejemplo, `ReglasDeCodigo.java`:

```java
package dev.javacadabra.clinica;

import static com.tngtech.archunit.library.GeneralCodingRules.NO_CLASSES_SHOULD_ACCESS_STANDARD_STREAMS;
import static com.tngtech.archunit.library.GeneralCodingRules.NO_CLASSES_SHOULD_USE_FIELD_INJECTION;

import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchRule;

class ReglasDeCodigo {

    @ArchTest
    static final ArchRule sin_inyeccion_en_campos = NO_CLASSES_SHOULD_USE_FIELD_INJECTION;

    @ArchTest
    static final ArchRule sin_salida_por_consola = NO_CLASSES_SHOULD_ACCESS_STANDARD_STREAMS
            .because("usamos SLF4J");
}
```

Los otros tres son iguales: las reglas que ya tenías, sin cambiar nada, y los `import` que usa cada una.

`archunit.properties`:

```properties
freeze.store.default.path=src/test/archunit_store
junit.displayName.replaceUnderscoresBySpaces=true
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Dónde va <code>@AnalyzeClasses</code> cuando repartes las reglas en grupos?</summary>

Solo en la clase que los reúne. Los grupos usan las clases que ella importa.

</details>

<details class="aviso pregunta">
<summary>Has repartido las reglas y todo está en verde. ¿Cómo sabes que no has perdido ninguna?</summary>

Comparando el número de tests con el de antes. Un grupo sin su campo `ArchTests` no se ejecuta y no avisa.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no funciona <code>-Dtest=ArquitecturaTest#dominio_sin_spring</code>?</summary>

Porque la regla es un campo y no un método. Se usa `-Darchunit.junit.testFilter`.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>@ArchIgnore</code> y <code>freeze(…)</code>?</summary>

Con `@ArchIgnore` la regla no se ejecuta. Congelada, sigue fallando con las infracciones nuevas.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `ArchTests.in(X.class)` | Reúne un grupo |
| `packagesOf = App.class` | Paquete de esa clase |
| `@ArchIgnore(reason = …)` | Salta una regla |
| `archunit.junit.testFilter` | Lanza solo esas |
| `archunit.properties` | En src/test/resources |
| `…allowEmptyShould(true)` | Permite cero clases |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Soporte de JUnit](https://www.archunit.org/userguide/html/000_Index.html#_junit_support) (integración con JUnit)
- [Configuración avanzada](https://www.archunit.org/userguide/html/000_Index.html#_advanced_configuration) (propiedades y `should` vacío)
- Comprobado con ArchUnit 1.5.1, JUnit 6 y Maven en la clínica, porque la guía no lo dice: el motivo de `@ArchIgnore`, los grupos omitidos, lo que hace `-Dtest` con una regla y el filtro que no encuentra nada.

</details>
