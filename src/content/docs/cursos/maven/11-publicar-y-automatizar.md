---
title: "Publicar y automatizar"
description: "Publicar una biblioteca para otros proyectos, entender las versiones SNAPSHOT, guardar las credenciales en settings.xml y construir en GitHub Actions."
sidebar: {"order": 11, "label": "11 · Publicar y automatizar", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Publicar una biblioteca con `mvn deploy`.
- Usarla desde otro proyecto.
- Qué significa `SNAPSHOT`.
- Dónde van el usuario y la contraseña, y dónde no.
- Que GitHub construya el proyecto en cada `push`.

</div>

`mvn install` deja tu biblioteca en `~/.m2`, y ahí solo la ves tú. Para que la use el resto del equipo hay que **publicarla** en un repositorio compartido.

<img src="/img/cursos/maven/11-publicar-y-automatizar/publicar.svg" alt="install copia a ~/.m2, solo para ti. deploy publica en el repositorio del equipo" width="690" height="237" loading="lazy" />

*`install` es para ti. `deploy`, para los demás.*

## A dónde

Ese repositorio suele ser un servidor: Nexus o Artifactory en una empresa, GitHub Packages en GitHub. Para aprender basta con una **carpeta**, que funciona igual. Se dice en `<distributionManagement>`:

```xml
<distributionManagement>
    <repository>
        <id>carpeta</id>
        <url>file://${project.basedir}/../repositorio</url>
    </repository>
</distributionManagement>
```

Y se publica con la última fase del ciclo de vida:

```bash
mvn clean deploy
```

Deja el JAR, el `pom.xml` y unas sumas para comprobar que nada se ha estropeado:

```text
repositorio/dev/ejemplo/moneda/
├── maven-metadata.xml
└── 1.0.0/
    ├── moneda-1.0.0.jar
    └── moneda-1.0.0.pom
```

Sin `<distributionManagement>`, Maven compila, empaqueta e instala, y falla al final: `Deployment failed: repository element was not specified in the POM…`.

## Usarla

El otro proyecto añade la dependencia de siempre, y además dice **dónde** buscarla, porque no está en Maven Central:

```xml
<repositories>
    <repository>
        <id>carpeta</id>
        <url>file://${project.basedir}/../repositorio</url>
    </repository>
</repositories>
```

<div class="aviso ojo">
<p class="aviso-titulo">En tu ordenador funciona aunque esté mal configurado</p>

`deploy` pasa antes por `install`, así que en **tu** ordenador la biblioteca ya está en `~/.m2`, y el otro proyecto funciona aunque `<repositories>` esté mal. Para probarlo de verdad, borra su carpeta de `~/.m2/repository` y repite.

</div>

## Versiones que se mueven

| Versión | Qué es | ¿Cambia? |
|---|---|---|
| `1.0.0` | Entregada | — |
| `1.1.0-SNAPSHOT` | En desarrollo | ✅ |

Con `-SNAPSHOT`, cada `deploy` sube un archivo nuevo, con la fecha y un número: `moneda-1.1.0-20261222.231538-1.jar`. Quien la usa recibe el último. Maven lo mira una vez al día; con `-U`, en el momento.

Lo habitual: se trabaja en `1.1.0-SNAPSHOT`, al entregar se quita `-SNAPSHOT`, se publica, y se sigue en `1.2.0-SNAPSHOT`. Una versión entregada no debería depender de ninguna `SNAPSHOT`: mañana sería otra cosa.

<div class="aviso ojo">
<p class="aviso-titulo">Una versión entregada no se vuelve a publicar</p>

Quien ya la descargó se queda con la antigua. Los servidores suelen rechazarla. Una carpeta no: la **sobrescribe**, y el mensaje despista, porque sale siempre al final, también la primera vez:

```text
[INFO] Skipping already-deployed dev.ejemplo:moneda:1.0.0
```

¿Te has equivocado? Corrige y publica la `1.0.1`.

</div>

## Usuario y contraseña

Un servidor pide credenciales. No van en el `pom.xml`, que está en Git, sino en `~/.m2/settings.xml`, que es solo tuyo:

```xml
<settings>
    <servers>
        <server>
            <id>empresa</id>
            <username>${env.MAVEN_USUARIO}</username>
            <password>${env.MAVEN_CLAVE}</password>
        </server>
    </servers>
</settings>
```

El `<id>` es lo que une las dos partes: tiene que ser **el mismo** que en `<distributionManagement>` o `<repositories>`. Si no coincide, Maven entra sin usuario y el servidor contesta `401`. `${env.…}` lee una variable de entorno, así que la contraseña ni siquiera está en el archivo.

En `settings.xml` va también el **espejo** (*mirror*) de muchas empresas: un servidor propio por el que pasan todas las descargas.

```xml
<mirrors>
    <mirror>
        <id>empresa</id>
        <url>https://maven.empresa.example/repository/todo</url>
        <mirrorOf>*</mirrorOf>
    </mirror>
</mirrors>
```

Para ver lo que Maven está usando, `mvn help:effective-settings`. Las contraseñas salen tapadas.

<div class="aviso info">
<p class="aviso-titulo">¿Y las contraseñas cifradas?</p>

Maven 3 puede cifrarlas, pero la llave está en otro archivo del mismo ordenador. La propia guía avisa de que protege de una mirada, no de quien tenga acceso a tus archivos. Mejor las variables de entorno.

</div>

## Construir en cada push

**Integración continua** (CI) es que un servidor construya el proyecto y pase los tests cada vez que alguien sube un cambio. En GitHub se hace con un archivo, `.github/workflows/ci.yml`:

```yaml
name: CI
on: [push, pull_request]
permissions:
  contents: read
jobs:
  verificar:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-java@v6
        with:
          distribution: temurin
          java-version: 25
          cache: maven
      - run: mvn -B -ntp -f moneda/pom.xml verify
```

| Línea | Para qué |
|---|---|
| `on` | Cuándo: en cada *push* y *pull request* |
| `checkout` | Descarga tu código |
| `setup-java` | Instala el JDK |
| `cache: maven` | Guarda las descargas para la próxima vez |
| `-B` | Modo sin preguntas ni colores |
| `-ntp` | Sin las líneas de descarga |

La orden es `verify`, no `install`: pasa todos los tests, y no hace falta copiar nada a `~/.m2`. Si tu proyecto lleva el *wrapper* (capítulo 01), cambia `mvn` por `./mvnw` y usará tu misma versión de Maven.

## Publicar desde GitHub

GitHub Packages es un repositorio de Maven unido al tuyo. En el `pom.xml`:

```xml
<distributionManagement>
    <repository>
        <id>github</id>
        <url>https://maven.pkg.github.com/USUARIO/REPOSITORIO</url>
    </repository>
</distributionManagement>
```

Y en el *workflow*, permiso para escribir paquetes y la contraseña que GitHub crea para esa ejecución:

```yaml
permissions:
  contents: read
  packages: write
# …
      - run: mvn -B -ntp deploy
        env:
          GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

El `settings.xml` lo crea `setup-java`, con el `<id>` `github`: no tienes que escribirlo. Para **descargar** de GitHub Packages también hace falta identificarse, aunque el paquete sea público.

Publicar en **Maven Central**, para todo el mundo, pide más: demostrar que el `groupId` es tuyo, firmar los archivos y añadir el código fuente y la documentación, que empaquetan `maven-source-plugin` y `maven-javadoc-plugin`. Los pasos están en la [guía de Central](https://central.sonatype.org/publish/publish-portal-maven/).

## La versión, desde fuera

En CI a veces la versión la decide quien lanza la orden. Se escribe `<version>${revision}</version>`, con un valor normal en `<properties>`, y se cambia con `-Drevision=1.2.0`.

<div class="aviso ojo">
<p class="aviso-titulo">En Maven 3, <code>${revision}</code> se publica sin sustituir</p>

En Maven 3, el `pom.xml` publicado lleva `${revision}` sin sustituir, y quien use la biblioteca no podrá resolverla. Hace falta un plugin más, `flatten-maven-plugin`, que lo deja escrito. Maven 4 ya no lo necesita.

</div>

## Práctica

Una biblioteca, `moneda`, y un programa, `precios`, que la necesita. Son dos proyectos separados. El repositorio del equipo será una carpeta, `repositorio`, al lado de los dos.

- [ ] Descarga el [script que monta el proyecto](/practicas/maven/cap11.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/maven/cap11.sh
  mkdir cap11 && cd cap11 && bash ../cap11.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap11`.

- [ ] Lanza `mvn -f precios/pom.xml compile`. No encuentra `moneda`: nadie la ha publicado.
- [ ] Añade `<distributionManagement>` a `moneda/pom.xml`, con la carpeta `repositorio`, y publícala con `mvn -f moneda/pom.xml clean deploy`. Mira lo que ha creado.
- [ ] Añade `<repositories>` a `precios/pom.xml`, con la misma carpeta.
- [ ] Para probarlo de verdad, borra `~/.m2/repository/dev/ejemplo/moneda` y ejecuta `precios`. Tiene que escribir `Pan: 1,45 €`:

  ```bash
  mvn -f precios/pom.xml compile exec:java -Dexec.mainClass=dev.ejemplo.precios.Precios
  ```

- [ ] La 1.0.0 ya está entregada: cambia la versión de `moneda` a `1.1.0-SNAPSHOT`.
- [ ] Escribe `.github/workflows/ci.yml` para que GitHub lance `mvn verify` en `moneda` en cada *push*, con Java 25 y guardando las descargas. No hace falta subirlo: basta con escribirlo.
- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Los dos `pom.xml`, la publicación, la prueba, el *workflow* y, al final, `moneda` con su siguiente versión:

```bash
cat > moneda/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>moneda</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <distributionManagement>
        <repository>
            <id>carpeta</id>
            <url>file://${project.basedir}/../repositorio</url>
        </repository>
    </distributionManagement>
</project>
FIN
cat > precios/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>precios</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <repositories>
        <repository>
            <id>carpeta</id>
            <url>file://${project.basedir}/../repositorio</url>
        </repository>
    </repositories>

    <dependencies>
        <dependency>
            <groupId>dev.ejemplo</groupId>
            <artifactId>moneda</artifactId>
            <version>1.0.0</version>
        </dependency>
    </dependencies>
</project>
FIN
mvn -f moneda/pom.xml clean deploy
mvn -f precios/pom.xml compile exec:java -Dexec.mainClass=dev.ejemplo.precios.Precios
mkdir -p .github/workflows
cat > .github/workflows/ci.yml <<'FIN'
name: CI
on: [push, pull_request]
permissions:
  contents: read
jobs:
  verificar:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: actions/setup-java@v6
        with:
          distribution: temurin
          java-version: 25
          cache: maven
      - run: mvn -B -ntp -f moneda/pom.xml verify
FIN
cat > moneda/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>moneda</artifactId>
    <version>1.1.0-SNAPSHOT</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <distributionManagement>
        <repository>
            <id>carpeta</id>
            <url>file://${project.basedir}/../repositorio</url>
        </repository>
    </distributionManagement>
</project>
FIN
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>install</code> y <code>deploy</code>?</summary>

`install` copia a `~/.m2`, en tu ordenador. `deploy` hace eso y además publica en el repositorio del equipo.

</details>

<details class="aviso pregunta">
<summary>¿Dónde se escribe la contraseña del servidor?</summary>

En `~/.m2/settings.xml`, dentro de un `<server>`, y mejor leída de una variable de entorno. Nunca en el `pom.xml`.

</details>

<details class="aviso pregunta">
<summary>El servidor contesta <code>401</code> y la contraseña es correcta. ¿Qué miras?</summary>

Que el `<id>` del `<server>` sea el mismo que el del repositorio en el `pom.xml`.

</details>

<details class="aviso pregunta">
<summary>Has publicado la 1.0.0 con un error. ¿Qué haces?</summary>

Corregir y publicar la 1.0.1. La 1.0.0 ya la puede tener alguien.

</details>

<details class="aviso pregunta">
<summary>¿Por qué en CI se usa <code>mvn verify</code> y no <code>mvn install</code>?</summary>

Porque `verify` ya pasa todos los tests. Copiar el resultado al `~/.m2` del servidor no sirve de nada.

</details>

<details class="aviso pregunta">
<summary>¿Qué hace <code>cache: maven</code>?</summary>

Guarda las bibliotecas descargadas entre una ejecución y la siguiente, para no bajarlas cada vez.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/11-chuleta.svg" alt="Lo que añade el capítulo 11 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `mvn deploy` | Publica para el equipo |
| `<distributionManagement>` | A dónde se publica |
| `<repositories>` | Dónde buscar |
| `1.1.0-SNAPSHOT` | Versión en desarrollo |
| `~/.m2/settings.xml` | Usuario y contraseña |
| `<server><id>` | Igual que el repositorio |
| `mvn -B -ntp verify` | La orden de CI |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Maven, en inglés: [`settings.xml`](https://maven.apache.org/settings.html), [Deploy Plugin](https://maven.apache.org/plugins/maven-deploy-plugin/usage.html), [CI y `${revision}`](https://maven.apache.org/guides/mini/guide-maven-ci-friendly.html), [espejos](https://maven.apache.org/guides/mini/guide-mirror-settings.html) y [contraseñas cifradas](https://maven.apache.org/guides/mini/guide-encryption.html).
- [`setup-java`](https://github.com/actions/setup-java), [GitHub Packages con Maven](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-apache-maven-registry) y [publicar en Maven Central](https://central.sonatype.org/publish/publish-portal-maven/), en inglés.
- Comprobado con Maven 3.10.3 y el JDK 25: las órdenes, sus salidas y los mensajes de error. La publicación en GitHub Packages y en Maven Central sale de su documentación: no se ha probado.

</details>
