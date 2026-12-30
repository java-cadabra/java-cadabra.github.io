---
title: "JUnit con Spring Boot"
description: "Qué añade Spring a JUnit, cómo arrancar solo la parte que pruebas y cuándo no hace falta arrancar nada."
sidebar: {"order": 10, "label": "10 · JUnit con Spring Boot", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué hace `@SpringBootTest` por debajo.
- Probar un controlador sin arrancar toda la aplicación.
- Sustituir una parte por un objeto simulado.
- Por qué unos tests de Spring tardan y otros no.
- Decidir si un test necesita Spring.

</div>

Este capítulo está comprobado con **Spring Boot 4.2.0**, el de la clínica.

## Qué pone Spring

Spring Boot ya trae JUnit, así que no hay que añadirlo. La clínica usa `spring-boot-starter-webmvc-test`, que incluye JUnit, AssertJ, Mockito y las herramientas para probar la parte web.

La unión es una **extensión**, como las del capítulo 09: `SpringExtension`. Arranca Spring antes de los tests y rellena los campos con `@Autowired`. No tienes que registrarla: `@SpringBootTest` y las demás anotaciones de Spring Boot ya llevan dentro su `@ExtendWith`.

<div class="aviso info">
<p class="aviso-titulo">Qué es el contexto</p>

El conjunto de objetos que Spring crea y conecta al arrancar: controladores, servicios, repositorios… Cada uno es un *bean*. «Arrancar el contexto» es crearlos todos, y es lo que tarda.

</div>

## Toda la aplicación: `@SpringBootTest`

Arranca el contexto entero. Es lo que hace `ClinicaApplicationTests`, y por eso puede recorrer la API de principio a fin:

```java
@SpringBootTest(properties = "clinica.laboratorio.fallar-cada=2")
@AutoConfigureMockMvc
class ClinicaApplicationTests {

    @Autowired
    private MockMvcTester mvc;
```

Por defecto **no arranca un servidor**. `MockMvcTester` hace las peticiones a Spring directamente, sin pasar por la red. Si necesitas un servidor de verdad, `webEnvironment = WebEnvironment.RANDOM_PORT` lo arranca en un puerto libre.

## Solo una parte: `@WebMvcTest`

Para probar un controlador no hace falta lo demás. `@WebMvcTest` arranca solo la parte web: ese controlador, la conversión a JSON y los `@RestControllerAdvice`, como `ManejadorErrores`. Los servicios y repositorios se quedan fuera.

Si el controlador necesita uno, le das un objeto **simulado** (*mock*) con `@MockitoBean`: tiene los mismos métodos, pero hace lo que tú le digas.

```java
import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.BDDMockito.given;

import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.assertj.MockMvcTester;
// …

@WebMvcTest(MascotaController.class)
class MascotaControllerTest {

    @Autowired
    private MockMvcTester mvc;

    @MockitoBean
    private RegistrarMascotaCasoUso registrar;

    @Test
    void sin_nombre_es_una_peticion_incorrecta() {
        given(registrar.registrar(any())).willThrow(new IllegalArgumentException("Falta el nombre"));

        assertThat(mvc.post().uri("/mascotas").contentType(MediaType.APPLICATION_JSON).content("{}"))
                .hasStatus(HttpStatus.BAD_REQUEST);
    }
}
```

`given(…).willThrow(…)` y `given(…).willReturn(…)` son de `BDDMockito`, y dicen qué hace el simulado cuando lo llamen. `any()` vale por cualquier dato. El `assertThat` es de **AssertJ**, que entiende las respuestas de `MockMvcTester`: `hasStatus`, o `bodyJson().extractingPath("$.nombre")` para mirar un campo del JSON.

<div class="aviso ojo">
<p class="aviso-titulo">Si falta un simulado, no arranca nada</p>

El controlador pide algo que no existe, el contexto no se crea y fallan **todos** los tests de la clase. El primero dice qué falta, con `UnsatisfiedDependencyException` o `NoSuchBeanDefinitionException`. En los siguientes solo sale esto:

```text
ApplicationContext failure threshold (1) exceeded: skipping repeated attempt to load context
```

Busca siempre el primer fallo.

</div>

Hay otras anotaciones de este tipo, como `@DataJpaTest` para la base de datos o `@JsonTest` para el JSON.

## El contexto se reutiliza

Spring guarda el contexto y lo usa en todas las clases que pidan **la misma configuración**. Diez clases con el mismo `@SpringBootTest` lo arrancan una vez.

Si algo cambia, arranca otro: otras `properties`, otro perfil u otro `@MockitoBean`. Es la causa habitual de que los tests de Spring se vuelvan lentos: cada clase pide algo un poco distinto.

<div class="aviso consejo">
<p class="aviso-titulo">Junta la configuración</p>

Pon las anotaciones comunes en una sola anotación tuya, como hiciste con `@Lento`, o en una clase base. Así todas piden lo mismo.

</div>

## ¿Hace falta Spring?

| Quieres probar… | Usa |
|---|---|
| Una regla del dominio | JUnit solo, con `new` |
| Un servicio con sus dependencias | JUnit solo, con `new` |
| Rutas, JSON y códigos HTTP | `@WebMvcTest` |
| Que todas las piezas encajan | `@SpringBootTest` |

La tabla es un consejo de este tutorial. En el capítulo 09 probaste `VisitaServicio` con `new`: recibe todo por el constructor, así que no necesita Spring. Un buen reparto son muchos tests sin Spring y unos pocos que lo arranquen.

## Práctica

`ClinicaApplicationTests` recorre el camino bueno, pero un caso como «el laboratorio no responde» es más fácil de provocar con un objeto simulado.

- [ ] Crea `VisitaControllerTest` en `dev.javacadabra.clinica.infraestructura.adaptador.entrada.rest`, con `@WebMvcTest` para `VisitaController` y tu etiqueta `@Lento`.
- [ ] Simula los tres casos de uso que pide el controlador en su constructor.
- [ ] Test `devuelve_la_visita_programada`: el caso de uso devuelve un `VisitaDTO`, y la respuesta es un 201 (`HttpStatus.CREATED`) con `estado` `PROGRAMADA` en el JSON.
- [ ] Test `una_visita_no_permitida_es_un_conflicto`: el caso de uso lanza `VisitaNoPermitidaExcepcion`, y la respuesta es un 409 (`CONFLICT`) con ese mensaje en el campo `detail`.
- [ ] Test `sin_laboratorio_el_servicio_no_esta_disponible`: al pedir la analítica se lanza `LaboratorioNoDisponibleExcepcion`, y la respuesta es un 503 (`SERVICE_UNAVAILABLE`).

<div class="aviso consejo">
<p class="aviso-titulo">El JSON de una visita</p>

Lleva `mascotaId`, un UUID entre comillas, `veterinario`, `fechaHora` (`"2027-01-15T11:00:00"`) y `motivo`. Tienes un ejemplo de petición en `ClinicaApplicationTests`. Las rutas están en `VisitaController`.

</div>

- [ ] Lanza cada clase por separado y compara el tiempo de la línea `Started … in … seconds`, lo que ha tardado Spring en arrancar. ¿Cuál esperas que gane?

  ```bash
  ./mvnw test -Dtest=VisitaControllerTest
  ```

  ```bash
  ./mvnw test -Dtest=ClinicaApplicationTests
  ```

<details class="aviso info">
<summary>Qué ha salido al escribir este capítulo</summary>

Ganó la aplicación entera las cinco veces: entre 1,3 y 2,7 segundos, y `VisitaControllerTest`, entre 2,1 y 5,5. La clínica es muy pequeña y no tiene base de datos: arrancarla toda cuesta poco, y lo más probable es que pese más preparar los objetos simulados. En una aplicación grande suele ser al revés. Lo que ganas aquí con `@WebMvcTest` es poder provocar cada caso.

</details>

- [ ] Ejecuta `./mvnw test`: 591 tests, 2 omitidos.
- [ ] Ejecuta `./mvnw test`: tus tests tienen que estar en verde. Un test en verde no demuestra que compruebe algo: rompe a propósito lo que mira cada uno (un nombre que sale en mayúsculas, una fecha equivocada…), comprueba que falla y deshaz el cambio. Después, compara con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`VisitaControllerTest.java`:

```java
package dev.javacadabra.clinica.infraestructura.adaptador.entrada.rest;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.BDDMockito.given;

import java.time.LocalDateTime;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.assertj.MockMvcTester;
import org.springframework.test.web.servlet.assertj.MvcTestResult;

import dev.javacadabra.clinica.Lento;
import dev.javacadabra.clinica.aplicacion.dto.NuevaVisitaDTO;
import dev.javacadabra.clinica.aplicacion.dto.VisitaDTO;
import dev.javacadabra.clinica.aplicacion.puerto.entrada.CancelarVisitaCasoUso;
import dev.javacadabra.clinica.aplicacion.puerto.entrada.ProgramarVisitaCasoUso;
import dev.javacadabra.clinica.aplicacion.puerto.entrada.SolicitarAnaliticaCasoUso;
import dev.javacadabra.clinica.aplicacion.puerto.salida.LaboratorioNoDisponibleExcepcion;
import dev.javacadabra.clinica.dominio.excepcion.VisitaNoPermitidaExcepcion;

@Lento
@WebMvcTest(VisitaController.class)
class VisitaControllerTest {

    private static final UUID ID = UUID.randomUUID();
    private static final LocalDateTime HORA = LocalDateTime.of(2027, 1, 15, 11, 0);
    private static final NuevaVisitaDTO NUEVA = new NuevaVisitaDTO(ID, "Dra. Ruiz", HORA, "Vacuna");

    @Autowired
    private MockMvcTester mvc;

    @MockitoBean
    private ProgramarVisitaCasoUso programar;

    @MockitoBean
    private CancelarVisitaCasoUso cancelar;

    @MockitoBean
    private SolicitarAnaliticaCasoUso analitica;

    @Test
    void devuelve_la_visita_programada() {
        given(programar.programar(NUEVA)).willReturn(
                new VisitaDTO(ID, ID, "Dra. Ruiz", HORA, "Vacuna", "PROGRAMADA"));

        assertThat(programarVisita())
                .hasStatus(HttpStatus.CREATED)
                .bodyJson().extractingPath("$.estado").isEqualTo("PROGRAMADA");
    }

    @Test
    void una_visita_no_permitida_es_un_conflicto() {
        given(programar.programar(any())).willThrow(new VisitaNoPermitidaExcepcion("Hora ocupada"));

        assertThat(programarVisita())
                .hasStatus(HttpStatus.CONFLICT)
                .bodyJson().extractingPath("$.detail").isEqualTo("Hora ocupada");
    }

    @Test
    void sin_laboratorio_el_servicio_no_esta_disponible() {
        given(analitica.solicitarAnalitica(ID)).willThrow(new LaboratorioNoDisponibleExcepcion("No responde"));

        assertThat(mvc.post().uri("/visitas/{id}/analitica", ID)).hasStatus(HttpStatus.SERVICE_UNAVAILABLE);
    }

    private MvcTestResult programarVisita() {
        return mvc.post().uri("/visitas").contentType(MediaType.APPLICATION_JSON).content("""
                {"mascotaId": "%s", "veterinario": "Dra. Ruiz", "fechaHora": "2027-01-15T11:00:00", "motivo": "Vacuna"}
                """.formatted(ID)).exchange();
    }
}
```

El primer test pide `programar(NUEVA)`, no `any()`: así comprueba también que el controlador ha leído bien el JSON. Si algún dato no coincide, el simulado devuelve `null` y el test falla.

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué no hay que escribir <code>@ExtendWith(SpringExtension.class)</code> con <code>@SpringBootTest</code>?</summary>

Porque `@SpringBootTest` ya la lleva dentro. Es una anotación compuesta, como tu `@Lento`.

</details>

<details class="aviso pregunta">
<summary>Un <code>@WebMvcTest</code> falla porque no encuentra un servicio. ¿Es un error de tu aplicación?</summary>

No. `@WebMvcTest` no crea servicios: dale uno simulado con `@MockitoBean`.

</details>

<details class="aviso pregunta">
<summary>Tus tests de Spring arrancan el contexto ocho veces. ¿Qué miras?</summary>

Qué cambia entre las clases: propiedades, perfiles o `@MockitoBean` distintos. Cada combinación necesita su contexto.

</details>

<details class="aviso pregunta">
<summary>¿Qué necesitas para probar que no se programa una visita en el pasado?</summary>

Solo JUnit. Es una regla del dominio y no hace falta arrancar Spring.

</details>

## Para la chuleta

<img src="/img/cursos/junit/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@SpringBootTest` | Toda la aplicación |
| `@WebMvcTest(C.class)` | Solo un controlador |
| `@MockitoBean` | Sustituye un bean |
| `MockMvcTester` | Hace peticiones |
| `given(…).willReturn(…)` | Qué hace el simulado |
| `.hasStatus(…)` | Comprueba el código |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Oficiales y en inglés, de Spring Boot 4.2.0: [probar aplicaciones](https://docs.spring.io/spring-boot/reference/testing/spring-boot-applications.html) y [las dependencias de los tests](https://docs.spring.io/spring-boot/reference/testing/test-scope-dependencies.html).
- Oficial y en inglés, de JUnit 6.1.3: [registrar extensiones](https://docs.junit.org/6.1.3/extensions/registering-extensions.html).
- Comprobado con la clínica: qué pasa si falta un simulado, y que cada una de las dos clases arranca su contexto.

</details>
