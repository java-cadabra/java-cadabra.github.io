# Una biblioteca sin publicar y un programa que la necesita
mkdir -p moneda/src/main/java/dev/ejemplo/moneda precios/src/main/java/dev/ejemplo/precios
cat > moneda/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>moneda</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>
</project>
FIN
cat > moneda/src/main/java/dev/ejemplo/moneda/Moneda.java <<'FIN'
package dev.ejemplo.moneda;

public class Moneda {

    public static String euros(int centimos) {
        return "%d,%02d €".formatted(centimos / 100, centimos % 100);
    }
}
FIN
cat > precios/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>precios</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <dependencies>
        <dependency>
            <groupId>dev.ejemplo</groupId>
            <artifactId>moneda</artifactId>
            <version>1.0.0</version>
        </dependency>
    </dependencies>
</project>
FIN
cat > precios/src/main/java/dev/ejemplo/precios/Precios.java <<'FIN'
package dev.ejemplo.precios;

import dev.ejemplo.moneda.Moneda;

public class Precios {

    public static void main(String[] args) {
        System.out.println("Pan: " + Moneda.euros(145));
    }
}
FIN
