---
titulo: "Un error de negocio no es un fallo técnico"
descripcion: "Un worker de Camunda podía cancelar un viaje ya pagado solo por recibir dos veces el mismo job. El problema estaba en tratar todos los errores igual."
fecha: 2026-12-20
etiquetas: ["camunda", "arquitectura", "microservicios"]
borrador: false
cabecera: "/img/blog/un-error-de-negocio-no-es-un-fallo-tecnico/cabecera-dos-sobres.svg"
compartir: "/img/blog/un-error-de-negocio-no-es-un-fallo-tecnico/cabecera-dos-sobres.png"
---

En [sistema-reservas-viaje](https://github.com/java-cadabra/sistema-reservas-viaje) encontré un fallo bastante feo leyendo el código: el cliente paga, todo sale bien y, aun así, el sistema puede cancelarle el viaje. Basta con que Camunda entregue dos veces el mismo job.

## El mismo job, dos veces

Cuando termina el pago, un worker devuelve al cliente al estado `ACTIVO` para que pueda hacer otra reserva. Guarda el cambio en su base de datos y después avisa a Camunda de que ha terminado.

Entre esos dos pasos hay un hueco. Si el servicio se cae justo ahí, el cambio está guardado, pero Camunda no lo sabe. Pasado un tiempo, vuelve a entregar el job. No es un defecto: Camunda garantiza que cada job se entrega <mark>al menos una vez</mark>, no una sola.

En la segunda entrega, el worker se encuentra con un cliente que ya está `ACTIVO` y le piden que lo pase a `ACTIVO`. El código solo conocía unas pocas transiciones, y esa no estaba:

```java
boolean transicionValida = switch (estadoActual) {
    case "ACTIVO" -> "EN_PROCESO_RESERVA".equals(nuevoEstado);
    case "EN_PROCESO_RESERVA" -> "RESERVA_CONFIRMADA".equals(nuevoEstado)
            || "ACTIVO".equals(nuevoEstado);
    case "RESERVA_CONFIRMADA" -> "ACTIVO".equals(nuevoEstado);
    default -> false;
};
```

Así que lanzaba un `BpmnError` con el código `ERROR_TRANSICION_INVALIDA`. En el subproceso de pago nadie esperaba ese error, de modo que subía al proceso principal. Allí hay un evento que captura cualquier error del pago y arranca la compensación: cancelar el vuelo, el hotel y el coche.

El viaje estaba pagado. Lo único que había fallado era un aviso.

<img src="/img/blog/un-error-de-negocio-no-es-un-fallo-tecnico/job-entregado-dos-veces.svg" alt="Diagrama de las dos entregas del job: en la primera, el worker guarda el estado ACTIVO y se cae antes de avisar a Camunda; en la segunda, responde con ERROR_TRANSICION_INVALIDA y el proceso cancela el viaje" width="720" height="576" loading="lazy" />

*El worker hizo su trabajo a la primera. Camunda no llegó a saberlo.*

## Dos clases de error

Un **error de negocio** es una respuesta válida que no nos gusta: la tarjeta está caducada o el cliente está bloqueado. Repetir la operación no cambia nada. El proceso tiene que saberlo y seguir por otro camino, y para eso está `BpmnError`.

Un **fallo técnico** no dice nada sobre el negocio: la base de datos no responde o hay un error en el código. Aquí el proceso no tiene que tomar ninguna decisión. Se reintenta y, si sigue fallando, alguien tiene que mirarlo.

| Qué ha pasado | Qué hace el worker | Qué hace Camunda |
|---|---|---|
| La respuesta es «no» | Lanza `BpmnError` | Sigue el camino de error del diagrama |
| Algo no responde | Lanza `JobError` con una espera | Espera, reintenta y, si se agotan los intentos, abre un incidente |
| Hay un fallo en el código | Deja pasar la excepción | Reintenta y, al final, abre un incidente |

## El `catch` que lo mezclaba todo

El worker terminaba así:

```java
} catch (Exception e) {
    throw BpmnError.bpmnError(
            "ERROR_ACTUALIZAR_ESTADO",
            "Error inesperado al actualizar estado: " + e.getMessage(),
            Map.of("estadoActualizado", false));
}
```

Parece prudente, porque no se escapa ninguna excepción. Pero convierte una base de datos caída durante dos segundos en una decisión de negocio. Camunda no reintenta, porque para ella el worker ha contestado, y el proceso se va a compensar.

Ahora solo son `BpmnError` las excepciones del dominio y los datos de entrada no válidos. Los fallos pasajeros de la base de datos piden otro intento:

```java
} catch (TransientDataAccessException | DataAccessResourceFailureException
         | CannotCreateTransactionException e) {
    throw JobError.jobError("Base de datos no disponible: " + e.getMessage(),
            null, null, Duration.ofSeconds(10), e);
}
```

No hay un `catch (Exception e)` para lo demás. Si aparece algo que no esperaba, quiero verlo como un incidente en Operate.

## Que repetir no haga daño

Reintentar solo es seguro si el worker se puede ejecutar dos veces. Por eso las dos cosas van juntas: si activas los reintentos sin ocuparte de las repeticiones, tienes más repeticiones que antes.

Lo primero que se te ocurre es comprobar el estado: si el cliente ya está `ACTIVO`, no hay nada que hacer. Arregla el caso del principio, pero deja otro. Imagina que el job repetido llega tarde, cuando el mismo cliente ya está haciendo *otra* reserva. El worker vería `EN_PROCESO_RESERVA`, lo pasaría a `ACTIVO` y dejaría a medias una reserva que no era la suya.

Faltaba un dato: qué reserva tiene ocupado al cliente. Ahora el agregado `Cliente` lo guarda y lo comprueba antes de cambiar nada:

```java
boolean ocupado = estado == EstadoCliente.EN_PROCESO_RESERVA
        || estado == EstadoCliente.RESERVA_CONFIRMADA;
boolean deOtraReserva = ocupado && reservaEnCurso != null
        && !reservaEnCurso.equals(reservaId);
boolean yaAplicado = estado == destino
        && (destino == EstadoCliente.ACTIVO || Objects.equals(reservaEnCurso, reservaId));

if (yaAplicado || (destino == EstadoCliente.ACTIVO && deOtraReserva)) {
    return;
}
```

Si el cambio ya estaba hecho, o si el aviso es de una reserva anterior, no se toca nada.

La regla está en el dominio y no en el worker. Saber si una reserva puede cambiar el estado de un cliente es cosa del negocio. Al worker le queda traducir: recibe un job, llama al servicio y convierte el resultado en algo que Camunda entienda.

## Cómo lo he comprobado

Con un test que entrega el mismo job dos veces. Con el código anterior, la segunda entrega terminaba en `ERROR_TRANSICION_INVALIDA`; con el nuevo, no cambia nada y no hay error. Otro test simula que la base de datos no responde y comprueba que sale un `JobError`.

<div class="aviso ojo">
<p class="aviso-titulo">Lo que queda por hacer</p>

El fallo lo deduje leyendo el código y los diagramas: no lo he visto ocurrir en un proceso real. Los tests ejecutan el worker, pero no el proceso completo con Camunda en marcha. Los demás workers del servicio de clientes tienen el mismo problema y siguen pendientes. Y si después del pago aparece un error de negocio de verdad, como un cliente bloqueado, el viaje se sigue cancelando: eso hay que resolverlo en el diagrama.

</div>

## Para revisar en tus workers

1. Busca los `catch (Exception e)` que acaban en un `BpmnError`.
2. Comprueba que cada código de error que lanzas tiene en el diagrama un evento que lo espera. Si no, acabará en el primero que capture cualquier cosa o, si no hay ninguno, en un incidente.
3. Escribe un test que llame dos veces al worker con el mismo job. Es corto y dice mucho.

## Para seguir

El problema está descrito en la [issue #65](https://github.com/java-cadabra/sistema-reservas-viaje/issues/65) y el arreglo, en la [pull request #91](https://github.com/java-cadabra/sistema-reservas-viaje/pull/91). Sobre reintentos, tiempos de espera y compensaciones en microservicios, te recomiendo [este artículo de Bernd Ruecker](https://berndruecker.io/3-common-pitfalls-in-microservice-integration-and-how-to-avo/), en inglés.
