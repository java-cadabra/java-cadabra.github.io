---
title: "La configuración, en un sitio"
description: "Un servidor con Spring Cloud Config para los ajustes de todos los servicios, las contraseñas en HashiCorp Vault y cómo cambiar un valor sin reiniciar."
sidebar: {"order": 6, "label": "06 · La configuración, en un sitio", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Repartir los ajustes de todos los servicios desde un solo sitio.
- Sacar las contraseñas de los archivos y guardarlas en Vault.
- Cambiar un valor sin reiniciar el servicio.
- Qué pasa cuando el servidor de configuración no está.

</div>

## Lo mismo, copiado en cada servicio

Abre el `application.yml` de la clínica y el del laboratorio. La dirección del registro está en los dos, y también lo de JPA. Si el registro cambia de sitio, hay que tocarlos todos, compilar y desplegar.

Y hay algo peor: la contraseña de cada base de datos está ahí escrita, en Git. La ve cualquiera que pueda leer el código, y se queda en el historial aunque la borres.

Son dos problemas distintos, con dos herramientas:

<pre class="mermaid">flowchart LR
  F[&quot;Carpeta config/&quot;] --&gt; S[&quot;Servidor de&lt;br&gt;configuración&lt;br&gt;:8888&quot;]
  S -- &quot;ajustes&quot; --&gt; C[&quot;Clínica&quot;]
  S -- &quot;ajustes&quot; --&gt; L[&quot;Laboratorio&quot;]
  V[&quot;Vault&lt;br&gt;:8200&quot;] -- &quot;su contraseña&quot; --&gt; C
  V -- &quot;la suya&quot; --&gt; L</pre>

*Los ajustes los puede ver todo el equipo. Cada contraseña, solo su servicio.*

## Un servidor que reparte ajustes

**Spring Cloud Config** es un servicio que lee archivos de configuración y los sirve por HTTP. Se activa con `@EnableConfigServer` en su clase principal, y se le dice de dónde leer:

```yaml
spring:
  profiles:
    active: native
  cloud:
    config:
      server:
        native:
          search-locations: file:../config
```

Con el perfil `native`, el servidor lee una carpeta (un perfil es un juego de ajustes que se activa por su nombre). Sin él, lee un repositorio de Git, y hay que decirle cuál. Es lo normal en producción: queda apuntado quién cambió qué y se puede volver atrás. Para practicar es más cómoda la carpeta, porque los cambios valen sin hacer un commit.

Dentro de la carpeta, el nombre del archivo dice para quién es:

| Archivo | Quién lo recibe |
|---|---|
| `application.yml` | Todos |
| `clinica.yml` | El servicio llamado `clinica` |
| `laboratorio.yml` | El llamado `laboratorio` |

Si un ajuste está en los dos, gana el del servicio.

<div class="aviso ojo">
<p class="aviso-titulo">Si se equivoca de carpeta, no avisa</p>

Con `search-locations` mal puesto, el servidor arranca igual y responde una lista vacía. Quien falla es el servicio, con un error que despista: «Failed to configure a DataSource». Antes de buscar ahí, pregunta al servidor en `http://localhost:8888/clinica/default` y mira `propertySources`.

`../config` se cuenta desde donde arrancas el servidor. Si lo lanzas desde el editor, comprueba que el directorio de trabajo es `configuracion`.

</div>

## Los servicios preguntan al arrancar

Cada servicio necesita la dependencia `spring-cloud-starter-config` y una línea que diga a quién preguntar. Se queda en su `application.yml`, junto con su nombre y su puerto:

```yaml
spring:
  application:
    name: clinica
  config:
    import:
      - configserver:http://localhost:${PUERTO_CONFIGURACION:8888}
```

Lo que llega del servidor gana a lo que hay en el `application.yml` del servicio. Pero una variable de entorno gana a los dos: con `LABORATORIO_TARDA=1s`, el laboratorio tarda un segundo diga lo que diga el servidor.

### Si el servidor no está

| Cuándo falla | Qué pasa |
|---|---|
| El servicio ya estaba en marcha | Nada: tiene su copia |
| El servicio arranca entonces | Se para, con un error |
| Se le pide que refresque | Responde 200 y no cambia nada |

Pararse al arrancar es lo que conviene: mejor eso que funcionar con ajustes a medias. Con `optional:configserver:…` seguiría adelante sin ellos. Aquí tampoco arrancaría: le faltaría la dirección de la base de datos.

La tercera fila engaña: un refresco sin cambios y un servidor caído responden lo mismo. Si el que no está es Vault, sí avisa: responde 500.

## Las contraseñas, en Vault

El servidor de configuración no es sitio para una contraseña: enseña lo que tiene a quien le pregunte, sin cifrar.

**HashiCorp Vault** es un almacén de secretos. Los guarda cifrados, puede apuntar quién los lee y pide una llave para abrir cada uno. No confundas los dos: el servidor de configuración es de Spring, y Vault es otro programa, que aquí va en un contenedor.

La práctica lo trae preparado en `vault/arranque.sh`. Por cada servicio hace tres cosas:

- **Guarda su contraseña** en `secret/clinica` o `secret/laboratorio`. El nombre del dato es el del ajuste, `spring.datasource.password`, y así Spring lo usa sin más.
- **Escribe una política**, la lista de lo que permite una llave: aquí, leer ese secreto y nada más.
- **Crea un token**, la llave, con esa política.

Con la dependencia `spring-cloud-starter-vault-config`, el servicio lo importa igual que la configuración:

```yaml
spring:
  config:
    import:
      - configserver:http://localhost:${PUERTO_CONFIGURACION:8888}
      - vault://secret/clinica
  cloud:
    vault:
      uri: http://localhost:${PUERTO_VAULT:8200}
      token: ${TOKEN_VAULT:clinica-en-mi-equipo}
      fail-fast: true
      config:
        lifecycle:
          enabled: false
```

- **`fail-fast`** para el servicio si no puede leer su secreto, y dice por qué: «403 Forbidden». Sin él, sigue sin contraseña y se para más tarde, con un error de la base de datos que no menciona Vault.
- **`lifecycle`** renueva los secretos que caducan. Los nuestros no caducan, y encendido da un problema que verás enseguida.

<div class="aviso info">
<p class="aviso-titulo">¿Y dónde se guarda la llave?</p>

Aquí está escrita en el archivo, para practicar, así que el problema solo ha cambiado de sitio. En producción no se escribe: la pone quien despliega, en una variable como `TOKEN_VAULT`, o el servicio demuestra quién es de otra forma. En Kubernetes puede hacerlo con su propia identidad. Aun así ya has ganado algo: esa llave abre un solo secreto, se puede anular y se cambia sin tocar el código.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Este Vault es de juguete</p>

Está en modo de desarrollo: lo guarda todo en memoria, sin cifrar el tráfico y con una llave maestra conocida. Al parar el contenedor, se pierde y se vuelve a crear.

</div>

## Cambiar un valor sin reiniciar

Cambias `laboratorio.tarda` en `config/laboratorio.yml` y el servidor lo reparte al momento, pero el laboratorio no se entera: preguntó al arrancar. Hacen falta dos cosas.

**Avisarle.** Actuator tiene un punto para eso, `/actuator/refresh`, cerrado por defecto. Se abre en `config/application.yml`:

```yaml
management:
  endpoints:
    web:
      exposure:
        include: health, refresh
```

Ahora cualquiera que llegue al puerto puede pedirlo: en producción hay que protegerlo. Una petición `POST` hace que el servicio pregunte otra vez, y responde con lo que ha cambiado: `["laboratorio.tarda"]`.

**Que alguien lo use.** `AnalizadorLento` recibe el valor con `@Value` al crearse y se lo queda. Con `@RefreshScope`, Spring crea otro después de cada refresco. Las clases con `@ConfigurationProperties` y métodos `set` no lo necesitan: se actualizan solas.

```java
@Component
@RefreshScope
class AnalizadorLento implements AnalizadorPuerto {
```

<div class="aviso ojo">
<p class="aviso-titulo">El refresco puede llevarse la contraseña</p>

Con `lifecycle` encendido, que es como viene, la respuesta fue `["laboratorio.tarda","spring.datasource.password"]`. La contraseña no había cambiado: había **desaparecido** de los ajustes. Nada falla en ese momento, porque el grupo de conexiones a la base de datos guarda la contraseña con la que arrancó. Con `enabled: false` se conserva.

La documentación desaconseja apagarlo, y con razón si Vault te da contraseñas temporales: dejarían de renovarse. Para contraseñas fijas, como estas, no se pierde nada.

</div>

### Lo que un refresco no arregla

- **Va de uno en uno.** Con tres laboratorios, hay que avisar a los tres. Spring Cloud Bus lo reparte con un sistema de mensajes, como el del capítulo 10.
- **No todo se puede refrescar.** Si cambias la contraseña en PostgreSQL y en Vault, el refresco dice que ha cambiado, pero las conexiones nuevas a la base de datos siguen usando la vieja y fallan. Reinicia el servicio enseguida.
- **No deja rastro en el servicio.** Dos instancias pueden estar funcionando con valores distintos. Por eso, para casi todo, es más sencillo reiniciar.

<div class="aviso info">
<p class="aviso-titulo">¿Merece la pena?</p>

Con dos servicios, casi no. Es otra pieza que tiene que estar en marcha para que arranquen las demás. Si despliegas en Kubernetes, que ya reparte ajustes y secretos, quizá no te haga falta: lo verás en el capítulo 12.

</div>

## Práctica

Vas a sacar los ajustes de la clínica y del laboratorio, y a cambiar uno en marcha. El gateway se queda como está: se haría igual. Necesitas Java 25, Docker, Git y `curl`.

<div class="aviso info">
<p class="aviso-titulo">El proyecto todavía no es público</p>

La práctica se hace sobre `clinica-microservicios`, que se publicará con el curso. Hasta entonces, puedes leer los pasos y la solución.

</div>

- [ ] En la carpeta del proyecto, guarda tu trabajo del capítulo anterior, si lo has hecho, y crea la rama de este:

  ```bash
  cd clinica-microservicios
  ```

  ```bash
  git add -A && git commit -m "Capítulo 05"
  ```

  ```bash
  git switch -c mi-cap06 cap06-inicio
  ```

  <div class="aviso ojo">
  <p class="aviso-titulo">Si algún puerto está ocupado</p>

  Ejecuta esto en **cada terminal que abras**, antes de las demás órdenes:

  ```bash
  export PUERTO_CLINICA=18080 PUERTO_LABORATORIO=18081 PUERTO_REGISTRO=18761 PUERTO_CONFIGURACION=18888 PUERTO_VAULT=18200 PUERTO_POSTGRES=15432 PUERTO_POSTGRES_LABORATORIO=15433
  ```

  </div>

- [ ] Arranca las bases de datos y Vault:

  ```bash
  docker compose up -d --wait
  ```

- [ ] Usa la llave del laboratorio para leer su secreto. Después cambia el último `laboratorio` por `clinica`: tiene que responder «permission denied»:

  ```bash
  docker compose exec -e VAULT_TOKEN=laboratorio-en-mi-equipo vault vault kv get -mount=secret laboratorio
  ```

- [ ] Activa el servidor, en la carpeta `configuracion`: la anotación `@EnableConfigServer` y el bloque de `application.yml` que has visto. Une los dos `spring:` en uno.

- [ ] Crea la carpeta `config`, junto a `clinica` y `laboratorio`, con tres archivos:
  1. `application.yml`: lo que se repite en los dos servicios (`jpa` y `eureka`) y el bloque `management`.
  2. `clinica.yml`: lo demás de la clínica, sin la contraseña.
  3. `laboratorio.yml`: lo demás del laboratorio, sin la contraseña.

- [ ] En la clínica y en el laboratorio:
  1. Añade al `pom.xml` las dependencias `spring-cloud-starter-config` y `spring-cloud-starter-vault-config`, las dos de `org.springframework.cloud` y sin versión.
  2. Deja en `application.yml` solo el puerto, el nombre, `config.import` y `cloud.vault`. En el laboratorio, cambia el nombre del secreto y el del token.

- [ ] Pon `@RefreshScope` en `AnalizadorLento`, en el laboratorio. Es de `org.springframework.cloud.context.config.annotation`.

- [ ] Los tests no deben depender de otros programas. Crea en cada servicio `src/test/resources/application.yml`, que sustituye al de la aplicación y lee los archivos directamente. Está en la solución. No toques el que ya hay en `src/test/resources/config/`: ese se suma, y apaga Eureka.

- [ ] Abre cuatro terminales y arranca un servicio en cada una, en este orden: `registro`, `configuracion`, `laboratorio` y `clinica`. Espera a que cada uno termine de arrancar. Es la misma orden, dentro de cada carpeta:

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] En otra terminal, mira lo que reparte el servidor. La contraseña no tiene que salir:

  ```bash
  curl "http://localhost:${PUERTO_CONFIGURACION:-8888}/laboratorio/default"
  ```

