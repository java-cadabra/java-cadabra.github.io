# Una agenda en Java con dos commits, y varias cosas a medias en la carpeta
git init -q -b main
cat > README.md <<'FIN'
# Agenda

Guarda contactos en memroia.
FIN
git add README.md
git commit -q -m "Añade el README"
cat > Agenda.java <<'FIN'
import java.util.ArrayList;
import java.util.List;

public class Agenda {

    private final List<String> nombres = new ArrayList<>();

    void agregar(String nombre) {
        nombres.add(nombre);
    }
}
FIN
git add Agenda.java
git commit -q -m "Añade la clase Agenda"

cat > README.md <<'FIN'
# Agenda

Guarda contactos en memoria.
FIN
cat > Agenda.java <<'FIN'
import java.util.ArrayList;
import java.util.List;

public class Agenda {

    private final List<String> nombres = new ArrayList<>();

    void agregar(String nombre) {
        nombres.add(nombre);
    }

    List<String> buscar(String texto) {
        return nombres.stream().filter(n -> n.contains(texto)).toList();
    }
}
FIN
mkdir target
echo 'compilado' > target/Agenda.class
echo 'clave=de-mentira' > claves.txt
