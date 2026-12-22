# Una tienda con ramas que ordenar: una mal escrita, otra que ya no hace falta, y una nueva que crear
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
git branch experimento
printf '# Tienda\n\nPrecios con IVA.\n' > README.md
git add README.md
guarda "Añade el README"
git switch -q -c fatcura
printf 'public class Factura {\n}\n' > Factura.java
git add Factura.java
guarda "Empieza la factura"
git switch -q main
