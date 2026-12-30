---
title: "Módulos, PlantUML y métricas"
description: "Usar un diagrama de PlantUML como regla, definir módulos con sus dependencias permitidas y medir la arquitectura con las métricas de Lakos, Martin y Dowalil."
sidebar: {"order": 13, "label": "13 · Módulos, PlantUML y métricas", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Comprobar que el código cumple un diagrama de PlantUML.
- Definir módulos y sus dependencias permitidas.
- Medir la arquitectura y entender qué dice cada número.
- Convertir una métrica en un test.

</div>

## Un diagrama que no miente

Los diagramas de arquitectura envejecen: el código cambia y nadie toca el dibujo. ArchUnit puede leer uno y comprobar que se cumple. El diagrama pasa a ser la regla.

<div class="aviso info">
<p class="aviso-titulo">Qué es PlantUML</p>

Un lenguaje para escribir diagramas con texto. Un `.puml` se guarda en Git como cualquier otro archivo, y hay complementos que lo dibujan en IntelliJ y en VS Code.

</div>

<img src="/img/cursos/archunit/13-modulos-plantuml-y-metricas/oficial-simple-plantuml-archrule-example.svg" alt="Dibujo oficial de un diagrama de componentes: Some Source apunta a Some Target, y cada componente lleva su paquete" loading="lazy" />

*Cada caja lleva entre `<<` y `>>` el paquete que representa.*

```text
@startuml
[Some Source] <<..some.source..>>
[Some Target] <<..some.target..>> as target

[Some Source] --> target
@enduml
```

Se aplica con una condición:

```java
classes().should(adhereToPlantUmlDiagram(diagrama, consideringOnlyDependenciesInDiagram()))
```

Cada flecha es un permiso, y lo que no tiene flecha está prohibido. Como en las capas, eliges qué dependencias cuentan:

| Opción | Qué mira |
|---|---|
| `consideringOnlyDependenciesInDiagram()` | Solo entre las cajas |
| `consideringOnlyDependenciesInAnyPackage(…)` | Solo con estos paquetes |
| `consideringAllDependencies()` | Todas, también las de Java |

<div class="aviso ojo">
<p class="aviso-titulo">Una caja mal escrita desaparece sin avisar</p>

El nombre va **entre corchetes**. Si escribes `"Dominio" <<..dominio..>> as dominio`, ArchUnit no lo reconoce y no dice nada. Deja de comprobarse **quién usa el dominio**. Pasa lo mismo si el alias tiene espacios o si pones el paquete detrás del alias. Después de cambiar una caja, borra una flecha que llegue a ella y mira si la regla falla.

</div>

Solo entiende diagramas sencillos: cajas con corchetes, paquetes, alias, colores y flechas de guiones. El alias, siempre sin comillas y detrás del paquete.

<div class="aviso info">
<p class="aviso-titulo">En clinica-veterinaria</p>

Al dibujar la clínica de memoria se olvidan dos cosas, y la regla las encuentra: que `ManejadorErrores`, el que convierte las excepciones en respuestas HTTP, usa el dominio desde `rest`, y que `MappersConfiguracion` no está en ninguna caja:

```text
Class dev.javacadabra.clinica.infraestructura.configuracion.MappersConfiguracion is not contained in any component
```

</div>

## Módulos

`modules()` se parece a `slices()`: forma porciones con el mismo tipo de patrón. Añade algo que los slices no tienen, una lista de **quién puede usar a quién**:

```java
@ArchTest
static final ArchRule modulos = modules().definedByPackages("..clinica.(*)..")
        .should().respectTheirAllowedDependencies(
                allow().fromModule("infraestructura").toModules("aplicacion", "dominio")
                        .fromModule("aplicacion").toModules("dominio"),
                consideringOnlyDependenciesBetweenModules());
```

Si falta un permiso, el mensaje nombra los módulos y no solo las clases:

```text
Module Dependency [infraestructura -> dominio]
```

En un proyecto grande, la lista puede estar en el propio código: una anotación tuya en el `package-info.java` de cada módulo, con sus dependencias permitidas y los paquetes que enseña a los demás. Así cada equipo mantiene la de su módulo. Está explicado, con un ejemplo, en la [guía oficial](https://www.archunit.org/userguide/html/000_Index.html#_modularization_rules).

| Quieres comprobar | Usa |
|---|---|
| Que no hay ciclos | `slices()` |
| Unas pocas capas | `layeredArchitecture()` |
| Hexagonal | `onionArchitecture()` |
| Muchos módulos con permisos | `modules()` |
| Lo que dice un dibujo | PlantUML |

## Medir la arquitectura

Una regla dice sí o no. Una métrica da un número, que sirve para ver si algo empeora poco a poco. Se calculan sobre componentes, y lo normal es que cada paquete sea uno:

```java
MetricsComponents<JavaClass> capas = MetricsComponents.fromPackages(
        clases.getPackage("dev.javacadabra.clinica").getSubpackages());
```

### Martin: quién depende de quién

| Medida | Qué cuenta |
|---|---|
| **Ce** | A cuántos componentes usa |
| **Ca** | Cuántos lo usan |
| **I**, inestabilidad | `Ce / (Ca + Ce)` |
| **A**, abstracción | Qué parte de las clases públicas son interfaces o abstractas |
| **D**, distancia | Lo lejos que está del equilibrio entre I y A |

La más útil es la **inestabilidad**. Va de 0 a 1: con 0, otros dependen de él y él de nadie; con 1, él depende de otros y nadie de él. «Inestable» no es malo. Quiere decir que se puede cambiar sin romper a otros.

Así sale la clínica:

| Capa | Ce | Ca | I | A | D |
|---|---|---|---|---|---|
| Dominio | 0 | 2 | 0 | 0,27 | 0,73 |
| Aplicación | 1 | 1 | 0,5 | 0,4 | 0,1 |
| Infraestructura | 2 | 0 | 1 | 0 | 0 |

La columna I cuenta la arquitectura hexagonal con números: el dominio es lo más estable y la infraestructura, lo que más se puede cambiar. La D del dominio es alta porque tiene pocas interfaces y muchas clases. Aquí no es un defecto: son las reglas del negocio, y cambian cuando cambia el negocio.

### Lakos: cuánto arrastras

Para cada componente, cuenta a cuántos llega siguiendo las flechas, incluido él mismo. La suma es el **CCD**. En la clínica es 6: el dominio llega a 1, la aplicación a 2 y la infraestructura a 3.

El que se compara entre proyectos es el **NCCD**, que divide esa suma entre la de un árbol equilibrado del mismo tamaño. Cerca de 1 es razonable, y sube mucho si hay ciclos. En la clínica es 1,2.

### Dowalil: cuánto enseñas

La **visibilidad relativa** es la parte de clases públicas de cada componente. Si todo es público, cualquiera puede usar lo que sea. La clínica, con un 0,97 en total, enseña casi todo: tiene margen para poner menos `public`.

<div class="aviso ojo">
<p class="aviso-titulo">Un número no es un objetivo</p>

Un valor aislado dice poco. Interesa cómo cambia con el tiempo y si coincide con la arquitectura que querías. Pon un test solo a los que tengan un valor claro, como la inestabilidad 0 del dominio.

</div>

## Una métrica como test

Hasta ahora `@ArchTest` iba en un campo. También vale en un **método** que recibe las clases importadas, y dentro puedes hacer lo que quieras:

```java
@ArchTest
static void el_dominio_es_estable(JavaClasses clases) {
    // calcular y comprobar con assertEquals
}
```

## Práctica

**El diagrama**:

- [ ] Crea `src/test/resources/clinica.puml` con seis componentes: `rest`, `persistencia`, `laboratorio`, `configuracion`, `aplicacion` y `dominio`, cada uno con su paquete.
- [ ] Dibuja solo estas flechas: de `rest`, `laboratorio` y `configuracion` a `aplicacion`; de `persistencia`, `laboratorio` y `aplicacion` a `dominio`.
- [ ] Crea `ReglasDelDiagrama`, reúnela en `ArquitecturaTest` y escribe `el_codigo_sigue_el_diagrama`. El archivo se lee con `ReglasDelDiagrama.class.getResource("/clinica.puml")`.
- [ ] Lánzala: hay 4 infracciones de `ManejadorErrores`. ¿Se equivoca el código o el dibujo? Aquí, el dibujo: añade la flecha que falta.

**La métrica**:

- [ ] Escribe el método `el_dominio_es_estable`: la inestabilidad de `dev.javacadabra.clinica.dominio` es 0. Está en `ArchitectureMetrics.componentDependencyMetrics(…)`, con `getInstability(…)`.
- [ ] Ejecuta `./mvnw test`: todo en verde, con 28 tests.
- [ ] Quita la flecha de `aplicacion` a `dominio`, mira cuántas infracciones aparecen y vuelve a ponerla.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`clinica.puml`:

```text
@startuml
[API REST] <<..adaptador.entrada.rest..>> as rest
[Persistencia] <<..adaptador.salida.persistencia..>> as persistencia
[Laboratorio] <<..adaptador.salida.laboratorio..>> as laboratorio
[Configuración] <<..infraestructura.configuracion..>> as configuracion
[Aplicación] <<..aplicacion..>> as aplicacion
[Dominio] <<..dominio..>> as dominio

rest --> aplicacion
rest --> dominio
persistencia --> dominio
laboratorio --> aplicacion
laboratorio --> dominio
configuracion --> aplicacion
aplicacion --> dominio
@enduml
```

`ReglasDelDiagrama.java`:

```java
package dev.javacadabra.clinica;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.classes;
import static com.tngtech.archunit.library.plantuml.rules.PlantUmlArchCondition.Configuration.consideringOnlyDependenciesInDiagram;
import static com.tngtech.archunit.library.plantuml.rules.PlantUmlArchCondition.adhereToPlantUmlDiagram;
import static org.junit.jupiter.api.Assertions.assertEquals;

import com.tngtech.archunit.core.domain.JavaClass;
import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchRule;
import com.tngtech.archunit.library.metrics.ArchitectureMetrics;
import com.tngtech.archunit.library.metrics.MetricsComponents;

class ReglasDelDiagrama {

    @ArchTest
    static final ArchRule el_codigo_sigue_el_diagrama = classes()
            .should(adhereToPlantUmlDiagram(
                    ReglasDelDiagrama.class.getResource("/clinica.puml"),
                    consideringOnlyDependenciesInDiagram()));

    @ArchTest
    static void el_dominio_es_estable(JavaClasses clases) {
        MetricsComponents<JavaClass> capas = MetricsComponents.fromPackages(
                clases.getPackage("dev.javacadabra.clinica").getSubpackages());

        double inestabilidad = ArchitectureMetrics.componentDependencyMetrics(capas)
                .getInstability("dev.javacadabra.clinica.dominio");

        assertEquals(0.0, inestabilidad, "El dominio depende de otra capa");
    }
}
```

Y en `ArquitecturaTest`:

```java
@ArchTest
static final ArchTests diagrama = ArchTests.in(ReglasDelDiagrama.class);
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>Con un diagrama como regla, ¿qué significa que no haya flecha entre dos cajas?</summary>

Que esa dependencia está prohibida.

</details>

<details class="aviso pregunta">
<summary>¿Qué pasa si declaras un componente entre comillas y no entre corchetes?</summary>

Que ArchUnit no lo lee y no avisa. Esa parte del código queda sin comprobar.

</details>

<details class="aviso pregunta">
<summary>¿Qué añade <code>modules()</code> a lo que ya hacía <code>slices()</code>?</summary>

Una lista de dependencias permitidas entre módulos, que también puede estar en una anotación.

</details>

<details class="aviso pregunta">
<summary>El dominio tiene inestabilidad 0. ¿Es bueno?</summary>

En una arquitectura hexagonal, sí: los demás dependen de él y él no depende de nadie.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no basta con una métrica para decir que una arquitectura es buena?</summary>

Porque un número no sabe qué arquitectura querías. Sirve para ver cambios y para vigilar los pocos que tienen un valor claro.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/comunes/13-chuleta.svg" alt="Lo que añade el capítulo 13 a la chuleta" width="700" height="223" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `adhereToPlantUmlDiagram` | El dibujo es la regla |
| `[Caja] <<..paquete..>>` | Componente en PlantUML |
| `modules()` | Módulos con permisos |
| `ArchitectureMetrics` | Mide la arquitectura |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [La Library API](https://www.archunit.org/userguide/html/000_Index.html#_the_library_api) (módulos, diagramas de PlantUML y métricas)
- Comprobado con ArchUnit 1.5.1 en la clínica, porque la guía no lo dice: el componente entre comillas, los números de cada métrica, las clases sin caja y los mensajes. La lectura de cada número es de este tutorial.

</details>
