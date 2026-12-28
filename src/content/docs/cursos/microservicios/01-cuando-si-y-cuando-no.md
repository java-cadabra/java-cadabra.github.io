---
title: "¿Microservicios? Cuándo sí y cuándo no"
description: "Qué es un monolito y qué es un microservicio, medir dónde se atasca una clínica veterinaria, arreglarlo sin separar nada y saber qué problemas sí justifican el cambio."
sidebar: {"order": 1, "label": "01 · ¿Microservicios? Cuándo sí y cuándo no", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué es un monolito, qué es un microservicio y en qué se diferencian.
- Medir qué parte de una aplicación frena a las demás.
- Arreglar un atasco que parecía pedir microservicios y no los necesitaba.
- Qué problemas sí justifican separar, y qué se paga por ello.

</div>

## Una clínica que se para

En una clínica veterinaria, todo funciona con una sola aplicación: registra mascotas, programa visitas y analiza muestras en su laboratorio. Cada análisis tarda dos segundos.

Consultar la ficha de una mascota es inmediato: unas 5 milésimas de segundo. Pero el día que coinciden 30 análisis, la misma consulta tarda **5,5 segundos**. La ficha no tiene nada que ver con el laboratorio y, aun así, espera.

En una reunión alguien dice: «esto con microservicios no pasaría». ¿Tiene razón? Para responder hay que saber qué son y, sobre todo, por qué se para la clínica.

## Monolito y microservicios

Un **monolito** es una aplicación que se construye y se despliega entera, en una sola pieza. La clínica lo es: un JAR, un proceso y una base de datos.

Con **microservicios**, la misma aplicación se reparte en varias más pequeñas. Cada una se ocupa de una parte del negocio, tiene sus propios datos, se despliega sin las demás y habla con ellas por la red.

<pre class="mermaid">flowchart LR
  subgraph M[&quot;Monolito: un proceso&quot;]
    direction TB
    A[&quot;Mascotas&lt;br&gt;Visitas&lt;br&gt;Laboratorio&quot;] --&gt; DA[(&quot;una base de datos&quot;)]
  end
  subgraph S[&quot;Microservicios: tres procesos&quot;]
    direction TB
    X[&quot;Visitas&quot;] -- red --- Y[&quot;Mascotas&quot;]
    X -- red --- Z[&quot;Laboratorio&quot;]
    X --&gt; DX[(&quot;datos&quot;)]
    Y --&gt; DY[(&quot;datos&quot;)]
    Z --&gt; DZ[(&quot;datos&quot;)]
  end
  M ~~~ S</pre>

*La misma clínica, de las dos formas. Lo que antes era una llamada a un método pasa a ser una petición por la red.*

<div class="aviso info">
<p class="aviso-titulo">Tres palabras</p>

- **Desplegar**: poner en marcha una versión de la aplicación donde la usan sus usuarios.
- **Proceso**: un programa en ejecución, con su propia memoria. Cada `java -jar` crea uno.
- **Escalar**: dar más capacidad. Con más máquina (escalado vertical) o con más copias de la aplicación (horizontal).

</div>

Monolito no significa código desordenado. El de la clínica está bien separado por dentro: las reglas del negocio van por un lado, y la web y la base de datos, por otro. Y un sistema de microservicios puede ser un desastre. **Son dos formas de desplegar, no dos niveles de calidad.**

## Buscar el atasco

Antes de cambiar la arquitectura, hay que encontrar la causa. Este es el método que pide un análisis:

```java
@Transactional
public AnaliticaDTO solicitar(UUID visitaId) {
    Visita visita = visitas.buscarPorId(new VisitaId(visitaId))
            .orElseThrow(() -> new NoEncontradoExcepcion(
                    "No existe la visita " + visitaId));
    Analitica analitica = Analitica.nueva(visita.getId(),
            analizador.analizar(visita.getId()));   // espera 2 s
    analiticas.guardar(analitica);
    return aDTO(analitica);
}
```

Busca la visita, espera al laboratorio (`analizar`, dos segundos) y guarda el resultado. Parece inofensivo. La primera pista está en el registro de la aplicación. Se han pedido 30 análisis a la vez, pero no empiezan a la vez. Estas son las líneas «Analizando la muestra…», contadas por el momento en que salen:

| Segundo | Análisis que empiezan |
|---|---:|
| 0 | 10 |
| 2 | 10 |
| 4 | 10 |

Van de diez en diez. Algo solo deja pasar a diez.

### Las conexiones a la base de datos

Abrir una conexión con PostgreSQL es lento, así que la aplicación abre unas cuantas al arrancar y las reutiliza. Ese grupo se llama **pool de conexiones**, y en Spring Boot lo gestiona una biblioteca, HikariCP. Por defecto son **diez**.

Funciona como diez mostradores: quien necesita la base de datos ocupa uno, hace su consulta y lo deja libre. Una consulta dura milésimas, así que con diez se atiende a mucha gente.

El problema es `@Transactional`. Al entrar en el método, Spring abre una transacción y le reserva una conexión, y no la suelta hasta que el método termina. Los dos segundos de laboratorio también cuentan:

<img src="/img/cursos/microservicios/01-cuando-si-y-cuando-no/conexion-ocupada.svg" alt="La conexión ocupada durante todo el método, y la conexión ocupada solo cuando se usa" width="690" height="290" loading="lazy" />

*En naranja, con una conexión ocupada. En verde, sin ella.*

Con diez análisis en marcha, los diez mostradores están ocupados por gente que no usa la base de datos: solo espera. Todo lo demás hace cola, también la ficha de una mascota.

PostgreSQL lo confirma. Si se le pregunta qué hacen sus conexiones en plena carga, responde esto:

```text
        state        | count
---------------------+-------
 idle in transaction |    10
```

`idle in transaction` quiere decir «con una transacción abierta y sin hacer nada».

<div class="aviso ojo">
<p class="aviso-titulo">Si sale <code>Connection is not available, request timed out after 30000ms</code></p>

Es el mismo problema, más avanzado. Quien pide una conexión espera 30 segundos como mucho (`spring.datasource.hikari.connection-timeout`) y después falla. Con 200 análisis a la vez, varias peticiones terminan en un error 500. Ese mensaje no dice que la base de datos esté caída: dice que las conexiones están ocupadas (`active=10, idle=0`).

</div>

### ¿Y si se amplía el pool?

Con `spring.datasource.hikari.maximum-pool-size` se pueden pedir 50 conexiones. Aguantaría más, pero el atasco volvería con 50 análisis, y cada conexión le cuesta memoria a PostgreSQL. Mueve el límite sin quitar la causa.

## ¿Lo arreglan los microservicios?

Imagina que se saca el laboratorio a otra aplicación y no se toca nada más. El método `solicitar` haría una petición por la red en vez de llamar a un método, y esperaría los mismos dos segundos **con la conexión ocupada**. La clínica se pararía igual, y además habría dos aplicaciones que mantener.

El arreglo de verdad es no tener una conexión reservada mientras se espera a otro. Lo harás en la práctica, y basta con quitar una anotación. Esto es lo que tarda la ficha de una mascota, medido antes y después:

| Análisis a la vez | Antes | Después |
|---:|---:|---:|
| 30 | 5,5 s | 0,007 s |
| 100 | 19,6 s | 0,006 s |
| 200 | error a los 31,5 s | 1,4 s |

*Medido en un portátil. En tu equipo saldrán otros números, pero la misma diferencia.*

Antes del arreglo, con 200 la ficha ni siquiera llegaba: agotaba los 30 segundos de espera por una conexión y fallaba.

Con 30 y con 100, problema resuelto sin separar nada. Primera lección del curso: **antes de cambiar la arquitectura, mide**. Muchos problemas que se achacan al monolito son errores que te llevarías también a los microservicios.

## Lo que sí es del monolito

Fíjate en la última fila. Con 200 análisis a la vez, la ficha vuelve a esperar, y ya no es por las conexiones.

Tomcat, el servidor web que lleva dentro Spring Boot, atiende cada petición con un **hilo**, y por defecto tiene 200 como máximo (`server.tomcat.threads.max`). Con 200 análisis esperando, no queda ninguno para la ficha. Se pueden poner más, y en el capítulo 09 verás otras salidas. Pero esta vez no hay ningún error en el código. El límite es de otra clase: **todo lo que vive en el mismo proceso comparte sus recursos**, y una parte que se desborda se los quita a las demás.

Separar Laboratorio aísla sus recursos, pero solo ayuda a la clínica si esta no se queda esperando la respuesta. Si espera, sus hilos se agotan igual.

En un monolito, las partes comparten más cosas:

- **El despliegue.** Para corregir una errata en Laboratorio hay que volver a desplegar también Mascotas y Visitas.
- **La capacidad.** Si Laboratorio necesita cinco copias, se levantan cinco copias de todo.
- **Los fallos.** Si una parte agota la memoria, cae la aplicación entera.
- **Las decisiones.** Una sola versión de Java, de Spring Boot y de cada biblioteca.

Eso es lo que separan los microservicios. Si no te duele nada de esa lista, no te hacen falta.

## Lo que se paga

Separar no elimina la complejidad: la cambia de sitio, del código a la red. Esta es la factura, con el capítulo del curso donde se paga cada cosa:

| Antes | Con microservicios | Capítulo |
|---|---|---|
| Llamar a un método | Una petición, que puede tardar o fallar | 03, 09 |
| Todo está en el mismo proceso | Hay que saber dónde está cada servicio | 04, 05 |
| Un archivo de configuración | Uno por servicio, y contraseñas que repartir | 06 |
| Un inicio de sesión | Cada servicio comprueba quién llama | 07 |
| Una consulta que cruza tablas | Datos en bases distintas | 08 |
| Una transacción | Varias, y ratos en que los datos no cuadran | 08, 10 |
| Un registro que leer | Seguir una petición por varios | 11 |
| Un JAR que desplegar | Muchos, automatizados y vigilados | 12 |

También se paga en máquina. La clínica, un programa pequeño, ocupó casi 600 MB de memoria en estas pruebas. Cada servicio nuevo es otro proceso de Java, con su propio consumo.

<div class="aviso info">
<p class="aviso-titulo">El sobreprecio de los microservicios</p>

Martin Fowler lo llama *microservice premium*: lo que cuesta de más, en trabajo y en riesgo, manejar un conjunto de servicios. En un sistema sencillo frena al equipo; en uno muy complejo puede compensar. Su consejo es no planteárselos salvo que el sistema sea demasiado complejo para manejarlo como un monolito.

</div>

## Cómo decidir

| Lo que pasa | ¿Separar? |
|---|---|
| Una consulta va lenta | No: mide y arréglala |
| El código está enredado | No: ordénalo por dentro |
| Es un proyecto nuevo con un equipo pequeño | No: empieza con un monolito |
| Varios equipos se estorban al desplegar | Sí, puede compensar |
| Una parte necesita mucha más capacidad que el resto | Sí, puede compensar |
| Una parte no puede caerse aunque caiga otra | Sí, puede compensar |

En el último caso, separar no basta: cada servicio tiene que saber qué hacer cuando otro no responde, como verás en el capítulo 09.

Con el código enredado, separar sale especialmente mal. Si dos partes dependen una de otra para todo, al ponerlas en servicios distintos seguirán dependiendo, pero por la red. A eso se le llama **monolito distribuido**: se paga el precio de los microservicios y no se gana ninguna ventaja.

Por eso suele aconsejarse el **monolito primero**. Al principio de un proyecto todavía no se sabe dónde están los límites entre las partes, y mover código dentro de un monolito es mucho más fácil que moverlo entre servicios. No todo el mundo está de acuerdo. Hay quien prefiere empezar separando, para que los equipos se acostumbren desde el principio, sobre todo cuando se sustituye un sistema que ya existe. Fowler solo lo aconseja si en el equipo ya hay experiencia con microservicios.

<div class="aviso info">
<p class="aviso-titulo">¿Y nuestra clínica?</p>

Con sinceridad: una clínica de este tamaño no necesita microservicios. En el curso la separaremos porque es pequeña y se entiende entera, y así lo difícil será la arquitectura y no el negocio. Imagina que ha crecido hasta ser una cadena, con un equipo por área y un laboratorio que trabaja para otras clínicas. En el capítulo 13 haremos cuentas: qué se ha ganado y qué ha costado.

</div>

## Práctica

Vas a ver el atasco con tus propios ojos y a arreglarlo. Necesitas Java 25, Docker, Git y `curl`.

<div class="aviso info">
<p class="aviso-titulo">El proyecto todavía no es público</p>

La práctica se hace sobre `clinica-microservicios`, que se publicará con el curso. Hasta entonces, puedes leer los pasos y la solución.

</div>

- [ ] Entra en la carpeta del proyecto y crea tu rama desde el punto de partida:

  ```bash
  cd clinica-microservicios
  ```

  ```bash
  git switch -c mi-cap01 cap01-inicio
  ```

  <div class="aviso ojo">
  <p class="aviso-titulo">Si el puerto 5432 o el 8080 está ocupado</p>

  Elige otros con las variables `PUERTO_POSTGRES` y `PUERTO_CLINICA`. Ejecuta esto en **cada terminal que abras**, antes de las demás órdenes:

  ```bash
  export PUERTO_POSTGRES=15432 PUERTO_CLINICA=18080
  ```

  </div>

- [ ] Arranca PostgreSQL. La orden espera a que esté listo:

  ```bash
  docker compose up -d --wait
  ```

- [ ] En **otra terminal**, entra en la carpeta `clinica` del proyecto, arranca la aplicación y déjala en marcha. Está lista cuando sale `Started ClinicaApplication`:

  ```bash
  cd clinica-microservicios/clinica
  ```

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] Vuelve a la primera terminal y lanza la carga. El programa pide 30 análisis a la vez y mide, mientras tanto, cuánto tarda la ficha de una mascota:

  ```bash
  ./carga.sh
  ```

  Mira también la terminal de la clínica: los análisis empiezan de diez en diez.

