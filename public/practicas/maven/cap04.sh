# Un recetario al que le falta una biblioteca y le sobran otras donde no tocan
mkdir -p src/main/java/dev/ejemplo src/test/java/dev/ejemplo
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>recetario</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.slf4j</groupId>
            <artifactId>slf4j-api</artifactId>
            <version>2.0.99</version>
        </dependency>
        <dependency>
            <groupId>org.slf4j</groupId>
            <artifactId>slf4j-simple</artifactId>
            <version>2.0.99</version>
        </dependency>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>6.1.3</version>
        </dependency>
    </dependencies>
</project>
FIN
cat > src/main/java/dev/ejemplo/Recetario.java <<'FIN'
package dev.ejemplo;

import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class Recetario {

    private static final Logger log = LoggerFactory.getLogger(Recetario.class);

    static String titulo(String nombre) {
        return StringUtils.capitalize(nombre.strip());
    }

    public static void main(String[] args) {
        log.info("Receta: {}", titulo(" tortilla "));
    }
}
FIN
cat > src/test/java/dev/ejemplo/RecetarioTest.java <<'FIN'
package dev.ejemplo;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class RecetarioTest {

    @Test
    void quitaLosEspaciosYPoneMayuscula() {
        assertEquals("Tortilla", Recetario.titulo(" tortilla "));
    }
}
FIN
