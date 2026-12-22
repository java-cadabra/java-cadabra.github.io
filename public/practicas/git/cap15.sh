# Una tienda pequeña para mirar por dentro: dos archivos iguales, una etiqueta anotada y una fusión
hora=10
guarda() {  # mensaje: guarda todo lo que haya, una hora después del anterior
    git add -A
    fecha="2026-12-01T${hora}:00:00+0100"
    GIT_AUTHOR_DATE="$fecha" GIT_COMMITTER_DATE="$fecha" git commit -q -m "$1"
    hora=$((hora + 1))
}
git init -q -b main
mkdir docs
printf '# Tienda\n' > README.md
printf '# Tienda\n' > docs/portada.md
printf 'puerto=8080\n' > tienda.properties
guarda "Primera versión de la tienda"
GIT_COMMITTER_DATE="2026-12-01T10:30:00+0100" git tag -a v1.0.0 -m "Primera versión"
git switch -q -c envios
printf 'public class Envio {\n\n    static final double COSTE = 4.95;\n}\n' > Envio.java
guarda "Añade los envíos"
git switch -q main
GIT_AUTHOR_DATE="2026-12-01T12:30:00+0100" GIT_COMMITTER_DATE="2026-12-01T12:30:00+0100" git merge -q --no-ff --no-edit envios
git branch -q -d envios