- [ ] Manda una muestra. Tarda dos segundos:

  ```bash
  time curl "http://localhost:${PUERTO_LABORATORIO:-8081}/analiticas" -H 'Content-Type: application/json' -d '{"referencia":"11111111-1111-1111-1111-111111111111"}'
  ```

- [ ] Cambia `tarda` a `200ms` en `config/laboratorio.yml`, guarda y manda otra: sigue tardando dos segundos. Avisa al laboratorio y repite:

  ```bash
  curl -X POST "http://localhost:${PUERTO_LABORATORIO:-8081}/actuator/refresh"
  ```

- [ ] Para el servidor de configuración con `Ctrl+C` y manda otra muestra: el laboratorio sigue funcionando. Páralo también e intenta arrancarlo: esta vez no puede.

- [ ] Comprueba lo que has visto: el servidor reparte los ajustes sin ninguna contraseña, el laboratorio coge el valor nuevo de `tarda` al refrescar y la respuesta es solo `["laboratorio.tarda"]`. Con el servidor de configuración parado, la clínica tiene que seguir funcionando. Ejecuta además `./mvnw verify` en las carpetas `clinica` y `laboratorio`, también con todo parado: los tests tienen que pasar. Después, compara tu código con la solución.
- [ ] Para los servicios con `Ctrl+C` y borra las bases de datos de la práctica:

  ```bash
  docker compose down -v
  ```

