# Dos proyectos hermanos que repiten todo y mezclan versiones de Jackson
mkdir -p web/src/main/java/dev/ejemplo almacen/src/main/java/dev/ejemplo almacen/src/test/java/dev/ejemplo
cat > web/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>web</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <dependencies>
        <dependency>
            <groupId>com.fasterxml.jackson.core</groupId>
            <artifactId>jackson-databind</artifactId>
            <version>2.23.1</version>
        </dependency>
        <dependency>
            <groupId>com.fasterxml.jackson.core</groupId>
            <artifactId>jackson-core</artifactId>
            <version>2.15.0</version>
        </dependency>
        <dependency>
            <groupId>com.fasterxml.jackson.datatype</groupId>
            <artifactId>jackson-datatype-jsr310</artifactId>
            <version>2.19.0</version>
        </dependency>
    </dependencies>
</project>
FIN
cat > web/src/main/java/dev/ejemplo/Web.java <<'FIN'
package dev.ejemplo;

import java.time.LocalDate;
import java.util.Map;

import com.fasterxml.jackson.databind.SerializationFeature;
import com.fasterxml.jackson.databind.json.JsonMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;

public class Web {

    public static void main(String[] args) throws Exception {
        var json = JsonMapper.builder()
                .addModule(new JavaTimeModule())
                .disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS)
                .build();
        System.out.println(json.writeValueAsString(Map.of("rebajas", LocalDate.of(2027, 1, 7))));
    }
}
FIN
cat > almacen/pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>almacen</artifactId>
    <version>1.0.0</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
    </properties>

    <dependencies>
        <dependency>
            <groupId>com.fasterxml.jackson.core</groupId>
            <artifactId>jackson-databind</artifactId>
            <version>2.17.0</version>
        </dependency>
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>6.1.3</version>
            <scope>test</scope>
        </dependency>
    </dependencies>
</project>
FIN
cat > almacen/src/main/java/dev/ejemplo/Almacen.java <<'FIN'
package dev.ejemplo;

import com.fasterxml.jackson.databind.json.JsonMapper;

public class Almacen {

    static int unidades(String json) throws Exception {
        return new JsonMapper().readTree(json).get("unidades").asInt();
    }
}
FIN
cat > almacen/src/test/java/dev/ejemplo/AlmacenTest.java <<'FIN'
package dev.ejemplo;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class AlmacenTest {

    @Test
    void leeLasUnidades() throws Exception {
        assertEquals(12, Almacen.unidades("{\"producto\":\"pan\",\"unidades\":12}"));
    }
}
FIN
