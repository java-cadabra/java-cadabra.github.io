---
title: "Llevarlo a sistema-reservas-viaje"
description: "Llevar ArchUnit a un proyecto real con seis servicios: actualizar la versión, descubrir las infracciones que ya hay, congelarlas y arreglar una."
sidebar: {"order": 11, "label": "11 · Llevarlo a sistema-reservas-viaje", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Actualizar ArchUnit en un proyecto con varios módulos.
- Elegir las primeras reglas para un proyecto que nunca las ha tenido.
- Leer las infracciones reales y decidir qué hacer con cada una.
- Dejar el proyecto protegido sin parar el trabajo.

</div>

`sistema-reservas-viaje` reserva vuelos, hoteles y coches con seis servicios y Camunda. Declara ArchUnit en todos y no tiene ni una regla. Vas a poner las primeras en `servicio-clientes`.

## Antes de la primera regla: la versión

El proyecto usa ArchUnit 1.3.0 y Java 25, y esa combinación no funciona. Si escribes una regla y la lanzas, verás muchos avisos como este:

```text
WARN com.tngtech.archunit.core.importer.ClassFileProcessor -- Couldn't import class from file:///…/TarjetaId.class
java.lang.IllegalArgumentException: Unsupported class file major version 69
```

<div class="aviso info">
<p class="aviso-titulo">Qué es la versión 69</p>

Cada versión de Java escribe los `.class` con su propio número. El 69 es el de Java 25. ArchUnit lee esos archivos, no el código fuente, y necesita conocer el formato.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Es un aviso, no un error</p>

La clase que no se puede leer se queda fuera del análisis. Aquí no se puede leer ninguna, y las reglas fallan con `failed to check any classes`. Lo peligroso es que falten solo algunas: la regla pasa sin mirarlas. Cada vez que subas de versión de Java, busca `Couldn't import class` en la salida de los tests y actualiza ArchUnit si aparece.

</div>

Al subir de versión cambia también el módulo. `archunit-junit6` es el de JUnit 6, que es lo que usa este proyecto.

## Un proyecto con varios módulos

La versión se escribe una vez, en el `pom.xml` de la raíz. Cada servicio pide la dependencia sin versión:

| Archivo | Qué tiene |
|---|---|
| `pom.xml` | La versión, en `dependencyManagement` |
| `servicio-*/pom.xml` | La dependencia, sin versión |

El test, en cambio, va **dentro de cada servicio**: `@AnalyzeClasses` solo ve las clases del módulo donde se ejecuta y las de sus dependencias.

## Qué reglas poner primero

Pocas, y que hablen de decisiones que el equipo ya ha tomado. El README dice que la arquitectura es hexagonal, así que:

1. **Sin ciclos entre las capas**: la más barata y la más difícil de arreglar después.
2. **El dominio, sin frameworks**.
3. **La cebolla**, con sus tres adaptadores: `camunda`, `rest` y `persistencia`.
4. **Se entra por los puertos**: un adaptador de entrada usa la interfaz del caso de uso, no el servicio.

Primero se lanzan **sin congelar**, para ver qué hay. Este es el resultado:

| Regla | Infracciones | Dónde |
|---|---|---|
| Ciclos entre capas | 0 | — |
| Dominio sin frameworks | 3 | `Cliente` |
| Cebolla | 18 | `DevAdminController` |
| Entrar por los puertos | 3 | `ActualizarEstadoClienteWorker` |

Son 24 líneas, pero solo **tres clases**. Antes de asustarte por el número, agrúpalas.

## Decidir qué se hace con cada una

**`Cliente` hereda de `AbstractAggregateRoot`**, una clase de Spring Data que sirve para publicar eventos. Quitarla obliga a publicar los eventos de otra manera. Es una decisión de diseño: se congela y se habla.

**`DevAdminController` usa la base de datos directamente**. Es una herramienta de desarrollo, y su propio comentario avisa de que no debe salir a producción. Se congela también. Se podría ignorar para siempre, pero así el proyecto recuerda que está pendiente.

**`ActualizarEstadoClienteWorker` usa `ClienteServicio`**. Es un *worker*, la clase que atiende una tarea de Camunda. Los demás del proyecto usan los puertos, y este no. Al mirar por qué, aparece la causa: el método que necesita, `aplicarEstadoDeReserva`, **no está en ningún puerto**. Se añadió al servicio y se olvidó en la interfaz. Se arregla en cinco minutos.

<div class="aviso ojo">
<p class="aviso-titulo">Un ciclo congelado falla con cualquier cambio</p>

Dentro del dominio también hay dos ciclos: `modelo` con `evento` y `modelo` con `excepcion`. Pero **no conviene congelarlos**: un ciclo entero es una sola infracción, con todas sus líneas. Basta con añadir un evento nuevo, igual que los demás, para que el texto cambie y la regla falle. Un ciclo se arregla, o se deja fuera de la regla.

</div>

## Práctica

**Prepara el proyecto.** [sistema-reservas-viaje](https://github.com/java-cadabra/sistema-reservas-viaje) es público. Clónalo y crea una rama desde un commit fijo, `c679e53`, para que te salga lo mismo que aquí:

```bash
git clone https://github.com/java-cadabra/sistema-reservas-viaje.git
cd sistema-reservas-viaje
git switch -c tutorial/archunit c679e53
```

- [ ] Lanza `./mvnw test -pl servicio-clientes`: 14 tests en verde. `-pl` elige el módulo.

**Actualiza**:

- [ ] En el `pom.xml` de la raíz, cambia `archunit.version` a `1.5.1` y `archunit-junit5` por `archunit-junit6`.
- [ ] Cambia también `archunit-junit5` por `archunit-junit6` en los seis servicios.

**Mira**:

- [ ] Crea `ArquitecturaTest` en `servicio-clientes/src/test/java`, en el paquete `dev.javacadabra.reservasviaje.cliente`. La clase de la aplicación es `ServicioClientesApplication`.
- [ ] Escribe `sin_ciclos_entre_capas`, `dominio_sin_frameworks` (Spring, `jakarta..` e `io.camunda..`), `los_adaptadores_no_se_conocen` y `se_entra_por_los_puertos`. En la cebolla, `dominio.evento` va con el modelo.
- [ ] Lánzalas y comprueba que ves lo mismo que en la tabla.

**Congela**:

- [ ] Envuelve en `freeze(…)` las tres que fallan, pon la ruta del almacén en `servicio-clientes/src/test/resources/archunit.properties` y créalo.

**Arregla**:

- [ ] Añade `aplicarEstadoDeReserva` a `GestionarEstadoClienteUseCase`, pon `@Override` en `ClienteServicio` y haz que `ActualizarEstadoClienteWorker` use el puerto.
- [ ] Ejecuta `./mvnw test -pl servicio-clientes`: 18 tests en verde. El archivo del almacén de esa regla se ha quedado vacío.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En el `pom.xml` de la raíz:

```xml
<archunit.version>1.5.1</archunit.version>
```

Y, más abajo y en cada servicio, el módulo nuevo:

```xml
<artifactId>archunit-junit6</artifactId>
```

`ArquitecturaTest.java`:

```java
package dev.javacadabra.reservasviaje.cliente;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;
import static com.tngtech.archunit.library.Architectures.onionArchitecture;
import static com.tngtech.archunit.library.dependencies.SlicesRuleDefinition.slices;
import static com.tngtech.archunit.library.freeze.FreezingArchRule.freeze;

import com.tngtech.archunit.core.importer.ImportOption.DoNotIncludeTests;
import com.tngtech.archunit.junit.AnalyzeClasses;
import com.tngtech.archunit.junit.ArchTest;
import com.tngtech.archunit.lang.ArchRule;

@AnalyzeClasses(packagesOf = ServicioClientesApplication.class, importOptions = DoNotIncludeTests.class)
class ArquitecturaTest {

    @ArchTest
    static final ArchRule sin_ciclos_entre_capas = slices()
            .matching("..cliente.(*)..")
            .should().beFreeOfCycles();

    @ArchTest
    static final ArchRule dominio_sin_frameworks = freeze(noClasses()
            .that().resideInAPackage("..dominio..")
            .should().dependOnClassesThat().resideInAnyPackage("org.springframework..", "jakarta..", "io.camunda..")
            .because("el dominio tiene que funcionar igual con otro framework"));

    @ArchTest
    static final ArchRule los_adaptadores_no_se_conocen = freeze(onionArchitecture()
            .domainModels("..dominio.modelo..", "..dominio.evento..", "..dominio.excepcion..")
            .domainServices("..dominio.repositorio..")
            .applicationServices("..aplicacion..")
            .adapter("camunda", "..adaptador.entrada.camunda..")
            .adapter("rest", "..adaptador.entrada.rest..")
            .adapter("persistencia", "..adaptador.salida.persistencia.."));

    @ArchTest
    static final ArchRule se_entra_por_los_puertos = freeze(noClasses()
            .that().resideInAPackage("..adaptador.entrada..")
            .should().dependOnClassesThat().resideInAPackage("..aplicacion.servicio..")
            .because("se entra a la aplicación por los puertos"));
}
```

`archunit.properties`:

```properties
freeze.store.default.path=src/test/archunit_store
```

Para crear el almacén:

```bash
./mvnw test -pl servicio-clientes -Darchunit.freeze.store.default.allowStoreCreation=true
```

En `GestionarEstadoClienteUseCase`, con el `import` de `EstadoCliente`:

```java
EstadoCliente aplicarEstadoDeReserva(String clienteId, EstadoCliente destino, String reservaId);
```

En `ClienteServicio`, `@Override` encima del método. Y en `ActualizarEstadoClienteWorker`, cambia el campo y la llamada:

```java
private final GestionarEstadoClienteUseCase gestionarEstado;
```

El constructor lo escribe Lombok, así que no hay que tocarlo.

</details>

<div class="aviso consejo">
<p class="aviso-titulo">El siguiente paso</p>

Los otros cinco servicios siguen sin reglas. Copia el test, cambia el paquete base y los adaptadores, y repite: lanzar, agrupar, decidir y congelar.

</div>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué pasa si ArchUnit es más antiguo que tu versión de Java?</summary>

Que avisa con `Unsupported class file major version` y deja esas clases fuera del análisis.

</details>

<details class="aviso pregunta">
<summary>¿Por qué lanzas las reglas sin congelar la primera vez?</summary>

Para ver lo que hay y decidir. Si congelas a ciegas, das por buenos fallos que se arreglan en cinco minutos.

</details>

<details class="aviso pregunta">
<summary>Una regla nueva da 18 infracciones. ¿Qué es lo primero que miras?</summary>

Cuántas clases las causan. Aquí eran 18 líneas de una sola.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no conviene congelar un ciclo?</summary>

Porque es una sola infracción con todas sus líneas, y cualquier dependencia nueva cambia el texto y la hace fallar.

</details>

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Instalación](https://www.archunit.org/userguide/html/000_Index.html#_installation) (los módulos de JUnit)
- [La Library API](https://www.archunit.org/userguide/html/000_Index.html#_the_library_api) (congelar reglas)
- [sistema-reservas-viaje](https://github.com/java-cadabra/sistema-reservas-viaje), en el commit `c679e53`, con Spring Boot 4.1.0 y Java 25. Comprobados ahí el aviso de la 1.3.0, las infracciones, el arreglo y lo que pasa al congelar un ciclo.

</details>
