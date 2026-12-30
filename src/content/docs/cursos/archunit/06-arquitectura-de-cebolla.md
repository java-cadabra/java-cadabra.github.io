---
title: "Arquitectura de cebolla"
description: "La arquitectura hexagonal en una regla con onionArchitecture(): modelo, servicios del dominio, aplicación y adaptadores que no se conocen entre sí."
sidebar: {"order": 6, "label": "06 · Arquitectura de cebolla", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Comprobar una arquitectura hexagonal con `onionArchitecture()`.
- Repartir tus paquetes entre el dominio, la aplicación y los adaptadores.
- Ver lo que la regla de capas no veía: un adaptador que usa otro.
- Sacar una consulta de un controlador a un caso de uso.

</div>

## Lo que las capas no ven

La regla del capítulo 05 trata toda la infraestructura como un bloque. Si un controlador usa directamente la clase que guarda los datos, no dice nada: los dos están en la misma capa.

En una arquitectura hexagonal eso también está prohibido. Cada adaptador se puede cambiar sin tocar los demás, y para eso no pueden conocerse.

<div class="aviso info">
<p class="aviso-titulo">Cebolla, hexagonal, puertos y adaptadores</p>

Son nombres de ideas muy parecidas, y ArchUnit las comprueba con la misma regla. El dominio está en el centro y no depende de nadie; la aplicación lo rodea; y fuera están los **adaptadores**, que conectan con el mundo: una API REST, una base de datos, otro servicio.

</div>

## La regla

`onionArchitecture()` también está en `Architectures`. No hay que decir quién usa a quién: esas normas ya las trae. Solo dices **qué paquetes son cada cosa**.

```java
onionArchitecture()
        .domainModels("com.myapp.domain.model..")
        .domainServices("com.myapp.domain.service..")
        .applicationServices("com.myapp.application..")
        .adapter("cli", "com.myapp.adapter.cli..")
        .adapter("persistence", "com.myapp.adapter.persistence..")
        .adapter("rest", "com.myapp.adapter.rest..");
```

| Parte | Puede usar |
|---|---|
| `domainModels` | Solo el propio modelo |
| `domainServices` | El modelo |
| `applicationServices` | Todo el dominio |
| `adapter` | Aplicación y dominio, nunca otro adaptador |

<img src="/img/cursos/archunit/06-arquitectura-de-cebolla/oficial-onion-architecture-check.svg" alt="Dibujo oficial de la arquitectura de cebolla: en verde, las dependencias hacia el dominio; en rojo, las que salen de él y las que van de un adaptador a otro" loading="lazy" />

*Las flechas verdes van hacia el centro. Entre adaptadores solo hay flechas rojas.*

<div class="aviso ojo">
<p class="aviso-titulo">La cebolla no mira Spring ni Java</p>

Solo comprueba las dependencias entre sus partes. Una clase del modelo con `@Component` pasa en verde. Por eso `dominio_sin_spring`, del capítulo 02, sigue haciendo falta.

</div>

## Repartir los paquetes de la clínica

La clínica no tiene un paquete `domain.service`. Hay que pensar qué hace cada paquete:

| Paquete | Parte |
|---|---|
| `dominio.modelo`, `dominio.excepcion` | `domainModels` |
| `dominio.repositorio` | `domainServices` |
| `aplicacion` | `applicationServices` |
| `adaptador.entrada.rest` | `adapter("rest", …)` |
| `adaptador.salida.persistencia` | `adapter("persistencia", …)` |
| `adaptador.salida.laboratorio` | `adapter("laboratorio", …)` |

Las excepciones van con el modelo porque `Visita` las lanza. Los repositorios van aparte porque conocen el modelo, pero el modelo no debe conocerlos: una `Visita` no se guarda sola.

<div class="aviso ojo">
<p class="aviso-titulo">Una parte sin clases hace fallar la regla</p>

Si no dices nada de `domainServices`, el mensaje es `Layer 'domain service' is empty`. Asigna ahí algún paquete o, si tu proyecto no tiene nada parecido, añade `.withOptionalLayers(true)`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un adaptador por cada tecnología, no uno para todo</p>

Con un solo `adapter("infraestructura", "..infraestructura..")` la regla vuelve a ver un bloque, y un controlador que use la persistencia pasa en verde. Y si olvidas alguno, sus clases quedan fuera de la cebolla y fallan por usar el dominio desde fuera.

</div>

<div class="aviso info">
<p class="aviso-titulo">En clinica-veterinaria</p>

`InformeController` cuenta las visitas preguntando a la clase que las guarda:

```text
Method <dev.javacadabra.clinica.infraestructura.adaptador.entrada.rest.InformeController.totalDeVisitas()> calls method <dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia.VisitaRepositorioEnMemoria.total()> in (InformeController.java:19)
```

El atajo parecía razonable, porque es una consulta de una línea. Pero ata la API al almacenamiento.

</div>

## Quitar un atajo

Para arreglarlo, el dato tiene que hacer el camino completo:

<pre class="mermaid">flowchart LR
  C[&quot;InformeController&quot;] --&gt; U[&quot;ContarVisitasCasoUso&quot;]
  S[&quot;VisitaServicio&quot;] -.-&gt;|implementa| U
  S --&gt; R[&quot;VisitaRepositorio&quot;]
  M[&quot;VisitaRepositorioEnMemoria&quot;] -.-&gt;|implementa| R</pre>

*El controlador solo conoce el caso de uso, y el servicio solo conoce la interfaz del repositorio.*

Son más piezas para el mismo número. A cambio, puedes cambiar cómo se guardan las visitas sin tocar la API, y otro adaptador puede usar la misma consulta.

## Práctica

- [ ] Escribe `los_adaptadores_no_se_conocen` con `onionArchitecture()` y el reparto de la tabla. No borres la regla de las capas.
- [ ] Ejecuta `./mvnw test`: falla la regla nueva con 3 infracciones, todas de `InformeController`.
- [ ] Crea la interfaz `ContarVisitasCasoUso` en `aplicacion.puerto.entrada`, con un método `int contar()`.
- [ ] Añade `int total();` a la interfaz `VisitaRepositorio`. `VisitaRepositorioEnMemoria` ya lo tiene: ponle `@Override`.
- [ ] Haz que `VisitaServicio` implemente el caso de uso nuevo.
- [ ] Cambia `InformeController` para que reciba `ContarVisitasCasoUso`.
- [ ] Ejecuta `./mvnw test`: todo en verde, con 19 tests.
- [ ] Junta los tres adaptadores en uno solo, deshaz el arreglo de `InformeController` y mira cómo la regla deja de verlo. Después déjalo todo como estaba.
- [ ] Compara tu regla con la solución. Que salga en verde no basta: tiene que haber fallado en el paso anterior.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

La regla, con `import static com.tngtech.archunit.library.Architectures.onionArchitecture;`:

```java
@ArchTest
static final ArchRule los_adaptadores_no_se_conocen = onionArchitecture()
        .domainModels("..dominio.modelo..", "..dominio.excepcion..")
        .domainServices("..dominio.repositorio..")
        .applicationServices("..aplicacion..")
        .adapter("rest", "..adaptador.entrada.rest..")
        .adapter("persistencia", "..adaptador.salida.persistencia..")
        .adapter("laboratorio", "..adaptador.salida.laboratorio..");
```

`ContarVisitasCasoUso.java`:

```java
package dev.javacadabra.clinica.aplicacion.puerto.entrada;

public interface ContarVisitasCasoUso {

    int contar();
}
```

En `VisitaRepositorio`, el método nuevo. En `VisitaRepositorioEnMemoria` ya existe: solo le falta `@Override`.

```java
int total();
```

En `VisitaServicio`, añade `ContarVisitasCasoUso` a la lista de `implements` y el método:

```java
@Override
public int contar() {
    return visitas.total();
}
```

Y en `InformeController`:

```java
private final ContarVisitasCasoUso contarVisitas;

public InformeController(ContarVisitasCasoUso contarVisitas) {
    this.contarVisitas = contarVisitas;
}

@GetMapping("/informes/visitas")
public int totalDeVisitas() {
    return contarVisitas.contar();
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué ve <code>onionArchitecture()</code> que no veía la regla de capas?</summary>

Que un adaptador usa otro, porque los trata por separado. También que el modelo usa los repositorios.

</details>

<details class="aviso pregunta">
<summary>¿Dónde dices que el dominio no puede usar la aplicación?</summary>

En ningún sitio: la regla ya lo trae. Solo dices qué paquetes son cada parte.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no conviene un único <code>adapter(…)</code> con toda la infraestructura?</summary>

Porque dentro de un mismo adaptador se permite todo, y no vería que un controlador usa la persistencia.

</details>

<details class="aviso pregunta">
<summary>El mensaje dice <code>Layer &#x27;domain service&#x27; is empty</code> y tu proyecto no tiene nada así. ¿Qué haces?</summary>

Añadir `withOptionalLayers(true)`, que permite partes sin clases.

</details>

## Para la chuleta

<img src="/img/cursos/archunit/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `onionArchitecture()` | Regla hexagonal |
| `.domainModels(…)` | Modelo, en el centro |
| `.domainServices(…)` | Usan el modelo |
| `.applicationServices(…)` | Casos de uso |
| `.adapter("rest", …)` | Uno por tecnología |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [La Library API](https://www.archunit.org/userguide/html/000_Index.html#_the_library_api) (arquitectura de cebolla)
- Comprobado con ArchUnit 1.5.1 en la clínica, porque la guía no lo dice: `withOptionalLayers`, lo que pasa con un adaptador olvidado o con uno solo para todo, el número de infracciones y los mensajes.

</details>
