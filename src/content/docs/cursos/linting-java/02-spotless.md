---
title: "Spotless: formato sin discusiones"
description: "Dejar que Spotless y google-java-format coloquen el código: comprobarlo en el build, corregirlo con una orden y aplicarlo a un proyecto que ya existe sin estropear su historial."
sidebar: {"order": 2, "label": "02 · Spotless: formato sin discusiones"}
---

<div class="aviso resumen">
<p class="aviso-titulo">Al terminar sabrás</p>

- Por qué el formato lo tiene que decidir un programa.
- Hacer que el build falle si el código está mal colocado, y arreglarlo con una orden.
- Proteger un trozo que has colocado a mano.
- Aplicar el formato a un proyecto que ya existe sin estropear su historial.
- Qué no arregla un formateador.

</div>

## Cambiar un número, tocar 39 líneas

El ejemplo de este capítulo es **la agenda de la clínica veterinaria**: apunta las citas de cada mascota y suma sus minutos. Es también el proyecto de la práctica, y tiene tres clases:

| Clase | Qué hace |
|---|---|
| `Cita` | Una cita: mascota, hora y minutos |
| `Agenda` | Apunta las citas y suma los minutos de una mascota |
| `Turnos` | Una tabla con los huecos de cada día |

Funciona bien. Al ejecutarla sale esto:

```text
Misu: 35 minutos
Huecos del lunes: 14
```

La empezó Marta. Así escribió el método que apunta una cita, que no puede durar más de 60 minutos:

```java
    public void apuntar(Cita cita) {
        if (cita.minutos() > 60) throw new IllegalArgumentException("Demasiado larga");
        citas.add(cita);
    }
```

Después, Luis bajó el máximo a 45. Un número. Pero su editor coloca el código de otra manera, y al guardar recolocó el archivo entero:

```java
  public void apuntar( Cita cita )
  {
    if (cita.minutos()>45) throw new IllegalArgumentException("Demasiado larga");
    citas.add( cita );
  }
```

Git lo cuenta así:

```text
 src/main/java/dev/ejemplo/clinica/Agenda.java | 39 ++++++++++++++-------------
 1 file changed, 21 insertions(+), 18 deletions(-)
```

Quien revise ese cambio tiene que encontrar un número entre 39 líneas. Y mañana Marta guardará el archivo y lo volverá a dejar a su manera.

Ninguna de las dos formas es mejor. El problema es que haya dos. La solución es que no decida nadie: un programa, el **formateador**, coloca el código siempre igual, lo escriba quien lo escriba.

## Las dos piezas

- **google-java-format** es el formateador: lee una clase y la vuelve a escribir con su estilo. Apenas tiene opciones, y es a propósito: si no hay nada que elegir, no hay nada que discutir.
- **Spotless** es el plugin de Maven que lo ejecuta. También sirve para otros formateadores y otros lenguajes.

En el `pom.xml` de la agenda no hay ningún `<build>`, así que se pega el bloque entero entre `</properties>` y `</project>`:

```xml
    <build>
        <plugins>
            <plugin>
                <groupId>com.diffplug.spotless</groupId>
                <artifactId>spotless-maven-plugin</artifactId>
                <version>3.12.0</version>
                <configuration>
                    <java>
                        <googleJavaFormat>
                            <version>2.0.0</version>
                            <style>AOSP</style>
                        </googleJavaFormat>
                    </java>
                </configuration>
                <executions>
                    <execution>
                        <goals>
                            <goal>check</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
        </plugins>
    </build>
```

La única decisión es el estilo, que se escribe en `<style>`:

| Estilo | Espacios por nivel |
|---|---|
| `GOOGLE` (por defecto) | 2 |
| `AOSP` | 4 |

`AOSP` es el estilo de Android. Es el que más se parece a lo que hacen los IDE de Java si no los configuras.

## Comprobar y corregir

Spotless tiene dos *goals*, y hacen cosas distintas:

| Orden | Qué hace |
|---|---|
| `mvn spotless:check` | Mira, y falla si algo está mal colocado. No toca nada |
| `mvn spotless:apply` | Recoloca los archivos |

Con el `<execution>` de arriba, `check` se ejecuta solo en la fase `verify`. Con el código tal como está, `mvn clean verify` falla y enseña qué cambiaría:

