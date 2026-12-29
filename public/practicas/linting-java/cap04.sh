# Las facturas de una clínica: un catch vacío que cobra de menos, un método sin usar y una clase copiada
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
cat > src/main/java/dev/ejemplo/clinica/Tarifas.java <<'FIN'
package dev.ejemplo.clinica;

public class Tarifas {

    /** Lee un precio escrito a mano, como «35» o «12,50». */
    public static double leer(String texto) {
        double precio = 0;
        try {
            precio = Double.parseDouble(texto);
        } catch (NumberFormatException e) {
        }
        return precio;
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/FacturaConsulta.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.List;
import java.util.Locale;

public class FacturaConsulta {

    public String texto(String cliente, List<String> precios) {
        double base = 0;
        for (String precio : precios) {
            base += Tarifas.leer(precio);
        }
        double descuento = base > 200 ? base * 0.05 : 0;
        double iva = (base - descuento) * 0.21;
        double total = base - descuento + iva;
        return "Cliente: "
                + cliente
                + String.format(Locale.ROOT, " | base %.2f", base)
                + String.format(Locale.ROOT, " | descuento %.2f", descuento)
                + String.format(Locale.ROOT, " | IVA %.2f", iva)
                + String.format(Locale.ROOT, " | total %.2f", total);
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/FacturaCirugia.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.List;
import java.util.Locale;

public class FacturaCirugia {

    public String texto(String cliente, List<String> precios) {
        double base = 0;
        for (String precio : precios) {
            base += Tarifas.leer(precio);
        }
        double descuento = base > 200 ? base * 0.05 : 0;
        double iva = (base - descuento) * 0.10;
        double total = base - descuento + iva;
        return "Cliente: "
                + cliente
                + String.format(Locale.ROOT, " | base %.2f", base)
                + String.format(Locale.ROOT, " | descuento %.2f", descuento)
                + String.format(Locale.ROOT, " | IVA %.2f", iva)
                + String.format(Locale.ROOT, " | total %.2f", total);
    }

    private double redondear(double importe) {
        return Math.round(importe * 100) / 100.0;
    }
}
FIN
cat > src/main/java/dev/ejemplo/clinica/Facturacion.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.List;

public class Facturacion {

    public static void main(String[] args) {
        System.out.println(new FacturaConsulta().texto("Marta", List.of("35", "12,50")));
        System.out.println(new FacturaCirugia().texto("Luis", List.of("180", "40")));
    }
}
FIN
