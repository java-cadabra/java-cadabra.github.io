# Una tienda con tres ramas: una que se fusiona con avance rápido, otra con commit de fusión y otra que se queda sin fusionar
dia=1
guarda() {
    GIT_AUTHOR_DATE="2026-12-0${dia}T10:00:00+0100" GIT_COMMITTER_DATE="2026-12-0${dia}T10:00:00+0100" git commit -q -m "$1"
    dia=$((dia + 1))
}
git init -q -b main
printf 'puerto=8080\nidioma=es\n' > tienda.properties
git add tienda.properties
guarda "Añade la configuración"
printf 'public class Precio {\n\n    static final double IVA = 0.21;\n}\n' > Precio.java
git add Precio.java
guarda "Añade el IVA"
git switch -q -c cabecera
printf 'public class Cabecera {\n\n    String titulo = "Tienda";\n}\n' > Cabecera.java
git add Cabecera.java
guarda "Añade la cabecera"
git switch -q -c pie main
printf 'public class Pie {\n\n    String texto = "Gracias por su compra";\n}\n' > Pie.java
git add Pie.java
guarda "Añade el pie"
git switch -q -c borrador main
printf 'Probar una cabecera con el logo\n' > notas.txt
git add notas.txt
guarda "Prueba otra cabecera"
git switch -q main
