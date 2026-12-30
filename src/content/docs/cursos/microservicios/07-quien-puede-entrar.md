---
title: "Quién puede entrar"
description: "Un servidor de identidad con Spring, un token JWT en cada petición y permisos comprobados en el gateway y en cada servicio, también cuando un servicio llama a otro."
sidebar: {"order": 7, "label": "07 · Quién puede entrar", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Poner un servidor que dice quién es cada uno.
- Leer un token y saber por qué se puede confiar en él.
- Decidir qué puede hacer cada cliente, en el gateway y en cada servicio.
- Que un servicio se identifique cuando llama a otro.

</div>

## Hoy entra cualquiera

La clínica vecina manda muestras al laboratorio por el gateway. Con la misma dirección puede leer nuestras mascotas y los teléfonos de sus propietarios: nadie le pregunta quién es.

En una sola aplicación bastaba con una pantalla de acceso y una sesión. Aquí hay varios servicios, y ninguno quiere guardar contraseñas ni preguntar a los demás en cada petición. Se reparte así:

- Un **servidor de identidad** comprueba quién eres, una vez, y te da un **token**.
- Tú mandas ese token en cada petición.
- Cada servicio lo comprueba por su cuenta, sin preguntar por cada petición.

<pre class="mermaid">sequenceDiagram
  participant R as Recepción
  participant I as Identidad
  participant G as Gateway
  participant C as Clínica
  participant L as Laboratorio
  R-&gt;&gt;I: soy recepción, y mi secreto
  I--&gt;&gt;R: token «clinica»
  R-&gt;&gt;G: petición + token
  G-&gt;&gt;C: la misma petición + token
  C-&gt;&gt;I: soy la clínica, y mi secreto
  I--&gt;&gt;C: token «laboratorio»
  C-&gt;&gt;L: petición + su propio token</pre>

*Los tokens se guardan unos minutos: no se pide uno en cada petición.*

Pedir y usar un token así es un estándar, **OAuth 2.0**, y lo entienden programas de cualquier lenguaje.

## Qué lleva un token

El nuestro es un **JWT**, otro estándar: tres trozos separados por puntos. El de en medio es un JSON que cualquiera puede leer:

```json
{
  "iss": "http://localhost:9100",
  "sub": "recepcion",
  "scope": ["clinica"],
  "exp": 1798663523
}
```

- **`iss`**: quién lo ha dado.
- **`sub`**: a quién.
- **`scope`**: para qué sirve. Es la lista de permisos.
- **`exp`**: cuándo caduca. Aquí, a los cinco minutos.

El último trozo es una **firma**. El servidor de identidad firma con una clave que solo tiene él, y publica otra con la que se comprueba. En las pruebas, un token con el nombre cambiado recibió un 401: el texto ya no cuadraba con la firma.

<div class="aviso ojo">
<p class="aviso-titulo">Firmado no es cifrado</p>

Quien tenga el token puede leerlo, y también usarlo: no se comprueba quién lo lleva. Por eso va siempre por HTTPS, dura poco y no lleva datos privados. En la práctica usamos HTTP porque todo está en tu equipo.

</div>

## El servidor de identidad

Está en la carpeta `identidad`. Con la dependencia `spring-boot-starter-security-oauth2-authorization-server`, basta con decir en su configuración quién puede pedir un token:

```yaml
spring:
  security:
    oauth2:
      authorizationserver:
        issuer: http://localhost:${server.port}
        client:
          recepcion:
            registration:
              client-id: recepcion
              client-secret: "{noop}recepcion-secreto"
              client-authentication-methods: client_secret_basic
              authorization-grant-types: client_credentials
              scopes: clinica
```

`client_credentials` es la forma de pedirlo cuando quien llama es un **programa**: da su nombre y su secreto. `{noop}` dice que el secreto está sin cifrar, y solo vale para practicar.

<div class="aviso ojo">
<p class="aviso-titulo">Pide el permiso, o el token no servirá</p>

Que el cliente tenga un permiso no basta: hay que nombrarlo al pedir el token, con `scope=clinica`. Sin eso, este servidor da un token correcto pero sin permisos, y todo responde 403. Otros servidores dan un error.

</div>

<div class="aviso info">
<p class="aviso-titulo">¿Y las personas?</p>

Una persona no pega un secreto en un programa. La aplicación la manda a la página del servidor de identidad, allí escribe su contraseña, y vuelve con el permiso para pedir el token. Se llama `authorization_code`, y desde los servicios no cambia nada: les llega un token igual. Este curso no tiene pantalla, así que no lo practicamos.

</div>

En una empresa, lo normal es usar un producto ya hecho, como Keycloak, o el servicio de tu nube. Los demás servicios se configuran igual: solo cambia la dirección.

## Comprobar el token

Quien recibe peticiones con token se llama **servidor de recursos**. Necesita la dependencia `spring-boot-starter-security-oauth2-resource-server` y saber de quién se fía:

```yaml
spring:
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: http://localhost:${PUERTO_IDENTIDAD:9100}
```

Con el primer token que recibe, pide las claves públicas al servidor de identidad y las guarda cinco minutos. Mientras las tiene, comprueba los tokens sin preguntar.

Las reglas van en una clase. Esta es la del gateway:

```java
@Bean
SecurityFilterChain puerta(HttpSecurity http) throws Exception {
    return http
            .authorizeHttpRequests(peticion -> peticion
                    .requestMatchers("/actuator/health").permitAll()
                    .requestMatchers("/laboratorio/**")
                            .hasAuthority("SCOPE_laboratorio")
                    .anyRequest().hasAuthority("SCOPE_clinica"))
            .oauth2ResourceServer(servidor -> servidor.jwt(withDefaults()))
            .csrf(AbstractHttpConfigurer::disable)
            .sessionManagement(sesion -> sesion
                    .sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .build();
}
```

- Se aplica **la primera regla que encaja**, así que `anyRequest` va al final.
- Spring pone `SCOPE_` delante de cada permiso del token.
- `STATELESS`: no se guarda sesión, porque cada petición trae su token.
- La protección contra CSRF frena las peticiones que otra web lanza en tu nombre aprovechando tus cookies. Aquí no hay cookies, y se quita.

| Respuesta | Qué significa |
|---|---|
| **401** | No sé quién eres: falta el token, o no vale |
| **403** | Sé quién eres, y no puedes |

### También en cada servicio

El gateway ya comprueba el token, y lo pasa tal cual al servicio. ¿Hace falta mirarlo otra vez? Sí. En el capítulo 05 viste que los puertos 8080 y 8081 siguen abiertos: quien llegue a ellos se salta la puerta.

La clínica y el laboratorio llevan su propia clase `Seguridad`. La del laboratorio, además, cierra el `/actuator/refresh` que dejaste abierto en el capítulo 06:

```java
.requestMatchers("/actuator/health").permitAll()
.requestMatchers("/actuator/**").hasAuthority("SCOPE_operaciones")
.anyRequest().hasAuthority("SCOPE_laboratorio"))
```

### Un límite para cada cliente

Con el token, el gateway ya sabe quién llama. El cubo de fichas del capítulo 05 deja de ser de una dirección IP:

```java
.setKeyResolver(peticion ->
        peticion.servletRequest().getUserPrincipal().getName())
```

`getName()` es el `sub` del token. En las pruebas, la clínica vecina agotó sus diez y la nuestra siguió con las suyas.

## Cuando un servicio llama a otro

Recepción pide un análisis a la clínica, y la clínica llama al laboratorio. ¿Con qué token? El de recepción no sirve: su permiso es `clinica`. Y no conviene darle más, porque entonces podría ir al laboratorio por su cuenta.

La clínica tiene **el suyo**. Es un cliente más, con su secreto en Vault. Necesita la dependencia `spring-boot-starter-security-oauth2-client` y decir cómo se presenta, en `config/clinica.yml`:

```yaml
spring:
  security:
    oauth2:
      client:
        registration:
          laboratorio:
            provider: identidad
            client-id: clinica
            authorization-grant-type: client_credentials
            scope: laboratorio
        provider:
          identidad:
            token-uri: http://localhost:${PUERTO_IDENTIDAD:9100}/oauth2/token
```

El cliente HTTP del capítulo 03 solo necesita una anotación, con el nombre de ese registro:

```java
@HttpExchange("/analiticas")
@ClientRegistrationId("laboratorio")
interface LaboratorioCliente {
```

Y una clase que lo conecta con los clientes HTTP de Spring:

```java
@Configuration
class LaboratorioToken {

    @Bean
    OAuth2RestClientHttpServiceGroupConfigurer conToken(
            OAuth2AuthorizedClientManager gestor) {
        return OAuth2RestClientHttpServiceGroupConfigurer.from(gestor);
    }
}
```

Spring pide el token, lo guarda y pide otro cuando caduca. Las llamadas no cambian.

## Si el servidor de identidad se cae

| Qué pasa entonces | Resultado |
|---|---|
| Llega un token que ya estaba dado | Funciona cinco minutos como mucho |
| Alguien pide un token nuevo | No puede |
| Un servicio arranca | Arranca, pero da 401 hasta que vuelva |
| La clínica necesita un token para el laboratorio | 500, si no haces nada |

En la primera fila, lo que se acaba son las claves públicas guardadas: el servicio no puede renovarlas y da 401, aunque el token no haya caducado.

La última es otro fallo que hay que traducir. En `LaboratorioHttp`, se añade al `catch` que ya daba el 503:

```java
} catch (RestClientException | IllegalStateException
        | OAuth2AuthorizationException e) {
    throw new LaboratorioNoDisponibleExcepcion(e);
}
```

<div class="aviso ojo">
<p class="aviso-titulo">Dos cosas que sorprenden</p>

- **Retirar un permiso no se nota al momento.** Cada servicio comprueba el token por su cuenta y no se entera: el que ya se dio sigue valiendo hasta que caduca. Por eso duran poco.
- **Al reiniciar nuestro servidor de identidad, los tokens de antes dejan de valer** en cuanto cada servicio pide las claves nuevas, porque las crea al arrancar. La clínica no se entera de que el suyo ya no sirve, y los análisis dan 500: reiníciala también. En producción, las claves se guardan aparte.

</div>

Hoy siguen sin protección el registro, el servidor de configuración y la conexión entre todos, que va sin cifrar. En producción, la red no deja llegar a ellos desde fuera.

## Práctica

Vas a repartir tokens, a cerrar las puertas y a intentar colarte. Son muchos cambios pequeños: hazlos en orden. Necesitas Java 25, Docker, Git y `curl`.

<div class="aviso info">
<p class="aviso-titulo">El proyecto todavía no es público</p>

La práctica se hace sobre `clinica-microservicios`, que se publicará con el curso. Hasta entonces, puedes leer los pasos y la solución.

</div>

- [ ] En la carpeta del proyecto, guarda tu trabajo del capítulo anterior, si lo has hecho, y crea la rama de este:

  ```bash
  cd clinica-microservicios
  ```

  ```bash
  git add -A && git commit -m "Capítulo 06"
  ```

  ```bash
  git switch -c mi-cap07 cap07-inicio
  ```

  <div class="aviso ojo">
  <p class="aviso-titulo">Si algún puerto está ocupado</p>

  Ejecuta esto en **cada terminal que abras**, antes de las demás órdenes:

  ```bash
  export PUERTO_CLINICA=18080 PUERTO_LABORATORIO=18081 PUERTO_REGISTRO=18761 PUERTO_GATEWAY=19000 PUERTO_CONFIGURACION=18888 PUERTO_IDENTIDAD=19100 PUERTO_VAULT=18200 PUERTO_POSTGRES=15432 PUERTO_POSTGRES_LABORATORIO=15433
  ```

  </div>

- [ ] En `identidad`, añade a `application.yml` cuatro clientes. El secreto de cada uno es su nombre seguido de `-secreto`:

  | Cliente | Permiso |
  |---|---|
  | `recepcion` | `clinica` |
  | `clinica-vecina` | `laboratorio` |
  | `clinica` | `laboratorio` |
  | `operador` | `operaciones` |

- [ ] Añade las dependencias, todas de `org.springframework.boot` y sin versión:
  1. En el gateway, la clínica y el laboratorio, `spring-boot-starter-security-oauth2-resource-server`.
  2. En la clínica, también `spring-boot-starter-security-oauth2-client`.
  3. En la clínica y el laboratorio, `spring-boot-starter-security-oauth2-resource-server-test`, con `<scope>test</scope>`.

- [ ] Di de quién se fían: el bloque con `issuer-uri` va en `config/application.yml`, para todos, y en el `application.yml` del gateway, que no usa el servidor de configuración.

- [ ] Crea la clase `Seguridad` en los tres. En la clínica, copia la del laboratorio y cambia solo el paquete y la última regla: `SCOPE_clinica`.

- [ ] En el gateway, cambia de quién es el cubo en `RutaLaboratorio`.

- [ ] Haz que la clínica se identifique ante el laboratorio: el registro en `config/clinica.yml`, la anotación, la clase `LaboratorioToken` junto a `LaboratorioCliente` y el `catch` de `LaboratorioHttp`. El secreto ya está en Vault.

- [ ] Los tests también necesitan permiso. Trae los ya adaptados, que usan un token de mentira, y mira cómo lo hacen en `ClinicaApplicationTests`:

  ```bash
  git checkout cap07-fin -- clinica/src/test laboratorio/src/test
  ```

- [ ] Arranca las bases de datos y Vault:

  ```bash
  docker compose up -d --wait
  ```

- [ ] Abre seis terminales y arranca un servicio en cada una, en este orden: `registro`, `configuracion`, `identidad`, `laboratorio`, `clinica` y `gateway`. Espera a que cada uno termine de arrancar. Es la misma orden, dentro de cada carpeta:

  ```bash
  ./mvnw spring-boot:run
  ```

- [ ] En otra terminal, pide un token. `token.sh` hace la petición y se queda con el texto:

  ```bash
  TOKEN=$(./token.sh recepcion clinica); echo $TOKEN
  ```

- [ ] Mira lo que lleva dentro:

  ```bash
  python3 -c "import sys, base64; print(base64.urlsafe_b64decode(sys.argv[1].split('.')[1] + '==').decode())" $TOKEN
  ```

- [ ] Lanza la carga por el gateway con ese token. Si se corta con un error 503, espera medio minuto y repite. Si es un 401, el token ha caducado: pide otro.

  ```bash
  TOKEN=$TOKEN PUERTO_CLINICA=${PUERTO_GATEWAY:-9000} ./carga.sh
  ```

- [ ] Ahora intenta colarte. Pide la agenda sin token, que da 401:

  ```bash
  curl -i "http://localhost:${PUERTO_GATEWAY:-9000}/visitas?dia=2099-01-15"
  ```

- [ ] Y después como la clínica vecina, que da 403:

  ```bash
  curl -i "http://localhost:${PUERTO_GATEWAY:-9000}/visitas?dia=2099-01-15" -H "Authorization: Bearer $(./token.sh clinica-vecina laboratorio)"
  ```

- [ ] Repite las dos contra la clínica, cambiando `PUERTO_GATEWAY:-9000` por `PUERTO_CLINICA:-8080`. La respuesta es la misma: saltarse la puerta ya no sirve.

- [ ] Comprueba lo que has visto: con su token, recepción usa la clínica por el gateway; sin token recibes un 401 y, como clínica vecina, un 403, tanto en el gateway como en la clínica. Pide además un análisis: tiene que funcionar, porque la clínica se identifica con su propio token. Ejecuta `./mvnw verify` en las carpetas `clinica` y `laboratorio`: los tests tienen que pasar. Después, compara tu código con la solución.
- [ ] Para los servicios con `Ctrl+C` y borra las bases de datos de la práctica:

  ```bash
  docker compose down -v
  ```

<details class="aviso ejemplo">
<summary>Solución</summary>

`identidad/src/main/resources/application.yml`:

```yaml
server:
  port: ${PUERTO_IDENTIDAD:9100}

spring:
  application:
    name: identidad
  security:
    oauth2:
      authorizationserver:
        issuer: http://localhost:${server.port}
        client:   # quién puede pedir un token, y para qué. Los secretos, sin cifrar: solo para practicar
          recepcion:   # el programa de recepción
            registration:
              client-id: recepcion
              client-secret: "{noop}recepcion-secreto"
              client-authentication-methods: client_secret_basic
              authorization-grant-types: client_credentials
              scopes: clinica
          clinica-vecina:   # otra clínica, que solo manda muestras
            registration:
              client-id: clinica-vecina
              client-secret: "{noop}clinica-vecina-secreto"
              client-authentication-methods: client_secret_basic
              authorization-grant-types: client_credentials
              scopes: laboratorio
          clinica:   # nuestro servicio, cuando llama al laboratorio
            registration:
              client-id: clinica
              client-secret: "{noop}clinica-secreto"
              client-authentication-methods: client_secret_basic
              authorization-grant-types: client_credentials
              scopes: laboratorio
          operador:   # quien mantiene los servicios
            registration:
              client-id: operador
              client-secret: "{noop}operador-secreto"
              client-authentication-methods: client_secret_basic
              authorization-grant-types: client_credentials
              scopes: operaciones
```

`Seguridad.java`, en el gateway:

```java
package dev.javacadabra.gateway;

import static org.springframework.security.config.Customizer.withDefaults;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.web.SecurityFilterChain;

/** Quién puede pasar, y a dónde. */
@Configuration
class Seguridad {

    @Bean
    SecurityFilterChain puerta(HttpSecurity http) throws Exception {
        return http
                .authorizeHttpRequests(peticion -> peticion
                        .requestMatchers("/actuator/health").permitAll()
                        .requestMatchers("/laboratorio/**").hasAuthority("SCOPE_laboratorio")
                        .anyRequest().hasAuthority("SCOPE_clinica"))
                .oauth2ResourceServer(servidor -> servidor.jwt(withDefaults()))
                .csrf(AbstractHttpConfigurer::disable)   // no hay cookies: cada petición trae su token
                .sessionManagement(sesion -> sesion.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .build();
    }
}
```

En la clínica va en el paquete `compartido`, y en el laboratorio, en `infraestructura.configuracion`. Solo cambian el paquete y las reglas, que en el laboratorio son:

```java
.authorizeHttpRequests(peticion -> peticion
        .requestMatchers("/actuator/health").permitAll()
        .requestMatchers("/actuator/**").hasAuthority("SCOPE_operaciones")
        .anyRequest().hasAuthority("SCOPE_laboratorio"))
```

`config/application.yml`:

```yaml
# Lo común: lo reciben todos los servicios
spring:
  jpa:
    open-in-view: false
    hibernate:
      ddl-auto: validate   # las tablas las crea Flyway
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: http://localhost:${PUERTO_IDENTIDAD:9100}   # de quién son los tokens que valen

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
  security:
    oauth2:
      client:
        registration:
          laboratorio:   # con qué nombre se presenta al laboratorio. El secreto está en Vault
            provider: identidad
            client-id: clinica
            authorization-grant-type: client_credentials
            scope: laboratorio
        provider:
          identidad:
            token-uri: http://localhost:${PUERTO_IDENTIDAD:9100}/oauth2/token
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

Los `import` de la parte del laboratorio:

```java
// LaboratorioCliente
import org.springframework.security.oauth2.client.annotation.ClientRegistrationId;

// LaboratorioToken
import org.springframework.security.oauth2.client.OAuth2AuthorizedClientManager;
import org.springframework.security.oauth2.client.web.client.support.OAuth2RestClientHttpServiceGroupConfigurer;

// LaboratorioHttp
import org.springframework.security.oauth2.core.OAuth2AuthorizationException;
```

Para ver todos los cambios, archivo por archivo:

```bash
git diff cap07-inicio cap07-fin
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cómo sabe la clínica que un token es bueno sin preguntar al servidor de identidad?</summary>

Comprueba la firma con la clave pública, que guarda unos minutos, y mira que no haya caducado y quién lo ha dado.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre un 401 y un 403?</summary>

El 401 es «no sé quién eres». El 403, «sé quién eres, y no puedes».

</details>

<details class="aviso pregunta">
<summary>Pides un token con tu nombre y tu secreto correctos, y todo responde 403. ¿Qué puede faltar?</summary>

Haber pedido el permiso con `scope`. Sin él, el token sale sin permisos.

</details>

<details class="aviso pregunta">
<summary>El gateway ya comprueba el token. ¿Por qué lo comprueba también cada servicio?</summary>

Porque se puede llegar a un servicio sin pasar por el gateway.

</details>

<details class="aviso pregunta">
<summary>¿Por qué la clínica no usa el token de recepción para llamar al laboratorio?</summary>

Porque ese token es para la clínica. Con el suyo, cada uno tiene solo los permisos que necesita.

</details>

<details class="aviso pregunta">
<summary>Le quitas un permiso a un cliente. ¿Desde cuándo no puede usarlo?</summary>

Desde que caduque el token que ya tiene. Aquí, unos seis minutos como mucho: cinco del token y uno de margen, por si los relojes no van iguales.

</details>

<details class="aviso pregunta">
<summary>¿Puedes guardar un dato privado en un JWT?</summary>

No. Está firmado, pero no cifrado: quien lo tiene lo puede leer.

</details>

## Para la chuleta

<img src="/img/cursos/microservicios/comunes/07-chuleta.svg" alt="Lo que añade el capítulo 07 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `issuer-uri` | De quién se fía |
| `hasAuthority("SCOPE_x")` | Pide ese permiso |
| `client_credentials` | Token para un programa |
| `@ClientRegistrationId` | Llama con su token |
| `401` | No sé quién eres |
| `403` | No puedes |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: Spring Security, [el servidor de autorización](https://docs.spring.io/spring-security/reference/servlet/oauth2/authorization-server/getting-started.html) y [el servidor de recursos con JWT](https://docs.spring.io/spring-security/reference/servlet/oauth2/resource-server/jwt.html).
- En inglés: [el token en los clientes HTTP](https://docs.spring.io/spring-security/reference/features/integrations/rest/http-service-client.html) y [en los tests](https://docs.spring.io/spring-security/reference/servlet/test/mockmvc/oauth2.html).
- Probado con Java 25, Spring Boot 4.2.1, Spring Security 7.2.1 y Spring Cloud 2026.0.1: los permisos, los límites, el token manipulado y las caídas del servidor de identidad. Sin probar: el acceso de personas y Keycloak.

</details>
