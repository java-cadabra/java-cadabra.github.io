---
title: "Herencia y BOM"
description: "Juntar en un proyecto padre lo que repiten los demás, dejar las versiones en un solo sitio con dependencyManagement y BOM, y entender el pom.xml de Spring Boot."
sidebar: {"order": 9, "label": "09 · Herencia y BOM", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Crear un proyecto padre y heredar de él.
- Escribir las versiones una sola vez.
- Usar un BOM para que las piezas de una familia encajen.
- Por qué en Spring Boot casi nada lleva versión.
- Saber de qué archivo sale cada valor.

</div>

Tienes dos proyectos con la misma versión de Java, las mismas bibliotecas y los mismos plugins. Al actualizar uno, el otro se queda atrás. La solución es un `pom.xml` común del que los dos **heredan**.

## El padre

Es un proyecto sin código. Lo dice su `<packaging>`:

```xml
<groupId>dev.ejemplo</groupId>
<artifactId>tiendas</artifactId>
<version>1.0.0</version>
<packaging>pom</packaging>

<properties>
    <maven.compiler.release>25</maven.compiler.release>
</properties>
```

El hijo dice de quién hereda, y ya no necesita ni `groupId` ni `version`: los toma del padre.

```xml
<parent>
    <groupId>dev.ejemplo</groupId>
    <artifactId>tiendas</artifactId>
    <version>1.0.0</version>
</parent>

<artifactId>web</artifactId>
```

Lo normal es tener el padre en la carpeta de arriba:

```text
tiendas/
├── pom.xml          el padre
├── web/pom.xml      un hijo
└── almacen/pom.xml  otro hijo
```

Maven lo busca ahí, en `../pom.xml`. Si no está, en `~/.m2` y en Maven Central.

| Se hereda | No se hereda |
|---|---|
| Propiedades | `artifactId` |
| Dependencias y plugins | `packaging` |
| Versiones gestionadas | `name` |

Si el hijo escribe un valor, **gana el del hijo**.

<div class="aviso ojo">
<p class="aviso-titulo">La versión del padre se cambia también en los hijos</p>

Si cambias la versión del padre, cámbiala también en el `<parent>` de los hijos. Si no coinciden, Maven no lo encuentra o, peor, usa sin avisar el antiguo que tengas en `~/.m2`:

```text
[FATAL] Non-resolvable parent POM for dev.ejemplo:web:1.0.0: … and 'parent.relativePath' points at wrong local POM
```

</div>

## Heredar versiones, no bibliotecas

Lo que pones en `<dependencies>` del padre les llega a **todos** los hijos, lo usen o no. Casi nunca es lo que quieres.

Lo que pones en `<dependencyManagement>` solo fija la versión. Ya lo usaste en el capítulo 05; en un padre es donde más sirve:

```xml
<!-- padre -->
<dependencyManagement>
    <dependencies>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-lang3</artifactId>
            <version>3.22.0</version>
        </dependency>
    </dependencies>
</dependencyManagement>

<!-- el hijo que la necesite -->
<dependency>
    <groupId>org.apache.commons</groupId>
    <artifactId>commons-lang3</artifactId>
</dependency>
```

El hijo la pide **sin versión**. Para actualizar, se cambia un número en el padre. Con los plugins pasa lo mismo: `<pluginManagement>` en el padre, y el hijo que lo quiera lo nombra.

## BOM: las versiones de una familia

Jackson, la biblioteca de JSON, son muchas piezas: `jackson-core`, `jackson-databind`, `jackson-datatype-jsr310`… Tienen que ir a la par. Si las mezclas, compila y falla al ejecutar:

```text
java.lang.NoSuchMethodError: 'void com.fasterxml.jackson.core.util.BufferRecycler.releaseToPool()'
```

Para eso, los autores publican un **BOM** (*Bill of Materials*, «lista de materiales»). Es un `pom.xml` que solo lleva una lista de versiones que encajan. Se **importa** dentro de `<dependencyManagement>`:

```xml
<dependencyManagement>
    <dependencies>
        <dependency>
            <groupId>com.fasterxml.jackson</groupId>
            <artifactId>jackson-bom</artifactId>
            <version>2.23.1</version>
            <type>pom</type>
            <scope>import</scope>
        </dependency>
    </dependencies>
</dependencyManagement>
```

<img src="/img/cursos/maven/09-herencia-y-bom/herencia.svg" alt="Los hijos heredan del padre, y el padre toma las versiones de los BOM" width="690" height="244" loading="lazy" />

*Un solo padre, pero todos los BOM que hagan falta.*

`<type>pom</type>` y `<scope>import</scope>` son obligatorios: sin ellos, no es más que otra dependencia. Desde ese momento, cualquier pieza de Jackson va sin versión.

| | Padre | BOM |
|---|---|---|
| Cuántos | Uno | Varios |
| Da versiones | ✅ | ✅ |
| Da propiedades y plugins | ✅ | — |

Tienen BOM JUnit (`junit-bom`), Jackson, Spring Boot, Spring Cloud, Testcontainers y muchas más. Si dos BOM hablan de la misma biblioteca, gana el que está escrito **antes**.

<div class="aviso ojo">
<p class="aviso-titulo">Una versión en el hijo gana a la del BOM</p>

Es la forma más fácil de volver a mezclar piezas: si usas un BOM, no pongas versiones de esa familia.

</div>

## El caso de Spring Boot

Un proyecto de Spring Boot empieza así:

```xml
<parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>4.2.1</version>
    <relativePath/>
</parent>
```

Es la herencia de este capítulo. `<relativePath/>`, vacío, dice que no lo busque en la carpeta de arriba, sino directamente en `~/.m2` y en Maven Central. Ese padre hereda a su vez de otro, `spring-boot-dependencies`, con cientos de versiones probadas juntas. Por eso las dependencias van sin versión.

Para cambiar una, se usa su propiedad, que está en la [lista de versiones](https://docs.spring.io/spring-boot/appendix/dependency-versions/properties.html):

```xml
<properties>
    <java.version>25</java.version>
    <jackson-2-bom.version>2.22.4</jackson-2-bom.version>
</properties>
```

Pon siempre `java.version`: si no, compila para Java 17.

¿Y si tu empresa ya tiene un padre? Solo puede haber uno. Entonces se importa `spring-boot-dependencies` como BOM: da las versiones, pero no la configuración de los plugins ni las propiedades para cambiarlas.

## De dónde sale cada valor

Con padres y BOM, el valor que buscas no está en tu archivo. Se lo preguntas a Maven:

```bash
mvn help:effective-pom -Dverbose
```

```xml
<artifactId>jackson-databind</artifactId>  <!-- dev.ejemplo:web:1.0.0, line 15 -->
<version>2.23.1</version>  <!-- com.fasterxml.jackson:jackson-bom:2.23.1, line 103 -->
```

Cada línea dice de qué `pom.xml` viene. La dependencia la pide `web`; la versión la pone el BOM.

## Práctica

Una tienda con dos proyectos, `web` y `almacen`. Repiten la configuración, y cada uno usa su propia mezcla de versiones de Jackson. `web` compila, pero falla al ejecutarse.

- [ ] Descarga el [script que monta el proyecto](/practicas/maven/cap09.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/maven/cap09.sh
  mkdir cap09 && cd cap09 && bash ../cap09.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap09`.

- [ ] Ejecuta `web` desde la carpeta principal y lee el error:

  ```bash
  mvn -f web/pom.xml compile exec:java -Dexec.mainClass=dev.ejemplo.Web
  ```

- [ ] Mira las versiones con `mvn -f web/pom.xml dependency:tree`: hay tres distintas de Jackson.
- [ ] Crea el padre: un `pom.xml` en la carpeta principal, `dev.ejemplo`, `tiendas`, `1.0.0`, de tipo `pom` y con la versión de Java.
- [ ] Importa en él dos BOM: `com.fasterxml.jackson:jackson-bom` 2.23.1 y `org.junit:junit-bom` 6.1.3.
- [ ] Haz que `web` y `almacen` hereden de él. Borra lo que ya no hace falta: `groupId`, `version`, la versión de Java y las versiones de las dependencias.
- [ ] En `web` sobra también `jackson-core`: lo trae `jackson-databind`.
- [ ] Vuelve a mirar el árbol y ejecuta `web`. Tiene que escribir `{"rebajas":"2027-01-07"}`.
- [ ] Pasa el test de `almacen`: `mvn -f almacen/pom.xml test`.
- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Los tres `pom.xml` y las dos pruebas:

```bash
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>tiendas</artifactId>
    <version>1.0.0</version>
    <packaging>pom</packaging>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>com.fasterxml.jackson</groupId>
                <artifactId>jackson-bom</artifactId>
                <version>2.23.1</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
            <dependency>
                <groupId>org.junit</groupId>
                <artifactId>junit-bom</artifactId>
                <version>6.1.3</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
</project>
FIN
cat > web/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>dev.ejemplo</groupId>
        <artifactId>tiendas</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>web</artifactId>

    <dependencies>
        <dependency>
            <groupId>com.fasterxml.jackson.core</groupId>
            <artifactId>jackson-databind</artifactId>
        </dependency>
        <dependency>
            <groupId>com.fasterxml.jackson.datatype</groupId>
            <artifactId>jackson-datatype-jsr310</artifactId>
        </dependency>
    </dependencies>
</project>
FIN
cat > almacen/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>dev.ejemplo</groupId>
        <artifactId>tiendas</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>almacen</artifactId>

    <dependencies>
        <dependency>
            <groupId>com.fasterxml.jackson.core</groupId>
            <artifactId>jackson-databind</artifactId>
        </dependency>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>
</project>
FIN
mvn -f almacen/pom.xml test
mvn -f web/pom.xml compile exec:java -Dexec.mainClass=dev.ejemplo.Web
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué lleva un proyecto padre en <code>&lt;packaging&gt;</code>?</summary>

`pom`. No tiene código ni crea ningún JAR.

</details>

<details class="aviso pregunta">
<summary>¿Por qué no se ponen las bibliotecas en <code>&lt;dependencies&gt;</code> del padre?</summary>

Porque les llegan a todos los hijos. En `<dependencyManagement>` solo se fija la versión, y cada hijo pide lo que usa.

</details>

<details class="aviso pregunta">
<summary>¿Qué es un BOM?</summary>

Un `pom.xml` con una lista de versiones que funcionan juntas. Se importa con `<type>pom</type>` y `<scope>import</scope>`.

</details>

<details class="aviso pregunta">
<summary>En un proyecto de Spring Boot, ¿por qué las dependencias van sin versión?</summary>

Porque su padre hereda de `spring-boot-dependencies`, que las tiene todas.

</details>

<details class="aviso pregunta">
<summary>Usas el BOM de Jackson y aun así una pieza sale con otra versión. ¿Qué buscas?</summary>

Una versión escrita a mano en ese `pom.xml`, que gana a la del BOM. `mvn help:effective-pom -Dverbose` dice de dónde sale.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/09-chuleta.svg" alt="Lo que añade el capítulo 09 a la chuleta" width="700" height="268" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `<packaging>pom` | Proyecto sin código |
| `<parent>` | De quién hereda |
| `<relativePath/>` | No lo busca en .. |
| `<scope>import` | Importa un BOM |
| `spring-boot-dependencies` | El BOM de Spring Boot |
| `effective-pom -Dverbose` | De dónde sale todo |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Maven, en inglés: [las dependencias y los BOM](https://maven.apache.org/guides/introduction/introduction-to-dependency-mechanism.html) y [la herencia en el POM](https://maven.apache.org/pom.html#Inheritance).
- Documentación de Spring Boot, en inglés: [usar el plugin de Maven](https://docs.spring.io/spring-boot/maven-plugin/using.html) y [propiedades de versiones](https://docs.spring.io/spring-boot/appendix/dependency-versions/properties.html).
- Comprobado con Maven 3.10.3 y el JDK 25: las órdenes, sus salidas y los mensajes de error.

</details>
