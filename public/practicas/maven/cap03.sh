# Una caja registradora que «funciona»: los tests están apagados, uno falla y target guarda algo que ya no existe
mkdir -p src/main/java/dev/ejemplo src/test/java/dev/ejemplo target/classes
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>caja</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
        <skipTests>true</skipTests>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>6.1.3</version>
            <scope>test</scope>
        </dependency>
    </dependencies>
</project>
FIN
cat > src/main/java/dev/ejemplo/Caja.java <<'FIN'
package dev.ejemplo;

public class Caja {

    /** Precio en céntimos, con el descuento en tanto por ciento. */
    static int total(int precio, int descuento) {
        return precio - descuento;
    }

    public static void main(String[] args) {
        boolean ofertas = Caja.class.getResource("/ofertas.properties") != null;
        System.out.println("Total: " + total(2000, ofertas ? 50 : 10) + " céntimos");
    }
}
FIN
cat > src/test/java/dev/ejemplo/CajaTest.java <<'FIN'
package dev.ejemplo;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class CajaTest {

    @Test
    void sinDescuento() {
        assertEquals(2000, Caja.total(2000, 0));
    }

    @Test
    void conDescuento() {
        assertEquals(1800, Caja.total(2000, 10));
    }
}
FIN
# Las ofertas se quitaron del proyecto, pero siguen en target
echo 'campaña=verano' > target/classes/ofertas.properties
