# Unas reservas en verde con dos fallos escondidos: un test que nadie ejecuta y otro que falla sin que Maven se pare
mkdir -p src/main/java/dev/ejemplo src/test/java/dev/ejemplo
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>reservas</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>6.1.3</version>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-failsafe-plugin</artifactId>
                <version>3.7.0</version>
                <executions>
                    <execution>
                        <goals>
                            <goal>integration-test</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
        </plugins>
    </build>
</project>
FIN
cat > src/main/java/dev/ejemplo/Reserva.java <<'FIN'
package dev.ejemplo;

public record Reserva(int personas, int noches) {

    /** Precio en euros: 40 por persona y noche, con un 10 % menos desde siete noches. */
    int precio() {
        int total = personas * noches * 40;
        return noches > 7 ? total * 90 / 100 : total;
    }
}
FIN
cat > src/main/java/dev/ejemplo/Factura.java <<'FIN'
package dev.ejemplo;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class Factura {

    static void guardar(Reserva reserva, Path archivo) throws IOException {
        Files.writeString(archivo, "Total: " + reserva.precio());
    }
}
FIN
cat > src/test/java/dev/ejemplo/ReservaTest.java <<'FIN'
package dev.ejemplo;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class ReservaTest {

    @Test
    void unaNoche() {
        assertEquals(80, new Reserva(2, 1).precio());
    }

    @Test
    void variasNoches() {
        assertEquals(240, new Reserva(2, 3).precio());
    }
}
FIN
cat > src/test/java/dev/ejemplo/DescuentoPrueba.java <<'FIN'
package dev.ejemplo;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class DescuentoPrueba {

    @Test
    void desdeSieteNoches() {
        assertEquals(504, new Reserva(2, 7).precio());
    }
}
FIN
cat > src/test/java/dev/ejemplo/FacturaIT.java <<'FIN'
package dev.ejemplo;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.nio.file.Files;
import java.nio.file.Path;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

class FacturaIT {

    @Test
    void guardaElTotal(@TempDir Path carpeta) throws Exception {
        Path archivo = carpeta.resolve("factura.txt");
        Factura.guardar(new Reserva(2, 3), archivo);
        assertEquals("Total: 240 €", Files.readString(archivo));
    }
}
FIN