```text
[ERROR] … The following files had format violations:
[ERROR]     src/main/java/dev/ejemplo/clinica/Cita.java
[ERROR]         @@ -2,6 +2,7 @@
…
[ERROR]         -\tpublic·String·resumen()·{
[ERROR]         -\t\treturn·hora·+·"·"·+·mascota·+·"·("·+·minutos·+·"·min)";·}
[ERROR]         +····public·String·resumen()·{
[ERROR]         +········return·hora·+·"·"·+·mascota·+·"·("·+·minutos·+·"·min)";
[ERROR]         +····}
…
[ERROR] Run 'mvn spotless:apply' to fix these violations.
```

Las líneas con `-` son las tuyas; las que llevan `+`, como deberían quedar. Los espacios se ven como `·` y los tabuladores como `\t`, porque muchas veces la diferencia es solo esa.

No hay que arreglar nada a mano. El propio mensaje de error lo dice en su última línea, `Run 'mvn spotless:apply' to fix these violations`: ejecuta `mvn spotless:apply` para corregirlo. Hazlo:

```bash
mvn spotless:apply
```

Y responde que ha corregido los tres archivos:

```text
[INFO] Spotless.Java is keeping 3 files clean - 3 were changed to be clean, 0 were already clean, …
```

El método de Luis queda ahora así, y quedaría igual si lo hubiera escrito Marta:

```java
    public void apuntar(Cita cita) {
        if (cita.minutos() > 45) throw new IllegalArgumentException("Demasiado larga");
        citas.add(cita);
    }
```

También ha ordenado los `import` y ha borrado el de `java.util.Map`, que no usaba nadie.

<div class="aviso ojo">
<p class="aviso-titulo">Con <code>mvn test</code> no se comprueba el formato</p>

Maven trabaja por fases, siempre en el mismo orden, y se para en la que le pides. Estas son las principales:

`compile` → `test` → `package` → `verify` → `install`

Spotless ejecuta `check` en `verify`. Si lanzas `mvn compile` o `mvn test`, Maven se para antes de llegar y sale `BUILD SUCCESS`, aunque el código esté mal colocado. Ese mensaje solo dice que ha ido bien lo que se ha ejecutado.

Antes de subir tus cambios, lanza `mvn verify`, que pasa por todas las fases anteriores y comprueba también el formato. Si solo quieres mirar el formato, `mvn spotless:check`.

</div>

<div class="aviso info">
<p class="aviso-titulo">El aviso de <code>sun.misc.Unsafe</code></p>

Con Java 25 salen varias líneas `WARNING: … sun.misc.Unsafe …`. Vienen de Spotless, no de tu código, y no paran el build.

</div>

## Proteger un trozo

La clase `Turnos` lleva una tabla con las columnas alineadas a mano:

```java
    static final int[][] HUECOS = {
        // lun  mar  mié  jue  vie
        {   8,   8,   6,   8,   4 },  // mañana
        {   6,   6,  10,   6,   0 },  // tarde
    };
```

El formateador le quita los espacios que sobran, y las columnas se pierden:

```java
        {8, 8, 6, 8, 4}, // mañana
        {6, 6, 10, 6, 0}, // tarde
```

Para que no la toque, hacen falta dos cosas. Una, activar la opción en el `pom.xml`, dentro de `<java>` y antes de `<googleJavaFormat>`:

```xml
<toggleOffOn/>
```

Otra, marcar el trozo con dos comentarios:

```java
    // spotless:off
    static final int[][] HUECOS = {
        // lun  mar  mié  jue  vie
        {   8,   8,   6,   8,   4 },  // mañana
        {   6,   6,  10,   6,   0 },  // tarde
    };
    // spotless:on
```

<div class="aviso ojo">
<p class="aviso-titulo">Los comentarios solos no hacen nada</p>

Sin `<toggleOffOn/>`, Spotless los trata como cualquier otro comentario, recoloca la tabla y no avisa.

</div>

Úsalo solo cuando alinear a mano ayude a leer, como en una tabla o una matriz. Si cada persona protege los trozos que prefiere a su manera, el código vuelve a tener varios estilos, que es justo lo que querías evitar.

## En un proyecto que ya existe

La primera vez, `apply` toca casi todos los archivos. Si lo mezclas con otros cambios, nadie podrá revisarlos. Hazlo en tres commits:

