# Una tienda con dos ramas que chocan con main: una hay que fusionarla resolviendo los conflictos, y la otra se aborta
dia=1
guarda() {
    GIT_AUTHOR_DATE="2026-12-0${dia}T10:00:00+0100" GIT_COMMITTER_DATE="2026-12-0${dia}T10:00:00+0100" git commit -q -m "$1"
    dia=$((dia + 1))
}
cambia() {  # sin sed -i, que en macOS es distinto
    sed "$1" "$2" > "$2.nuevo" && mv "$2.nuevo" "$2"
}
git init -q -b main
printf 'public class Precio {\n\n    static final double IVA = 0.21;\n    static final double DESCUENTO = 0.10;\n}\n' > Precio.java
printf '# Tienda\n\nPrecios con IVA.\n' > README.md
printf 'puerto=8080\nidioma=es\n' > tienda.properties
git add .
guarda "Primera versión de la tienda"
git switch -q -c rebajas
cambia 's/DESCUENTO = 0.10/DESCUENTO = 0.20/' Precio.java
echo 'Rebajas de enero: 20 %.' >> README.md
printf 'rebajas=si\n' >> tienda.properties
git add .
guarda "Prepara las rebajas"
git switch -q main
cambia 's/DESCUENTO = 0.10/DESCUENTO = 0.15/' Precio.java
printf 'Envío gratis desde 50 €.\n' >> README.md
git add .
guarda "Sube el descuento y anuncia el envío gratis"
git switch -q -c prueba main~1
cambia 's/DESCUENTO = 0.10/DESCUENTO = 0.50/' Precio.java
git add Precio.java
guarda "Prueba un descuento enorme"
git switch -q main
