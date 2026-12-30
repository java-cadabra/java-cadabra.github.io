---
title: "El resto"
description: "@Delegate, @Tolerate, val, var, @ExtensionMethod, onX y @Helper: qué hacen, para reconocerlas en código ajeno, y por qué casi siempre hay algo mejor."
sidebar: {"order": 13, "label": "13 · El resto", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Repartir el trabajo a otro objeto con `@Delegate`, y su trampa.
- Añadir un setter con otro tipo gracias a `@Tolerate`.
- Por qué ya no necesitas `val` ni `var` de Lombok.
- Reconocer `@ExtensionMethod`, `onX` y `@Helper` en código ajeno.

</div>

Son las menos usadas. Las dos primeras tienen su momento; las demás interesan sobre todo para **entenderlas cuando las encuentres**.

## `@Delegate`: que lo haga otro

Imagina que quieres escribir un log cada vez que se guarda una mascota, sin tocar el repositorio. Se hace con una clase que envuelve a la original: añade lo suyo en un método y, en los demás, solo llama a la de dentro. Con diez métodos, son nueve iguales de una línea.

<div class="aviso info">
<p class="aviso-titulo">Es el patrón Decorator</p>

Una clase implementa la misma interfaz que otra, la lleva dentro y le añade algo. Quien la usa no nota la diferencia.

</div>

`@Delegate` escribe esos métodos:

```java
@Slf4j
@RequiredArgsConstructor
public class MascotaRepositorioConRegistro implements MascotaRepositorio {

    @Delegate(excludes = Guardar.class)
    private final MascotaRepositorio repositorio;

    @Override
    public void guardar(Mascota mascota) {
        repositorio.guardar(mascota);
        log.info("Mascota {} guardada", mascota.getId().valor());
    }

    private interface Guardar {
        void guardar(Mascota mascota);
    }
}
```

- Genera todos los métodos públicos del **tipo del campo**, menos los de `Object`, como `toString()`.
- Con `types` eliges qué interfaces se delegan.
- Con `excludes` dices cuáles no. Como una anotación no puede nombrar métodos, se le da una interfaz privada con sus firmas.

Si tu método tiene exactamente la misma firma, Lombok lo respeta también sin `excludes`. Escribirlo deja claro que es a propósito.

<div class="aviso ojo">
<p class="aviso-titulo">Las llamadas de dentro no pasan por ti</p>

Si envuelves una `List` y cambias `add`, `addAll` no usa el tuyo: va directa a la lista de dentro. Medido con una lista que escribe cada elemento que recibe:

```java
lista.add("a");                   // escribe +a
lista.addAll(List.of("b", "c"));  // no escribe nada, y los añade
```

Es un problema de cualquier clase que envuelve a otra, pero `@Delegate` lo esconde, porque no ves el `addAll`.

</div>

La guía ve su futuro **negativo**: no espera que deje pronto de ser experimental, y avisa de que **podría dejar de tener soporte** si una versión futura del compilador lo complica. Con dos o tres métodos, escríbelos; IntelliJ los genera con `Generate > Delegate Methods`.

## `@Tolerate`: «haz como si no estuviera»

Lombok no genera un método si ya hay **otro con el mismo nombre y el mismo número de parámetros**, aunque sean de otro tipo. Si a esta clase le añades `setFecha(String)`, te quedas sin `setFecha(LocalDate)`, y con `@Setter` en la clase no hay ni aviso:

```java
@Getter
@Setter
public class RecordatorioDTO {

    private LocalDate fecha;

    public void setFecha(String fecha) {
        this.fecha = LocalDate.parse(fecha);
    }
}
```

Con `@Tolerate` en tu método, Lombok no lo tiene en cuenta y genera el suyo:

```java
@Tolerate
public void setFecha(String fecha) {
```

Vale también para constructores. Se importa de `lombok.experimental`.

## `val` y `var`

Declaran una variable local sin escribir su tipo. `val`, además, la hace `final`:

```java
val visita = visitas.buscarPorId(id);   // de Lombok
var visita = visitas.buscarPorId(id);   // de Java, desde la versión 10
```

**Usa el `var` de Java**, y `final var` si la quieres `final`. No necesitas importar nada. El `var` de Lombok se hizo para cuando Java no lo tenía. En código antiguo, un `import lombok.var` se puede borrar sin más.

<div class="aviso info">
<p class="aviso-titulo"><code>var</code> no es una variable sin tipo</p>

El tipo se decide al compilar y ya no cambia: `var n = "uno"; n = 1;` da `incompatible types: int cannot be converted to String`.

</div>

## `@ExtensionMethod`

Permite llamar a un método `static` como si fuera del propio objeto:

```java
@ExtensionMethod(Telefonos.class)
public class Agenda {

    String limpio(String telefono) {
        return telefono.normalizar();   // en realidad, Telefonos.normalizar(telefono)
    }
}
```

Quien lo lea buscará `normalizar` en `String` y no lo encontrará. Además, funciona incluso si `telefono` es `null`, cosa que una llamada normal no hace. **No lo uses en código compartido.**

## `onX`: anotaciones en lo generado

Pone una anotación en un constructor, un método o un parámetro que escribe Lombok:

```java
@RequiredArgsConstructor(onConstructor_ = @Autowired)
@Getter(onMethod_ = @JsonIgnore)
@Setter(onParam_ = @Size(max = 80))
```

El guion bajo del final es obligatorio desde Java 8. La guía advierte de que podría dejar de funcionar con cualquier versión de Java; con la 25 funciona.

El primer uso, que es el que más verás, **ya no hace falta**: Spring usa el constructor sin `@Autowired` si es el único. Para copiar anotaciones del campo, mejor `lombok.copyableAnnotations` (capítulo 10).

## `@Helper`

Permite usar los métodos de una clase declarada dentro de un método sin crear el objeto. Es una rareza: un método privado hace lo mismo y lo entiende todo el mundo.

## Elegir con cabeza

| Encuentras | En código nuevo |
|---|---|
| `val`, `var` de Lombok | `final var`, `var` |
| `onConstructor_ = @Autowired` | nada |
| `@Helper` | un método privado |
| `@ExtensionMethod` | llamar al método `static` |
| `@Delegate` | métodos a mano, si son pocos |
| `@Tolerate` | ✅ |

<div class="aviso consejo">
<p class="aviso-titulo">La regla para todo Lombok</p>

Una anotación compensa cuando quien la lee sabe qué genera sin ir a mirarlo. `@Getter`, `@RequiredArgsConstructor` y `@Slf4j` lo cumplen. Si hay que explicarla, escribe el código.

</div>

## Práctica

Vas a envolver el repositorio de mascotas para apuntar cada guardado y a crear un DTO que admite la fecha de dos formas.

- [ ] En `infraestructura.adaptador.salida.persistencia`, crea `MascotaRepositorioConRegistro`, que implementa `MascotaRepositorio` y recibe otro en el constructor. Buscar lo hace el de dentro, sin que escribas ese método.
- [ ] Escribe `guardar`: guarda con el de dentro y después escribe un `info`, `Mascota {} guardada`, con el identificador. No le pongas `@Component`: habría dos repositorios y Spring no sabría cuál usar.
- [ ] En `aplicacion.dto`, crea `RecordatorioDTO` con `LocalDate fecha`, `@Getter` y `@Setter` en la clase, y un `setFecha(String)` tuyo que lea el texto. Tienen que existir los dos.
- [ ] Ejecuta `./mvnw clean test`: 6 en verde.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`MascotaRepositorioConRegistro.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.salida.persistencia;

import dev.javacadabra.clinica.dominio.modelo.Mascota;
import dev.javacadabra.clinica.dominio.repositorio.MascotaRepositorio;
import lombok.RequiredArgsConstructor;
import lombok.experimental.Delegate;
import lombok.extern.slf4j.Slf4j;

/** Añade un log al guardar y deja lo demás en manos del repositorio que lleva dentro. */
@Slf4j
@RequiredArgsConstructor
public class MascotaRepositorioConRegistro implements MascotaRepositorio {

    @Delegate(excludes = Guardar.class)
    private final MascotaRepositorio repositorio;

    @Override
    public void guardar(Mascota mascota) {
        repositorio.guardar(mascota);
        log.info("Mascota {} guardada", mascota.getId().valor());
    }

    private interface Guardar {
        void guardar(Mascota mascota);
    }
}
```

`RecordatorioDTO.java`:

```java
package dev.javacadabra.clinica.aplicacion.dto;

import java.time.LocalDate;

import lombok.Getter;
import lombok.Setter;
import lombok.experimental.Tolerate;

/** Un aviso para una fecha, que se puede dar como fecha o como texto. */
@Getter
@Setter
public class RecordatorioDTO {

    private LocalDate fecha;

    @Tolerate
    public void setFecha(String fecha) {
        this.fecha = LocalDate.parse(fecha);
    }
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué métodos genera <code>@Delegate</code>?</summary>

Los públicos del tipo del campo, menos los de `Object` y los que excluyas.

</details>

<details class="aviso pregunta">
<summary>Envuelves una <code>List</code> con <code>@Delegate</code> y cuentas los elementos en tu <code>add</code>. ¿Por qué falla la cuenta?</summary>

Porque `addAll` va a la lista de dentro y no pasa por tu `add`.

</details>

<details class="aviso pregunta">
<summary>Añades <code>setFecha(String)</code> a una clase con <code>@Setter</code> y desaparece el de <code>LocalDate</code>. ¿Cómo lo recuperas?</summary>

Con `@Tolerate` en el tuyo.

</details>

<details class="aviso pregunta">
<summary>Un proyecto con Java 25 usa <code>val</code>. ¿Por qué lo cambiarías?</summary>

Por `final var`, que es de Java, hace lo mismo y no necesita Lombok.

</details>

<details class="aviso pregunta">
<summary>¿Hace falta <code>onConstructor_ = @Autowired</code> en un servicio de Spring?</summary>

No, si solo tiene un constructor.

</details>

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [@Delegate](https://projectlombok.org/features/experimental/Delegate)
- [@Tolerate](https://projectlombok.org/features/experimental/Tolerate)
- [val](https://projectlombok.org/features/val)
- [var](https://projectlombok.org/features/var)
- [@ExtensionMethod](https://projectlombok.org/features/experimental/ExtensionMethod)
- [onX](https://projectlombok.org/features/experimental/onX)
- [@Helper](https://projectlombok.org/features/experimental/Helper)
- Comprobado con Lombok 1.18.48 y Java 25, porque la documentación no lo dice: los mensajes, que `@Delegate` respeta un método tuyo con la misma firma y que `addAll` no pasa por tu `add`. El consejo de no usarlas es de este curso, salvo donde se cita la guía.

</details>
