---
title: "Ignorar y congelar"
description: "Convivir con las infracciones que ya hay: ignorar una excepción con ignoreDependency o un patrón, y congelar una regla con FreezingArchRule para que solo falle con lo nuevo."
sidebar: {"order": 8, "label": "08 · Ignorar y congelar", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Poner una regla nueva en un proyecto que ya la incumple.
- Congelar las infracciones que hay para que solo falle lo nuevo.
- Dejar una excepción justificada en una regla de arquitectura.
- Reconocer cuándo ignorar esconde más de lo que querías.

</div>

## El problema de llegar tarde

En un proyecto con años, una regla nueva puede dar cientos de infracciones. No las vas a arreglar hoy, y con el build en rojo nadie puede trabajar. Lo habitual es quitar la regla. Entonces siguen llegando infracciones nuevas.

La solución es aceptar las de hoy y no dejar pasar ninguna más.

## Congelar

`freeze(…)`, de `FreezingArchRule`, envuelve una regla cualquiera:

```java
@ArchTest
static final ArchRule aplicacion_sin_spring = freeze(noClasses()
        .that().resideInAPackage("..aplicacion..")
        .should().dependOnClassesThat().resideInAPackage("org.springframework.."));
```

La primera vez guarda todas las infracciones en un **almacén** y pasa en verde. Desde entonces:

| Qué pasa | Resultado |
|---|---|
| Las de siempre | Verde |
| Una nueva | Rojo, y solo enseña esa |
| Arreglas una | Verde, y sale del almacén |

Lo que se arregla no puede volver: como ya no está en el almacén, contaría como nueva. Y si el código se mueve de línea no pasa nada, porque los números de línea no se comparan.

## Preparar el almacén

El almacén son archivos de texto. Tienen que ir **en Git**, para que el proyecto falle igual en todos los ordenadores. Se le dice dónde en `archunit.properties`.

<div class="aviso info">
<p class="aviso-titulo">Qué es <code>archunit.properties</code></p>

Es el archivo de configuración de ArchUnit. Va en `src/test/resources` y es opcional. Cualquier propiedad se puede dar también al lanzar los tests, con `-Darchunit.` delante del nombre.

</div>

```properties
freeze.store.default.path=src/test/archunit_store
```

La primera vez falla:

```text
Creating new violation store is disabled (enable by configuration freeze.store.default.allowStoreCreation=true)
```

Es una protección: en el servidor donde se compila el proyecto, un almacén perdido se crearía de nuevo y aceptaría todo sin avisar. El permiso se da una sola vez, al lanzar los tests:

```bash
./mvnw test -Darchunit.freeze.store.default.allowStoreCreation=true
```

Dentro quedan `stored.rules`, con el texto de cada regla y el archivo que le toca, y un archivo por regla, con una infracción por línea.

<div class="aviso ojo">
<p class="aviso-titulo">Cambiar el texto de la regla la congela otra vez</p>

El almacén busca cada regla **por su texto**. Si la corriges o le añades un `because`, para ArchUnit es una regla nueva: guarda lo que haya en ese momento, también las infracciones nuevas, y pasa en verde. No pide el permiso, porque el almacén ya existe. Antes de tocar una regla congelada, comprueba que está en verde. Después, revisa con `git diff` lo que ha cambiado en el almacén. La entrada antigua se queda allí: bórrala a mano, con su archivo.

</div>

Para aceptar a propósito lo que hay ahora está `-Darchunit.freeze.refreeze=true`. Úsalo solo para una ejecución y nunca lo dejes en el archivo: con él, la regla no falla jamás.

## Una excepción justificada

A veces no hay nada que arreglar: es un caso especial. Las reglas de capas y de cebolla permiten apuntarlo:

```java
onionArchitecture()
        // …
        .ignoreDependency(resideInAPackage("..infraestructura.configuracion.."), alwaysTrue())
```

`resideInAPackage` se importa de `JavaClass.Predicates` y `alwaysTrue`, de `DescribedPredicate`. Se lee: ignora las dependencias que **salen** de ese paquete y van **a cualquier sitio**. También admite dos clases concretas: `.ignoreDependency(Origen.class, Destino.class)`.

El ejemplo es real. Una clase de configuración de Spring crea los objetos y los une. Necesita conocerlos todos, así que no encaja en ninguna parte de la cebolla.

## Ignorar por el texto

Un archivo `archunit_ignore_patterns.txt` en `src/test/resources` lleva una expresión regular por línea. Se ignora toda infracción que coincida:

```text
# Se va a rehacer en enero
.*some\.pkg\.LegacyService.*
```

<div class="aviso ojo">
<p class="aviso-titulo">Vale para todas las reglas, no para una</p>

Con `.*VisitaServicio.*` en la clínica, el dominio podría usar ese servicio y ninguna regla lo diría. Además, lo que coincide sale del almacén de las reglas congeladas, como si lo hubieras arreglado. Úsalo solo para código que vas a borrar, y con patrones muy concretos.

</div>

## Cuál elegir

| Situación | Herramienta |
|---|---|
| Muchas infracciones que irás arreglando | `freeze(…)` |
| Un caso que está bien así | `ignoreDependency(…)` |
| Código heredado que va a desaparecer | `archunit_ignore_patterns.txt` |

<div class="aviso info">
<p class="aviso-titulo">En clinica-veterinaria</p>

Los casos de uso de la clínica llevan `@Service` y los mappers, `@Component`. Es una decisión habitual y discutible: la aplicación queda atada a Spring. Vamos a quitarlo de los mappers y a dejar los servicios congelados.

</div>

## Práctica

**Congelar**:

- [ ] Crea `src/test/resources/archunit.properties` con la ruta del almacén: `src/test/archunit_store`.
- [ ] Escribe `aplicacion_sin_spring`, congelada: ninguna clase de `..aplicacion..` depende de `org.springframework..`. Pon el motivo con `because` **antes** de congelarla, dentro del `freeze(…)`.
- [ ] Ejecuta `./mvnw test` y lee el fallo.
- [ ] Vuelve a lanzarlo con el permiso para crear el almacén. Pasa en verde. Abre los dos archivos de `src/test/archunit_store`: hay 4 infracciones.
- [ ] Pon `@Component` a cualquier otra clase de la aplicación que no lo tenga, como la interfaz `RegistrarMascotaCasoUso`. Lanza los tests: solo te enseña esa. Deshazlo.

**Arreglar la mitad**:

- [ ] Quita `@Component` y su `import` de `MascotaMapper` y `VisitaMapper`.
- [ ] Crea `MappersConfiguracion` en `infraestructura.configuracion`, con `@Configuration` y un `@Bean` para cada uno. Sin ella, Spring no los encuentra.
- [ ] Lanza los tests: la cebolla da 4 infracciones por la clase nueva. Añade la excepción a la regla.
- [ ] Ejecuta `./mvnw test`: todo en verde, con 22 tests. En el almacén quedan 2 infracciones.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama. El almacén también va en el commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

`src/test/resources/archunit.properties`:

```properties
freeze.store.default.path=src/test/archunit_store
```

Los `import` nuevos:

```java
import static com.tngtech.archunit.base.DescribedPredicate.alwaysTrue;
import static com.tngtech.archunit.core.domain.JavaClass.Predicates.resideInAPackage;
import static com.tngtech.archunit.library.freeze.FreezingArchRule.freeze;
```

Las dos reglas:

```java
@ArchTest
static final ArchRule aplicacion_sin_spring = freeze(noClasses()
        .that().resideInAPackage("..aplicacion..")
        .should().dependOnClassesThat().resideInAPackage("org.springframework..")
        .because("los casos de uso tienen que funcionar igual con otro framework"));

@ArchTest
static final ArchRule los_adaptadores_no_se_conocen = onionArchitecture()
        .domainModels("..dominio.modelo..", "..dominio.excepcion..")
        .domainServices("..dominio.repositorio..")
        .applicationServices("..aplicacion..")
        .adapter("rest", "..adaptador.entrada.rest..")
        .adapter("persistencia", "..adaptador.salida.persistencia..")
        .adapter("laboratorio", "..adaptador.salida.laboratorio..")
        .ignoreDependency(resideInAPackage("..infraestructura.configuracion.."), alwaysTrue());
```

`MappersConfiguracion.java`:

```java
package dev.javacadabra.clinica.infraestructura.configuracion;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import dev.javacadabra.clinica.aplicacion.mapper.MascotaMapper;
import dev.javacadabra.clinica.aplicacion.mapper.VisitaMapper;

/** Registra los mappers en Spring: así la aplicación no necesita sus anotaciones. */
@Configuration
class MappersConfiguracion {

    @Bean
    MascotaMapper mascotaMapper() {
        return new MascotaMapper();
    }

    @Bean
    VisitaMapper visitaMapper() {
        return new VisitaMapper();
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué hace una regla congelada con una infracción nueva?</summary>

Falla, y solo enseña esa. Las que ya estaban en el almacén no cuentan.

</details>

<details class="aviso pregunta">
<summary>¿Por qué hay que guardar el almacén en Git?</summary>

Para que todos comparen con las mismas infracciones. Sin él, los tests fallan en los demás ordenadores. Y si alguien permite crearlo, acepta las que tenga en ese momento.

</details>

<details class="aviso pregunta">
<summary>Añades un <code>because</code> a una regla congelada y sigue en verde. ¿Qué ha pasado?</summary>

Que el texto ha cambiado y se ha vuelto a congelar entera, con lo que hubiera en ese momento. Hay que revisar el `git diff` del almacén.

</details>

<details class="aviso pregunta">
<summary>¿Qué riesgo tiene <code>archunit_ignore_patterns.txt</code>?</summary>

Que afecta a todas las reglas. Un patrón amplio esconde infracciones que no buscabas ignorar.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo usarías <code>ignoreDependency(…)</code> y no <code>freeze(…)</code>?</summary>

Cuando no hay nada que arreglar y el caso es correcto así, como una clase de configuración.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `freeze(regla)` | Solo falla lo nuevo |
| `freeze.store.default.path` | Dónde va el almacén |
| `…allowStoreCreation=true` | Permite crearlo |
| `freeze.refreeze=true` | Acepta lo de ahora |
| `.ignoreDependency(a, b)` | Excepción en capas |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [La Library API](https://www.archunit.org/userguide/html/000_Index.html#_the_library_api) (congelar reglas)
- [La Lang API](https://www.archunit.org/userguide/html/000_Index.html#_the_lang_api) (ignorar infracciones)
- [Configuración avanzada](https://www.archunit.org/userguide/html/000_Index.html#_advanced_configuration) (sobrescribir la configuración)
- Comprobado con ArchUnit 1.5.1 en la clínica, porque la guía no lo dice: `ignoreDependency`, los archivos del almacén, lo que pasa al cambiar el texto de una regla congelada, el alcance de los patrones y los mensajes.

</details>
