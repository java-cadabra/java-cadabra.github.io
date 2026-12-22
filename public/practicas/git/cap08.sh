# Una tienda con dos ramas que se quedaron atrás: una se rebasa sin problemas y la otra choca con main
dia=1
guarda() {
    GIT_AUTHOR_DATE="2026-12-0${dia}T10:00:00+0100" GIT_COMMITTER_DATE="2026-12-0${dia}T10:00:00+0100" git commit -q -m "$1"
    dia=$((dia + 1))
}
cambia() {  # sin sed -i, que en macOS es distinto
    sed "$1" "$2" > "$2.nuevo" && mv "$2.nuevo" "$2"
}
git init -q -b main
printf 'public class Precio {\n\n    static final double IVA = 0.21;\n}\n' > Precio.java
printf '# Tienda\n\nPrecios con IVA.\n' > README.md
git add .
guarda "Primera versión de la tienda"
git switch -q -c envios
printf 'public class Envio {\n\n    static final double COSTE = 4.95;\n}\n' > Envio.java
git add Envio.java
guarda "Añade los envíos"
printf 'public class Envio {\n\n    static final double COSTE = 4.95;\n    static final double GRATIS_DESDE = 50;\n}\n' > Envio.java
git add Envio.java
guarda "Añade el envío gratis"
git switch -q -c ofertas main
cambia 's/^Precios con IVA\.$/Precios con IVA. Ofertas cada lunes./' README.md
git add README.md
guarda "Anuncia las ofertas"
git switch -q main
cambia 's/^Precios con IVA\.$/Precios con IVA del 21 %./' README.md
git add README.md
guarda "Explica el IVA en el README"