- [ ] Pregunta a PostgreSQL qué hacen sus conexiones. Tiene que ser durante la carga, así que lánzala con 100, que da más tiempo, en una **tercera terminal**:

  ```bash
  cd clinica-microservicios
  ```

  ```bash
  ./carga.sh 100
  ```

  Y antes de que termine, ejecuta esto en la primera:

  ```bash
  docker compose exec postgres psql -U clinica -c "select state, count(*) from pg_stat_activity where usename = 'clinica' and pid <> pg_backend_pid() group by state"
  ```

  Tienen que salir diez en `idle in transaction`. La fila sin nombre es un proceso interno de PostgreSQL.

- [ ] Arregla el método `solicitar` de `AnaliticaServicio` para que no ocupe una conexión mientras espera al laboratorio. La clase está en `clinica/src/main/java/dev/javacadabra/clinica/aplicacion/servicio/`. No cambies lo que tarda el laboratorio ni el tamaño del pool: el atasco tiene que desaparecer con los valores que hay.
- [ ] Para la clínica con `Ctrl+C` y arráncala otra vez: sin reiniciar, sigue en marcha el código de antes. Repite `./carga.sh`, y prueba también con 200 para ver el segundo límite:

  ```bash
  ./carga.sh 200
  ```

- [ ] Repite `./carga.sh`: con 30 análisis en marcha, la ficha tiene que responder al momento. Ejecuta también `./mvnw verify` en la carpeta `clinica`: los tests tienen que pasar. Después, compara tu código con la solución.
- [ ] Para la clínica con `Ctrl+C` y borra la base de datos de la práctica:

  ```bash
  docker compose down -v
  ```

