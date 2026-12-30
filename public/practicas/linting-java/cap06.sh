# Las fichas de una clínica: tres datos que pueden faltar y nadie lo dice
mkdir -p src/main/java/dev/ejemplo/clinica .mvn
printf 'target/\n.idea/\n' > .gitignore
cat > .mvn/jvm.config <<'FIN'
--add-exports jdk.compiler/com.sun.tools.javac.api=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.file=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.main=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.model=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.parser=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.processing=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.tree=ALL-UNNAMED
--add-exports jdk.compiler/com.sun.tools.javac.util=ALL-UNNAMED
--add-opens jdk.compiler/com.sun.tools.javac.code=ALL-UNNAMED
--add-opens jdk.compiler/com.sun.tools.javac.comp=ALL-UNNAMED
FIN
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
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.16.0</version>
                <configuration>
                    <compilerArgs>
                        <arg>-XDcompilePolicy=simple</arg>
                        <arg>--should-stop=ifError=FLOW</arg>
                        <arg>-Xplugin:ErrorProne</arg>
                    </compilerArgs>
                    <annotationProcessorPaths>
                        <path>
                            <groupId>com.google.errorprone</groupId>
                            <artifactId>error_prone_core</artifactId>
                            <version>2.54.0</version>
                        </path>
                    </annotationProcessorPaths>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
FIN
cat > src/main/java/dev/ejemplo/clinica/Mascota.java <<'FIN'
package dev.ejemplo.clinica;

public record Mascota(String nombre, String chip, Propietario propietario) {}
FIN
cat > src/main/java/dev/ejemplo/clinica/Propietario.java <<'FIN'
package dev.ejemplo.clinica;

public record Propietario(String nombre, String correo) {}
FIN
cat > src/main/java/dev/ejemplo/clinica/Fichero.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.HashMap;
import java.util.Map;

public class Fichero {

    private final Map<String, Mascota> mascotas = new HashMap<>();

    public void guardar(Mascota mascota) {
        mascotas.put(mascota.nombre(), mascota);
    }

    public Mascota buscar(String nombre) {
        return mascotas.get(nombre);
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/Recepcion.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.Locale;

public class Recepcion {

    private final Fichero fichero;

    public Recepcion(Fichero fichero) {
        this.fichero = fichero;
    }

    public String ficha(String nombre) {
        Mascota mascota = fichero.buscar(nombre);
        return mascota.nombre()
                + " | chip "
                + mascota.chip().toUpperCase(Locale.ROOT)
                + " | "
                + mascota.propietario().correo().toLowerCase(Locale.ROOT);
    }

    public static void main(String[] args) {
        Fichero fichero = new Fichero();
        fichero.guardar(
                new Mascota("Misu", "es-941", new Propietario("Marta", "Marta@Ejemplo.dev")));
        fichero.guardar(new Mascota("Toby", null, new Propietario("Luis", null)));
        Recepcion recepcion = new Recepcion(fichero);
        System.out.println(recepcion.ficha("Misu"));
        System.out.println(recepcion.ficha("Toby"));
        System.out.println(recepcion.ficha("Kira"));
    }
}
FIN
