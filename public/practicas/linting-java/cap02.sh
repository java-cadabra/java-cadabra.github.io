# La agenda de una clínica: dos personas, dos formas de colocar el código, y un cambio de un número que toca el archivo entero
git init -q -b main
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
cat > src/main/java/dev/ejemplo/clinica/Agenda.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.List;
import java.util.ArrayList;
import java.util.Map;

public class Agenda {

    private final List<Cita> citas = new ArrayList<>();

    public void apuntar(Cita cita) {
        if (cita.minutos() > 60) throw new IllegalArgumentException("Demasiado larga");
        citas.add(cita);
    }

    public int minutosDe(String mascota) {
        return citas.stream().filter(c -> c.mascota().equals(mascota)).mapToInt(Cita::minutos).sum();
    }

    public static void main(String[] args) {
        Agenda agenda = new Agenda();
        agenda.apuntar(new Cita("Misu", "09:00", 20));
        agenda.apuntar(new Cita("Toby", "09:30", 30));
        agenda.apuntar(new Cita("Misu", "12:00", 15));
        System.out.println("Misu: " + agenda.minutosDe("Misu") + " minutos");
        System.out.println("Huecos del lunes: " + Turnos.delDia(0));
    }
}
FIN
printf 'package dev.ejemplo.clinica;\n\npublic record Cita(String mascota, String hora, int minutos) {\n\n\tpublic String resumen() {\n\t\treturn hora + " " + mascota + " (" + minutos + " min)"; }\n}\n' > src/main/java/dev/ejemplo/clinica/Cita.java
cat > src/main/java/dev/ejemplo/clinica/Turnos.java <<'FIN'
package dev.ejemplo.clinica;

public class Turnos {

    static final int[][] HUECOS = {
        // lun  mar  mié  jue  vie
        {   8,   8,   6,   8,   4 },  // mañana
        {   6,   6,  10,   6,   0 },  // tarde
    };

    static int delDia(int dia) {
        return HUECOS[0][dia] + HUECOS[1][dia];
    }
}
FIN
git add .
GIT_AUTHOR_NAME="Marta Gil" GIT_AUTHOR_EMAIL="marta@example.com" git commit -qm "Agenda de citas"
cat > src/main/java/dev/ejemplo/clinica/Agenda.java <<'FIN'
package dev.ejemplo.clinica;

import java.util.List;
import java.util.ArrayList;
import java.util.Map;

public class Agenda
{
  private final List<Cita> citas = new ArrayList<>();

  public void apuntar( Cita cita )
  {
    if (cita.minutos()>45) throw new IllegalArgumentException("Demasiado larga");
    citas.add( cita );
  }

  public int minutosDe(String mascota)
  {
    return citas.stream().filter(c -> c.mascota().equals(mascota)).mapToInt(Cita::minutos).sum();
  }

  public static void main(String[] args)
  {
    Agenda agenda=new Agenda();
    agenda.apuntar(new Cita("Misu","09:00",20));
    agenda.apuntar(new Cita("Toby","09:30",30));
    agenda.apuntar(new Cita("Misu","12:00",15));
    System.out.println("Misu: "+agenda.minutosDe("Misu")+" minutos");
    System.out.println("Huecos del lunes: "+Turnos.delDia(0));
  }
}
FIN
git add .
GIT_AUTHOR_NAME="Luis Vega" GIT_AUTHOR_EMAIL="luis@example.com" git commit -qm "Citas de 45 minutos como mucho"
