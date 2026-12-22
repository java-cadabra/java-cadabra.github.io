# Una cartelera que tendría que entregarse en un solo JAR: el plugin está en el pom.xml, pero no hace nada
mkdir -p src/main/java/dev/ejemplo
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>cartelera</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-lang3</artifactId>
            <version>3.12.0</version>
        </dependency>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-text</artifactId>
            <version>1.15.0</version>
        </dependency>
        <dependency>
            <groupId>org.slf4j</groupId>
            <artifactId>slf4j-simple</artifactId>
            <version>2.0.20</version>
        </dependency>
    </dependencies>

    <build>
        <pluginManagement>
            <plugins>
                <plugin>
                    <groupId>org.apache.maven.plugins</groupId>
                    <artifactId>maven-shade-plugin</artifactId>
                    <version>3.6.2</version>
                    <executions>
                        <execution>
                            <id>un-solo-jar</id>
                            <phase>package</phase>
                            <goals>
                                <goal>shade</goal>
                            </goals>
                        </execution>
                    </executions>
                </plugin>
            </plugins>
        </pluginManagement>
    </build>
</project>
FIN
cat > src/main/java/dev/ejemplo/Cartelera.java <<'FIN'
package dev.ejemplo;

import org.apache.commons.lang3.StringUtils;
import org.apache.commons.text.WordUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class Cartelera {

    private static final Logger log = LoggerFactory.getLogger(Cartelera.class);

    public static void main(String[] args) {
        String pelicula = StringUtils.normalizeSpace("  el  viaje de chihiro ");
        log.info("Hoy: {}", WordUtils.capitalizeFully(pelicula));
    }
}
FIN
