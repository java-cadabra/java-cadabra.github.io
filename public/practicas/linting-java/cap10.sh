# El cierre de caja de una clínica: cuatro fallos, uno para cada herramienta, y ninguna puesta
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
</project>
FIN
cat > src/main/java/dev/ejemplo/clinica/Cobro.java <<'FIN'
package dev.ejemplo.clinica;

public record Cobro(String servicio, String metodo) {

    /** Lee una línea de la caja, como «consulta;efectivo». */
    public static Cobro leer(String linea) {
        String[] datos = linea.split(";", -1);
        return new Cobro(datos[0], datos[1]);
    }

    public boolean enEfectivo() {
        return metodo == "efectivo";
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/Tarifas.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.Map;

public class Tarifas {

    private static final Map<String,Integer> PRECIOS = Map.of( "consulta", 35, "vacuna", 20 );

    public Integer precio( String servicio )
    {
      return PRECIOS.get(servicio);
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/Caja.java <<'FIN'
package dev.ejemplo.clinica;

import java.io.BufferedWriter;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

public class Caja {

    private final Tarifas tarifas = new Tarifas();

    public int total(List<Cobro> cobros) {
        int total = 0;
        for (Cobro cobro : cobros) {
            total += tarifas.precio(cobro.servicio());
        }
        return total;
    }

    public void guardar(Path archivo, List<Cobro> cobros) throws IOException {
        BufferedWriter salida = Files.newBufferedWriter(archivo);
        for (Cobro cobro : cobros) {
            salida.write(cobro.servicio() + ";" + cobro.metodo());
            salida.newLine();
        }
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/Cierre.java <<'FIN'
package dev.ejemplo.clinica;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;
import java.util.stream.Stream;

public class Cierre {

    public static void main(String[] args) throws IOException {
        List<Cobro> cobros =
                Stream.of("consulta;efectivo", "vacuna;tarjeta", "peluquería;efectivo")
                        .map(Cobro::leer)
                        .toList();
        System.out.println("En efectivo: " + cobros.stream().filter(Cobro::enEfectivo).count());
        Path archivo = Path.of("target", "caja.csv");
        Caja caja = new Caja();
        caja.guardar(archivo, cobros);
        System.out.println("Guardados: " + Files.readAllLines(archivo).size());
        System.out.println("Total: " + caja.total(cobros) + " €");
    }
}
FIN
git init -q -b main
git add -A
git commit -q -m "El cierre de caja"
