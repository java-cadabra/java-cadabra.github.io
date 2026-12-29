---
title: "El pom.xml"
description: "Las coordenadas de un proyecto, la versión de Java, las propiedades, las carpetas que espera Maven y todo lo que el pom.xml da por hecho."
sidebar: {"order": 2, "label": "02 · El pom.xml", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Identificar cualquier proyecto con sus tres coordenadas.
- Elegir la versión de Java, y qué pasa si no la eliges.
- Usar propiedades para no repetir valores.
- En qué carpeta va cada cosa.
- Ver lo que Maven usa de verdad, no solo lo que has escrito.

</div>

POM son las siglas de *Project Object Model*, el modelo del proyecto. Es un archivo por proyecto, y casi todo lo que harás en Maven es cambiarlo.

## Las tres coordenadas

Un proyecto se identifica con tres datos. Juntos no se repiten en todo el mundo:

<img src="/img/cursos/maven/02-el-pom/coordenadas.svg" alt="groupId, artifactId y version" width="560" height="168" loading="lazy" />

*Así se escriben en una línea: `dev.ejemplo:inventario:1.0.0`.*

| Dato | Costumbre |
|---|---|
| `groupId` | Un dominio tuyo, al revés: `dev.ejemplo` |
| `artifactId` | Minúsculas y guiones: `servicio-clientes` |
| `version` | Números con puntos: `1.0.0` |

El JAR se llama `artifactId-version.jar`: aquí, `inventario-1.0.0.jar`.

Las tres son obligatorias, salvo que vengan de otro `pom.xml` (capítulo 09). Si falta una, Maven no llega ni a empezar:

```text
[FATAL] 'version' is missing. @ line 1, column 52
```

<div class="aviso info">
<p class="aviso-titulo"><code>SNAPSHOT</code></p>

Una versión que acaba en `-SNAPSHOT` está en desarrollo y puede cambiar: `1.0.0-SNAPSHOT` es lo que hay **antes** de la `1.0.0`. Sin esa palabra, es una versión publicada y ya no debería cambiar nunca.

</div>

## La versión de Java

```xml
<properties>
    <maven.compiler.release>25</maven.compiler.release>
</properties>
```

Con `release`, el compilador usa la sintaxis y las clases de esa versión de Java, aunque tu JDK sea más nuevo. Con Java 25 instalado puedes compilar para la 21, por ejemplo.

<div class="aviso ojo">
<p class="aviso-titulo">Sin indicar la versión, se compila para Java 8</p>

Si no la pones, el plugin que compila usa **Java 8**, aunque tu JDK sea el 25. El código moderno falla. Entre varios `[WARNING]` sobre Java 8 está el error; aquí, por usar un `record`, que es de Java 16:

```text
[ERROR] …/Producto.java:[3,8] records are not supported in -source 8
  (use -source 16 or higher to enable records)
```

</div>

<div class="aviso info">
<p class="aviso-titulo"><code>source</code> y <code>target</code></p>

En proyectos antiguos verás `maven.compiler.source` y `maven.compiler.target`. Esas dos no comprueban si usas una clase que no existía en esa versión de Java; `release` sí. Desde Java 9, usa `release`.

</div>

## Propiedades

Lo que va en `<properties>` son valores con nombre. Algunos los leen los plugins, como `maven.compiler.release`. También puedes inventarte los tuyos, y usarlos con `${…}`:

```xml
<properties>
    <junit.version>6.1.3</junit.version>
</properties>
```

Después, donde haga falta esa versión, se escribe `${junit.version}`. Si cambia, se cambia en un solo sitio. Los datos del proyecto también tienen nombre: `${project.version}` es su versión.

## Las carpetas

Maven no pregunta dónde está el código: lo busca en estas carpetas.

<img src="/img/cursos/maven/02-el-pom/carpetas.svg" alt="Las carpetas de un proyecto Maven" width="690" height="156" loading="lazy" />

*`target` la crea Maven. Las otras tres las creas tú.*

También existe `src/test/resources`, para los archivos que solo usan los tests.

<div class="aviso ojo">
<p class="aviso-titulo">Si el código está en otra carpeta, Maven no avisa</p>

Si el código está en otro sitio, `mvn compile` **no avisa**: no encuentra nada que compilar y dice que todo ha ido bien. Según el caso, escribe esto o `No sources to compile`:

```text
[INFO] Nothing to compile - all classes are up to date.
[INFO] BUILD SUCCESS
```

Con `mvn package` sí hay una pista: `JAR will be empty`. Si dice `BUILD SUCCESS` y en `target/classes` no están tus clases, casi siempre es eso.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">En <code>src/main/java</code>, solo archivos <code>.java</code></p>

En `src/main/java` solo se hace caso a los `.java`. Un `.properties`, un `.sql` o una plantilla que dejes ahí no llega al JAR, y el programa no lo encuentra al ejecutarse. Su sitio es `src/main/resources`.

</div>

Se pueden cambiar las carpetas en el `pom.xml`, pero no lo hagas: quien abra tu proyecto ya sabe dónde está todo, y las herramientas también.

## Lo que no has escrito

¿Cómo puede bastar un `pom.xml` de diez líneas? Porque Maven parte de otro, el **POM de base** (*super POM*), que ya trae las carpetas, Maven Central y el nombre del JAR.

<img src="/img/cursos/maven/02-el-pom/efectivo.svg" alt="El POM efectivo sale del POM de base y del tuyo" width="690" height="240" loading="lazy" />

*Lo que escribes manda sobre los valores por defecto. Maven añade también los plugins de cada tipo de proyecto.*

El resultado es el **POM efectivo**, lo que Maven usa de verdad. Se ve con:

```bash
mvn help:effective-pom
```

Son más de cien líneas. Cuando Maven haga algo que no has pedido, búscalo ahí. Para ver un solo valor:

```bash
mvn help:evaluate -Dexpression=project.build.finalName -q -DforceStdout
```

```text
inventario-1.0.0
```

`-D` da un valor desde la terminal: aquí, qué dato quieres (`expression`) y que lo escriba tal cual (`forceStdout`). `-q` calla todo lo que no sean errores.

<div class="aviso info">
<p class="aviso-titulo">UTF-8 viene de serie desde Maven 3.10</p>

En casi todos los proyectos verás `<project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>`. Con Maven 3.10 ya no hace falta: está en el POM de base. No estorba, y conviene dejarlo si alguien usa una versión anterior.

</div>

## Práctica

Un inventario que no funciona. Tiene cuatro problemas, y al arreglar uno aparece el siguiente. Compila después de cada cambio y lee lo que dice Maven.

- [ ] Descarga el [script que monta el proyecto](/practicas/maven/cap02.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/maven/cap02.sh
  mkdir cap02 && cd cap02 && bash ../cap02.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap02`.

- [ ] Lanza `mvn compile`. Falta un dato en el `pom.xml`: la versión será `1.0.0`.
- [ ] Vuelve a compilar. Dice `BUILD SUCCESS`, pero no ha compilado nada. Pon los dos `.java` en su carpeta y borra `src/java`, que sobra.
- [ ] Compila otra vez. El código usa `record`: elige Java 25 con `maven.compiler.release`.
- [ ] Ejecuta `java -cp target/classes dev.ejemplo.Inventario`. No encuentra un archivo: llévalo a donde toca, compila y vuelve a ejecutarlo. Tiene que decir `Tienda Centro: 18 unidades`.
- [ ] Crea el JAR.
- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Dentro de `cap02`. La primera orden escribe el `pom.xml` entero; también puedes añadir las líneas en el editor:

```bash
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>inventario</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>
</project>
FIN
mv src/java/dev/ejemplo/*.java src/main/java/dev/ejemplo/
rm -r src/java
mkdir -p src/main/resources
mv src/main/java/tienda.properties src/main/resources/
mvn clean package
java -cp target/classes dev.ejemplo.Inventario
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cómo se llama el JAR de <code>dev.ejemplo:pedidos:2.1.0</code>?</summary>

`pedidos-2.1.0.jar`. El `groupId` no sale en el nombre.

</details>

<details class="aviso pregunta">
<summary>Tienes el JDK 25 y Maven dice que no admite <code>record</code>. ¿Por qué?</summary>

Porque falta `maven.compiler.release`, y entonces compila para Java 8.

</details>

<details class="aviso pregunta">
<summary>Maven dice <code>BUILD SUCCESS</code>, pero <code>target/classes</code> está vacía. ¿Qué miras?</summary>

Que el código esté en `src/main/java`.

</details>

<details class="aviso pregunta">
<summary>¿Dónde va un <code>mensajes.properties</code> que usa el programa?</summary>

En `src/main/resources`. En `src/main/java` no llegaría al JAR.

</details>

<details class="aviso pregunta">
<summary>¿Qué enseña <code>mvn help:effective-pom</code>?</summary>

Lo que Maven usa de verdad: tu `pom.xml` y todos los valores por defecto.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/02-chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `groupId` | De quién es |
| `artifactId` | Cómo se llama |
| `1.0.0-SNAPSHOT` | Versión en desarrollo |
| `maven.compiler.release` | Versión de Java |
| `src/main/java` | El código |
| `src/main/resources` | Los demás archivos |
| `mvn help:effective-pom` | Lo que Maven usa |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Maven, en inglés: [introducción al POM](https://maven.apache.org/guides/introduction/introduction-to-the-pom.html), [referencia del POM](https://maven.apache.org/pom.html), [las carpetas](https://maven.apache.org/guides/introduction/introduction-to-the-standard-directory-layout.html), [la versión de Java](https://maven.apache.org/guides/mini/guide-java-target.html), [los nombres](https://maven.apache.org/guides/mini/guide-naming-conventions.html), [el POM de base](https://maven.apache.org/ref/3.10.3/maven-model-builder/super-pom.html), [Help Plugin](https://maven.apache.org/plugins/maven-help-plugin/) y [novedades de la 3.10](https://maven.apache.org/docs/3.10.0/release-notes.html).
- Comprobado con Maven 3.10.3 y el JDK 25: las órdenes, sus salidas y los mensajes de error.

</details>
