# Una tienda con cuatro pull requests: el tuyo (resenas), con un cambio pedido en la revisión, y tres aprobados que hay que fusionar
dia=1
guarda() {
    GIT_AUTHOR_DATE="2026-12-0${dia}T10:00:00+0100" GIT_COMMITTER_DATE="2026-12-0${dia}T10:00:00+0100" git commit -q -m "$1"
    dia=$((dia + 1))
}
git init -q --bare -b main servidor.git
git init -q -b main tienda
cd tienda
git remote add origin ../servidor.git
printf '# Tienda\n' > README.md
printf 'public class Precio {\n\n    static final double BASE = 10;\n}\n' > Precio.java
git add .
guarda "Primera versión de la tienda"
git switch -q -c resenas
printf 'public class Resena {\n\n    int puntos;\n    String texto;\n}\n' > Resena.java
git add .
guarda "Añade las reseñas"
git switch -q -c envios main
printf 'public class Envio {\n\n    static final double COSTE = 4.95;\n}\n' > Envio.java
git add .
guarda "Añade los envíos"
printf 'public class Envio {\n\n    static final double COSTE = 4.95;\n    static final double GRATIS_DESDE = 50;\n}\n' > Envio.java
git add .
guarda "Añade el envío gratis"
git switch -q -c ofertas main
printf 'public class Oferta {\n\n    static final double DESCUETNO = 0.10;\n}\n' > Oferta.java
git add .
guarda "Empieza las ofertas"
printf 'public class Oferta {\n\n    static final double DESCUENTO = 0.10;\n}\n' > Oferta.java
git add .
guarda "Arregla una errata"
git switch -q -c iva main
printf 'public class Iva {\n\n    static final double GENERAL = 0.21;\n}\n' > Iva.java
git add .
guarda "Añade el IVA general"
printf 'public class Iva {\n\n    static final double GENERAL = 0.21;\n    static final double REDUCIDO = 0.10;\n}\n' > Iva.java
git add .
guarda "Añade el IVA reducido"
git switch -q main
printf '# Tienda\n\nArranca en el puerto 8080.\n' > README.md
git add .
guarda "Explica cómo arrancar la tienda"
git push -q -u origin main resenas envios ofertas iva
git branch -q -D envios ofertas iva
