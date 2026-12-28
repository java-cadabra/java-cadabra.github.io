# La caja de una clínica: compila sin avisos y cobra mal
mkdir -p src/main/java/dev/ejemplo/clinica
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
cat > src/main/java/dev/ejemplo/clinica/Caja.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.ArrayList;
import java.util.List;

public class Caja {

    private final List visitas = new ArrayList();
    private int puntos;

    public int precio(String especie, boolean urgente) {
        int precio = 0;
        switch (especie) {
            case "gato":
                precio = 35;
            case "perro":
                precio = 45;
                break;
            default:
                precio = 55;
        }
        if (urgente);
            precio += 20;
        return precio;
    }

    public void anotar(String mascota, int precio) {
        mascota.trim();
        visitas.add(mascota);
        puntos += precio * 0.1;
        System.out.println("[" + mascota + "] " + precio + " €");
    }

    public static void main(String[] args) {
        Caja caja = new Caja();
        caja.anotar(" Misu ", caja.precio("gato", false));
        caja.anotar("Toby", caja.precio("perro", false));
        caja.anotar("Kira", caja.precio("perro", true));
        System.out.println("Visitas: " + caja.visitas.size() + ", puntos: " + caja.puntos);
    }
}
FIN
printf 'target/\n' > .gitignore