<img src="/img/cursos/linting-java/02-spotless/tres-commits.svg" alt="Tres commits: la configuración de Spotless, solo el formato, y el archivo que lo apunta" width="690" height="119" loading="lazy" />

*El segundo commit no se revisa línea a línea: lo ha hecho un programa.*

1. **Configuración**: el plugin en el `pom.xml` y los comentarios `// spotless:off` y `// spotless:on` en los trozos que quieras proteger. Van antes que el formato; si no, el siguiente paso los recolocaría.
2. **Solo formato**: lo que cambie `mvn spotless:apply`, sin tocar nada a mano.
3. **Apuntarlo**: un archivo que le dice a Git qué commit es el del formato. Se explica a continuación.

Queda un problema. `git blame` dice quién escribió cada línea, y ahora dirá que casi todo lo escribió quien pasó el formateador:

```text
7b5e1f7f (Ana       2026-12-28 …  6)         return hora + " " + mascota + " (" + minutos + " min)";
```

Para eso está el tercer commit: un archivo, `.git-blame-ignore-revs`, con el identificador completo del commit de formato. Se crea justo después de hacer ese commit:

```bash
git rev-parse HEAD > .git-blame-ignore-revs
```

<div class="aviso info">
<p class="aviso-titulo">Qué hace <code>git rev-parse HEAD</code></p>

Cada commit tiene un identificador de 40 caracteres. `git log --oneline` solo enseña el principio, como `6427055`. En este archivo tiene que ir entero: con el corto, `git blame` falla con `invalid object name`.

`git rev-parse` recibe un nombre y escribe el identificador completo del commit al que se refiere. `HEAD` es el commit en el que estás, que ahora es el del formato:

```text
642705517d44e3e6402c15077fbfc21785e447ce
```

El tuyo será otro. Con `>`, ese texto se guarda en el archivo en lugar de salir en la pantalla. Si el archivo ya existía, lo sustituye: para añadir otro commit más adelante, usa `>>`.

Si ya has hecho otro commit después, `HEAD` ya no es el del formato. Búscalo con `git log --oneline` y pon su identificador corto en lugar de `HEAD`: `git rev-parse 6427055 > .git-blame-ignore-revs`.

</div>

Y se le dice a Git que lo use. Esta orden la lanza cada persona una vez, en su copia del proyecto:

```bash
git config blame.ignoreRevsFile .git-blame-ignore-revs
```

La línea vuelve a ser de quien la escribió:

```text
^b769efe (Marta Gil 2026-12-28 …  6)         return hora + " " + mascota + " (" + minutos + " min)";
```

GitHub lee ese archivo sin configurar nada, siempre que se llame así y esté en la raíz.

Elige un buen momento para el commit de formato: si hay ramas abiertas, choca con todas. Mejor cuando haya pocas.

<div class="aviso info">
<p class="aviso-titulo">¿Y si son miles de archivos?</p>

Cambiarlos todos de golpe puede no ser buena idea: es un commit enorme y choca con el trabajo de todo el equipo. La alternativa es **ir poco a poco**: Spotless solo mira los archivos que tú has tocado y deja los demás como están.

Se activa con `<ratchetFrom>`, en la configuración del plugin:

```xml
<configuration>
    <ratchetFrom>origin/main</ratchetFrom>
    <java>
        <!-- lo de antes -->
    </java>
</configuration>
```

`origin/main` es la rama `main` del servidor, tal como la descargaste por última vez. Spotless compara tu carpeta con ella. Si en un proyecto de 3000 archivos cambias dos, `check` y `apply` solo miran esos dos.

- **Se recoloca el archivo entero**, no solo las líneas que has cambiado.
- Los archivos que nadie toca se quedan con el formato antiguo. Es normal: se arreglan el día que alguien trabaje en ellos.
- No hay un gran commit de formato, así que tampoco hace falta `.git-blame-ignore-revs`. A cambio, en cada archivo se mezclan una vez tus cambios y el formato.

</div>

<div class="aviso ojo">
<p class="aviso-titulo">En tu ordenador funciona y en el servidor falla con <code>No such reference &#x27;origin/main&#x27;</code></p>

Muchos equipos tienen un **servidor de integración**, como GitHub Actions: cada vez que alguien sube cambios, descarga el proyecto en una máquina limpia y lanza `mvn verify`.

