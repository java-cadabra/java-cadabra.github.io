---
title: "Hacia Maven 4"
description: "Qué cambia en Maven 4, qué hace fallar a un proyecto de Maven 3 y cómo probarlo hoy con el wrapper sin dejar la versión estable."
sidebar: {"order": 12, "label": "12 · Hacia Maven 4", "badge": {"text": "Borrador", "variant": "caution"}}
---

<div class="aviso ojo">
<p class="aviso-titulo">Capítulo en borrador</p>

Todavía no está revisado: puede tener errores y cambiar.

</div>

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Si te conviene pasar ya a Maven 4.
- Probarlo en un proyecto sin tocar tu instalación.
- Arreglar lo que Maven 3 perdonaba y Maven 4 no.
- Qué novedades son opcionales, y qué pierdes al usarlas.

</div>

<div class="aviso info">
<p class="aviso-titulo">Estado en diciembre de 2026</p>

Maven 4 todavía no es definitivo. La última versión es la **4.0.0-rc-7**: *RC* es *release candidate*, «candidata a definitiva». Para trabajar, sigue con Maven 3.10. Pero conviene probar tus proyectos con ella, y eso es este capítulo. Mira cuál es la última en la [página de descargas](https://maven.apache.org/download.cgi).

</div>

## Lo primero que hay que saber

- Tu `pom.xml` de siempre **sirve**. Maven 4 sigue entendiendo el modelo 4.0.0.
- Para ejecutarse necesita **Java 17** o posterior. Puedes seguir compilando para versiones anteriores.
- Lo que publiques lo puede usar cualquiera, también con Maven 3.
- Hay cosas nuevas que piden otro modelo, el **4.1.0**. Son opcionales.

## El camino

<img src="/img/cursos/maven/12-hacia-maven-4/camino.svg" alt="Tres pasos: poner al día el proyecto con Maven 3, probar con Maven 4 sin dejar Maven 3, y pasar a Maven 4" width="450" height="133" loading="lazy" />

*Los dos primeros pasos se pueden hacer hoy. El tercero no tiene vuelta atrás con Maven 3.*

1. **Preparar**, con Maven 3: última versión de los plugins y ni un aviso.
2. **Probar** con Maven 4, arreglando solo lo que siga funcionando en Maven 3.
3. **Migrar**, cuando haya versión definitiva: usar lo nuevo.

## Probarlo sin instalarlo

El *wrapper* del capítulo 01 vale para esto. En una rama aparte:

```bash
mvn wrapper:wrapper -Dmaven=4.0.0-rc-7
./mvnw clean verify
```

`./mvnw` usa Maven 4; `mvn`, el tuyo de siempre. Así comparas los dos en el mismo proyecto.

## Lo que deja de funcionar

Casi todo lo que falla ya era un aviso en Maven 3.

**Las variables `${pom.…}`.** Maven 3 las llamaba *deprecated* («en desuso»). Maven 4 no las conoce:

```text
[ERROR] 'dependencies.dependency.version' for groupId='dev.ejemplo', artifactId='citas', type='jar' must be a valid version but is '${pom.version}'.
```

Se cambian por `${project.…}`.

**Un perfil que no existe.** El aviso del capítulo 08 ahora para la construcción:

```text
[ERROR] The requested profiles [empresa] could not be activated or deactivated because they do not exist.
```

Suele salir de una orden vieja, de un *workflow* o de `.mvn/maven.config`, el archivo donde se guardan opciones que se añaden a todas las órdenes. Bórralo de ahí. Si solo existe en algunos proyectos, márcalo como opcional: `-P?empresa`. Maven 3 lo admite, pero seguirá avisando.

<div class="aviso info">
<p class="aviso-titulo">Las fases <code>pre-</code> y <code>post-</code></p>

En Maven 4, `pre-integration-test` se llama `before:integration-test`, y `post-integration-test`, `after:integration-test`. Los nombres antiguos siguen funcionando. No los cambies todavía: Maven 3 no ejecuta lo que esté enganchado a los nuevos, y no avisa.

</div>

## Que no quede ni un aviso

Maven 4 tiene una opción para eso, `--fail-on-severity`, que para la construcción si hay avisos:

```bash
./mvnw clean verify --fail-on-severity WARN
```

El que sale en casi todos los proyectos es este:

```text
[WARNING] Version not locked for default bindings plugins [maven-clean-plugin, maven-resources-plugin, maven-compiler-plugin, maven-surefire-plugin, maven-jar-plugin], you should define versions in pluginManagement section of your pom.xml or parent
```

Son los plugins que Maven trae puestos. Si no fijas su versión, cambia al cambiar de Maven. Se escriben en el `<pluginManagement>` del padre, y sirve también para Maven 3:

```xml
<build>
    <pluginManagement>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.16.0</version>
            </plugin>
            <!-- y los demás del aviso -->
        </plugins>
    </pluginManagement>
</build>
```

Con Spring Boot ya vienen fijados en su padre.

El otro aviso, `Unable to find the root directory`, se quita creando una carpeta `.mvn` en la raíz del proyecto. Con el *wrapper* ya la tienes.

## mvnup

Maven 4 trae una herramienta que revisa el proyecto, `mvnup`. El *wrapper* la descarga con todo lo demás, en la carpeta `bin` de `~/.m2/wrapper/dists/apache-maven-4.0.0-rc-7/…/`. Lánzala con su ruta completa, desde la carpeta de tu proyecto.

| Orden | Qué hace |
|---|---|
| `mvnup check` | Dice qué cambiaría |
| `mvnup apply` | Lo cambia |

<div class="aviso ojo">
<p class="aviso-titulo"><code>mvnup check</code> no lo ve todo</p>

En un proyecto con `${pom.version}`, que no se puede construir, `mvnup check` termina con `No POMs required modifications`. La prueba de verdad es `./mvnw clean verify`.

</div>

## Lo nuevo, si dejas Maven 3

Con el modelo 4.1.0, un proyecto con módulos queda mucho más corto. El principal:

```xml
<project xmlns="http://maven.apache.org/POM/4.1.0" root="true">
    <modelVersion>4.1.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>agenda</artifactId>
    <version>1.0.0</version>
    <packaging>pom</packaging>

    <subprojects>
        <subproject>citas</subproject>
        <subproject>app</subproject>
    </subprojects>
</project>
```

Y un módulo entero:

```xml
<project xmlns="http://maven.apache.org/POM/4.1.0">
    <parent/>

    <artifactId>app</artifactId>

    <dependencies>
        <dependency>
            <groupId>dev.ejemplo</groupId>
            <artifactId>citas</artifactId>
        </dependency>
    </dependencies>
</project>
```

- Los módulos se llaman **subproyectos**. Si no pones la lista, los busca en las carpetas.
- `<parent/>` vacío toma los datos del `pom.xml` de arriba.
- Entre subproyectos no hace falta la versión.

<div class="aviso ojo">
<p class="aviso-titulo">Con el modelo 4.1.0, Maven 3 ya no sirve</p>

Maven 3 no puede construir ese proyecto: `'modelVersion' of '4.1.0' is newer than the versions supported by this version of Maven`. Antes de cambiarlo, comprueba que tu IDE, tu CI y todo el equipo usan Maven 4.

</div>

Lo que se **publica** es distinto de lo que escribes: Maven 4 crea otro `pom.xml`, en el modelo de siempre, para quien use tu biblioteca. Lo llama *consumer POM*.

## Mejoras que vienen solas

| Antes, en Maven 3 | En Maven 4 |
|---|---|
| `-rf :informes`, que a veces falla | `-r` sigue donde se quedó |
| `deploy` publica módulo a módulo | Publica al final, si todo va bien |
| `${revision}` pide un plugin | Funciona sin él |
| `pre-` y `post-` en pocas fases | `before:` y `after:` en todas |

Y una recomendación de su propia documentación que ya has seguido en este curso: para el día a día, `mvn verify`, no `mvn clean install`.

## Práctica

Una agenda con dos módulos. Maven 3 la construye, con unos avisos que nadie lee. Hay que dejarla lista para Maven 4 sin que deje de funcionar en Maven 3.

- [ ] Descarga el [script que monta el proyecto](/practicas/maven/cap12.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/maven/cap12.sh
  mkdir cap12 && cd cap12 && bash ../cap12.sh
  ```

  En Windows, usa Git Bash. Deja el script fuera de `cap12`.

- [ ] Lanza `mvn clean verify` y lee los avisos: hay dos distintos.
- [ ] Añade el *wrapper* con Maven 4: `mvn wrapper:wrapper -Dmaven=4.0.0-rc-7`. La primera vez que lo uses, lo descarga.
- [ ] Lanza `./mvnw clean verify`. Falla: corrige la variable de `app/pom.xml`.
- [ ] Lánzalo otra vez. Ahora falla por un perfil. Nadie lo ha escrito en la orden: búscalo en `.mvn/maven.config` y quítalo. Era lo único que había, así que puedes borrar el archivo.
- [ ] Ya construye. Lánzalo con `--fail-on-severity WARN` y fija la versión de los cinco plugins que nombra: `clean` 3.5.0, `resources` 3.5.0, `compiler` 3.16.0, `surefire` 3.7.0 y `jar` 3.5.1.
- [ ] Comprueba que sigue funcionando también con Maven 3: `mvn clean verify`, sin avisos.
- [ ] Compara tu proyecto, y lo que escribe el programa, con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Los dos `pom.xml`, sin el perfil, y la prueba con Maven 4:

```bash
rm .mvn/maven.config
cat > app/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>dev.ejemplo</groupId>
        <artifactId>agenda</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>app</artifactId>

    <dependencies>
        <dependency>
            <groupId>dev.ejemplo</groupId>
            <artifactId>citas</artifactId>
            <version>${project.version}</version>
        </dependency>
    </dependencies>
</project>
FIN
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>agenda</artifactId>
    <version>1.0.0</version>
    <packaging>pom</packaging>

    <modules>
        <module>citas</module>
        <module>app</module>
    </modules>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <build>
        <pluginManagement>
            <plugins>
                <plugin>
                    <groupId>org.apache.maven.plugins</groupId>
                    <artifactId>maven-clean-plugin</artifactId>
                    <version>3.5.0</version>
                </plugin>
                <plugin>
                    <groupId>org.apache.maven.plugins</groupId>
                    <artifactId>maven-resources-plugin</artifactId>
                    <version>3.5.0</version>
                </plugin>
                <plugin>
                    <groupId>org.apache.maven.plugins</groupId>
                    <artifactId>maven-compiler-plugin</artifactId>
                    <version>3.16.0</version>
                </plugin>
                <plugin>
                    <groupId>org.apache.maven.plugins</groupId>
                    <artifactId>maven-surefire-plugin</artifactId>
                    <version>3.7.0</version>
                </plugin>
                <plugin>
                    <groupId>org.apache.maven.plugins</groupId>
                    <artifactId>maven-jar-plugin</artifactId>
                    <version>3.5.1</version>
                </plugin>
            </plugins>
        </pluginManagement>
    </build>
</project>
FIN
mvn wrapper:wrapper -Dmaven=4.0.0-rc-7
./mvnw clean verify -fos WARN
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Hay que cambiar el <code>pom.xml</code> para usar Maven 4?</summary>

No. El modelo 4.0.0 sigue valiendo. El 4.1.0 solo hace falta para algunas novedades.

</details>

<details class="aviso pregunta">
<summary>¿Cómo pruebas Maven 4 sin quitar Maven 3?</summary>

Con el *wrapper*: `mvn wrapper:wrapper -Dmaven=…`. `./mvnw` usa Maven 4 y `mvn`, el instalado.

</details>

<details class="aviso pregunta">
<summary>¿Qué pasa en cada versión con un perfil que no existe?</summary>

Maven 3 avisa y sigue. Maven 4 se para, salvo que sea opcional: `-P?nombre`.

</details>

<details class="aviso pregunta">
<summary>¿Por qué hay que fijar la versión de los plugins que Maven trae puestos?</summary>

Porque cada versión de Maven trae las suyas: al cambiar de Maven, el proyecto podría construirse de otra manera.

</details>

<details class="aviso pregunta">
<summary>Pasas al modelo 4.1.0. ¿Quién deja de poder construir el proyecto?</summary>

Cualquiera que use Maven 3. Usar la biblioteca publicada sí se puede, porque se publica con el modelo de siempre.

</details>

## Para la chuleta

<img src="/img/cursos/maven/comunes/12-chuleta.svg" alt="Lo que añade el capítulo 12 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `-Dmaven=4.0.0-rc-7` | Con wrapper:wrapper |
| `${project.version}` | Nunca pom.version |
| `-P?empresa` | Perfil opcional |
| `-fos WARN` | Falla si hay avisos |
| `mvn verify -r` | Sigue donde falló |
| `mvnup check` | Revisa el proyecto |
| `<subprojects>` | Los módulos, en 4.1.0 |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- Documentación de Maven, en inglés: [novedades de Maven 4](https://maven.apache.org/whatsnewinmaven4.html), [pasar a Maven 4](https://maven.apache.org/guides/mini/guide-migration-to-mvn4.html), [`mvnup`](https://maven.apache.org/tools/mvnup.html) y [subproyectos](https://maven.apache.org/guides/mini/guide-multiple-subprojects-4.html).
- Comprobado con Maven 3.10.3, Maven 4.0.0-rc-7 y el JDK 25: las órdenes, sus salidas y los mensajes de error. La publicación al final sale de la documentación.

</details>
