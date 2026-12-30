# Los recordatorios de una clínica: cuatro errores que compilan y que javac no ve
mkdir -p src/main/java/dev/ejemplo/clinica
printf 'target/\n.idea/\n' > .gitignore
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>clinica</artifactId>
    <version>1.0-SNAPSHOT</version>

    <properties>
        <maven.compiler.release>25</maven.compiler.release>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    </properties>

    <build>
        <plugins>
            <plugin>
                <groupId>com.diffplug.spotless</groupId>
                <artifactId>spotless-maven-plugin</artifactId>
                <version>3.12.0</version>
                <configuration>
                    <java>
                        <googleJavaFormat>
                            <version>2.0.0</version>
                            <style>AOSP</style>
                        </googleJavaFormat>
                    </java>
                </configuration>
                <executions>
                    <execution>
                        <goals>
                            <goal>check</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
        </plugins>
    </build>
</project>
FIN
cat > src/main/java/dev/ejemplo/clinica/Operacion.java <<'FIN'
package dev.ejemplo.clinica;

import java.time.LocalDate;

public record Operacion(String mascota, String telefono, LocalDate dia) {

    /** Lee una línea del cuaderno, como «Misu;600111222;2025-12-23». */
    public static Operacion leer(String linea) {
        String[] datos = linea.split(";", -1);
        return new Operacion(datos[0], datos[1], LocalDate.parse(datos[2]));
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/Recordatorios.java <<'FIN'
package dev.ejemplo.clinica;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

public class Recordatorios {

    private static final DateTimeFormatter FECHA =
            DateTimeFormatter.ofPattern("dd/MM/YYYY", Locale.of("es", "ES"));

    /** La revisión es una semana después de la operación. */
    public LocalDate revision(Operacion operacion) {
        LocalDate dia = operacion.dia();
        dia.plusDays(7);
        return dia;
    }

    public String mensaje(Operacion operacion) {
        if (operacion.telefono().isBlank()) {
            new IllegalArgumentException("Falta el teléfono de " + operacion.mascota());
        }
        return "SMS a "
                + operacion.telefono()
                + ": revisión de "
                + operacion.mascota()
                + " el "
                + FECHA.format(revision(operacion));
    }

    public boolean mismoCliente(Operacion una, Operacion otra) {
        return una.telefono() == otra.telefono();
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/Avisos.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.List;

public class Avisos {

    public static void main(String[] args) {
        Recordatorios recordatorios = new Recordatorios();
        Operacion misu = Operacion.leer("Misu;600111222;2025-12-23");
        Operacion kira = Operacion.leer("Kira;600111222;2025-12-23");
        Operacion toby = Operacion.leer("Toby;;2025-12-26");
        for (Operacion operacion : List.of(misu, kira, toby)) {
            try {
                System.out.println(recordatorios.mensaje(operacion));
            } catch (IllegalArgumentException e) {
                System.out.println("Sin avisar: " + e.getMessage());
            }
        }
        System.out.println("¿Mismo cliente? " + recordatorios.mismoCliente(misu, kira));
    }
}
FIN