<details class="aviso ejemplo">
<summary>Solución</summary>

Se quita `@Transactional` de `solicitar`, y también su `import`, que ya no se usa:

```java
@Override
public AnaliticaDTO solicitar(UUID visitaId) {
```

Ahora buscar la visita y guardar el resultado tienen cada uno su propia transacción: los repositorios de Spring Data la abren por su cuenta si no hay otra. Son dos transacciones de milésimas, con la espera fuera de ellas.

¿Se pierde algo? Aquí no: solo hay una escritura, así que no hay nada a medias que deshacer. Si el método guardara en dos sitios, esas dos escrituras sí tendrían que ir juntas en una transacción, pero después de la espera.

<div class="aviso ojo">
<p class="aviso-titulo">En tu aplicación, mira también <code>spring.jpa.open-in-view</code></p>

Por defecto es `true`, y entonces la conexión sigue ocupada hasta que termina la petición, aunque quites `@Transactional`. Con ese valor, la ficha vuelve a tardar 5,5 segundos con 30 análisis. La clínica lo tiene en `false`, en su `application.yml`.

</div>

Si quieres traer la solución a tu rama, ejecuta esto en la carpeta `clinica-microservicios`. Ojo, que pisa tu versión del archivo:

```bash
git restore --source cap01-fin -- clinica/src/main/java/dev/javacadabra/clinica/aplicacion/servicio/AnaliticaServicio.java
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia a un monolito de unos microservicios?</summary>

La forma de desplegar. El monolito es una sola pieza; los microservicios son varias aplicaciones, cada una con sus datos, que se despliegan por separado y hablan por la red.

</details>

<details class="aviso pregunta">
<summary>¿Por qué la ficha de una mascota esperaba al laboratorio?</summary>

Cada análisis reservaba una conexión a la base de datos durante sus dos segundos de espera. Con diez análisis se agotaban las diez conexiones, y las demás peticiones hacían cola.

</details>

<details class="aviso pregunta">
<summary>¿Lo habría arreglado sacar el laboratorio a otro servicio?</summary>

No por sí solo. La clínica habría esperado la respuesta de la red con la conexión igual de ocupada.

</details>

<details class="aviso pregunta">
<summary>Sin ese error, con 200 análisis la ficha vuelve a esperar. ¿Por qué es distinto?</summary>

Se agotan los hilos de Tomcat, y no hay nada mal escrito: todas las partes comparten los del mismo proceso.

</details>

<details class="aviso pregunta">
<summary>Tu equipo, de tres personas, empieza una aplicación. ¿Microservicios?</summary>

En general, no. Todavía no se conocen los límites entre las partes, y se pagaría todo el coste sin tener los problemas que resuelve. Mejor un monolito bien ordenado por dentro.

</details>

<details class="aviso pregunta">
<summary>¿Qué es un monolito distribuido?</summary>

Servicios separados que dependen tanto unos de otros que no pueden cambiar ni desplegarse por su cuenta. Tiene los costes de los microservicios y ninguna de sus ventajas.

</details>

## Para la chuleta

<img src="/img/cursos/microservicios/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `docker compose up -d --wait` | Arranca y espera |
| `docker compose down -v` | Para y borra datos |
| `idle in transaction` | Conexión retenida |
| `…hikari.maximum-pool-size` | Conexiones: 10 |
| `…hikari.connection-timeout` | Espera: 30 s |
| `server.tomcat.threads.max` | Hilos: 200 |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés, de Martin Fowler: [Microservices](https://martinfowler.com/articles/microservices.html) (con James Lewis), [MonolithFirst](https://martinfowler.com/bliki/MonolithFirst.html) y [MicroservicePremium](https://martinfowler.com/bliki/MicroservicePremium.html).
- En inglés, sobre el monolito distribuido: [resumen de una charla de Sam Newman](https://www.infoq.com/news/2020/05/monolith-decomposition-newman/).
- En inglés: [HikariCP](https://github.com/brettwooldridge/HikariCP), con sus valores por defecto, y [propiedades de Spring Boot](https://docs.spring.io/spring-boot/appendix/application-properties/index.html), con el máximo de hilos de Tomcat y `spring.jpa.open-in-view`.
- En inglés: [`@Transactional`](https://docs.spring.io/spring-framework/reference/data-access/transaction/declarative/annotations.html) y [transacciones en Spring Data JPA](https://docs.spring.io/spring-data/jpa/reference/jpa/transactions.html).
- Medido con Java 25, Spring Boot 4.2.1 y PostgreSQL 18.7: los tiempos, el estado de las conexiones, los errores y la memoria.

</details>
