# Un avisador que no sabe ni su versión ni su servidor, con un sonido que no se puede filtrar
mkdir -p src/main/java/dev/ejemplo src/main/resources
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>aviso</artifactId>
    <version>2.3.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>
</project>
FIN
cat > src/main/java/dev/ejemplo/Aviso.java <<'FIN'
package dev.ejemplo;

import java.io.IOException;
import java.util.Properties;

public class Aviso {

    public static void main(String[] args) throws IOException {
        var datos = new Properties();
        try (var archivo = Aviso.class.getResourceAsStream("/aviso.properties");
             var timbre = Aviso.class.getResourceAsStream("/timbre.wav")) {
            datos.load(archivo);
            System.out.println("Versión: " + datos.getProperty("version"));
            System.out.println("Servidor: " + datos.getProperty("servidor"));
            System.out.println("Timbre: " + timbre.readAllBytes().length + " bytes");
        }
    }
}
FIN
cat > src/main/resources/aviso.properties <<'FIN'
version=${project.version}
servidor=${servidor}
FIN
printf 'RIFF\044\000\000\000WAVE\377\376\200\201\000\001' > src/main/resources/timbre.wav
