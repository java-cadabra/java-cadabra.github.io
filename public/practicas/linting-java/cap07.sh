# Las vacunas de una clínica: un archivo que se queda vacío, una consulta abierta a cualquiera y una lista prestada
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
cat > src/main/java/dev/ejemplo/clinica/Vacuna.java <<'FIN'
package dev.ejemplo.clinica;

public record Vacuna(String mascota, String nombre) {}
FIN
cat > src/main/java/dev/ejemplo/clinica/Informe.java <<'FIN'
package dev.ejemplo.clinica;

import java.io.BufferedWriter;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

public class Informe {

    /** Escribe una vacuna por línea y devuelve cuántas ha escrito. */
    public int guardar(Path archivo, List<Vacuna> vacunas) throws IOException {
        BufferedWriter salida = Files.newBufferedWriter(archivo);
        for (Vacuna vacuna : vacunas) {
            salida.write(vacuna.mascota() + ";" + vacuna.nombre());
            salida.newLine();
        }
        return vacunas.size();
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/Historial.java <<'FIN'
package dev.ejemplo.clinica;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class Historial {

    public List<Vacuna> buscar(Connection conexion, String mascota) throws SQLException {
        String consulta = "SELECT mascota, nombre FROM vacunas WHERE mascota = '" + mascota + "'";
        List<Vacuna> vacunas = new ArrayList<>();
        try (Statement orden = conexion.createStatement();
                ResultSet filas = orden.executeQuery(consulta)) {
            while (filas.next()) {
                vacunas.add(new Vacuna(filas.getString("mascota"), filas.getString("nombre")));
            }
        }
        return vacunas;
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/Cartilla.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.ArrayList;
import java.util.List;

public class Cartilla {

    private final List<Vacuna> vacunas = new ArrayList<>();

    public void poner(Vacuna vacuna) {
        vacunas.add(vacuna);
    }

    public List<Vacuna> vacunas() {
        return vacunas;
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/Archivo.java <<'FIN'
package dev.ejemplo.clinica;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class Archivo {

    public static void main(String[] args) throws IOException {
        Cartilla cartilla = new Cartilla();
        cartilla.poner(new Vacuna("Misu", "Trivalente"));
        cartilla.poner(new Vacuna("Toby", "Rabia"));
        Path archivo = Path.of("target", "vacunas.csv");
        int escritas = new Informe().guardar(archivo, cartilla.vacunas());
        System.out.println("Escritas: " + escritas);
        System.out.println("En el archivo: " + Files.readAllLines(archivo).size());
    }
}
FIN
