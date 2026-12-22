---
titulo: "Un banner de Spring Boot con tu logo a color"
descripcion: "Spring Boot convertía tu logo en un banner de arranque, hasta que la versión 3 lo quitó. Cómo hacerlo hoy, a color, con un programa de Java sin dependencias."
fecha: 2026-12-22
etiquetas: ["java", "spring-boot"]
borrador: false
cabecera: "/img/blog/banner-de-spring-boot-con-tu-logo/cabecera-banner-de-pixeles.svg"
compartir: "/img/blog/banner-de-spring-boot-con-tu-logo/cabecera-banner-de-pixeles.png"
---

Cada vez que arranca una aplicación de Spring Boot, lo primero que sale es su logo en letras. Se puede cambiar por el tuyo, y a color:

<img src="/img/blog/banner-de-spring-boot-con-tu-logo/banner-javacadabra-en-color.png" alt="El logo de JavaCadabra y el nombre, a color, en el arranque de una aplicación con Spring Boot 4.2.1" width="700" height="294" loading="lazy" />

No sirve para nada importante. Pero de un vistazo sabes qué aplicación ha arrancado y con qué versión, y hacerlo es un buen rato.

## El truco que ya no funciona

Desde Spring Boot 1.4, bastaba con una imagen. Dejabas un `banner.png` en `src/main/resources` y Spring Boot lo convertía en letras al arrancar.

