---
title: "Primeros pasos con Lombok"
description: "Qué genera Lombok al compilar, cómo se instala con Maven y en el IDE, y el primer @Getter en una clase de la clínica."
sidebar: {"order": 1, "label": "01 · Primeros pasos con Lombok", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Qué hace Lombok y en qué momento.
- Instalarlo en un proyecto con Java 25, en los dos sitios donde hace falta.
- Qué necesita tu IDE para entenderlo.
- Sustituir los getters de una clase por `@Getter` y ver que siguen ahí.
- Reconocer los errores de una instalación a medias.

</div>

## Qué es Lombok

Lombok es una biblioteca que **escribe por ti el código repetitivo de Java**: getters, setters, `toString()`, constructores… Tú pones una anotación y él añade los métodos al compilar.

En la clínica, `Visita` tiene seis datos y, para leerlos, seis métodos iguales:

```java
public VisitaId getId() {
    return id;
}

public MascotaId getMascotaId() {
    return mascotaId;
}

// …y cuatro más
```

Con Lombok, los seis se quedan en una línea encima de la clase:

```java
@Getter
public class Visita {
```

## Cómo funciona

Lombok trabaja **mientras se compila**. Tu archivo `.java` no cambia: los métodos aparecen en el `.class`.

<pre class="mermaid">flowchart LR
  A[&quot;Visita.java&lt;br&gt;con @Getter&quot;] --&gt; B[&quot;Compilador de Java&lt;br&gt;+ Lombok&quot;]
  B --&gt; C[&quot;Visita.class&lt;br&gt;con getId(), getMotivo()…&quot;]</pre>

*Del código a la clase compilada: los getters no están en tu archivo, pero sí en el resultado.*

<div class="aviso info">
<p class="aviso-titulo">Qué es un procesador de anotaciones</p>

Es un programa que el compilador de Java ejecuta mientras compila, para que lea las anotaciones del código y haga algo con ellas. MapStruct, por ejemplo, es otro: lee `@Mapper` y escribe la clase que convierte un objeto en otro. Spring es distinto: lee `@Service` cuando la aplicación arranca, no al compilar.

</div>

De ahí salen dos consecuencias:

- Para quien usa la clase no hay diferencia: `visita.getMotivo()` se llama igual que antes.
- Lombok solo hace falta **al compilar**. La aplicación no lo necesita para funcionar.

## Instalarlo

Lombok se declara dos veces, y hacen falta las dos: como **dependencia** que solo se usa al compilar, para poder escribir las anotaciones, y como **procesador de anotaciones**, para que el compilador lo ejecute.

<div class="pestanas">

<p class="pestana-titulo">Maven (pom.xml)</p>

En `<dependencies>`:

```xml
<dependency>
    <groupId>org.projectlombok</groupId>
    <artifactId>lombok</artifactId>
    <version>1.18.48</version>
    <scope>provided</scope>
</dependency>
```

En `<build><plugins>`:

```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-compiler-plugin</artifactId>
    <configuration>
        <annotationProcessorPaths>
            <path>
                <groupId>org.projectlombok</groupId>
                <artifactId>lombok</artifactId>
                <version>1.18.48</version>
            </path>
        </annotationProcessorPaths>
    </configuration>
</plugin>
```

<p class="pestana-titulo">Gradle (build.gradle)</p>

Dos líneas para el código y otras dos para los tests:

```groovy
dependencies {
    compileOnly("org.projectlombok:lombok:1.18.48")
    annotationProcessor("org.projectlombok:lombok:1.18.48")

    testCompileOnly("org.projectlombok:lombok:1.18.48")
    testAnnotationProcessor("org.projectlombok:lombok:1.18.48")
}
```

La guía recomienda un plugin que lo hace por ti, `io.freefair.lombok`.

</div>

<!-- /pestañas -->

En Maven, la segunda parte (`annotationProcessorPaths`) es obligatoria desde el JDK 23, y desde el JDK 9 si el proyecto usa módulos (`module-info.java`). La clínica usa Java 25, así que la necesita.

<div class="aviso info">
<p class="aviso-titulo">Qué es el ámbito <code>provided</code></p>

Le dice a Maven que la biblioteca hace falta para compilar, pero que no es parte de lo que se entrega. Es lo que se hacía con la API de servlets en un WAR: se compila con ella y la pone Tomcat. En el caso de Lombok no la pone nadie, porque al ejecutar ya no se usa.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Sin el procesador, el error sale en otra clase</p>

Si te falta la segunda parte, Lombok está en el proyecto pero nadie lo ejecuta. La anotación se acepta, los getters no se generan y el error sale **en otra clase**, la que los usa:

```text
VisitaMapper.java:[13,23] cannot find symbol
  symbol:   method getId()
  location: variable visita of type dev.javacadabra.clinica.dominio.modelo.Visita
```

Cuando veas `cannot find symbol` con un método que debía generar Lombok, mira primero `annotationProcessorPaths`.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Sin la dependencia, el error sale en tu clase</p>

Si lo que falta es la dependencia, el error es otro y sale en tu clase:

```text
Visita.java:[7,14] package lombok does not exist
```

</div>

<div class="aviso ojo">
<p class="aviso-titulo">Al subir de Java, sube también Lombok</p>

Lombok depende mucho de la versión de Java. Con Java 25, la 1.18.36 ni siquiera deja compilar:

```text
Fatal error compiling: java.lang.ExceptionInInitializerError: com.sun.tools.javac.code.TypeTag :: UNKNOWN
```

Se arregla con una versión más reciente. Al subir de Java, sube también Lombok.

</div>

<div class="aviso info">
<p class="aviso-titulo">En Spring Boot</p>

Comprobado en la clínica, con Spring Boot 4.2.0:
- **La versión** de Lombok ya la fija Spring Boot, y es la 1.18.48. Puedes quitar `<version>` en los dos sitios y sigue compilando. Aquí la dejamos escrita, como en la guía.
- **El JAR final** lleva dentro `lombok-1.18.48.jar` aunque la dependencia sea `provided`. No molesta, pero sobra: con `<optional>true</optional>` en la dependencia se queda fuera.
- **Un aviso al compilar**: con Java 25 salen unas líneas `WARNING` que dicen que Lombok usa `sun.misc.Unsafe`. No es un error de tu código y compila igual.

</div>

## El IDE también tiene que saberlo

El IDE analiza el código por su cuenta. Si no entiende Lombok, marca en rojo `visita.getMotivo()` aunque Maven compile bien.

| IDE | Qué hace falta |
|---|---|
| IntelliJ IDEA | Nada o el plugin de Lombok, según la versión |
| VS Code | El Extension Pack for Java |
| Eclipse | Ejecutar `lombok.jar`, que es un instalador |

En IntelliJ, la guía dice que de la 2020.3 a la 2023.1 no hace falta plugin y que en las demás se puede añadir. Búscalo como «Lombok» en `File > Settings > Plugins`.

## Ver lo que ha generado

El JDK trae `javap`, que enseña los métodos de un `.class`. Con `@Getter` en `Visita` y sin ningún getter escrito a mano:

```bash
javap -cp target/classes dev.javacadabra.clinica.dominio.modelo.Visita
```

```text
public class dev.javacadabra.clinica.dominio.modelo.Visita {
  public static dev.javacadabra.clinica.dominio.modelo.Visita programar(…);
  public void cancelar(java.time.LocalDateTime);
  …
  public dev.javacadabra.clinica.dominio.modelo.VisitaId getId();
  public dev.javacadabra.clinica.dominio.modelo.MascotaId getMascotaId();
  public java.lang.String getVeterinario();
  public java.time.LocalDateTime getFechaHora();
  public java.lang.String getMotivo();
  public dev.javacadabra.clinica.dominio.modelo.EstadoVisita getEstado();
}
```

Ahí están los seis. Lombok trae además una herramienta, **delombok**, que escribe el código Java completo con los métodos ya generados; se ve en el capítulo 10.

## Práctica

Vas a instalar Lombok en la clínica y a quitar los seis getters de `Visita`.

- [ ] Clona [clinica-veterinaria](https://github.com/vicente-priego-aviles/clinica-veterinaria-tutoriales), ábrelo y crea tu rama desde la etiqueta `base-1`: `git switch -c tutorial/lombok base-1`.
- [ ] Ejecuta `./mvnw test` antes de tocar nada: 6 tests en verde.
- [ ] Añade al `pom.xml` la dependencia `org.projectlombok:lombok`, versión 1.18.48, con ámbito `provided`.
- [ ] En `Visita` (paquete `dominio.modelo`), pon `@Getter` encima de la clase, con `import lombok.Getter;`, y borra los seis getters. Deja `estaProgramada()`: no es un getter, hace una comparación.
- [ ] Ejecuta `./mvnw test`. Tiene que fallar con `cannot find symbol`: aún falta el procesador de anotaciones.
- [ ] Añade el `maven-compiler-plugin` con Lombok en `annotationProcessorPaths`, dentro de `<build><plugins>`.
- [ ] Vuelve a ejecutar `./mvnw test`: otra vez 6 en verde.
- [ ] Mira los getters generados con el `javap` de arriba.
- [ ] Ejecuta `./mvnw verify`: tiene que compilar y pasar los tests. Después, compara tu código con la solución.
- [ ] Guarda el resultado con un commit en tu rama.

<details class="aviso ejemplo">
<summary>Solución</summary>

En el `pom.xml`, dentro de `<dependencies>`:

```xml
<dependency>
    <groupId>org.projectlombok</groupId>
    <artifactId>lombok</artifactId>
    <version>1.18.48</version>
    <scope>provided</scope>
</dependency>
```

Dentro de `<build><plugins>`, junto al plugin de Spring Boot:

```xml
<plugin>
    <groupId>org.apache.maven.plugins</groupId>
    <artifactId>maven-compiler-plugin</artifactId>
    <configuration>
        <annotationProcessorPaths>
            <path>
                <groupId>org.projectlombok</groupId>
                <artifactId>lombok</artifactId>
                <version>1.18.48</version>
            </path>
        </annotationProcessorPaths>
    </configuration>
</plugin>
```

Y `Visita.java`, donde solo cambia el principio y desaparecen los seis getters del final:

```java
import dev.javacadabra.clinica.dominio.excepcion.VisitaNoPermitidaExcepcion;
import lombok.Getter;

/** Agregado: la cita de una mascota con un veterinario. Apunta a la mascota por su identificador. */
@Getter
public class Visita {

    private final VisitaId id;
    private final MascotaId mascotaId;
    private final String veterinario;
    private final LocalDateTime fechaHora;
    private final String motivo;
    private EstadoVisita estado;

    // el constructor, programar, cancelar, estaProgramada, equals, hashCode y toString no cambian
}
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Cuándo trabaja Lombok: al compilar o al arrancar la aplicación?</summary>

Al compilar. Los métodos quedan en el `.class` y la aplicación ya no necesita Lombok.

</details>

<details class="aviso pregunta">
<summary>¿Por qué hay que poner Lombok dos veces en el <code>pom.xml</code>?</summary>

La dependencia permite usar las anotaciones en tu código; `annotationProcessorPaths` hace que el compilador ejecute Lombok. Lo segundo es obligatorio desde el JDK 23.

</details>

<details class="aviso pregunta">
<summary>¿Por qué la dependencia es <code>provided</code>?</summary>

Porque solo hace falta para compilar, no para ejecutar la aplicación.

</details>

<details class="aviso pregunta">
<summary>Maven dice <code>cannot find symbol … method getId()</code> y tu clase tiene <code>@Getter</code>. ¿Qué miras?</summary>

Que Lombok esté en `annotationProcessorPaths`. Si la anotación se acepta pero el método no existe, lo más probable es que nadie esté ejecutando Lombok.

</details>

<details class="aviso pregunta">
<summary>Maven compila, pero el IDE marca los getters en rojo. ¿Qué pasa?</summary>

Que el IDE no entiende Lombok: le falta el plugin o la extensión. El proyecto está bien.

</details>

## Para la chuleta

<img src="/img/cursos/lombok/comunes/01-chuleta.svg" alt="Lo que añade el capítulo 01 a la chuleta" width="700" height="245" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `<scope>provided</scope>` | Solo para compilar |
| `annotationProcessorPaths` | Maven ejecuta Lombok |
| `compileOnly` | Gradle: solo para compilar |
| `annotationProcessor` | Gradle: ejecuta Lombok |
| `javap -cp …` | Enseña lo generado |
| `@Getter class …` | Getters de la clase |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- [Funcionalidades estables](https://projectlombok.org/features/)
- [Maven](https://projectlombok.org/setup/maven)
- [Gradle](https://projectlombok.org/setup/gradle)
- [IntelliJ IDEA](https://projectlombok.org/setup/intellij)
- [Visual Studio Code](https://projectlombok.org/setup/vscode)
- [Eclipse](https://projectlombok.org/setup/eclipse)
- [@Getter y @Setter](https://projectlombok.org/features/GetterSetter)
- [Delombok](https://projectlombok.org/features/delombok)
- Comprobado con Lombok 1.18.48, Java 25 y Spring Boot 4.2.0 en la clínica, porque la documentación no lo dice: los mensajes de error, el fallo de la 1.18.36, el aviso de `Unsafe`, la versión que fija Spring Boot y Lombok dentro del JAR.

</details>
