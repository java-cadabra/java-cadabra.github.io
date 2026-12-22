# Una tienda con tres líos: una rama con commits de borrador, un commit en la rama equivocada y una rama borrada por error
hora=10
guarda() {  # mensaje: guarda todo lo que haya, una hora después del anterior
    git add -A
    fecha="2026-12-01T${hora}:00:00+0100"
    GIT_AUTHOR_DATE="$fecha" GIT_COMMITTER_DATE="$fecha" git commit -q -m "$1"
    hora=$((hora + 1))
}
git init -q -b main
printf '# Tienda\n' > README.md
guarda "Primera versión de la tienda"
git switch -q -c ofertas
printf 'public class Oferta {\n\n    static final double DESCUETNO = 0.10;\n}\n' > Oferta.java
guarda "Añade las ofertas"
printf 'public class Oferta {\n\n    static final double DESCUENTO = 0.10;\n}\n' > Oferta.java
guarda "arreglo"
printf 'public class Cartel {\n\n    String texto = "Offers";\n}\n' > Cartel.java
guarda "Añade el cartel"
printf 'public class Cartel {\n\n    String texto = "Ofertas";\n}\n' > Cartel.java
guarda "wip"
git switch -q main
printf 'public class Caja {\n\n    boolean abierta;\n}\n' > Caja.java
guarda "Empieza la caja nueva"
git switch -q -c cupones main~1
printf 'public class Cupon {\n\n    String codigo;\n}\n' > Cupon.java
git add Cupon.java
git commit -q -m "Añade los cupones"
git switch -q main
git branch -q -D cupones