Lo he probado con la misma imagen en dos versiones. En la 2.7.18 sale el logo de JavaCadabra. En la 3.0.0 sale el logo de Spring, sin ningún aviso. La [guía de migración a la 3.0](https://github.com/spring-projects/spring-boot/wiki/Spring-Boot-3.0-Migration-Guide) lo explica: los banners de imagen se eliminaron, y `banner.gif`, `banner.jpg` y `banner.png` se ignoran.

Lo que sigue funcionando es el `banner.txt`. Así que <mark>la imagen hay que convertirla antes, una sola vez, y guardar el resultado</mark>.

## Lo que admite banner.txt

Es un archivo de texto en `src/main/resources`, con variables que Spring Boot sustituye al arrancar:

| Variable | Qué pone |
|---|---|
| `${AnsiColor.209}` | Color del texto, de 0 a 255 |
| `${AnsiBackground.231}` | Color del fondo, de 0 a 255 |
| `${AnsiStyle.NORMAL}` | Vuelve al estilo normal |
| `${spring-boot.version}` | Versión de Spring Boot |
| `${application.version}` | Versión de tu aplicación |

También valen las propiedades de la aplicación y las del sistema, como `${java.version}`. Los 256 colores llegaron en la 2.2: antes solo se podían usar los 16 básicos, por su nombre.

## De una imagen a letras

Una letra de terminal es más o menos el doble de alta que de ancha. El carácter `▀` pinta solo su mitad de arriba: si le das un color al texto y otro al fondo, en cada letra caben dos puntos cuadrados. Con 28 letras de ancho y 14 líneas tienes un dibujo de 28 × 28 puntos.

El programa hace tres cosas:

1. Divide la imagen en zonas, una por punto, y se queda con **el color que más se repite** en cada una. Con la media, los bordes de un logo salen borrosos.
2. Busca el color más parecido de la paleta de 256.
3. Escribe cada pareja de puntos con `▀`, `▄`, `█` o un espacio, y sus colores.

<img src="/img/blog/banner-de-spring-boot-con-tu-logo/logo-antes-y-despues.png" alt="A la izquierda, el logo de JavaCadabra original; a la derecha, el mismo logo hecho con 28 letras de ancho y 14 líneas" width="700" height="321" loading="lazy" />

Queda un detalle. Cuando no hay color, Spring Boot quita los códigos y deja solo las letras. Si todo el logo estuviera hecho de bloques, saldría una mancha. Por eso el color más claro se pinta siempre que se puede como fondo de un espacio: sin color desaparece, y queda el trazo. Es el mismo `banner.txt`: Spring Boot decide al arrancar si usa los colores.

<img src="/img/blog/banner-de-spring-boot-con-tu-logo/banner-javacadabra-sin-color.png" alt="El mismo banner sin colores: el logo de JavaCadabra se reconoce por su contorno" width="700" height="294" loading="lazy" />

## Hazlo con tu logo

Necesitas Java 25, porque el programa es un solo archivo sin clase, y un PNG con el fondo transparente. Van mejor los logos de colores planos y pocos detalles.

<details class="aviso ejemplo">
<summary>GeneraBanner.java, completo</summary>

```java
import java.awt.Color;
import java.awt.image.BufferedImage;
import javax.imageio.ImageIO;

static final int TRANSPARENTE = -1;

void main(String[] args) throws Exception {
    if (args.length < 3) {
        IO.println("Uso: java GeneraBanner.java <imagen.png> <columnas> <banner.txt> [rotulo.txt]");
        return;
    }
    var imagen = ImageIO.read(new File(args[0]));
    if (imagen == null) {
        throw new IllegalArgumentException("No es una imagen que Java sepa leer: " + args[0]);
    }
    int columnas = Integer.parseInt(args[1]);
    var rotulo = args.length > 3 ? Files.readAllLines(Path.of(args[3])) : List.<String>of();

    int[][] puntos = reducir(imagen, columnas);
    int papel = colorMasClaro(puntos);
    int filas = puntos.length / 2;
    int primera = Math.max(0, (filas - rotulo.size()) / 2);

    var banner = new StringBuilder("\n");
    for (int fila = 0; fila < filas; fila++) {
        banner.append("  ").append(linea(puntos[2 * fila], puntos[2 * fila + 1], papel));
        int i = fila - primera;
        if (i >= 0 && i < rotulo.size()) {
            banner.append("   ").append(rotulo.get(i));
        }
        banner.append("${AnsiStyle.NORMAL}\n");
    }
    Files.writeString(Path.of(args[2]), banner);
}

/** Reduce la imagen: cada punto se queda con el color que más se repite en su zona. */
int[][] reducir(BufferedImage imagen, int columnas) {
    int ancho = imagen.getWidth(), alto = imagen.getHeight();
    int altoPuntos = Math.round((float) columnas * alto / ancho);
    altoPuntos += altoPuntos % 2;                       // dos puntos por línea de texto
    var puntos = new int[altoPuntos][columnas];
    for (int y = 0; y < altoPuntos; y++) {
        for (int x = 0; x < columnas; x++) {
            var votos = new HashMap<Integer, Integer>();
            for (int py = y * alto / altoPuntos; py < (y + 1) * alto / altoPuntos; py++) {
                for (int px = x * ancho / columnas; px < (x + 1) * ancho / columnas; px++) {
                    votos.merge(color256(imagen.getRGB(px, py)), 1, Integer::sum);
                }
            }
            puntos[y][x] = votos.isEmpty() ? TRANSPARENTE
                    : Collections.max(votos.entrySet(), Map.Entry.comparingByValue()).getKey();
        }
    }
    return puntos;
}

/** Una línea de texto pinta dos filas de puntos: la mitad de arriba y la de abajo. */
String linea(int[] arriba, int[] abajo, int papel) {
    var sb = new StringBuilder();
    int tinta = TRANSPARENTE, fondo = TRANSPARENTE;
    for (int x = 0; x < arriba.length; x++) {
        int a = arriba[x], b = abajo[x];
        char letra;
        int t = tinta, f = TRANSPARENTE;
        if (a == b) {
            if (a == TRANSPARENTE) { letra = ' '; }
            else if (a == papel) { letra = ' '; f = a; }
            else { letra = '█'; t = a; }
        }
        else if (b == TRANSPARENTE || (b == papel && a != TRANSPARENTE)) { letra = '▀'; t = a; f = b; }
        else { letra = '▄'; t = b; f = a; }

        if (f != fondo) {
            sb.append(f == TRANSPARENTE ? "${AnsiBackground.DEFAULT}" : "${AnsiBackground." + f + "}");
            fondo = f;
        }
        if (t != tinta) {
            sb.append("${AnsiColor." + t + "}");
            tinta = t;
        }
        sb.append(letra);
    }
    return sb.append(fondo == TRANSPARENTE ? "" : "${AnsiBackground.DEFAULT}").toString();
}

/** El color más parecido de los 240 fijos de la paleta: el cubo de 6 × 6 × 6 y los grises. */
int color256(int argb) {
    if ((argb >>> 24) < 128) {
        return TRANSPARENTE;
    }
    var c = new Color(argb);
    int mejor = 16;
    double minima = Double.MAX_VALUE;
    for (int i = 16; i < 256; i++) {
        int[] p = rgb(i);
        double d = Math.pow(c.getRed() - p[0], 2) + Math.pow(c.getGreen() - p[1], 2) + Math.pow(c.getBlue() - p[2], 2);
        if (d < minima) {
            minima = d;
            mejor = i;
        }
    }
    return mejor;
}

int[] rgb(int i) {
    if (i >= 232) {
        int gris = 8 + 10 * (i - 232);
        return new int[] {gris, gris, gris};
    }
    int n = i - 16;
    return new int[] {nivel(n / 36), nivel(n / 6 % 6), nivel(n % 6)};
}

int nivel(int n) {
    return n == 0 ? 0 : 55 + 40 * n;
}

/** El color más claro hace de papel: sin color, solo se ven los trazos. */
int colorMasClaro(int[][] puntos) {
    return Arrays.stream(puntos).flatMapToInt(Arrays::stream).filter(p -> p != TRANSPARENTE).boxed()
            .max(Comparator.comparingInt(p -> Arrays.stream(rgb(p)).sum())).orElse(TRANSPARENTE);
}
```

</details>

Se lanza sin compilar nada:

```shell
java GeneraBanner.java logo.png 28 src/main/resources/banner.txt rotulo.txt
```

El 28 es el ancho en letras. Prueba varios: en mi caso, con 36 la mascota de JavaCadabra salía con un ojo torcido, y con 28, bien. El rótulo es opcional: un archivo de texto que se pone a la derecha del dibujo y admite las mismas variables. Las letras grandes se pueden sacar de un [generador de texto ASCII](https://patorjk.com/software/taag/); las mías son del tipo *Slant*.

## Si algo no sale bien

**No sale el color.** Spring Boot solo lo usa si detecta una terminal, y la consola de un IDE puede no parecerlo. Se fuerza en `application.properties`:

```properties
spring.output.ansi.enabled=always
```

Mejor solo en tu perfil de desarrollo: si la salida va a un archivo, los códigos de color acaban dentro.

**Salen interrogaciones en lugar del dibujo.** Java no está escribiendo en UTF-8, y sin él no puede pintar los bloques. Puede pasar en servidores y contenedores sin el idioma configurado. Se arregla así:

```shell
java -Dstdout.encoding=UTF-8 -jar app.jar
```

**Desaparece una barra invertida.** Las letras grandes están llenas de `\`. En Spring Boot 4.2.1, una `\` pegada a `${` se toma como carácter de escape y no se imprime; en la 3.0.0, sí. Deja un espacio entre las dos.

**No sale la versión de tu aplicación.** `${application.version}` se lee del JAR, así que al arrancar desde el IDE queda vacía. Desde Spring Boot 3.4 puedes darla tú en `application.properties`:

```properties
spring.application.version=@project.version@
```

Con Maven y `spring-boot-starter-parent`, `@project.version@` se cambia por la versión del `pom.xml` al compilar.

## Y si molesta

En producción, catorce líneas de logo en cada arranque pueden sobrar. `spring.main.banner-mode=off` lo quita, y `log` lo manda al log en lugar de a la consola. Con el log estructurado en JSON por consola se desactiva solo.

La referencia completa está en la [documentación de Spring Boot](https://docs.spring.io/spring-boot/reference/features/spring-application.html#features.spring-application.banner).
