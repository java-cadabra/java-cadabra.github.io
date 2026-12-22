# Un boletín que compila y falla al ejecutarse: dos bibliotecas piden versiones distintas de commons-lang3
mkdir -p src/main/java/dev/ejemplo
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>boletin</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <dependencies>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-configuration2</artifactId>
            <version>2.8.0</version>
        </dependency>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-text</artifactId>
            <version>1.15.0</version>
        </dependency>
        <dependency>
            <groupId>org.slf4j</groupId>
            <artifactId>jcl-over-slf4j</artifactId>
            <version>2.0.20</version>
        </dependency>
        <dependency>
            <groupId>org.slf4j</groupId>
            <artifactId>slf4j-simple</artifactId>
            <version>2.0.20</version>
            <scope>runtime</scope>
        </dependency>
    </dependencies>
</project>
FIN
cat > src/main/java/dev/ejemplo/Boletin.java <<'FIN'
package dev.ejemplo;

import java.io.StringReader;

import org.apache.commons.configuration2.PropertiesConfiguration;
import org.apache.commons.text.StringEscapeUtils;

public class Boletin {

    static String titulo(String datos) throws Exception {
        var config = new PropertiesConfiguration();
        config.read(new StringReader(datos));
        return "<h1>" + StringEscapeUtils.escapeHtml4(config.getString("titulo")) + "</h1>";
    }

    public static void main(String[] args) throws Exception {
        System.out.println(titulo("titulo = Libros & discos de diciembre"));
    }
}
FIN