Para ir más rápido, ese servidor no descarga todo el historial, sino solo el commit que va a comprobar. Tu ordenador tiene `origin/main` porque clonaste el proyecto entero; el servidor, no. Spotless no tiene con qué comparar y se para:

```text
No such reference 'origin/main'
```

La solución es pedirle que lo descargue todo. En GitHub Actions, con `fetch-depth: 0` en el paso que descarga el proyecto:

```yaml
- uses: actions/checkout@v7
  with:
    fetch-depth: 0
```

</div>

## Lo que un formateador no arregla

Coloca el código, pero no opina sobre él. En la agenda ha dejado igual:

- El `if` sin llaves, en una sola línea.
- El `60` o el `45` escritos a pelo, sin una constante que diga qué son.
- Los nombres. Una clase `agenda2` o un método `Hacer_Cosas` seguirían así.

De eso se encarga la siguiente herramienta, Checkstyle, en el capítulo 03. Como el formato ya está resuelto, allí no hará falta ni una regla de espacios.

## Práctica

La agenda de la clínica, en un repositorio de Git con dos commits: el de Marta y el de Luis. La dejarás con un solo formato y sin perder quién escribió qué.

- [ ] Descarga el [script que monta el proyecto](/practicas/linting-java/cap02.sh), échale un vistazo y lánzalo dentro de una carpeta nueva y vacía:

  ```bash
  curl -fLO https://java-cadabra.github.io/practicas/linting-java/cap02.sh
  mkdir cap02 && cd cap02 && bash ../cap02.sh
  ```

  Hace falta Git, con tu nombre y tu correo configurados. En Windows, usa Git Bash. Deja el script fuera de `cap02`.

- [ ] Mira los dos commits del proyecto, el de Marta y, encima, el de Luis:

  ```bash
  git log --oneline
  ```

- [ ] Mira lo que cambió Luis. `git show` enseña **solo el último commit**, que es el suyo. Busca, entre tanto cambio de espacios, el único número que ha cambiado:

  ```bash
  git show
  ```

  Si no cabe en la pantalla, se avanza con `Espacio` y se sale con `q`. `(END)` quiere decir que has llegado al final.

- [ ] Añade Spotless al `pom.xml`, con el estilo `AOSP`, y comprueba que el build falla:

  ```bash
  mvn clean verify
  ```

- [ ] Protege la tabla de `Turnos` **antes** de aplicar el formato: `<toggleOffOn/>` y los dos comentarios.
- [ ] Haz el primer commit, con el `pom.xml` y `Turnos.java`.
- [ ] Aplica el formato. Mira con `git diff` que la tabla sigue igual, y haz el segundo commit, solo con eso:

  ```bash
  mvn spotless:apply
  ```

- [ ] Mira de quién dice Git que es `Cita`:

  ```bash
  git blame src/main/java/dev/ejemplo/clinica/Cita.java
  ```

- [ ] Crea `.git-blame-ignore-revs` con el identificador del segundo commit, haz el tercero y configura `blame.ignoreRevsFile`. Es un archivo nuevo, así que necesita `git add` antes: `git commit -a` solo recoge los que Git ya conoce. Repite `git blame`: vuelve a salir Marta.
- [ ] Descoloca una línea, lanza `mvn verify` para ver cómo falla y arréglalo con `mvn spotless:apply`.
- [ ] Comprueba que Maven termina con `BUILD SUCCESS` y que el programa escribe lo que se pide. Después, compara tu proyecto con la solución.
<details class="aviso ejemplo">
<summary>Solución</summary>

Copia y pega cada bloque en la terminal, en orden y dentro de `cap02`.

El `pom.xml`, con Spotless:

```bash
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>clinica</artifactId>
    <version>1.0-SNAPSHOT</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <build>
        <plugins>
            <plugin>
                <groupId>com.diffplug.spotless</groupId>
                <artifactId>spotless-maven-plugin</artifactId>
                <version>3.12.0</version>
                <configuration>
                    <java>
                        <toggleOffOn/>
                        <googleJavaFormat>
                            <version>2.0.0</version>
                            <style>AOSP</style>
                        </googleJavaFormat>
                    </java>
                </configuration>
                <executions>
                    <execution>
                        <goals>
                            <goal>check</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
        </plugins>
    </build>
</project>
FIN
```

