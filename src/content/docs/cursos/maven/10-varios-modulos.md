---
title: "Varios módulos"
description: "Dividir un proyecto en módulos que se construyen juntos, entender el orden, construir solo una parte y evitar los JAR viejos."
sidebar: {"order": 10, "label": "10 · Varios módulos", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Crear un proyecto con varios módulos.
- En qué orden los construye Maven.
- Construir solo un módulo con lo que necesita.
- Seguir desde donde falló.
- Por qué a veces se usa un JAR viejo, y cómo evitarlo.

</div>

Un proyecto que crece se suele partir en **módulos**: el catálogo por un lado, los informes por otro, la aplicación que los junta. Cada uno es un proyecto de Maven con su `pom.xml`, pero se construyen todos con una orden.

## La lista de módulos

En la carpeta principal va un `pom.xml` de tipo `pom` con la lista:

```xml
<artifactId>biblioteca</artifactId>
<version>1.0.0</version>
<packaging>pom</packaging>

<modules>
    <module>app</module>
    <module>informes</module>
    <module>catalogo</module>
</modules>
```

Cada `<module>` es el nombre de una **carpeta**. Lo normal es que ese mismo `pom.xml` sea también el padre del que heredan (capítulo 09). Son dos cosas distintas que se suelen hacer juntas:

| | Quién lo escribe | Para qué |
|---|---|---|
| `<parent>` | El hijo | Heredar |
| `<modules>` | El de arriba | Construir juntos |

## Un módulo que usa otro

Se pide como cualquier biblioteca. La versión, con una variable, para no tocarla en cada entrega:

```xml
<dependency>
    <groupId>dev.ejemplo</groupId>
    <artifactId>catalogo</artifactId>
    <version>${project.version}</version>
</dependency>
```

## El orden

Al lanzar Maven desde la carpeta principal, lee todos los `pom.xml` y los ordena. A esa parte se la llama ***reactor***:

```text
[INFO] Reactor Build Order:
[INFO] biblioteca                                                         [pom]
[INFO] catalogo                                                           [jar]
[INFO] informes                                                           [jar]
[INFO] app                                                                [jar]
```

<img src="/img/cursos/maven/10-varios-modulos/reactor.svg" alt="app necesita informes, e informes necesita catalogo: se construyen al revés, empezando por catalogo" width="560" height="131" loading="lazy" />

*Primero, lo que otros necesitan. El orden de la lista da igual, salvo en los empates.*

Si dos módulos se necesitan el uno al otro, no hay orden posible, y Maven se para:

```text
[ERROR] The projects in the reactor contain a cyclic reference: …
```

Se arregla sacando lo que comparten a un tercer módulo.

<div class="aviso ojo">
<p class="aviso-titulo">Una carpeta no es un módulo hasta que está en la lista</p>

Una carpeta con su `pom.xml` no es un módulo hasta que está en la lista. Si falta, Maven no la construye. Y si otro módulo la necesita, la busca en internet:

```text
[ERROR] Could not find artifact dev.ejemplo:informes:jar:1.0.0 in central (https://repo.maven.apache.org/maven2)
```

Cuando el `groupId` que no encuentra es **el tuyo**, no es un problema de conexión: falta un módulo en la lista o en la orden.

</div>

## Construir solo una parte

Con muchos módulos, construirlo todo tarda. Siempre desde la carpeta principal:

| Orden | Qué construye |
|---|---|
| `mvn verify -pl app -am` | `app` y lo que necesita |
| `mvn verify -pl catalogo -amd` | `catalogo` y quien lo usa |
| `mvn verify -pl '!app'` | Todo menos `app` |

`-pl` viene de *project list*; `-am`, de *also make* («haz también»); `-amd`, de *also make dependents* («y los que dependen de él»).

`-am` es la de cada día. La de `-amd` sirve al cambiar algo que otros usan: dice si has roto a alguien.

## La trampa de install

Sin `-am`, `mvn verify -pl app` falla, porque nadie ha construido `informes`. Mucha gente lo arregla con `mvn install`, que copia los módulos a `~/.m2`. Funciona… hasta que cambias `informes`:

<img src="/img/cursos/maven/10-varios-modulos/install.svg" alt="Con -pl app se usa el JAR viejo de ~/.m2; con -am se construye el actual" width="430" height="242" loading="lazy" />

*Has cambiado el código, y el programa sigue haciendo lo de antes.*

Maven no avisa: usa el JAR que encuentra, el de la última vez que instalaste. Por eso, en un proyecto con módulos, acostúmbrate a `mvn verify` con `-am`, y deja `install` para cuando otro proyecto, de fuera, necesite el tuyo.

<div class="aviso consejo">
<p class="aviso-titulo">Si ya te ha pasado</p>

Borra la carpeta de tu proyecto en `~/.m2/repository` (la de tu `groupId`) y vuelve a construir. Lo que estaba escondido saldrá como error.

</div>

## Cuando uno falla

Maven se para, y los que faltan salen como `SKIPPED`:

```text
[INFO] catalogo ........................................... SUCCESS [  0.789 s]
[ERROR] informes ........................................... FAILURE [  0.042 s]
[INFO] app ................................................ SKIPPED
…
[ERROR]   mvn <args> -rf :informes
```

Al final propone seguir desde ahí con `-rf` (*resume from*). En Maven 3 no siempre funciona: se salta `catalogo`, y si no está instalado no lo encuentra. Es más seguro repetir la orden, o usar `-pl informes -am`. En Maven 4 está arreglado (capítulo 12).

| Opción | Qué hace |
|---|---|
| `--fail-at-end` | Sigue con los que no dependan del que falla |
| `-T 1C` | Varios a la vez: uno por núcleo |

<div class="aviso info">
<p class="aviso-titulo">Un test de un solo módulo</p>

`mvn test -pl app -am -Dtest=PedidoTest` falla en los otros módulos, porque no tienen ese test. Añade `-Dsurefire.failIfNoSpecifiedTests=false`.

</div>

## ¿Módulos o carpetas?

Un módulo obliga a decir de qué depende, y el compilador lo vigila: `catalogo` no puede usar nada de `app`. A cambio, son más archivos y más tiempo. Si solo quieres ordenar el código, bastan los paquetes de Java.

## Práctica

Una biblioteca en tres módulos: `catalogo` tiene los libros, `informes` cuenta páginas y `app` lo enseña. Los tres tienen su código, pero no se construyen juntos.

- [ ] Descarga el [script que monta el proyecto](/practicas/maven/cap10.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/maven/cap10.sh
  mkdir cap10 && cd cap10 && bash ../cap10.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap10`.

- [ ] Lanza `mvn clean verify` desde la carpeta principal. Maven busca `informes` en internet: mira la lista de módulos.
- [ ] Añádelo y repite. Ahora falla al compilar `informes`: usa una clase de otro módulo y no lo dice.
- [ ] Añade la dependencia que falta, con `${project.version}`.
- [ ] Lanza otra vez. Mira el orden en `Reactor Build Order` y compáralo con el de tu lista.
- [ ] Prueba `mvn verify -pl app`, que falla, y después añade lo que hace falta para que construya también lo que necesita.
- [ ] Escribe en `respuestas.txt` qué módulo con código se construye primero y la orden del paso anterior:

  ```text
  primero: …
  solo-app: mvn …
  ```

- [ ] Ejecuta el programa. Tiene que escribir `2 libros, 600 páginas`:

  ```bash
  java -cp app/target/classes:informes/target/classes:catalogo/target/classes dev.ejemplo.app.App
  ```

  En Windows, separa las carpetas con `;` y pon la lista entre comillas.
- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Los dos `pom.xml` que cambian, las pruebas y las respuestas:

```bash
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>biblioteca</artifactId>
    <version>1.0.0</version>
    <packaging>pom</packaging>

    <modules>
        <module>app</module>
        <module>informes</module>
        <module>catalogo</module>
    </modules>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>
</project>
FIN
cat > informes/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>dev.ejemplo</groupId>
        <artifactId>biblioteca</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>informes</artifactId>

    <dependencies>
        <dependency>
            <groupId>dev.ejemplo</groupId>
            <artifactId>catalogo</artifactId>
            <version>${project.version}</version>
        </dependency>
    </dependencies>
</project>
FIN
mvn clean verify
java -cp app/target/classes:informes/target/classes:catalogo/target/classes dev.ejemplo.app.App
cat > respuestas.txt <<'FIN'
primero: catalogo
solo-app: mvn verify -pl app -am
FIN
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>&lt;parent&gt;</code> y <code>&lt;modules&gt;</code>?</summary>

`<parent>` lo escribe el hijo, para heredar. `<modules>` lo escribe el de arriba, para construirlos juntos.

</details>

<details class="aviso pregunta">
<summary>Escribes los módulos en otro orden. ¿Cambia algo?</summary>

Casi nunca: Maven los ordena según quién necesita a quién.

</details>

<details class="aviso pregunta">
<summary>Maven no encuentra en Central un artefacto con tu propio <code>groupId</code>. ¿Qué ha pasado?</summary>

Es un módulo tuyo que no se está construyendo: falta en `<modules>`, o falta `-am` en la orden.

</details>

<details class="aviso pregunta">
<summary>Has corregido un error en <code>informes</code>, lanzas <code>mvn verify -pl app</code> y sigue saliendo. ¿Por qué?</summary>

Porque usa el JAR de `informes` que instalaste hace tiempo en `~/.m2`. Con `-am` lo construye de nuevo.

</details>

<details class="aviso pregunta">
<summary>Cambias <code>catalogo</code> y quieres saber si has roto a alguien. ¿Qué orden usas?</summary>

`mvn verify -pl catalogo -amd`.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/10-chuleta.svg" alt="Lo que añade el capítulo 10 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `<modules>` | Los que van juntos |
| `${project.version}` | Versión entre módulos |
| `-pl app -am` | Uno y lo que necesita |
| `-pl catalogo -amd` | Uno y quien lo usa |
| `-rf :informes` | Sigue desde ese |
| `--fail-at-end` | No para al primer fallo |
| `-T 1C` | Varios a la vez |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Maven, en inglés: [varios módulos](https://maven.apache.org/guides/mini/guide-multiple-modules.html), [módulos en el POM](https://maven.apache.org/pom.html#Aggregation) y [opciones de la línea de órdenes](https://maven.apache.org/ref/3.10.3/maven-embedder/cli.html).
- Comprobado con Maven 3.10.3 y el JDK 25: las órdenes, sus salidas y los mensajes de error.

</details>
