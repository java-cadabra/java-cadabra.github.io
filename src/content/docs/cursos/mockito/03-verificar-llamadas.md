---
title: "Verificar llamadas"
description: "Comprobar cuántas veces se ha llamado a un mock, que no se ha llamado y en qué orden, y cuándo un verify de más solo hace frágil el test."
sidebar: {"order": 3, "label": "03 · Verificar llamadas", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Comprobar cuántas veces se ha hecho una llamada, con `times`.
- Comprobar que **no** se ha hecho, con `never` y `verifyNoInteractions`.
- Comprobar el orden de dos llamadas con `InOrder`.
- Qué llamadas merece la pena verificar y cuáles no.

</div>

Hasta ahora has usado `verify` de una sola forma: esta llamada se ha hecho. A veces eso no basta. Que se haya avisado al propietario está bien; que se le haya avisado tres veces, no.

## El ejemplo: anular una visita

La clínica puede anular una visita, por ejemplo si la veterinaria se pone enferma. Hay que guardar el cambio y avisar al propietario. Si el aviso no llega, se intenta otra vez, hasta tres en total:

```java
visita.cancelar(LocalDateTime.now(reloj));
visitas.guardar(visita);
return avisar(mascota, visita);
```

Los avisos salen de la aplicación, así que van detrás de una interfaz, como el laboratorio:

```java
public interface AvisosPuerto {

    /** Devuelve si el aviso ha llegado. */
    boolean avisarAnulacion(Propietario propietario, Visita visita);
}
```

Copiarás las dos clases en la práctica. Los ejemplos que siguen salen de ahí: `ana` es la propietaria, `visita`, su visita, y `avisos`, el mock.

## Cuántas veces: `times`

```java
verify(avisos, times(3)).avisarAnulacion(ana, visita);
```

`times` se importa como `verify`, con `import static org.mockito.Mockito.times;`. Lo mismo vale para `never`, `inOrder` y las demás órdenes de este capítulo.

El número va como **segundo argumento de `verify`**, y son tres llamadas justas: ni dos ni cuatro. Sin número, `verify` pide una, porque `times(1)` es el valor predeterminado. Por eso no hace falta escribirlo.

Si el servicio avisa tres veces y el test esperaba una, falla así:

```text
TooManyActualInvocations:

avisos.avisarAnulacion(
    Propietario[nombre=Ana, …],
    Visita(id=VisitaId[valor=cf36d958-…], …, estado=CANCELADA)
);
Wanted 1 time:
-> at …AnulacionServicioTest.avisa_una_sola_vez_si_el_aviso_llega(…)
But was 3 times:
-> at …AnulacionServicio.avisar(AnulacionServicio.java:45)
-> at …AnulacionServicio.avisar(AnulacionServicio.java:45)
-> at …AnulacionServicio.avisar(AnulacionServicio.java:45)
```

`Wanted` es lo que pedías; `But was`, lo que ha pasado, con la línea de cada llamada. Si faltan llamadas, la excepción se llama `TooFewActualInvocations` y se lee igual.

También puedes pedir un mínimo o un máximo:

| Escribes | Pasa con |
|---|---|
| `times(3)` | 3 |
| `atLeastOnce()` | 1 o más |
| `atLeast(2)` | 2 o más |
| `atMostOnce()` | 0 o 1 |
| `atMost(5)` | de 0 a 5 |

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>atLeastOnce()</code> no ves las llamadas de más</p>

Si el servicio avisa tres veces a la misma persona, `verify(avisos, atLeastOnce())` sigue en verde. Úsalo solo cuando repetir la llamada no importe. Si sabes el número, pide el número.

</div>

## Que no se llame: `never`

En el capítulo 02 comprobaste que `programar` rechaza una hora ocupada. Pero lanzar la excepción no demuestra que la visita no se haya guardado: el código podría guardarla y quejarse después. Se comprueba así:

```java
verify(visitas, never()).guardar(any());
```

`never()` es lo mismo que `times(0)`, y se entiende mejor. `any()` significa «con cualquier argumento», y se importa de `org.mockito.ArgumentMatchers`. El capítulo 04 explica esta familia; aquí solo hace falta esta forma.

Si se guarda, el mensaje dice dónde y con qué:

```text
NeverWantedButInvoked:

visitas.guardar(<any>);
Never wanted here:
-> at …VisitaServicioTest.rechaza_una_hora_ocupada(…)
But invoked here:
-> at …VisitaServicio.programar(VisitaServicio.java:50) with arguments: [Visita(id=VisitaId[valor=7d3878fd-…], …)]
```

<div class="aviso ojo">
<p class="aviso-titulo"><code>never()</code> con un argumento concreto puede estar siempre en verde</p>

`verify(visitas, never()).guardar(otraVisita)` solo dice que no se ha guardado **esa**. `programar` crea su propia visita, con un identificador nuevo, así que nunca será la de tu test. El código puede guardar la suya y el test no se entera.

</div>

### Que no se use un mock para nada

```java
verifyNoInteractions(avisos);
```

`never` mira **una llamada**; `verifyNoInteractions`, **el mock entero**. Si la visita ya estaba cancelada, no hay nada que contarle al propietario, ni con este método ni con otro que se añada al puerto.

## El orden: `InOrder`

Primero se guarda y después se avisa. Al revés, si guardar fallara, Ana recibiría el aviso de una anulación que no se ha hecho.

Dos `verify` seguidos **no comprueban el orden**: solo dicen que las dos llamadas se han hecho. Para eso está `InOrder`, que es una clase (`import org.mockito.InOrder;`):

```java
InOrder orden = inOrder(visitas, avisos);
orden.verify(visitas).guardar(visita);
orden.verify(avisos).avisarAnulacion(ana, visita);
```

Se le pasan los mocks que intervienen y se verifica **a través de él**, en el orden que esperas. No tienes que contarlo todo, solo las llamadas cuyo orden importa.

Si se avisa antes de guardar:

```text
VerificationInOrderFailure:

Verification in order failure
Wanted but not invoked:
avisos.avisarAnulacion(
    Propietario[nombre=Ana, …],
    Visita(id=VisitaId[valor=3d80acc3-…], …)
);
…
Wanted anywhere AFTER following interaction:
visitas.guardar(
    Visita(id=VisitaId[valor=3d80acc3-…], …)
);
```

«Wanted but not invoked» despista, porque el aviso sí se ha hecho. La clave está más abajo, en `AFTER`: no se ha hecho **después** de guardar.

<div class="aviso ojo">
<p class="aviso-titulo"><code>InOrder</code> también cuenta las llamadas</p>

`orden.verify(avisos)` pide una sola, igual que `verify`. Si no preparas la respuesta `true`, el mock responde `false`, el servicio reintenta y el test falla con `Wanted 1 time` y `But was 3 times`, aunque el orden sea correcto.

</div>

<div class="aviso consejo">
<p class="aviso-titulo">El orden casi nunca hace falta</p>

Muchas veces ya lo comprueba otra cosa. Que `programar` mire si la hora está libre **antes** de guardar lo demuestra el `never()` de arriba. Deja `InOrder` para cuando el orden sea una regla, como aquí.

</div>

## Que no haya nada más: `verifyNoMoreInteractions`

```java
verify(avisos).avisarAnulacion(ana, visita);
verifyNoMoreInteractions(visitas);
```

Falla si al mock le queda alguna llamada sin verificar. Parece prudente, pero aquí hace fallar el test con el código bueno:

```text
NoInteractionsWanted:

No interactions wanted here:
-> at …AnulacionServicioTest.avisa_una_sola_vez_si_el_aviso_llega(…)
But found this interaction on mock 'visitas':
-> at …AnulacionServicio.anular(AnulacionServicio.java:39)
***
For your reference, here is the list of all invocations ([?] - means unverified).
1. -> at …AnulacionServicio.anular(AnulacionServicio.java:34)
2. [?]-> at …AnulacionServicio.anular(AnulacionServicio.java:39)
```

La línea 39 es `visitas.guardar(visita)`, que tenía que estar. El test hablaba de los avisos y ahora también depende de cómo se guarda. La línea 34 es `buscarPorId`: no lleva `[?]` porque el modo estricto da por verificadas las respuestas preparadas que se usan.

La documentación lo advierte: no se recomienda en todos los tests, porque los hace demasiado específicos y más difíciles de mantener. Para decir que algo no debe pasar, `never()` es más claro.

## ¿Hace falta un mock?

Con un mock puedes verificar cualquier llamada. Eso no quiere decir que convenga. Separa las llamadas en dos grupos:

| Llamada | Qué hace | ¿`verify`? |
|---|---|---|
| `visitas.guardar` | cambia algo | ✅ |
| `avisos.avisarAnulacion` | cambia algo | ✅ |
| `visitas.buscarPorId` | pregunta | — |
| `visitas.estaOcupado` | pregunta | — |

**Las que cambian algo** son parte de lo que promete el servicio. Si no se guarda o se avisa tres veces, alguien lo nota.

**Las que preguntan** son un medio para llegar al resultado. Prepara su respuesta y comprueba qué hace el servicio con ella. Si verificas `buscarPorId`, el test se rompe el día que alguien busque la visita de otra forma, aunque la anulación siga funcionando.

<div class="aviso consejo">
<p class="aviso-titulo">La regla de este curso</p>

Verifica lo que notaría alguien de fuera: que se guarda, que se avisa, que no se avisa dos veces. Si un cambio que no altera el resultado te rompe el test, sobra algún `verify`.

</div>

`AvisosPuerto` es un buen mock: el de verdad mandaría mensajes a personas, y no podrías provocar tres fallos seguidos. `Propietario`, `Mascota` y `Visita` siguen siendo de verdad.

## Práctica

Vas a completar un test del 02 y a escribir cuatro para la anulación.

- [ ] Abre tu copia de la clínica, en la rama `tutorial/mockito`, con la práctica del 02 hecha. `./mvnw test` da 11 en verde.

**Lo que no debe pasar.**

- [ ] En `VisitaServicioTest`, al final de `rechaza_una_hora_ocupada`, comprueba que no se ha guardado ninguna visita.

**Copia el código nuevo.** Son dos archivos:

- [ ] `src/main/java/dev/javacadabra/clinica/aplicacion/puerto/salida/AvisosPuerto.java`:

```java
package dev.javacadabra.clinica.aplicacion.puerto.salida;

import dev.javacadabra.clinica.dominio.modelo.Propietario;
import dev.javacadabra.clinica.dominio.modelo.Visita;

/** Los avisos que la clínica manda a los propietarios. */
public interface AvisosPuerto {

    /** Devuelve si el aviso ha llegado. */
    boolean avisarAnulacion(Propietario propietario, Visita visita);
}
```

- [ ] `src/main/java/dev/javacadabra/clinica/aplicacion/servicio/AnulacionServicio.java`:

```java
package dev.javacadabra.clinica.aplicacion.servicio;

import java.time.Clock;
import java.time.LocalDateTime;
import java.util.UUID;

import dev.javacadabra.clinica.aplicacion.puerto.salida.AvisosPuerto;
import dev.javacadabra.clinica.dominio.excepcion.NoEncontradoExcepcion;
import dev.javacadabra.clinica.dominio.modelo.Mascota;
import dev.javacadabra.clinica.dominio.modelo.Visita;
import dev.javacadabra.clinica.dominio.modelo.VisitaId;
import dev.javacadabra.clinica.dominio.repositorio.MascotaRepositorio;
import dev.javacadabra.clinica.dominio.repositorio.VisitaRepositorio;

/** La clínica anula una visita y avisa al propietario de la mascota. */
public class AnulacionServicio {

    private static final int INTENTOS = 3;

    private final VisitaRepositorio visitas;
    private final MascotaRepositorio mascotas;
    private final AvisosPuerto avisos;
    private final Clock reloj;

    public AnulacionServicio(VisitaRepositorio visitas, MascotaRepositorio mascotas, AvisosPuerto avisos, Clock reloj) {
        this.visitas = visitas;
        this.mascotas = mascotas;
        this.avisos = avisos;
        this.reloj = reloj;
    }

    /** Devuelve si el propietario ha recibido el aviso. */
    public boolean anular(UUID visitaId) {
        Visita visita = visitas.buscarPorId(new VisitaId(visitaId))
                .orElseThrow(() -> new NoEncontradoExcepcion("No existe la visita " + visitaId));
        Mascota mascota = mascotas.buscarPorId(visita.getMascotaId())
                .orElseThrow(() -> new NoEncontradoExcepcion("No existe la mascota de la visita " + visitaId));
        visita.cancelar(LocalDateTime.now(reloj));
        visitas.guardar(visita);
        return avisar(mascota, visita);
    }

    private boolean avisar(Mascota mascota, Visita visita) {
        for (int intento = 1; intento <= INTENTOS; intento++) {
            if (avisos.avisarAnulacion(mascota.getPropietario(), visita)) {
                return true;
            }
        }
        return false;
    }
}
```

<div class="aviso info">
<p class="aviso-titulo">Por qué <code>AnulacionServicio</code> no lleva <code>@Service</code></p>

Nadie ha escrito todavía la clase que manda los avisos, y Spring no podría crear el servicio. Para probarlo no hace falta: basta con el mock de `AvisosPuerto`.

</div>

**Escribe sus tests.**

- [ ] Crea `AnulacionServicioTest` junto a `VisitaServicioTest`, con la extensión y tres mocks: `VisitaRepositorio`, `MascotaRepositorio` y `AvisosPuerto`.
- [ ] Crea de verdad, en campos, un `Propietario`, su `Mascota` y una `Visita` de esa mascota para el día siguiente. El identificador de la mascota es `luna.getId()`.
- [ ] En un método `@BeforeEach`, crea el servicio con un reloj parado y prepara las dos búsquedas: la visita y la mascota. Pueden ir ahí porque las usan los cuatro tests.
- [ ] Test `avisa_una_sola_vez_si_el_aviso_llega`: el aviso llega a la primera. Comprueba que `anular` devuelve `true` y que se ha avisado una vez a esa persona, sobre esa visita.
- [ ] Test `lo_intenta_tres_veces_si_el_aviso_no_llega`: comprueba que `anular` devuelve `false` y que se ha intentado tres veces justas. ¿Hace falta preparar la respuesta del aviso?
- [ ] Test `guarda_la_visita_antes_de_avisar`: el aviso llega. Comprueba el orden de las dos llamadas.
- [ ] Test `no_avisa_si_la_visita_ya_estaba_cancelada`: cancela la visita antes de llamar al servicio. Comprueba que se lanza `VisitaNoPermitidaExcepcion` y que `avisos` no se ha usado.
- [ ] No verifiques las consultas (`buscarPorId`, `estaOcupado`).
- [ ] Ejecuta `./mvnw test`: 15 en verde.
- [ ] Guarda lo que llevas con un commit, incluidos los archivos nuevos (`git add src` y después `git commit`). Así podrás deshacer lo que viene ahora.

**Míralo fallar.**

- [ ] En `anular`, avisa antes de guardar. Cambia las dos últimas líneas por estas:

  ```java
  boolean avisado = avisar(mascota, visita);
  visitas.guardar(visita);
  return avisado;
  ```

- [ ] Lanza los tests. Solo falla uno de los cuatro. ¿Cuál?

  ```bash
  ./mvnw test -Dtest=AnulacionServicioTest
  ```

- [ ] Deshaz el cambio:

  ```bash
  git restore src/main/java/dev/javacadabra/clinica/aplicacion/servicio/AnulacionServicio.java
  ```

- [ ] Añade `verifyNoMoreInteractions(visitas);` al final de `avisa_una_sola_vez_si_el_aviso_llega` y lanza la misma orden. El código es correcto y el test falla: busca en el mensaje la línea con `[?]` y mira qué llamada es. Después, borra lo que has añadido.
- [ ] Ejecuta `./mvnw test`: tienen que salir 15 tests en verde. Después, rompe a propósito el código y comprueba que falla el test que toca: en `AnulacionServicio`, cambia `INTENTOS` por 2 y luego por 4, o quita `visitas.guardar(visita);`; en `programar`, de `VisitaServicio`, guarda la visita antes de mirar si la hora está ocupada. Deshaz cada cambio antes del siguiente. Por último, compara con la solución.
- [ ] Si has cambiado algo desde el último commit, guárdalo con otro.

<details class="aviso ejemplo">
<summary>Solución</summary>

En `VisitaServicioTest`, dos `import` nuevos y la última línea del test:

```java
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
```

```java
@Test
void rechaza_una_hora_ocupada() {
    Mascota luna = luna();
    when(mascotas.buscarPorId(luna.getId())).thenReturn(Optional.of(luna));
    when(visitas.estaOcupado("Dra. Ruiz", MANANA)).thenReturn(true);
    NuevaVisitaDTO nueva = nuevaVisita(luna.getId());

    assertThrows(VisitaNoPermitidaExcepcion.class, () -> servicio.programar(nueva));
    verify(visitas, never()).guardar(any());
}
```

`src/test/java/dev/javacadabra/clinica/aplicacion/servicio/AnulacionServicioTest.java`:

```java
package dev.javacadabra.clinica.aplicacion.servicio;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.inOrder;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import java.time.Clock;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InOrder;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import dev.javacadabra.clinica.aplicacion.puerto.salida.AvisosPuerto;
import dev.javacadabra.clinica.dominio.excepcion.VisitaNoPermitidaExcepcion;
import dev.javacadabra.clinica.dominio.modelo.Especie;
import dev.javacadabra.clinica.dominio.modelo.Mascota;
import dev.javacadabra.clinica.dominio.modelo.Propietario;
import dev.javacadabra.clinica.dominio.modelo.Visita;
import dev.javacadabra.clinica.dominio.repositorio.MascotaRepositorio;
import dev.javacadabra.clinica.dominio.repositorio.VisitaRepositorio;

@ExtendWith(MockitoExtension.class)
class AnulacionServicioTest {

    private static final LocalDateTime AHORA = LocalDateTime.of(2027, 1, 15, 10, 0);

    @Mock
    private VisitaRepositorio visitas;
    @Mock
    private MascotaRepositorio mascotas;
    @Mock
    private AvisosPuerto avisos;

    private final Propietario ana = new Propietario("Ana", "600000000", "ana@example.com");
    private final Mascota luna = Mascota.builder().nombre("Luna").especie(Especie.GATO).propietario(ana).build();
    private final Visita visita = Visita.programar(luna.getId(), "Dra. Ruiz", AHORA.plusDays(1), "Vacuna", AHORA);

    private AnulacionServicio servicio;

    @BeforeEach
    void prepararVisita() {
        Clock reloj = Clock.fixed(AHORA.toInstant(ZoneOffset.UTC), ZoneOffset.UTC);
        servicio = new AnulacionServicio(visitas, mascotas, avisos, reloj);
        when(visitas.buscarPorId(visita.getId())).thenReturn(Optional.of(visita));
        when(mascotas.buscarPorId(luna.getId())).thenReturn(Optional.of(luna));
    }

    @Test
    void avisa_una_sola_vez_si_el_aviso_llega() {
        when(avisos.avisarAnulacion(ana, visita)).thenReturn(true);

        assertTrue(servicio.anular(visita.getId().valor()));

        verify(avisos).avisarAnulacion(ana, visita);
    }

    @Test
    void lo_intenta_tres_veces_si_el_aviso_no_llega() {
        assertFalse(servicio.anular(visita.getId().valor()));

        verify(avisos, times(3)).avisarAnulacion(ana, visita);
    }

    @Test
    void guarda_la_visita_antes_de_avisar() {
        when(avisos.avisarAnulacion(ana, visita)).thenReturn(true);

        servicio.anular(visita.getId().valor());

        InOrder orden = inOrder(visitas, avisos);
        orden.verify(visitas).guardar(visita);
        orden.verify(avisos).avisarAnulacion(ana, visita);
    }

    @Test
    void no_avisa_si_la_visita_ya_estaba_cancelada() {
        visita.cancelar(AHORA);

        assertThrows(VisitaNoPermitidaExcepcion.class, () -> servicio.anular(visita.getId().valor()));

        verifyNoInteractions(avisos);
    }
}
```

- Al avisar antes de guardar solo falla `guarda_la_visita_antes_de_avisar`. Los otros tres no miran el orden.
- `lo_intenta_tres_veces_si_el_aviso_no_llega` no prepara el aviso: un `boolean` sin preparar es `false`, que es justo «no ha llegado».
- `verify(avisos)` no es redundante en el primer test. El `true` dice que el aviso ha llegado, no cuántos se han mandado.
- JUnit crea un objeto nuevo de la clase para cada test. Por eso cancelar la visita en uno no afecta a los demás.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>verify(m).f()</code> y <code>verify(m, times(1)).f()</code>?</summary>

Ninguna. Una llamada justa es el valor predeterminado.

</details>

<details class="aviso pregunta">
<summary>El servicio avisa dos veces a la misma persona. ¿Lo detecta <code>atLeastOnce()</code>?</summary>

No: dos también es «una o más». Lo detecta `verify(avisos)`, que pide una.

</details>

<details class="aviso pregunta">
<summary>¿Por qué <code>verify(visitas, never()).guardar(visita())</code> no sirve para probar <code>programar</code>?</summary>

Porque `programar` crea su propia visita, distinta de la del test. Esa llamada concreta no se hace nunca, aunque el código guarde la suya. Hace falta `any()`.

</details>

<details class="aviso pregunta">
<summary>¿Cuándo usas <code>verifyNoInteractions</code> y cuándo <code>never</code>?</summary>

`verifyNoInteractions`, si el mock no debe usarse para nada. `never`, si solo está prohibida una llamada.

</details>

<details class="aviso pregunta">
<summary>Dos <code>verify</code> seguidos, primero <code>guardar</code> y luego <code>avisarAnulacion</code>. ¿Comprueban el orden?</summary>

No. Solo dicen que las dos llamadas se han hecho. El orden se comprueba con `InOrder`.

</details>

<details class="aviso pregunta">
<summary>¿Verificarías <code>buscarPorId</code>?</summary>

No. Es una consulta: se prepara su respuesta y se comprueba lo que hace el servicio con ella. Verificarla ata el test a cómo está escrito el código.

</details>

## Para la chuleta

<img src="/img/cursos/mockito/comunes/03-chuleta.svg" alt="Lo que añade el capítulo 03 a la chuleta" width="700" height="312" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `verify(m, times(3)).f(x)` | Tres veces justas |
| `verify(m, never()).f(x)` | Ninguna vez |
| `atLeast(2), atMost(5)` | Mínimo y máximo |
| `verifyNoInteractions(m)` | El mock no se usa |
| `inOrder(m1, m2)` | Prepara el orden |
| `orden.verify(m).f(x)` | Lo siguiente es esto |
| `verifyNoMoreInteractions` | Nada más: casi nunca |
| `Llamada que pregunta` | No la verifiques |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Verificación](https://javadoc.io/doc/org.mockito/mockito-core/5.25.0/org.mockito/org/mockito/Mockito.html#4): secciones 4, 6, 7 y 8 del Javadoc
- [Cómo escribir buenos tests](https://github.com/mockito/mockito/wiki/How-to-write-good-tests)
- Javadoc de 5.25.0, sin traducir: [`verifyNoInteractions`](https://javadoc.io/doc/org.mockito/mockito-core/5.25.0/org.mockito/org/mockito/Mockito.html#verifyNoInteractions(java.lang.Object...)).
- Comprobado con Mockito 5.25.0, JUnit 6.1.3, Spring Boot 4.2.0 y Java 25 en la clínica: los mensajes, que `InOrder` cuenta las llamadas, que `verifyNoMoreInteractions` da por verificadas las respuestas preparadas y el recuento de tests. Separar las llamadas que cambian algo de las que preguntan es una regla de este curso, no de Mockito.

</details>