La tabla de `Turnos`, protegida:

```bash
cat > src/main/java/dev/ejemplo/clinica/Turnos.java <<'FIN'
package dev.ejemplo.clinica;

public class Turnos {

    // spotless:off
    static final int[][] HUECOS = {
        // lun  mar  mié  jue  vie
        {   8,   8,   6,   8,   4 },  // mañana
        {   6,   6,  10,   6,   0 },  // tarde
    };
    // spotless:on

    static int delDia(int dia) {
        return HUECOS[0][dia] + HUECOS[1][dia];
    }
}
FIN
```

Primer commit, con la configuración:

```bash
git commit -am "Spotless revisa el formato"
```

Aplica el formato:

```bash
mvn spotless:apply
```

Segundo commit, solo con el formato:

```bash
git commit -am "Aplicar el formato, sin más cambios"
```

Apunta ese commit para que `git blame` se lo salte:

```bash
git rev-parse HEAD > .git-blame-ignore-revs
```

Añade el archivo:

```bash
git add .git-blame-ignore-revs
```

Tercer commit:

```bash
git commit -m "git blame se salta el commit de formato"
```

Dile a Git que use ese archivo:

```bash
git config blame.ignoreRevsFile .git-blame-ignore-revs
```

Comprueba que todo pasa:

```bash
mvn clean verify
```

</details>

## Repaso

<details class="aviso pregunta">
<summary>¿Por qué es un problema que cada uno coloque el código a su manera?</summary>

Porque los cambios de verdad se pierden entre los de formato: cuesta revisarlos, y el historial se llena de ruido.

</details>

<details class="aviso pregunta">
<summary>¿Qué diferencia hay entre <code>spotless:check</code> y <code>spotless:apply</code>?</summary>

`check` mira y falla si algo está mal colocado. `apply` lo recoloca.

</details>

<details class="aviso pregunta">
<summary><code>mvn test</code> sale en verde y <code>mvn verify</code> falla por el formato. ¿Por qué?</summary>

Porque `check` está enganchado a la fase `verify`, que va después de `test`.

</details>

<details class="aviso pregunta">
<summary>Has puesto <code>// spotless:off</code> y Spotless ha recolocado el trozo igualmente. ¿Qué falta?</summary>

`<toggleOffOn/>` en el `pom.xml`. Sin él, son comentarios normales.

</details>

<details class="aviso pregunta">
<summary>¿Por qué el formato va solo en su commit?</summary>

Para poder revisar los demás cambios sin ruido, y para que `git blame` pueda saltárselo con `.git-blame-ignore-revs`.

</details>

<details class="aviso pregunta">
<summary>¿El formateador pone las llaves que faltan en un <code>if</code>?</summary>

No. Coloca lo que hay. Exigir las llaves es cosa de Checkstyle.

</details>

## Para la chuleta

<img src="/img/cursos/linting-java/02-spotless/chuleta.svg" alt="Lo que añade el capítulo 02 a la chuleta" width="700" height="290" loading="lazy" />

| Entrada | Qué hace |
|---|---|
| `mvn spotless:check` | Falla si está mal colocado |
| `mvn spotless:apply` | Lo recoloca |
| `<style>AOSP` | Cuatro espacios |
| `<toggleOffOn/>` | Permite proteger un trozo |
| `// spotless:off` | No tocar hasta on |
| `<ratchetFrom>` | Solo lo que ha cambiado |
| `.git-blame-ignore-revs` | Commits que blame salta |

## Fuentes

<details class="aviso cita">
<summary>Fuentes</summary>

- En inglés: [Spotless para Maven](https://github.com/diffplug/spotless/tree/main/plugin-maven), [google-java-format](https://github.com/google/google-java-format), [`git blame`](https://git-scm.com/docs/git-blame) y [cómo usa GitHub `.git-blame-ignore-revs`](https://docs.github.com/en/repositories/working-with-files/using-files/viewing-and-understanding-files).
- Comprobado con el JDK 25, Maven 3.10.3, Spotless 3.12.0 y google-java-format 2.0.0: las órdenes, sus salidas y los mensajes. Lo de GitHub y lo del servidor de integración sale de su documentación: no se ha probado.

</details>
