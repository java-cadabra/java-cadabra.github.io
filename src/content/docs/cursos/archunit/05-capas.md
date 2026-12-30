---
title: "Capas"
description: "Describir la arquitectura entera en una sola regla con layeredArchitecture(): definir las capas, decir quién puede usar cada una y elegir qué dependencias se miran."
sidebar: {"order": 5, "label": "05 · Capas", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Describir todas las capas de una aplicación en una sola regla.
- Decir quién puede usar cada capa.
- Elegir qué dependencias mira la regla y cuáles deja pasar.
- Evitar que una capa mal escrita o sin restricciones deje la regla sin efecto.

</div>

## Una regla en vez de muchas

Con lo que sabes puedes escribir «el dominio no usa la aplicación», «la aplicación no usa la infraestructura»… Son varias reglas para contar una sola idea: **qué partes hay y quién puede usar a quién**.

<div class="aviso info">
<p class="aviso-titulo">Qué es una capa</p>

Es un grupo de clases con la misma responsabilidad: atender peticiones, aplicar las reglas del negocio, guardar datos. En una arquitectura en capas, cada una solo puede usar algunas de las otras.

</div>

`layeredArchitecture()` escribe esa idea entera. Está en `com.tngtech.archunit.library.Architectures`:

```java
layeredArchitecture()
    .consideringAllDependencies()
    .layer("Controller").definedBy("..controller..")
    .layer("Service").definedBy("..service..")
    .layer("Persistence").definedBy("..persistence..")

    .whereLayer("Controller").mayNotBeAccessedByAnyLayer()
    .whereLayer("Service").mayOnlyBeAccessedByLayers("Controller")
    .whereLayer("Persistence").mayOnlyBeAccessedByLayers("Service")
```

Tiene tres partes:

1. **Qué dependencias se miran**: `consideringAllDependencies()` y sus alternativas. Las verás más abajo.
2. **Qué capas hay**: `layer(…)` les da nombre y `definedBy(…)` dice en qué paquetes están.
3. **Quién usa a quién**: un `whereLayer(…)` por capa.

<img src="/img/cursos/archunit/05-capas/oficial-layer-check.svg" alt="Dibujo oficial: en verde, las llamadas permitidas de una capa a la siguiente; en rojo, las que se saltan una capa o van al revés" loading="lazy" />

*Las flechas verdes cumplen la regla. Las rojas se saltan una capa o van en sentido contrario.*

## Quién puede usar cada capa

Puedes decirlo desde los dos lados: quién la usa o a quién usa.

| Restricción | Qué dice |
|---|---|
| `mayNotBeAccessedByAnyLayer()` | Nadie la usa |
| `mayOnlyBeAccessedByLayers(…)` | Solo la usan estas |
| `mayNotAccessAnyLayer()` | No usa ninguna |
| `mayOnlyAccessLayers(…)` | Solo usa estas |

En la clínica las dependencias miran hacia dentro: la infraestructura conoce a la aplicación, y las dos conocen el dominio.

<pre class="mermaid">flowchart LR
  I[&quot;Infraestructura&quot;] --&gt; A[&quot;Aplicación&quot;]
  A --&gt; D[&quot;Dominio&quot;]
  I --&gt; D</pre>

*Cada flecha es un permiso. Lo que no tiene flecha está prohibido.*

<div class="aviso ojo">
<p class="aviso-titulo">Una capa sin <code>whereLayer</code> no está protegida</p>

Definir las capas no prohíbe nada. Si no pones ningún `whereLayer(…)`, la regla pasa siempre. Escribe uno por cada capa, aunque te parezca evidente.

</div>

## Qué dependencias se miran

Una clase también depende de `String`, de `Object` y de Spring. ¿Cuentan? Lo eliges al principio de la regla:

| Opción | Qué mira |
|---|---|
| `consideringOnlyDependenciesInLayers()` | Solo entre las capas |
| `consideringOnlyDependenciesInAnyPackage(…)` | Solo con estos paquetes |
| `consideringAllDependencies()` | Todas, también las de Java |

Importa sobre todo cuando dices **a quién usa** una capa. Imagina que dices que el dominio `mayNotAccessAnyLayer()` y que la aplicación `mayOnlyAccessLayers("Dominio")`. Con `consideringAllDependencies()`, la regla da 208 infracciones en la clínica. Casi todas son de este estilo:

```text
Class <dev.javacadabra.clinica.dominio.modelo.MascotaId> extends class <java.lang.Record> in (MascotaId.java:0)
```

`java.lang` no es ninguna capa, así que usarlo cuenta como salirse. Con `consideringOnlyDependenciesInLayers()` solo quedan las 3 de verdad. Para describir capas, es la opción más cómoda.

## Lo que la regla no ve

<div class="aviso ojo">
<p class="aviso-titulo">Un paquete mal escrito deja la capa vacía</p>

Si te equivocas en el patrón, la capa no tiene clases. ArchUnit avisa y la regla falla:

```text
Layer 'Dominio' is empty
```

Si una capa puede estar vacía de verdad, por ejemplo al empezar un proyecto, se declara con `optionalLayer(…)` en lugar de `layer(…)`.

</div>

El otro hueco son las clases que no están en **ninguna** capa. Con `consideringOnlyDependenciesInLayers()`, un paquete nuevo que nadie ha apuntado puede usar lo que quiera. Para que no se cuele, añade `.ensureAllClassesAreContainedInArchitecture()`: cada clase fuera de las capas será una infracción. En la clínica marcaría `ClinicaApplication`, que está en el paquete raíz.

<div class="aviso info">
<p class="aviso-titulo">En clinica-veterinaria</p>

La aplicación tiene que hablar con el repositorio a través de la interfaz del dominio. `MascotaServicio` se la salta y usa la clase que guarda en memoria:

```text
Field <dev.javacadabra.clinica.aplicacion.servicio.MascotaServicio.mascotas> has type <dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.MascotaRepositorioEnMemoria> in (MascotaServicio.java:0)
```

Funciona igual, pero el día que las mascotas se guarden en una base de datos habría que cambiar el caso de uso.

</div>

## Práctica

Sigues en la rama `tutorial/archunit`, en `ArquitecturaTest.java`.

- [ ] Escribe `las_capas_miran_hacia_dentro` con `layeredArchitecture()` y `consideringOnlyDependenciesInLayers()`. Tres capas: `Dominio`, `Aplicación` e `Infraestructura`.
- [ ] Pon un `whereLayer(…)` a cada una, desde el lado de **quién la usa**, según el dibujo de las tres flechas.
- [ ] Ejecuta `./mvnw test`: falla la regla nueva con 3 infracciones, todas de `MascotaServicio`. Una única dependencia aparece como campo, como parámetro y como llamada.
- [ ] Arregla `MascotaServicio` para que use la interfaz `MascotaRepositorio`.
- [ ] Ejecuta `./mvnw test`: todo en verde, con 18 tests.
- [ ] Comprueba que la regla protege: quita un momento el `whereLayer("Infraestructura")`, deshaz el arreglo y mira cómo pasa en verde. Déjalo todo como estaba.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `ArquitecturaTest.java`, el `import` nuevo:

```java
import static com.tngtech.archunit.library.Architectures.layeredArchitecture;
```

La regla:

```java
@ArchTest
static final ArchRule las_capas_miran_hacia_dentro = layeredArchitecture().consideringOnlyDependenciesInLayers()
        .layer("Dominio").definedBy("..dominio..")
        .layer("Aplicación").definedBy("..aplicacion..")
        .layer("Infraestructura").definedBy("..infraestructura..")
        .whereLayer("Infraestructura").mayNotBeAccessedByAnyLayer()
        .whereLayer("Aplicación").mayOnlyBeAccessedByLayers("Infraestructura")
        .whereLayer("Dominio").mayOnlyBeAccessedByLayers("Aplicación", "Infraestructura");
```

Y en `MascotaServicio`, cambiando también el `import`:

```java
private final MascotaRepositorio mascotas;
private final MascotaMapper mapper;

public MascotaServicio(MascotaRepositorio mascotas, MascotaMapper mapper) {
    this.mascotas = mascotas;
    this.mapper = mapper;
}
```

Spring sigue encontrando `MascotaRepositorioEnMemoria`: es la única clase que implementa la interfaz.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué aporta <code>layeredArchitecture()</code> frente a varias reglas con <code>noClasses()</code>?</summary>

Que la arquitectura entera se lee en un solo sitio: las capas que hay y quién puede usar cada una.

</details>

<details class="aviso pregunta">
<summary>Defines tres capas y no escribes ningún <code>whereLayer(…)</code>. ¿Qué comprueba la regla?</summary>

Nada: pasa siempre. Cada capa necesita su restricción.

</details>

<details class="aviso pregunta">
<summary>Tu regla marca que el dominio usa <code>java.lang.Object</code>. ¿Qué cambias?</summary>

La opción del principio: `consideringOnlyDependenciesInLayers()` mira solo las dependencias entre capas.

</details>

<details class="aviso pregunta">
<summary>¿Qué significa <code>Layer &#x27;Dominio&#x27; is empty</code>?</summary>

Que ninguna clase coincide con el patrón de esa capa. Casi siempre es un paquete mal escrito.

</details>

<details class="aviso pregunta">
<summary>¿Cómo te enteras de que alguien ha creado un paquete fuera de las capas?</summary>

Con `ensureAllClassesAreContainedInArchitecture()`, que marca las clases que no están en ninguna.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `layeredArchitecture()` | Regla de capas |
| `.layer("D").definedBy(…)` | Nombre y paquetes |
| `.whereLayer("D")` | Restringe una capa |
| `mayOnlyBeAccessedBy…` | Quién puede usarla |
| `…OnlyDependenciesInLayers` | Ignora Java y Spring |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [La Library API](https://www.archunit.org/userguide/html/000_Index.html#_the_library_api) (arquitectura en capas)
- [Qué comprobar](https://www.archunit.org/userguide/html/000_Index.html#_what_to_check) (comprobaciones de capas)
- Comprobado con ArchUnit 1.5.1 en la clínica, porque la guía no lo dice: el efecto de cada opción de dependencias, las capas vacías y sin restricción, `ensureAllClassesAreContainedInArchitecture()`, el número de infracciones y los mensajes.

</details>
