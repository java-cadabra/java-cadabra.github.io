# Una tienda en Java con siete commits de dos personas, para investigar
guarda() {  # fecha, autor, mensaje
    correo=$(echo "$2" | cut -d' ' -f1 | tr 'A-Z' 'a-z')@example.com
    git add -A
    GIT_AUTHOR_NAME="$2" GIT_AUTHOR_EMAIL="$correo" GIT_AUTHOR_DATE="$1T10:00:00+0100" \
    GIT_COMMITTER_NAME="$2" GIT_COMMITTER_EMAIL="$correo" GIT_COMMITTER_DATE="$1T10:00:00+0100" git commit -q -m "$3"
}
precio() {  # iva, descuento
    cat <<FIN
public class Precio {

    static final double IVA = $1;
    static final double DESCUENTO = $2;

    static double total(double base) {
        return base * (1 - DESCUENTO) * (1 + IVA);
    }
}
FIN
}
git init -q -b main
echo '# Tienda' > README.md
guarda 2026-09-01 "Ana Ruiz" "Añade el README"
precio 0.21 0.05 > Precio.java
guarda 2026-09-08 "Ana Ruiz" "Añade el cálculo del precio"
printf 'pan;1.20\nleche;0.95\n' > productos.csv
guarda 2026-09-15 "Luis Vega" "Añade los primeros productos"
precio 0.21 0.15 > Precio.java
guarda 2026-10-02 "Luis Vega" "Ajusta la campaña de otoño"
printf 'pan;1.20\nleche;0.95\nhuevos;2.10\n' > productos.csv
guarda 2026-10-20 "Ana Ruiz" "Añade los huevos"
precio 0.10 0.15 > Precio.java
guarda 2026-11-05 "Luis Vega" "Prepara la Navidad"
printf '# Tienda\n\nPrecios con IVA incluido.\n' > README.md
guarda 2026-11-12 "Ana Ruiz" "Explica los precios en el README"