<details class="aviso ejemplo">
<summary>Solución</summary>

`configuracion/src/main/resources/application.yml`:

```yaml
server:
  port: ${PUERTO_CONFIGURACION:8888}

spring:
  application:
    name: configuracion
  profiles:
    active: native   # lee una carpeta; sin esto, un repositorio de Git
  cloud:
    config:
      server:
        native:
          search-locations: file:../config
```

`config/application.yml`:

```yaml
# Lo común: lo reciben todos los servicios
spring:
  jpa:
    open-in-view: false
    hibernate:
      ddl-auto: validate   # las tablas las crea Flyway

eureka:
  client:
    service-url:
      defaultZone: http://localhost:${PUERTO_REGISTRO:8761}/eureka
  instance:
    hostname: localhost   # todo está en tu equipo

management:
  endpoints:
    web:
      exposure:
        include: health, refresh
```

`config/clinica.yml`:

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:${PUERTO_POSTGRES:5432}/clinica
    username: clinica   # la contraseña está en Vault
  cloud:
    loadbalancer:
      cache:
        enabled: false   # Eureka ya guarda su propia copia de la lista
  http:
    clients:
      imperative:
        factory: jdk   # Eureka trae otro, que solo abre 5 conexiones por instancia
    serviceclient:
      laboratorio:
        connect-timeout: 1s
        read-timeout: 5s   # un análisis tarda 2 s
