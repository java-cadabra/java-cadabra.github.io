---
title: "Conflictos de versiones"
description: "Entender por qué Maven elige una versión y no otra, encontrar los conflictos con dependency:tree y resolverlos con dependencyManagement y exclusiones."
sidebar: {"order": 5, "label": "05 · Conflictos de versiones", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué versión usa Maven cuando dos bibliotecas piden una distinta.
- Reconocer un conflicto por el error que da.
- Encontrarlo con `mvn dependency:tree -Dverbose`.
- Fijar la versión buena con `<dependencyManagement>`.
- Quitar una biblioteca que sobra con `<exclusions>`.
- Ver qué dependencias tienen versión nueva.

</div>

Tus dependencias traen otras. Tarde o temprano, dos piden la misma con versiones distintas. En el programa solo cabe **una**, y Maven elige sin preguntar. A veces elige mal.

## Un programa que compila y falla

Este proyecto usa dos bibliotecas:

```xml
<dependencies>
    <dependency>
        <groupId>org.apache.commons</groupId>
        <artifactId>commons-configuration2</artifactId>
        <version>2.8.0</version>
    </dependency>
    <dependency>
        <groupId>org.apache.commons</groupId>
        <artifactId>commons-text</artifactId>
        <version>1.15.0</version>
    </dependency>
</dependencies>
```

`mvn compile` termina bien. Al ejecutarlo:

```text
Exception in thread "main" java.lang.NoSuchMethodError: 'org.apache.commons.lang3.Range org.apache.commons.lang3.Range.of(java.lang.Comparable, java.lang.Comparable)'
	at org.apache.commons.text.translate.NumericEntityEscaper.<init>(NumericEntityEscaper.java:97)
```

Se lee así: `commons-text` llama a un método de `commons-lang3`, y ese método **no está**. Existe en la versión que `commons-text` pide, pero no en la que ha puesto Maven.

<div class="aviso info">
<p class="aviso-titulo">Por qué no avisa el compilador</p>

El compilador revisa **tu** código. El de las bibliotecas ya viene compilado, y nadie lo mira hasta que se ejecuta.

</div>

| Error al ejecutar | Suele ser |
|---|---|
| `NoSuchMethodError` | Versión equivocada: falta un método |
| `NoClassDefFoundError` | Falta la biblioteca, o es otra versión |
| `AbstractMethodError` | Dos piezas de versiones distintas |

## Cómo elige Maven

La regla es **la más cercana gana**. Cercana a tu proyecto, en pasos: lo que escribes en tu `pom.xml` está a un paso; lo que trae esa biblioteca, a dos.

<img src="/img/cursos/maven/05-conflictos-de-versiones/cercania.svg" alt="commons-lang3 está a dos pasos por los dos caminos, y gana la de la primera dependencia escrita" width="690" height="234" loading="lazy" />

*Empate a dos pasos: gana la primera del `pom.xml`, aunque sea la más antigua.*

Son dos reglas, en este orden:

1. Gana la que está a menos pasos.
2. Si empatan, gana la que viene de la dependencia escrita **antes**.

Maven no compara los números: que una versión sea más nueva no cuenta. Gradle, en cambio, se queda con la más alta.

## Encontrar el conflicto

El árbol normal solo enseña la elegida. Con `-Dverbose` salen también las descartadas, y con `-Dincludes`, solo la biblioteca que buscas:

```bash
mvn dependency:tree -Dverbose -Dincludes=org.apache.commons:commons-lang3
```

```text
[INFO] dev.ejemplo:boletin:jar:1.0.0
[INFO] +- org.apache.commons:commons-configuration2:jar:2.8.0:compile
[INFO] |  \- org.apache.commons:commons-lang3:jar:3.12.0:compile
[INFO] \- org.apache.commons:commons-text:jar:1.15.0:compile
[INFO]    \- (org.apache.commons:commons-lang3:jar:3.20.0:compile - omitted for conflict with 3.12.0)
```

La línea **entre paréntesis** es la que se ha quedado fuera. `commons-text` pide la 3.20.0 y se usa la 3.12.0: ahí está el error.

<div class="aviso consejo">
<p class="aviso-titulo">Qué biblioteca buscar</p>

La dice el error. `org.apache.commons.lang3.Range` es una clase de `commons-lang3`.

</div>

## Fijar la versión

Di tú qué versión quieres, en `<dependencyManagement>`:

```xml
<dependencyManagement>
    <dependencies>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-lang3</artifactId>
            <version>3.22.0</version>
        </dependency>
    </dependencies>
</dependencyManagement>
```

Esto **no añade** la biblioteca. Solo dice: «si alguien la trae, que sea esta versión». Vale para todas las transitivas, estén a los pasos que estén. En el árbol queda anotado: `version managed from 3.12.0`.

¿Qué versión poner? Al menos, la más alta de las que piden. De una versión principal a otra (de la 3 a la 4) puede haber métodos que desaparecen: en ese caso, mira si hay una versión más nueva de la biblioteca que se ha quedado atrás.

| Otra forma | Por qué no |
|---|---|
| Cambiar el orden de las dependencias | Funciona, pero se rompe al ordenarlas |
| Escribirla en `<dependencies>` | Parece que tu código la usa |

Si tu código **sí** la importa, entonces va en `<dependencies>`, con su versión: está a un paso y gana.

## Quitar una que sobra

Hay otro conflicto que Maven no ve: dos bibliotecas con **nombres distintos** y las mismas clases dentro. Un caso muy común es el de los mensajes del programa. `commons-configuration2` trae `commons-logging`, pero el proyecto escribe los suyos con SLF4J. La pieza `jcl-over-slf4j` la sustituye: tiene las mismas clases y lleva los mensajes a SLF4J. Con las dos puestas, no se sabe cuál actúa.

Se quita con una **exclusión**, dentro de la dependencia que la trae:

```xml
<dependency>
    <groupId>org.apache.commons</groupId>
    <artifactId>commons-configuration2</artifactId>
    <version>2.8.0</version>
    <exclusions>
        <exclusion>
            <groupId>commons-logging</groupId>
            <artifactId>commons-logging</artifactId>
        </exclusion>
    </exclusions>
</dependency>
```

La exclusión va sin versión. Solo corta **ese** camino: si otra dependencia también la trae, hay que excluirla allí.

<div class="aviso ojo">
<p class="aviso-titulo">Excluir sin poner otra falla al ejecutar</p>

Excluir no es gratis: la biblioteca la usaba alguien. Si la quitas y no pones otra en su lugar, compila igual y falla al ejecutar:

```text
java.lang.NoClassDefFoundError: org/apache/commons/logging/Log
```

</div>

Para un conflicto de versiones, mejor `<dependencyManagement>`. La exclusión, para lo que no debe estar.

## Lo que declaras y lo que usas

`mvn dependency:analyze` compara tu código con el `pom.xml`:

- **Used undeclared**: la importas y no la has escrito. Funciona porque la trae otra; el día que esa otra cambie, dejará de compilar. Escríbela.
- **Unused declared**: está escrita y tu código no la importa. Quizá sobre.

<div class="aviso ojo">
<p class="aviso-titulo">«Sin usar» no significa que sobre</p>

Solo mira el código. De `jcl-over-slf4j` dice `Unused declared dependencies found`, y sin ella el programa no arranca. Antes de borrar nada, comprueba si hace falta al ejecutar.

</div>

## Qué se ha quedado viejo

Muchos conflictos salen de una dependencia que nadie ha actualizado. El plugin *versions* las busca, sin añadir nada al `pom.xml`:

```bash
mvn versions:display-dependency-updates
```

```text
[INFO] The following dependencies in Dependencies have newer versions:
[INFO]   org.apache.commons:commons-configuration2 ............ 2.8.0 -> 2.15.1
```

En este proyecto, subir esa versión resuelve el conflicto sin fijar nada: `commons-configuration2` 2.15.1 ya pide `commons-lang3` 3.20.0, la misma que `commons-text`.

| Orden | Qué hace |
|---|---|
| `mvn versions:display-dependency-updates` | Enseña las dependencias con versión nueva |
| `mvn versions:display-plugin-updates` | Lo mismo, con los plugins |
| `mvn versions:use-latest-releases` | **Cambia** el `pom.xml` |

Las dos primeras solo miran. La tercera escribe las versiones nuevas y deja una copia del archivo anterior, `pom.xml.versionsBackup`: bórrala o no la guardes en Git.

<div class="aviso ojo">
<p class="aviso-titulo">Más nueva no quiere decir compatible</p>

Sube las versiones de una en una, pasa los tests y lee las notas de la versión si cambia el primer número.

</div>

## Práctica

Un boletín de una librería. Lee el titular de un archivo y lo escribe en HTML. Compila, pero al ejecutarlo falla.

- [ ] Descarga el [script que monta el proyecto](/practicas/maven/cap05.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/maven/cap05.sh
  mkdir cap05 && cd cap05 && bash ../cap05.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap05`.

- [ ] Ejecútalo con `mvn compile exec:java -Dexec.mainClass=dev.ejemplo.Boletin` y lee el error: qué clase nombra y qué método falta.
- [ ] Busca el conflicto con `mvn dependency:tree -Dverbose`. En un archivo `respuestas.txt`, escribe la versión que usa el proyecto y la que pide `commons-text`:

  ```text
  elegida: …
  necesaria: …
  ```

- [ ] Fija `commons-lang3` en la `3.22.0` con `<dependencyManagement>`, sin añadirla a `<dependencies>`.
- [ ] Ejecuta otra vez. Tiene que escribir `<h1>Libros &amp; discos de diciembre</h1>`.
- [ ] El proyecto ya lleva `jcl-over-slf4j`, así que `commons-logging` sobra: exclúyela de la dependencia que la trae.
- [ ] Comprueba con `mvn dependency:tree` que ya no está, y que el programa sigue funcionando.
- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

El `pom.xml` completo, la prueba y las respuestas:

```bash
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>boletin</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.apache.commons</groupId>
                <artifactId>commons-lang3</artifactId>
                <version>3.22.0</version>
            </dependency>
        </dependencies>
    </dependencyManagement>

    <dependencies>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-configuration2</artifactId>
            <version>2.8.0</version>
            <exclusions>
                <exclusion>
                    <groupId>commons-logging</groupId>
                    <artifactId>commons-logging</artifactId>
                </exclusion>
            </exclusions>
        </dependency>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-text</artifactId>
            <version>1.15.0</version>
        </dependency>
        <dependency>
            <groupId>org.slf4j</groupId>
            <artifactId>jcl-over-slf4j</artifactId>
            <version>2.0.20</version>
        </dependency>
        <dependency>
            <groupId>org.slf4j</groupId>
            <artifactId>slf4j-simple</artifactId>
            <version>2.0.20</version>
            <scope>runtime</scope>
        </dependency>
    </dependencies>
</project>
FIN
mvn compile exec:java -Dexec.mainClass=dev.ejemplo.Boletin
cat > respuestas.txt <<'FIN'
elegida: 3.12.0
necesaria: 3.20.0
FIN
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>Dos bibliotecas piden versiones distintas de una tercera, y tú no la has escrito. ¿Cuál se usa?</summary>

La que está a menos pasos de tu proyecto. Si empatan, la de la dependencia escrita antes en el `pom.xml`. El número de versión no cuenta.

</details>

<details class="aviso pregunta">
<summary><code>NoSuchMethodError</code> en una clase que no es tuya. ¿Qué haces primero?</summary>

Mirar de qué biblioteca es la clase y buscarla en `mvn dependency:tree -Dverbose`: seguramente hay otra versión descartada.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>&lt;dependencies&gt;</code> y <code>&lt;dependencyManagement&gt;</code>?</summary>

`<dependencies>` añade la biblioteca. `<dependencyManagement>` solo dice qué versión usar si alguien la trae.

</details>

<details class="aviso pregunta">
<summary>¿Por qué Maven no avisa de que <code>commons-logging</code> y <code>jcl-over-slf4j</code> chocan?</summary>

Porque tienen nombres distintos: para Maven son dos bibliotecas sin relación, aunque dentro lleven las mismas clases.

</details>

<details class="aviso pregunta">
<summary>¿Cómo sabes qué dependencias tienen versión nueva?</summary>

Con `mvn versions:display-dependency-updates`. Solo las enseña: el `pom.xml` lo cambias tú.

</details>

<details class="aviso pregunta">
<summary><code>dependency:analyze</code> dice que no usas una dependencia. ¿La borras?</summary>

No sin comprobarlo: solo mira tu código. Puede hacer falta al ejecutar.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/05-chuleta.svg" alt="Lo que añade el capítulo 05 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `dependency:tree -Dverbose` | Enseña las descartadas |
| `-Dincludes=grupo:nombre` | Solo esa biblioteca |
| `<dependencyManagement>` | Fija la versión |
| `<exclusions>` | Quita una transitiva |
| `mvn dependency:analyze` | Lo que falta o sobra |
| `NoSuchMethodError` | Versión equivocada |
| `mvn versions:display-…` | Qué tiene versión nueva |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Maven, en inglés: [las dependencias](https://maven.apache.org/guides/introduction/introduction-to-dependency-mechanism.html), [exclusiones](https://maven.apache.org/guides/introduction/introduction-to-optional-and-excludes-dependencies.html), [`dependency:tree`](https://maven.apache.org/plugins/maven-dependency-plugin/tree-mojo.html) y [`dependency:analyze`](https://maven.apache.org/plugins/maven-dependency-plugin/analyze-mojo.html).
- [Plugin *versions*](https://www.mojohaus.org/versions/versions-maven-plugin/), en inglés.
- [SLF4J con otras bibliotecas de mensajes](https://www.slf4j.org/legacy.html), en inglés.
- Comprobado con Maven 3.10.3 y el JDK 25: las órdenes, sus salidas y los mensajes de error.

</details>
