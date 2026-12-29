# El calendario de vacunas de una clínica: con el formato resuelto y sin cumplir ninguna de las normas del equipo
mkdir -p src/main/java/dev/ejemplo/clinica
printf 'target/\n.idea/\n' > .gitignore
cat > NORMAS.md <<'FIN'
# Normas del equipo

1. Llaves siempre, también si dentro hay una sola línea.
2. Las clases, en `MayusculaInicial`; los métodos, en `minusculaInicial`; las constantes, en `MAYUSCULAS_CON_GUIONES`.
3. La ñ y las tildes valen en los nombres.
4. Ningún número suelto en medio del código: va en una constante con su nombre.
5. Fechas con `java.time`. Nada de `java.util.Date` ni `java.util.Calendar`.
FIN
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
cat > src/main/java/dev/ejemplo/clinica/Vacuna.java <<'FIN'
package dev.ejemplo.clinica;

import java.time.LocalDate;

public record Vacuna(String mascota, String nombre, LocalDate puesta) {

    public boolean caducada(LocalDate hoy) {
        return puesta.plusDays(365).isBefore(hoy);
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/calendario_vacunas.java <<'FIN'
package dev.ejemplo.clinica;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class calendario_vacunas {

    static final int maximoPorDia = 10;

    private final List<Vacuna> vacunas = new ArrayList<>();
    private final Date creado = new Date();
    private int avisos;

    public void añadir(Vacuna vacuna) {
        vacunas.add(vacuna);
    }

    public List<String> pendientes(LocalDate hoy) {
        List<String> mascotas = new ArrayList<>();
        for (Vacuna vacuna : vacunas)
            if (vacuna.caducada(hoy) && mascotas.size() < maximoPorDia)
                mascotas.add(vacuna.mascota());
        avisos++;
        return mascotas;
    }

    public String resumen() {
        return "Avisos: " + avisos;
    }

    public Date creado() {
        return creado;
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/Recepcion.java <<'FIN'
package dev.ejemplo.clinica;

import java.time.LocalDate;

public class Recepcion {

    public static void main(String[] args) {
        calendario_vacunas calendario = new calendario_vacunas();
        calendario.añadir(new Vacuna("Misu", "Trivalente", LocalDate.parse("2025-11-03")));
        calendario.añadir(new Vacuna("Toby", "Rabia", LocalDate.parse("2026-05-20")));
        calendario.añadir(new Vacuna("Kira", "Rabia", LocalDate.parse("2025-12-01")));
        System.out.println(
                "Toca vacunar a " + calendario.pendientes(LocalDate.parse("2026-12-28")));
        System.out.println(calendario.resumen());
    }
}
FIN
