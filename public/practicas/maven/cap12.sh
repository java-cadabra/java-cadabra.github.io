# Una agenda que Maven 3 construye con avisos y que Maven 4 no acepta
mkdir -p .mvn citas/src/main/java/dev/ejemplo/citas app/src/main/java/dev/ejemplo/app
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>agenda</artifactId>
    <version>1.0.0</version>
    <packaging>pom</packaging>

    <modules>
        <module>citas</module>
        <module>app</module>
    </modules>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>
</project>
FIN
cat > citas/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>dev.ejemplo</groupId>
        <artifactId>agenda</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>citas</artifactId>
</project>
FIN
cat > app/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>dev.ejemplo</groupId>
        <artifactId>agenda</artifactId>
        <version>1.0.0</version>
    </parent>

    <artifactId>app</artifactId>

    <dependencies>
        <dependency>
            <groupId>dev.ejemplo</groupId>
            <artifactId>citas</artifactId>
            <version>${pom.version}</version>
        </dependency>
    </dependencies>
</project>
FIN
cat > citas/src/main/java/dev/ejemplo/citas/Cita.java <<'FIN'
package dev.ejemplo.citas;

public record Cita(String hora, String asunto) {
}
FIN
cat > app/src/main/java/dev/ejemplo/app/Agenda.java <<'FIN'
package dev.ejemplo.app;

import dev.ejemplo.citas.Cita;

public class Agenda {

    public static void main(String[] args) {
        System.out.println(new Cita("10:30", "Dentista"));
    }
}
FIN
echo '-Pempresa' > .mvn/maven.config