```

`config/laboratorio.yml`:

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:${PUERTO_POSTGRES_LABORATORIO:5433}/laboratorio
    username: laboratorio   # la contraseña está en Vault

laboratorio:
  tarda: 2s   # lo que tarda la máquina en analizar una muestra
```

`clinica/src/main/resources/application.yml`. El del laboratorio es igual, con su puerto y su nombre:

```yaml
server:
  port: ${PUERTO_CLINICA:8080}

spring:
  application:
    name: clinica
  config:
    import:
      - configserver:http://localhost:${PUERTO_CONFIGURACION:8888}
      - vault://secret/clinica
  cloud:
    vault:
      uri: http://localhost:${PUERTO_VAULT:8200}
      token: ${TOKEN_VAULT:clinica-en-mi-equipo}   # solo para practicar
      fail-fast: true   # sin sus secretos, mejor no arrancar
      config:
        lifecycle:
          enabled: false   # las contraseñas no caducan; encendido, se pierden al refrescar
```

`clinica/src/test/resources/application.yml`. En el del laboratorio cambian el nombre y el último archivo:

```yaml
# Sustituye al de la aplicación: en los tests no hay servidor de configuración ni Vault. Se leen los mismos archivos de config/
spring:
  application:
    name: clinica
  cloud:
    config:
      enabled: false
    vault:
      enabled: false
  config:
    import:
      - file:../config/application.yml
      - file:../config/clinica.yml
```

