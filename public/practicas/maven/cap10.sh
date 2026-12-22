# Una biblioteca en tres módulos: uno no está en la lista y a otro le falta una dependencia
mkdir -p app/src/main/java/dev/ejemplo/app informes/src/main/java/dev/ejemplo/informes catalogo/src/main/java/dev/ejemplo/catalogo
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>biblioteca</artifactId>
    <version>1.0.0</version>
    <packaging>pom</packaging>

    <modules>
        <module>app</module>
        <module>catalogo</module>
    </modules>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>
</project>
FIN
cat > app/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>dev.ejemplo</groupId>
        <artifactId>biblioteca</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>app</artifactId>

    <dependencies>
        <dependency>
            <groupId>dev.ejemplo</groupId>
            <artifactId>informes</artifactId>
            <version>${project.version}</version>
        </dependency>
    </dependencies>
</project>
FIN
cat > informes/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>dev.ejemplo</groupId>
        <artifactId>biblioteca</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>informes</artifactId>
</project>
FIN
cat > catalogo/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>dev.ejemplo</groupId>
        <artifactId>biblioteca</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>catalogo</artifactId>
</project>
FIN
cat > app/src/main/java/dev/ejemplo/app/App.java <<'FIN'
package dev.ejemplo.app;

import java.util.List;

import dev.ejemplo.catalogo.Libro;
import dev.ejemplo.informes.Informe;

public class App {

    public static void main(String[] args) {
        System.out.println(Informe.de(List.of(new Libro("Niebla", 296), new Libro("Nada", 304))));
    }
}
FIN
cat > informes/src/main/java/dev/ejemplo/informes/Informe.java <<'FIN'
package dev.ejemplo.informes;

import java.util.List;

import dev.ejemplo.catalogo.Libro;

public class Informe {

    public static String de(List<Libro> libros) {
        return libros.size() + " libros, " + libros.stream().mapToInt(Libro::paginas).sum() + " páginas";
    }
}
FIN
cat > catalogo/src/main/java/dev/ejemplo/catalogo/Libro.java <<'FIN'
package dev.ejemplo.catalogo;

public record Libro(String titulo, int paginas) {
}
FIN
