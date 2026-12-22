# Un servidor en la carpeta de al lado (hace de GitHub) y un compañero, Luis, que sube un cambio cuando se lanza luis.sh
dia=1
guarda() {
    GIT_AUTHOR_DATE="2026-12-0${dia}T10:00:00+0100" GIT_COMMITTER_DATE="2026-12-0${dia}T10:00:00+0100" git commit -q -m "$1"
    dia=$((dia + 1))
}
git init -q --bare -b main servidor.git
git init -q -b main semilla
cd semilla
printf 'puerto=8080\nidioma=es\n' > tienda.properties
git add .
guarda "Añade la configuración"
printf 'public class Precio {\n\n    static final double IVA = 0.21;\n}\n' > Precio.java
git add .
guarda "Añade el IVA"
git push -q ../servidor.git main main:antigua
cd ..
rm -rf semilla
cat > luis.sh << 'FIN'
#!/usr/bin/env bash
# Hace de Luis, tu compañero: descarga la tienda en una carpeta temporal, guarda un cambio y lo sube al servidor
set -eu
cd "$(dirname "$0")"
servidor="$PWD/servidor.git"
if git --git-dir="$servidor" log --format=%s main | grep -q "Explica el horario"; then
    echo "Luis ya había subido su cambio."
    exit 0
fi
carpeta=$(mktemp -d)
trap 'rm -rf "$carpeta"' EXIT
export GIT_AUTHOR_NAME="Luis Gil" GIT_AUTHOR_EMAIL="luis@example.com" GIT_COMMITTER_NAME="Luis Gil" GIT_COMMITTER_EMAIL="luis@example.com"
git clone -q "$servidor" "$carpeta/tienda"
cd "$carpeta/tienda"
printf '# Tienda\n\nAbierta de lunes a sábado.\n' > README.md
git add README.md
git commit -q -m "Explica el horario de la tienda"
git push -q origin main
echo "Luis ha subido un commit a main: «Explica el horario de la tienda»."
FIN
