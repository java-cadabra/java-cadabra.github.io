# Una tienda que trabaja con Gitflow: la 1.0.0 publicada, la 1.1.0 lista en develop y una función a medio integrar
hora=10
guarda() {  # mensaje: guarda todo lo que haya, una hora después del anterior
    git add -A
    fecha="2026-12-01T${hora}:00:00+0100"
    GIT_AUTHOR_DATE="$fecha" GIT_COMMITTER_DATE="$fecha" git commit -q -m "$1"
    hora=$((hora + 1))
}
git init -q -b main
printf 'version=1.0.0\npuerto=8080\n' > tienda.properties
printf 'public class Precio {\n\n    static final double IVA = 0.12;\n}\n' > Precio.java
guarda "Primera versión de la tienda"
GIT_COMMITTER_DATE="2026-12-01T10:30:00+0100" git tag -a v1.0.0 -m "Primera versión"
git switch -q -c develop
git switch -q -c feature/envios
printf 'public class Envio {\n\n    static final double COSTE = 4.95;\n}\n' > Envio.java
guarda "Añade los envíos"
git switch -q develop
GIT_AUTHOR_DATE="2026-12-01T11:30:00+0100" GIT_COMMITTER_DATE="2026-12-01T11:30:00+0100" git merge -q --no-ff --no-edit feature/envios
git branch -q -d feature/envios
git switch -q -c feature/resenas
printf 'public class Resena {\n\n    int estrellas;\n}\n' > Resena.java
guarda "Añade las reseñas"
git switch -q develop
