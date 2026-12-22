# Una tienda con la versión 1.0.0 publicada, dos cambios sin etiquetar y una etiqueta que sobra
dia=1
guarda() {
    GIT_AUTHOR_DATE="2026-12-0${dia}T10:00:00+0100" GIT_COMMITTER_DATE="2026-12-0${dia}T10:00:00+0100" git commit -q -m "$1"
    dia=$((dia + 1))
}
git init -q --bare -b main servidor.git
git init -q -b main tienda
cd tienda
git remote add origin ../servidor.git
printf 'public class Precio {\n\n    static final double IVA = 0.21;\n}\n' > Precio.java
git add .
guarda "Añade el precio con IVA"
printf 'public class Carrito {\n\n    int productos;\n}\n' > Carrito.java
git add .
guarda "Añade el carrito"
GIT_COMMITTER_DATE="2026-12-02T12:00:00+0100" git tag -a v1.0.0 -m "Primera versión de la tienda"
printf 'public class Precio {\n\n    static final double IVA = 0.21;\n\n    static double redondea(double precio) {\n        return Math.round(precio * 100) / 100.0;\n    }\n}\n' > Precio.java
git add .
guarda "Corrige el redondeo de los precios"
printf 'public class Envio {\n\n    static final double GRATIS_DESDE = 30;\n}\n' > Envio.java
git add .
guarda "Añade el envío a domicilio"
git tag version-final
git push -q -u origin main v1.0.0 version-final
