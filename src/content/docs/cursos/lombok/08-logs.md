---
title: "Logs"
description: "@Slf4j y las demás anotaciones de log, cómo cambiar el nombre del logger, y qué se escribe en un log y qué no."
sidebar: {"order": 8, "label": "08 · Logs", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Sustituir la línea del logger por `@Slf4j`.
- Elegir la anotación que corresponde a tu biblioteca de logs.
- Dar a un logger un nombre propio con `topic`.
- Escribir logs que no hagan trabajo de más ni saquen datos personales.

</div>

## La línea que sobra

Casi todas las clases con logs empiezan igual, y es fácil copiarla de otra y dejarse el nombre de la clase anterior:

```java
private static final Logger log = LoggerFactory.getLogger(LaboratorioSimulado.class);
```

`@Slf4j` genera esa misma línea, siempre con la clase correcta:

```java
@Slf4j
@Component
public class LaboratorioSimulado implements LaboratorioPuerto {

    // log.info(…) ya funciona
}
```

El campo se llama `log` y es `private static final`. La anotación se importa de `lombok.extern.slf4j.Slf4j`.

<div class="aviso info">
<p class="aviso-titulo">Qué es SLF4J</p>

Es una API común para escribir logs. Tu código llama a SLF4J y, por debajo, los escribe otra biblioteca que se puede cambiar. En Spring Boot, si no dices otra cosa, es Logback. Se parece a JDBC: el código es el mismo y cambia el driver.

</div>

## Elegir la anotación

| Anotación | Biblioteca |
|---|---|
| `@Slf4j` | SLF4J |
| `@Log4j2` | Log4j 2 |
| `@Log` | `java.util.logging`, la del JDK |
| `@CommonsLog` | Apache Commons Logging |
| `@JBossLog` | JBoss Logging |
| `@Flogger` | Flogger, de Google |
| `@CustomLog` | la tuya, descrita en `lombok.config` |

Hay dos más, `@XSlf4j` y `@Log4j`, esta última para la versión 1 de Log4j. **Con Spring Boot, usa `@Slf4j`.** Lombok no añade la biblioteca: tiene que estar ya en el proyecto.

<div class="aviso ojo">
<p class="aviso-titulo"><code>@Log</code> no es la de SLF4J</p>

`@Log` parece la general, pero es la de `java.util.logging`. Sus métodos son otros (`log.warning` en vez de `log.warn`) y no entiende las llaves `{}` de SLF4J.

</div>

## Un logger con nombre propio

El logger se llama como la clase, con su paquete. Con `topic` eliges otro nombre:

```java
@Slf4j(topic = "clinica.errores")
@RestControllerAdvice
public class ManejadorErrores {
```

Sirve para tratar aparte un grupo de mensajes. En Spring Boot, el nivel se ajusta por ese nombre en `application.yml`:

```yaml
logging:
  level:
    clinica.errores: warn
```

## Si ya hay un `log`

Lombok no pisa el tuyo, y avisa:

```text
[WARNING] Field 'log' already exists.
```

Suele querer decir que te has dejado la línea antigua. Hay otros dos casos en los que no sirve:

- **En una interfaz** no compila: `@Slf4j is legal only on classes and enums.`
- **Desde una clase hija** no se ve el `log` del padre, porque es privado: `log has private access in …`. Pon la anotación también en la hija; así, además, cada mensaje sale con su clase.

## Escribir buenos logs

Esto ya no es de Lombok, pero `@Slf4j` hace tan fácil escribir logs que conviene saberlo:

```java
log.info("Visita {} cancelada", visitaId);                 // sí
log.info("Visita " + visitaId + " cancelada");             // monta el texto aunque no se escriba
log.error("No se pudo cancelar {}", visitaId, excepcion);  // la excepción, al final y sin llaves
```

<div class="aviso ojo">
<p class="aviso-titulo">Nada que cambie datos dentro de un log</p>

`log.debug("Turno {}", turnos.siguiente())` gasta un turno solo por escribirlo. La guía pide además no hacerlo por otro motivo: en el futuro, Lombok podría saltarse la llamada entera cuando ese nivel esté apagado, y el turno dejaría de avanzar.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Un objeto entero en un log lleva todo su <code>toString()</code></p>

`log.info("Registrada {}", mascota)` escribe lo que diga su `toString()`. Por eso en el capítulo 02 dejaste fuera al propietario. Mejor aún, escribe solo el identificador.

</div>

## Práctica

Vas a quitar el logger escrito a mano y a añadir dos logs útiles.

- [ ] En `LaboratorioSimulado`, borra el campo `log` y los dos `import` de `org.slf4j`, y pon `@Slf4j`.
- [ ] En `VisitaServicio`, pon `@Slf4j` y, en `cancelar`, después de guardar, escribe un `info`: `Visita {} cancelada`, con el identificador.
- [ ] En `ManejadorErrores`, pon `@Slf4j(topic = "clinica.errores")` y, en `laboratorioNoDisponible`, escribe un `warn`: `Sin laboratorio: {}`, con el mensaje de la excepción.
- [ ] Ejecuta `./mvnw clean test`: 6 en verde. Busca en la salida la línea de `clinica.errores`.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

`LaboratorioSimulado.java`:

```java
@Slf4j
@Component
public class LaboratorioSimulado implements LaboratorioPuerto {

    private final int fallarCada;
```

`VisitaServicio.java`:

```java
@Override
public VisitaDTO cancelar(UUID visitaId) {
    Visita visita = buscar(visitaId);
    visita.cancelar(LocalDateTime.now(reloj));
    visitas.guardar(visita);
    log.info("Visita {} cancelada", visitaId);
    return mapper.aDTO(visita);
}
```

`ManejadorErrores.java`:

```java
@ExceptionHandler
ProblemDetail laboratorioNoDisponible(LaboratorioNoDisponibleExcepcion e) {
    log.warn("Sin laboratorio: {}", e.getMessage());
    return ProblemDetail.forStatusAndDetail(HttpStatus.SERVICE_UNAVAILABLE, e.getMessage());
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué genera <code>@Slf4j</code>?</summary>

Un campo `private static final Logger log` con el nombre de la clase.

</details>

<details class="aviso pregunta">
<summary>Pones <code>@Log</code> en una clase de Spring Boot y <code>log.warn(…)</code> no compila. ¿Por qué?</summary>

Porque `@Log` es la de `java.util.logging`. La que buscas es `@Slf4j`.

</details>

<details class="aviso pregunta">
<summary>¿Para qué sirve <code>topic</code>?</summary>

Para que el logger tenga un nombre elegido por ti en vez del de la clase, y ajustar su nivel aparte.

</details>

<details class="aviso pregunta">
<summary>Una clase hija no encuentra <code>log</code>, y el padre lleva <code>@Slf4j</code>. ¿Qué haces?</summary>

Poner `@Slf4j` también en la hija. El campo generado es privado.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se debe llamar a un método que cambia datos dentro de un log?</summary>

Porque escribir un log no debería cambiar nada, y porque Lombok podría llegar a saltarse esa llamada si el nivel está apagado.

</details>

## Para la chuleta

<img src="/img/cursos/lombok/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@Slf4j` | Crea el campo log |
| `topic = "nombre"` | Nombre del logger |
| `@Log4j2` | Para Log4j 2 |
| `@Log` | Para el del JDK |
| `@CustomLog` | Para el tuyo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [@Log (y compañía)](https://projectlombok.org/features/log)
- Comprobado con Lombok 1.18.48 en la clínica, porque la documentación no lo dice: los mensajes de error y que una subclase no ve el `log` del padre. Los niveles, las llaves `{}` y pasar la excepción al final son de SLF4J, no de Lombok.

</details>
