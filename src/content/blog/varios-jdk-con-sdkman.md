---
titulo: "Varios JDK en la misma máquina con SDKMAN"
descripcion: "Un proyecto en Java 25, otro en 21 y alguno antiguo en 17. Con SDKMAN cada uno usa su JDK sin tocar JAVA_HOME a mano."
fecha: 2026-12-15
etiquetas: ["java", "sdkman", "herramientas"]
borrador: false
cabecera: "/img/blog/varios-jdk-con-sdkman/cabecera-varios-jdk.svg"
compartir: "/img/blog/varios-jdk-con-sdkman/cabecera-varios-jdk.png"
---

Es normal tener a la vez un proyecto nuevo en Java 25, otro en Java 21 y alguno antiguo que sigue en 17. Cambiar `JAVA_HOME` y el `PATH` a mano cada vez que salto de uno a otro es la forma más rápida de compilar con el JDK equivocado sin darme cuenta.

## Qué es SDKMAN

[SDKMAN!](https://sdkman.io/) es un gestor de versiones para herramientas de la JVM: Java, Maven, Gradle, la CLI de Spring Boot, JMeter… Instala cada versión en tu carpeta personal, sin permisos de administrador, y cambia de una a otra con un comando. Funciona en Linux y macOS con Bash o Zsh; en Windows no se instala de forma nativa, pero va bien dentro de WSL o, con algún tropiezo, en Git Bash.

<a class="ampliar" href="/img/blog/varios-jdk-con-sdkman/sdkman-logo.svg"><img src="/img/blog/varios-jdk-con-sdkman/sdkman-logo.svg" alt="Logo de SDKMAN!" width="280" height="163" loading="lazy" /></a>

## Instalarlo

```shell
curl -s "https://get.sdkman.io" | bash
```

El instalador necesita `zip` y `unzip`. Si no los tienes, se para con un «Looking for zip... Not found.»: instálalos con el gestor de paquetes de tu sistema y vuelve a lanzarlo. Al terminar, abre una terminal nueva (o ejecuta `source "$HOME/.sdkman/bin/sdkman-init.sh"`) y comprueba que responde:

```shell
sdk version
```

## Instalar un JDK

`sdk list java` enseña todas las distribuciones con su identificador: la versión y, detrás, un sufijo con el proveedor (`tem` es Eclipse Temurin; `graalce`, GraalVM Community). Ese identificador es lo que se pasa a los demás comandos:

```shell
sdk install java 25.0.5.1+2-tem
sdk install java 21.0.13.1+2-tem
```

<div class="aviso consejo">
<p class="aviso-titulo">Copia el identificador de la lista</p>

Los identificadores cambian con cada actualización del JDK. Los de arriba son los de hoy: antes de instalar, búscalos en `sdk list java`. En esa lista, `+` marca lo que ya tienes instalado y `>` lo que estás usando.

</div>

## Cambiar de versión

```shell
sdk use java 21.0.13.1+2-tem      # solo en esta terminal
sdk default java 25.0.5.1+2-tem   # en todas las terminales nuevas
sdk current java                  # cuál estoy usando
```

La diferencia importa: `use` es para probar algo un momento y `default` es la versión con la que arranca cada terminal.

## Una versión por proyecto

Lo que de verdad me ahorra errores es el archivo `.sdkmanrc`. En la raíz del proyecto:

```shell
sdk env init
```

Crea un `.sdkmanrc` con el JDK que estés usando, en formato `clave=valor`. Se pueden añadir más herramientas, una por línea:

```properties
java=25.0.5.1+2-tem
maven=3.10.3
```

Desde ese momento, `sdk env` cambia la terminal a esas versiones y `sdk env clear` vuelve a las de siempre. Si te falta alguna, `sdk env install` la instala.

Y se puede automatizar. Con `sdk config` se abre la configuración de SDKMAN; si pones `sdkman_auto_env=true`, cambia de versión solo al entrar con `cd` en una carpeta que tenga `.sdkmanrc`, y vuelve a la predeterminada al salir.

<div class="aviso info">
<p class="aviso-titulo">Súbelo al repositorio</p>

El `.sdkmanrc` es un archivo de texto de dos líneas: vale la pena versionarlo. Quien clone el proyecto solo tiene que ejecutar `sdk env install` para tener exactamente las mismas versiones.

</div>

## No solo Java

Lo mismo sirve para el resto de herramientas:

```shell
sdk install maven
sdk install gradle
sdk install springboot
```

Sin versión, instala la última estable y pregunta si quieres que sea la predeterminada.

## Mantenerlo al día

- `sdk upgrade` dice qué herramientas instaladas tienen una versión más nueva.
- `sdk update` refresca la lista de versiones disponibles, y `sdk selfupdate`, el propio SDKMAN.
- `sdk uninstall java 21.0.13.1+2-tem` borra una versión que ya no usas.
- `sdk home java 25.0.5.1+2-tem` da la carpeta de un JDK, útil para configurar el IDE o un script.

<div class="aviso ojo">
<p class="aviso-titulo">No borres carpetas a mano</p>

Si algo se queda raro, usa `sdk flush`. Borrar a mano carpetas como `~/.sdkman/tmp` rompe SDKMAN.

</div>

## Cuándo no lo uso

En integración continua no hace falta: en GitHub Actions, `actions/setup-java` instala el JDK que pida el flujo, y en un contenedor la imagen ya trae el suyo. SDKMAN es para la máquina donde trabajo, donde conviven proyectos que no se ponen de acuerdo en la versión.
