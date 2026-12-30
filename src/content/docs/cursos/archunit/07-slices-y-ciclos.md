---
title: "Slices y ciclos"
description: "Dividir el código en slices, es decir, en porciones por paquete, y comprobar que no forman ciclos ni dependen unas de otras."
sidebar: {"order": 7, "label": "07 · Slices y ciclos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Dividir el código en porciones a partir del nombre de los paquetes.
- Encontrar ciclos y leer el informe.
- Exigir que unas porciones no dependan de otras.
- Romper un ciclo.

</div>

## Qué es un ciclo

Si un paquete usa a otro y ese otro usa al primero, los dos forman un ciclo.

<img src="/img/cursos/archunit/07-slices-y-ciclos/oficial-cycle-check.svg" alt="Dibujo oficial de un ciclo: tres módulos que se usan en círculo" loading="lazy" />

*Cada módulo usa a otro y se vuelve al primero.*

<div class="aviso info">
<p class="aviso-titulo">Por qué molestan</p>

En un ciclo no hay un primero. No puedes entender, probar ni mover un paquete sin llevarte los demás. Y nadie decide crearlo: aparece solo, con un `import` que en su momento parecía inocente.

</div>

Ni las capas ni la cebolla lo ven si ocurre **dentro** de una capa.

## Porciones a partir de los paquetes

Un **slice** es una porción de código. `slices()` las forma con un patrón de paquete que lleva una parte entre paréntesis. Lo que coincide con los paréntesis da nombre a la porción:

```java
slices().matching("..myapp.(*)..").should().beFreeOfCycles()
```

| Patrón | Porciones en la clínica |
|---|---|
| `..clinica.(*)..` | `dominio`, `aplicacion`, `infraestructura` |
| `..clinica.dominio.(*)..` | `modelo`, `excepcion`, `repositorio` |
| `..clinica.(**)` | Cada paquete, por separado |

`(*)` toma un nivel y `(**)` todos los que haya. Cada uno ve ciclos que el otro no:

- `(**)` ve el de dos paquetes hermanos, como `modelo` y `excepcion`.
- `(*)` ve el de dos paquetes grandes, aunque cada tramo pase por subpaquetes distintos. Si un caso de uso llama a la persistencia y `rest` llama a un caso de uso, hay un ciclo entre `aplicacion` e `infraestructura`. Entre los paquetes pequeños no lo hay.

En la clínica basta con `(**)`: los de las capas ya los impide la regla del capítulo 05.

<div class="aviso ojo">
<p class="aviso-titulo">Sin paréntesis no hay porciones</p>

Con `"..clinica.*.."`, o con un paquete mal escrito, la regla no forma ninguna porción y falla con `failed to check any classes`.

</div>

## Leer el informe

```text
Cycle detected: Slice dominio.excepcion ->
                Slice dominio.modelo ->
                Slice dominio.excepcion
  1. Dependencies of Slice dominio.excepcion
    - Method <dev.javacadabra.clinica.dominio.excepcion.NoEncontradoExcepcion.mascota(dev.javacadabra.clinica.dominio.modelo.MascotaId)> has parameter of type <dev.javacadabra.clinica.dominio.modelo.MascotaId> in (NoEncontradoExcepcion.java:0)
    …
  2. Dependencies of Slice dominio.modelo
    …
```

Arriba está el círculo. Debajo, un apartado por cada tramo, con las líneas que lo causan. **Para romperlo basta con quitar un tramo**: busca el que tenga menos líneas o el que tenga menos sentido.

Todo el ciclo cuenta como **una** infracción, por muchas líneas que tenga. ArchUnit enseña hasta 100 ciclos y 20 líneas por tramo. Si es demasiado, se cambia en `archunit.properties`, un archivo que verás en el capítulo 08.

## Tres formas de romperlo

1. **Pasar un dato simple** en lugar del objeto: un `UUID` en vez de `MascotaId`.
2. **Mover la clase** al paquete que más la usa.
3. **Poner una interfaz** en medio, para dar la vuelta a la flecha.

<div class="aviso info">
<p class="aviso-titulo">En clinica-veterinaria</p>

`Visita` lanza excepciones, así que el modelo usa `dominio.excepcion`. Tiene sentido. Lo que sobra es la vuelta: `NoEncontradoExcepcion` recibe `MascotaId` y `VisitaId` solo para escribir el número en un mensaje. Con el `UUID` le basta.

</div>

## Porciones que no se usan

`beFreeOfCycles()` deja que una porción use otra, mientras no haya vuelta. `notDependOnEachOther()` es más estricta: ninguna puede usar a ninguna.

```java
slices().matching("..adaptador.*.(*)..").should().notDependOnEachOther()
```

Aquí el asterisco **sin** paréntesis acepta `entrada` o `salida`, pero no entra en el nombre. Las porciones son `rest`, `persistencia` y `laboratorio`. Si una usara a otra:

```text
Slice rest depends on Slice persistencia:
```

¿No lo comprobaba ya la cebolla? Sí, pero allí tienes que apuntar cada adaptador. Aquí, uno nuevo entra solo.

<div class="aviso consejo">
<p class="aviso-titulo">Nombres más claros</p>

`.namingSlices("adaptador $1")` cambia el nombre de cada porción en el informe. `$1` es lo que coincidió con el primer paréntesis.

</div>

## Práctica

- [ ] Escribe `sin_ciclos_entre_paquetes`: cada paquete de la clínica es una porción, y no hay ciclos.
- [ ] Escribe `adaptadores_independientes`: los adaptadores no se usan entre sí, estén en `entrada` o en `salida`.
- [ ] Ejecuta `./mvnw test`: falla la primera, con un ciclo entre `dominio.excepcion` y `dominio.modelo`. Busca en el informe qué líneas hacen cada tramo.
- [ ] Rompe el ciclo: `NoEncontradoExcepcion.mascota(…)` y `visita(…)` reciben un `UUID`. Adapta las llamadas de `VisitaServicio`.
- [ ] Ejecuta `./mvnw test`: todo en verde, con 21 tests.
- [ ] La segunda regla no ha fallado nunca. Declara un campo `VisitaRepositorioEnMemoria` en `LaboratorioSimulado`, mira el mensaje y deshazlo. La cebolla también falla: vigila lo mismo.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

Con `import static com.tngtech.archunit.library.dependencies.SlicesRuleDefinition.slices;`:

```java
@ArchTest
static final ArchRule sin_ciclos_entre_paquetes = slices()
        .matching("..clinica.(**)")
        .should().beFreeOfCycles();

@ArchTest
static final ArchRule adaptadores_independientes = slices()
        .matching("..adaptador.*.(*)..")
        .should().notDependOnEachOther();
```

En `NoEncontradoExcepcion`, con `import java.util.UUID;` y sin los dos del modelo:

```java
public static NoEncontradoExcepcion mascota(UUID id) {
    return new NoEncontradoExcepcion("No existe la mascota " + id);
}

public static NoEncontradoExcepcion visita(UUID id) {
    return new NoEncontradoExcepcion("No existe la visita " + id);
}
```

Y en `VisitaServicio` se pasa el valor: `NoEncontradoExcepcion.mascota(mascotaId.valor())` y `NoEncontradoExcepcion.visita(id.valor())`.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Para qué sirven los paréntesis en <code>&quot;..clinica.(*)..&quot;</code>?</summary>

Para decir qué parte del nombre del paquete identifica cada porción. Sin ellos no se forma ninguna.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>(*)</code> y <code>(**)</code>?</summary>

`(*)` toma un solo nivel de paquete; `(**)`, todos los que haya.

</details>

<details class="aviso pregunta">
<summary>El informe de un ciclo tiene 40 líneas. ¿Hay que arreglarlas todas?</summary>

No. Basta con quitar uno de los tramos.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo usarías <code>notDependOnEachOther()</code> en lugar de <code>beFreeOfCycles()</code>?</summary>

Cuando las porciones no deben usarse en ningún sentido, como los adaptadores.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `slices().matching(…)` | Divide en porciones |
| `"..app.(*).."` | Una por paquete hijo |
| `"..app.(**)"` | Una por cada paquete |
| `.beFreeOfCycles()` | Sin ciclos |
| `.notDependOnEachOther()` | No se usan |
| `.namingSlices("x $1")` | Nombre en el informe |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [La Library API](https://www.archunit.org/userguide/html/000_Index.html#_the_library_api) (slices y configuración)
- [Qué comprobar](https://www.archunit.org/userguide/html/000_Index.html#_what_to_check) (comprobaciones de ciclos)
- Comprobado con ArchUnit 1.5.1 en la clínica, porque la guía no lo dice: el patrón sin paréntesis, `namingSlices`, el asterisco que no da nombre y los mensajes.

</details>