Para ver todos los cambios, archivo por archivo:

```bash
git diff cap06-inicio cap06-fin
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué archivo de config/ recibe la clínica?</summary>

Dos: `application.yml`, que es para todos, y `clinica.yml`. Si un ajuste está en los dos, gana el segundo.

</details>

<details class="aviso pregunta">
<summary>El servidor de configuración se cae. ¿Qué servicios dejan de funcionar?</summary>

Ninguno de los que están en marcha. El que se reinicie entonces no podrá arrancar.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se guarda la contraseña en el servidor de configuración?</summary>

Porque enseña lo que tiene a quien le pregunte. En Vault hace falta una llave, y cada una abre solo lo suyo.

</details>

<details class="aviso pregunta">
<summary>Cambias un valor, refrescas y el servicio dice que ha cambiado, pero sigue usando el viejo. ¿Qué falta?</summary>

`@RefreshScope` en la clase que lo recibe con `@Value`. Sin él, se queda con el valor que recibió al crearse.

</details>

<details class="aviso pregunta">
<summary>El refresco responde []. ¿Qué dos cosas puede significar?</summary>

Que no ha cambiado nada, o que el servidor de configuración no responde.

</details>

<details class="aviso pregunta">
<summary>Un ajuste está en el servidor y también en una variable de entorno. ¿Cuál gana?</summary>

La variable de entorno.

</details>

<details class="aviso pregunta">
<summary>Has cambiado la contraseña en PostgreSQL y en Vault. ¿Basta con refrescar?</summary>

No. Las conexiones a la base de datos no se refrescan: hay que reiniciar el servicio.

</details>

## Para la chuleta

<img src="/img/cursos/microservicios/comunes/06-chuleta.svg" alt="Lo que añade el capítulo 06 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `@EnableConfigServer` | Reparte los ajustes |
| `configserver:http://…` | A quién se los pide |
| `vault://secret/clinica` | Lee su contraseña |
| `fail-fast: true` | Sin secretos, no arranca |
| `POST /actuator/refresh` | Vuelve a preguntar |
| `@RefreshScope` | Usa el valor nuevo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: Spring Cloud Config, [el servidor](https://docs.spring.io/spring-cloud-config/reference/server/environment-repository.html) y [el cliente](https://docs.spring.io/spring-cloud-config/reference/client.html).
- En inglés: Spring Cloud Vault, [cómo se importan los secretos](https://docs.spring.io/spring-cloud-vault/reference/config-data.html) y [los que caducan](https://docs.spring.io/spring-cloud-vault/reference/advanced-topics.html).
- Medido o probado con Java 25, Spring Boot 4.2.1, Spring Cloud 2026.0.1 y Vault 2.2.3: los refrescos, lo que gana a qué, las llaves, el cambio de contraseña y las paradas. Sin probar: el repositorio de Git, el refresco de `@ConfigurationProperties`, Spring Cloud Bus y la identidad de Kubernetes.

</details>
