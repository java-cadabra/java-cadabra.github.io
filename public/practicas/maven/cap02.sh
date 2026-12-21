# Un inventario que no compila: al pom.xml le faltan cosas y hay archivos fuera de su sitio
cat > pom.xml <<'FIN'
<project xmlns="http://maven.apache.org/POM/4.0.0">
    <modelVersion>4.0.0</modelVersion>

    <groupId>dev.ejemplo</groupId>
    <artifactId>inventario</artifactId>
</project>
FIN
mkdir -p src/java/dev/ejemplo src/main/java/dev/ejemplo
cat > src/java/dev/ejemplo/Producto.java <<'FIN'
package dev.ejemplo;

public record Producto(String nombre, int unidades) {
}
FIN
cat > src/java/dev/ejemplo/Inventario.java <<'FIN'
package dev.ejemplo;

import java.io.IOException;
import java.io.InputStream;
import java.util.List;
import java.util.Properties;

public class Inventario {

    public static void main(String[] args) throws IOException {
        var tienda = new Properties();
        try (InputStream datos = Inventario.class.getResourceAsStream("/tienda.properties")) {
            if (datos == null) {
                System.out.println("No encuentro tienda.properties");
                return;
            }
            tienda.load(datos);
        }
        var productos = List.of(new Producto("pan", 12), new Producto("leche", 6));
        int total = productos.stream().mapToInt(Producto::unidades).sum();
        System.out.println(tienda.getProperty("nombre") + ": " + total + " unidades");
    }
}
FIN
echo 'nombre=Tienda Centro' > src/main/java/tienda.properties
