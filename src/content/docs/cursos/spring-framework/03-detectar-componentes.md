---
title: "Detectar componentes"
description: "Cómo hacer que Spring encuentre las clases de la aplicación con @ComponentScan y @Component, y cuándo hace falta @Autowired."
sidebar: {"order": 3, "label": "03 · Detectar componentes", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Hacer que Spring encuentre tus clases, sin escribir un método `@Bean` por cada una.
- Elegir entre `@Component`, `@Service` y `@Repository`.
- Cuándo hace falta `@Autowired` y cuándo sobra.
- Qué dejar en métodos `@Bean`.
- Reconocer los dos errores típicos: Spring no encuentra la clase, o la encuentra dos veces.

</div>

## Un método por clase es mucho escribir

Hasta ahora, cada objeto de la clínica tiene su método en `ClinicaConfig`. Muchos hacen siempre lo mismo: recibir unos parámetros y pasárselos a un constructor. Si el constructor cambia, hay que cambiar también el método.

Spring puede hacerlo solo. Tú marcas las clases, y él las busca, llama a su constructor y le pasa lo que pide. Son dos piezas:

| Pieza | Dónde va | Qué hace |
|---|---|---|
| `@Component` | En tu clase | La marca para que sea un bean |
| `@ComponentScan` | En la clase de configuración | Busca las clases marcadas |

Los ejemplos siguen con la farmacia de la clínica, que no está en tu proyecto.

## Marcar y buscar

La clase lleva la anotación encima, y lo demás no cambia:

```java
import org.springframework.stereotype.Component;

@Component
public class Farmacia {

    private final Existencias existencias;

    public Farmacia(Existencias existencias) {
        this.existencias = existencias;
    }
}
```

La clase de configuración dice que hay que buscar. Ya no necesita el método `farmacia`:

```java
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.Configuration;

@Configuration
@ComponentScan
public class ClinicaConfig {
}
```

A esta búsqueda se le llama **escaneo de componentes**. Al arrancar, Spring mira las clases, crea un bean por cada una marcada y resuelve sus dependencias como en los capítulos anteriores: por el tipo de los parámetros del constructor.

La anotación va en la **clase**, no en la interfaz. Si `Existencias` es una interfaz, se marca la clase que la implementa. Quien pida `Existencias` recibirá ese objeto.

### Dónde busca

Si no le dices nada, `@ComponentScan` busca en el paquete de la clase de configuración y en los que cuelgan de él. Con `ClinicaConfig` en `dev.javacadabra.clinica`:

| Paquete de la clase | ¿La encuentra? |
|---|:---:|
| `dev.javacadabra.clinica` | ✅ |
| `dev.javacadabra.clinica.farmacia` | ✅ |
| `dev.javacadabra.tienda` | — |

Para buscar en otro sitio, se escribe el paquete: `@ComponentScan("dev.javacadabra")`.

### Cómo se llama el bean

Con `@Bean`, el nombre era el del método. Aquí es **el de la clase, con la primera letra en minúscula**: `Farmacia` da el bean `farmacia`, y `ExistenciasEnMemoria`, el bean `existenciasEnMemoria`. Si empieza por dos mayúsculas, como `URLAviso`, se queda igual. Si quieres otro, va entre paréntesis: `@Component("botica")`.

## `@Component`, `@Service` y `@Repository`

Hay tres anotaciones más que hacen lo mismo que `@Component` y, además, dicen qué papel tiene la clase:

| Anotación | Para qué clases |
|---|---|
| `@Service` | Las que hacen el trabajo de la aplicación |
| `@Repository` | Las que guardan y buscan datos |
| `@Controller` | Las que reciben peticiones web (capítulo 15) |
| `@Component` | Las demás |

Para el contenedor son iguales. Elige la que describa mejor la clase: quien lea el código sabrá qué hace, y otras partes de Spring se apoyan en ellas. Por ejemplo, `@Repository` permite que Spring convierta los errores de cada base de datos en excepciones comunes.

Las cuatro están en el paquete `org.springframework.stereotype`.

<div class="aviso info">
<p class="aviso-titulo">Cómo sabe Spring que <code>@Service</code> es un componente</p>

Porque la anotación `@Service` lleva a su vez `@Component` encima. Una anotación puesta sobre otra se llama **metaanotación**, y Spring la tiene en cuenta como si estuviera en tu clase. Muchas anotaciones de Spring son combinaciones de otras más sencillas.

</div>

## Cuándo hace falta `@Autowired`

Con **un solo constructor, no hace falta nada**. Spring no tiene dónde elegir, así que usa ese. Es lo que pasa en `Farmacia`.

`@Autowired` sirve para lo demás: le dice a Spring «esto rellénalo tú». Está en el paquete `org.springframework.beans.factory.annotation`.

| Sitio | ¿Hace falta? |
|---|---|
| El único constructor | No |
| Uno de varios constructores | Sí, en el que tiene que usar |
| Un setter | Sí |
| Un campo | Sí, pero mejor evitarlo |

<div class="aviso ojo">
<p class="aviso-titulo">Con dos constructores y ninguno marcado, el contenedor no arranca</p>

Spring no elige por ti:

```text
Failed to instantiate [dev.javacadabra.clinica.Farmacia]: No default constructor found
```

Deja uno solo, o pon `@Autowired` en el que tenga que usar.

Hay un caso peor: si ninguno está marcado y uno de ellos no tiene parámetros, no sale ningún error. Spring usa ese, y las dependencias no llegan.

</div>

### En un setter

En el capítulo 02, el setter lo llamabas tú desde el método `@Bean`. Si ese método desaparece, alguien tiene que llamarlo:

```java
@Autowired(required = false)
public void setEtiquetas(Etiquetas etiquetas) {
    this.etiquetas = etiquetas;
}
```

`@Autowired` a secas significa **obligatorio**: si no hay ningún bean `Etiquetas`, el contenedor no arranca. Con `required = false`, Spring no llama al setter y la farmacia se queda con su valor por defecto. Es lo que quieres en una dependencia opcional.

### En un campo

También funciona, y lo verás en mucho código:

```java
@Autowired
private Existencias existencias;
```

Es más corto, pero pierdes lo que daba el constructor. El campo no puede ser `final`, y, como ya no hay constructor que lo pida, `new Farmacia()` compila y lo deja a `null`: solo lo rellena Spring. En código nuevo, usa el constructor.

## Qué se queda en `@Bean`

El escaneo no lo sustituye todo. Hay objetos que Spring no puede crear solo:

| Caso | Componente | Método Bean |
|---|:---:|:---:|
| Una clase tuya que recibe otros beans | ✅ | — |
| Una clase de una biblioteca | — | ✅ |
| Un objeto con valores concretos | — | ✅ |
| Una lambda | — | ✅ |

En la clase de una biblioteca no puedes escribir anotaciones. Un horario de 9 a 20 necesita dos números que no son beans. Y una lambda no tiene una clase tuya que marcar.

Las dos formas conviven: un componente puede pedir en su constructor un bean que sale de un método `@Bean`, y al revés.

## Los dos errores típicos

<div class="aviso ojo">
<p class="aviso-titulo">Spring no encuentra la clase</p>

Es el mensaje de los capítulos anteriores, ahora con otras causas:

```text
No qualifying bean of type 'dev.javacadabra.clinica.Existencias' available:
expected at least 1 bean which qualifies as autowire candidate.
```

Repasa, por este orden: que la clase lleve su anotación, que esté en la clase y no en la interfaz, que su paquete cuelgue del de la configuración y que la configuración lleve `@ComponentScan`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Spring la encuentra dos veces</p>

Pasa al poner `@Component` en una clase y dejar su método `@Bean`. Hay dos beans del mismo tipo, con nombres distintos, y nada le dice a Spring cuál usar:

```text
No qualifying bean of type 'dev.javacadabra.clinica.Existencias' available:
expected single matching bean but found 2: existenciasEnMemoria,existencias
```

Borra el método. Cuando de verdad quieras dos, el capítulo 04 enseña a elegir.

A veces el error no sale, porque Spring elige el bean que se llama igual que el campo o el parámetro. El otro sigue sobrando.

Si los dos nombres coinciden, como en `Farmacia` y el método `farmacia`, no hay error: gana el método `@Bean` y el componente se ignora.

</div>

<div class="aviso info">
<p class="aviso-titulo">Y en Spring Boot</p>

La anotación `@SpringBootApplication`, que llevan todas las aplicaciones de Boot, incluye `@ComponentScan`. Por eso la clase principal se pone en el paquete de más arriba: así todo lo demás cuelga de ella y se encuentra.

</div>

## Práctica

Vas a quitar de `ClinicaConfig` los métodos que Spring puede hacer solo. La clínica tiene que seguir haciendo lo mismo.

- [ ] Abre el proyecto, con la práctica del capítulo 02 terminada. Si no la hiciste, copia su solución.
- [ ] Pon `@ComponentScan` en `ClinicaConfig` y `@Repository` en `MascotasEnMemoria`, **sin borrar nada**. Ejecuta la clínica y busca en el error los nombres de los dos beans:

  ```bash
  mvn -q compile exec:java
  ```

- [ ] Borra el método `mascotas` de `ClinicaConfig`. Ejecútala: vuelve a funcionar.
- [ ] Haz lo mismo con las otras tres: `@Component` en `AvisosPorConsola` y `@Service` en `Recepcion` y en `Recordatorios`. En `ClinicaConfig` solo quedan los métodos `horario` y `plantilla`.
- [ ] Ejecútala. El aviso ha vuelto al texto por defecto, porque ya nadie llama a `setPlantilla`:

  ```text
  Aviso al 600 111 222: a Luna le toca la vacuna (de 9 a 20 h)
  ```

- [ ] Haz que lo llame Spring, sin que sea obligatorio que haya una `Plantilla`. Ejecútala otra vez:

  ```text
  Aviso al 600 111 222: te esperamos con Luna para su vacuna (de 9 a 20 h)
  ```

- [ ] Quita el `@Bean` del método `plantilla` y ejecútala: arranca, con el texto por defecto. Vuelve a ponerlo.
- [ ] Ejecuta los tests. `RecordatoriosTest` no ha cambiado y sigue pasando, porque las anotaciones no hacen nada cuando creas el objeto con `new`:

  ```bash
  mvn -q test
  ```

- [ ] Ejecuta `mvn test`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit.

<details class="aviso ejemplo">
<summary>Solución</summary>

Solo cambian estos cinco archivos.

`ClinicaConfig.java`:

```java
package dev.javacadabra.clinica;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.annotation.Configuration;

/** Dice a Spring dónde buscar los componentes de la clínica y crea los beans que no salen de una clase anotada. */
@Configuration
@ComponentScan
public class ClinicaConfig {

    @Bean
    public Horario horario() {
        return new Horario(9, 20);
    }

    @Bean
    public Plantilla plantilla() {
        return mascota -> "te esperamos con " + mascota.nombre() + " para su vacuna";
    }
}
```

`MascotasEnMemoria.java`:

```java
package dev.javacadabra.clinica;

import java.util.HashMap;
import java.util.Map;
import java.util.Optional;
import org.springframework.stereotype.Repository;

/** Guarda las mascotas en un mapa: se pierden al cerrar el programa. */
@Repository
public class MascotasEnMemoria implements Mascotas {

    private final Map<String, Mascota> porChip = new HashMap<>();

    @Override
    public void guardar(Mascota mascota) {
        porChip.put(mascota.chip(), mascota);
    }

    @Override
    public Optional<Mascota> buscar(String chip) {
        return Optional.ofNullable(porChip.get(chip));
    }
}
```

`AvisosPorConsola.java`:

```java
package dev.javacadabra.clinica;

import org.springframework.stereotype.Component;

/** Escribe el aviso en la consola, en lugar de enviarlo. */
@Component
public class AvisosPorConsola implements Avisos {

    @Override
    public void enviar(String telefono, String texto) {
        IO.println("Aviso al " + telefono + ": " + texto);
    }
}
```

`Recepcion.java`:

```java
package dev.javacadabra.clinica;

import org.springframework.stereotype.Service;

/** Da de alta a las mascotas que llegan a la clínica y recuerda su primera vacuna. */
@Service
public class Recepcion {

    private final Mascotas mascotas;
    private final Recordatorios recordatorios;

    public Recepcion(Mascotas mascotas, Recordatorios recordatorios) {
        this.mascotas = mascotas;
        this.recordatorios = recordatorios;
    }

    public void registrar(String chip, String nombre, String telefono) {
        mascotas.guardar(new Mascota(chip, nombre, telefono));
        recordatorios.recordarVacuna(chip);
    }
}
```

`Recordatorios.java`:

```java
package dev.javacadabra.clinica;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

/** Recuerda las vacunas a quien cuida de cada mascota. */
@Service
public class Recordatorios {

    private final Mascotas mascotas;
    private final Avisos avisos;
    private final Horario horario;
    private Plantilla plantilla = mascota -> "a " + mascota.nombre() + " le toca la vacuna";

    public Recordatorios(Mascotas mascotas, Avisos avisos, Horario horario) {
        this.mascotas = mascotas;
        this.avisos = avisos;
        this.horario = horario;
    }

    /** Cambia el texto del recordatorio. Si no se llama, se usa el de siempre. */
    @Autowired(required = false)
    public void setPlantilla(Plantilla plantilla) {
        this.plantilla = plantilla;
    }

    public void recordarVacuna(String chip) {
        Mascota mascota = mascotas.buscar(chip)
                .orElseThrow(() -> new IllegalArgumentException("No hay ninguna mascota con el chip " + chip));
        avisos.enviar(mascota.telefono(), plantilla.vacuna(mascota) + " (" + horario.texto() + ")");
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué pasa si pones <code>@Service</code> en una clase, pero ninguna configuración lleva <code>@ComponentScan</code>?</summary>

Nada: Spring no la busca y no hay bean. La anotación solo marca la clase.

</details>

<details class="aviso pregunta">
<summary><code>Recordatorios</code> tiene un constructor con tres parámetros y ningún <code>@Autowired</code> en él. ¿Por qué funciona?</summary>

Porque es el único constructor. Spring lo usa y busca un bean para cada parámetro.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>setPlantilla</code> sí necesita <code>@Autowired</code>?</summary>

Porque Spring no llama a los setters por su cuenta. Sin la anotación se queda el valor por defecto, y ningún error lo avisa.

</details>

<details class="aviso pregunta">
<summary>¿Cómo se llama el bean de <code>MascotasEnMemoria</code>?</summary>

`mascotasEnMemoria`: el nombre de la clase con la primera letra en minúscula. Antes se llamaba `mascotas`, como el método.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>Horario</code> se queda en un método <code>@Bean</code>?</summary>

Porque su constructor pide dos `int`, y no hay beans de ese tipo. Alguien tiene que escribir el 9 y el 20.

</details>

<details class="aviso pregunta">
<summary>El error dice <code>expected single matching bean but found 2</code>. ¿Qué miras?</summary>

Los dos nombres del final. Si uno es el de una clase y el otro el de un método, la clase está marcada y además tiene su método `@Bean`: sobra uno.

</details>

## Para la chuleta

<img src="/img/cursos/spring-framework/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@ComponentScan` | Busca las clases marcadas |
| `@Component` | La clase es un bean |
| `@Service` | Componente que trabaja |
| `@Repository` | Componente que guarda datos |
| `@Autowired` | Spring llama al setter |
| `(required = false)` | Si no hay bean, sigue |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Escaneo del classpath y componentes gestionados](https://docs.spring.io/spring-framework/reference/core/beans/classpath-scanning.html)
- [Uso de `@Autowired`](https://docs.spring.io/spring-framework/reference/core/beans/annotation-config/autowired.html)
- [Estructurar el código](https://docs.spring.io/spring-boot/reference/using/structuring-your-code.html), en Spring Boot: dónde va la clase principal.
- Comprobado con Spring Framework 7.1.1 y el JDK 25: los mensajes de error, las salidas, los nombres de los beans y cuál gana cuando coinciden.

</details>
