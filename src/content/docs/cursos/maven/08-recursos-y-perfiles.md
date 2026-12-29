---
title: "Recursos y perfiles"
description: "Poner valores del pom.xml en los archivos de recursos, tener una configuración por entorno con perfiles y evitar los fallos que no avisan."
sidebar: {"order": 8, "label": "08 · Recursos y perfiles", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Escribir la versión del proyecto en un archivo sin copiarla a mano.
- Filtrar solo los archivos que lo necesitan.
- Cambiar un valor con un perfil o al lanzar la orden.
- Saber qué perfiles están activos.
- Cuándo un perfil **no** es la solución.

</div>

Lo que hay en `src/main/resources` se copia tal cual a `target/classes`. Pero a veces un archivo necesita un dato del `pom.xml`, como la versión. O un valor que cambia: la dirección del servidor de pruebas y la del de verdad.

## Filtrar recursos

**Filtrar** es sustituir las variables de un archivo al copiarlo. En `aviso.properties`:

```properties
version=${project.version}
servidor=${servidor}
```

Por defecto no se filtra nada, y el programa lee `${project.version}` con todas sus letras. Hay que pedirlo:

```xml
<build>
    <resources>
        <resource>
            <directory>src/main/resources</directory>
            <filtering>true</filtering>
        </resource>
    </resources>
</build>
```

<img src="/img/cursos/maven/08-recursos-y-perfiles/filtrado.svg" alt="El archivo con variables y los valores del pom.xml se juntan en target/classes" width="690" height="228" loading="lazy" />

*El original no cambia. Los valores se ponen en la copia.*

Valen los datos del proyecto (`${project.version}`, `${project.name}`), tus `<properties>` y lo que pases con `-D`.

<div class="aviso ojo">
<p class="aviso-titulo">Una variable sin valor se queda escrita tal cual</p>

Si una variable no tiene valor, Maven no avisa: la deja escrita. El programa acaba conectándose a un servidor que se llama `${servidor}`.

</div>

## Filtrar solo lo necesario

Con el bloque de arriba se filtra **todo** lo que hay en la carpeta, también lo que no es texto. Un sonido o un certificado puede quedar estropeado, o parar Maven:

```text
[ERROR] … filtering src/main/resources/timbre.wav to target/classes/timbre.wav failed with MalformedInputException: Input length = 1
```

Las imágenes más comunes (`png`, `jpg`, `gif`…) ya están protegidas. Para lo demás, lo más seguro es separar: un bloque filtra los archivos que tú digas y otro copia el resto.

```xml
<resources>
    <resource>
        <directory>src/main/resources</directory>
        <filtering>true</filtering>
        <includes>
            <include>aviso.properties</include>
        </includes>
    </resource>
    <resource>
        <directory>src/main/resources</directory>
        <excludes>
            <exclude>aviso.properties</exclude>
        </excludes>
    </resource>
</resources>
```

Hacen falta los dos. Si solo pones el primero, lo demás no se copia.

<div class="aviso info">
<p class="aviso-titulo">En Spring Boot</p>

Si tu proyecto hereda de `spring-boot-starter-parent`, los archivos `application*` ya se filtran, pero las variables se escriben entre arrobas: `@project.version@`. Es para no chocar con las `${…}` del propio Spring.

</div>

## Perfiles

Un **perfil** es un trozo de `pom.xml` que solo cuenta cuando lo activas. Primero, el valor normal, en `<properties>`:

```xml
<properties>
    <servidor>http://localhost:8080</servidor>
</properties>
```

Y después, el perfil que lo cambia:

```xml
<profiles>
    <profile>
        <id>produccion</id>
        <properties>
            <servidor>https://api.ejemplo.dev</servidor>
        </properties>
    </profile>
</profiles>
```

Se activa con `-P` y el nombre, todo junto:

```bash
mvn clean package -Pproduccion
```

Dentro de un perfil también caben dependencias, plugins y recursos.

| Orden | Qué hace |
|---|---|
| `-Pproduccion` | Activa uno |
| `-Pproduccion,extra` | Activa varios |
| `-P'!produccion'` | Lo apaga |
| `-Dservidor=…` | Cambia el valor sin perfil |

Lo que escribes con `-D` gana a todo, también a los perfiles. Si dos perfiles activos cambian lo mismo, gana el que está **más abajo** en el `pom.xml`, no el último de la orden.

<div class="aviso ojo">
<p class="aviso-titulo">Un perfil mal escrito no para Maven</p>

Maven construye con los valores normales y deja un aviso entre los demás:

```text
[WARNING] The requested profile "produción" could not be activated because it does not exist.
```

Antes de entregar algo, mira el resultado. En Maven 4 esto ya es un error (capítulo 12).

</div>

## Perfiles que se activan solos

Un perfil puede activarse por el sistema operativo, la versión de Java, un archivo o una propiedad:

```xml
<activation>
    <property>
        <name>entorno</name>
        <value>produccion</value>
    </property>
</activation>
```

Con eso, `mvn package -Dentorno=produccion` lo activa.

También existe `<activeByDefault>`, y tiene trampa: el perfil se apaga en cuanto activas **otro** del mismo `pom.xml`. Los valores normales, mejor en `<properties>`, que están siempre.

Para saber cuáles están activos, y cuáles hay:

```bash
mvn help:active-profiles -Pproduccion
mvn help:all-profiles
```

## Cuándo no usar un perfil

Un perfil decide al **construir**. Si la dirección del servidor va dentro del JAR, necesitas un JAR para pruebas y otro para producción, y el que entregas no es el que has probado.

Lo que cambia de un sitio a otro es mejor leerlo al **ejecutar**: una variable de entorno o un archivo de fuera. Spring Boot tiene sus propios perfiles, que funcionan así y no tienen nada que ver con los de Maven.

| Mejor en Maven | Mejor al ejecutar |
|---|---|
| Versión y nombre del programa | Direcciones de servidores |
| Tests lentos solo a veces | Usuarios y contraseñas |
| Una pieza según el sistema operativo | Ajustes que cambian sin entregar |

Una contraseña no va nunca en el `pom.xml`: queda en Git y dentro del JAR.

## Práctica

Un avisador que al arrancar dice su versión y a qué servidor se conecta. Ahora no sabe ninguna de las dos cosas. También lleva un sonido, que tiene que llegar entero. No cambies `aviso.properties`: los valores los pone Maven.

- [ ] Descarga el [script que monta el proyecto](/practicas/maven/cap08.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/maven/cap08.sh
  mkdir cap08 && cd cap08 && bash ../cap08.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap08`.

- [ ] Empaqueta y ejecútalo: `mvn package` y `java -cp target/classes dev.ejemplo.Aviso`. Salen las variables sin sustituir.
- [ ] Activa el filtrado de toda la carpeta y repite. Maven se para con el sonido: lee el error.
- [ ] Sepáralo en dos bloques `<resource>`: uno filtra `aviso.properties` y el otro copia lo demás.
- [ ] Ya sale la versión, `2.3.0`. Falta el servidor: ponle el valor normal, `http://localhost:8080`, en `<properties>`.
- [ ] Crea el perfil `produccion`, con `https://api.ejemplo.dev`.
- [ ] Prueba los dos casos, con `-Pproduccion` y sin él. El timbre tiene que medir siempre 18 bytes.
- [ ] Escribe mal el perfil a propósito, `-Pproducion`. Busca el aviso en la salida y mira qué servidor ha quedado.
- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

El `pom.xml` completo y la prueba con el perfil:

```bash
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>aviso</artifactId>
    <version>2.3.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
        <servidor>http://localhost:8080</servidor>
    </properties>

    <build>
        <resources>
            <resource>
                <directory>src/main/resources</directory>
                <filtering>true</filtering>
                <includes>
                    <include>aviso.properties</include>
                </includes>
            </resource>
            <resource>
                <directory>src/main/resources</directory>
                <excludes>
                    <exclude>aviso.properties</exclude>
                </excludes>
            </resource>
        </resources>
    </build>

    <profiles>
        <profile>
            <id>produccion</id>
            <properties>
                <servidor>https://api.ejemplo.dev</servidor>
            </properties>
        </profile>
    </profiles>
</project>
FIN
mvn clean package -Pproduccion
java -cp target/classes dev.ejemplo.Aviso
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>Tu programa enseña <code>${project.version}</code> en vez del número. ¿Qué falta?</summary>

`<filtering>true</filtering>` en el `<resource>` de esa carpeta.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no conviene filtrar toda la carpeta?</summary>

Porque puede haber archivos que no son texto: se estropean, o Maven se para al leerlos.

</details>

<details class="aviso pregunta">
<summary>Lanzas <code>mvn package -Pprodución</code> y termina bien. ¿Lo entregas?</summary>

No. Ese perfil no existe, y Maven solo avisa: se ha construido con los valores normales.

</details>

<details class="aviso pregunta">
<summary>¿Qué problema tiene <code>&lt;activeByDefault&gt;</code>?</summary>

Que se apaga al activar otro perfil del mismo `pom.xml`. Los valores normales van en `<properties>`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué la contraseña de la base de datos no va en un perfil?</summary>

Porque quedaría en Git y dentro del JAR. Se lee al ejecutar, de una variable de entorno, por ejemplo.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/08-chuleta.svg" alt="Lo que añade el capítulo 08 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `<filtering>true` | Sustituye las variables |
| `${project.version}` | La versión del proyecto |
| `-Pproduccion` | Activa un perfil |
| `-P'!produccion'` | Lo apaga |
| `-Dservidor=valor` | Gana a los perfiles |
| `help:active-profiles` | Cuáles están activos |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Maven, en inglés: [filtrar recursos](https://maven.apache.org/guides/mini/guide-filtering-resources.html), [perfiles](https://maven.apache.org/guides/introduction/introduction-to-profiles.html) y, del plugin *Resources*, [archivos que no son texto](https://maven.apache.org/plugins/maven-resources-plugin/examples/binaries-filtering.html).
- [Spring Boot con Maven](https://docs.spring.io/spring-boot/maven-plugin/using.html), en inglés.
- Comprobado con Maven 3.10.3 y el JDK 25: las órdenes, sus salidas y los mensajes de error.

</details>
