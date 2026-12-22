# Una tienda con un cambio a medias en carrito, un fallo escondido en main, su arreglo en otra rama y unas ofertas por terminar
hora=10
guarda() {  # mensaje: guarda todo lo que haya, una hora después del anterior
    git add -A
    fecha="2026-12-01T${hora}:00:00+0100"
    GIT_AUTHOR_DATE="$fecha" GIT_COMMITTER_DATE="$fecha" git commit -q -m "$1"
    hora=$((hora + 1))
}
mkdir tienda
cd tienda
git init -q -b main
printf '#!/usr/bin/env bash\n# Precio con IVA, sin decimales\nbase=$1\necho $((base * 121 / 100))\n' > total.sh
printf '#!/usr/bin/env bash\n# Un producto de 150 cuesta 181 con IVA\nif [ "$(bash total.sh 150)" = 181 ]; then echo "bien"; else echo "mal"; exit 1; fi\n' > comprobar.sh
guarda "Añade el cálculo del total"
printf '# Tienda\n' > README.md
guarda "Añade el README"
GIT_COMMITTER_DATE="2026-12-01T11:30:00+0100" git tag -a v1.0.0 -m "Primera versión"
printf 'public class Envio {\n\n    static final double COSTE = 4.95;\n}\n' > Envio.java
guarda "Añade los envíos"
printf '# Tienda\n\nEnvíos a toda la península.\n' > README.md
guarda "Explica los envíos en el README"
printf '#!/usr/bin/env bash\n# Precio con IVA, sin decimales\nbase=$1\niva=21\necho $((base * (100 + iva) / 100))\n' > total.sh
guarda "Pasa el IVA a una variable"
printf 'public class Carrito {\n\n    int productos;\n}\n' > Carrito.java
guarda "Añade el carrito"
printf '#!/usr/bin/env bash\n# Precio con IVA, sin decimales\nbase=$1\niva=21\necho $((base / 100 * (100 + iva)))\n' > total.sh
guarda "Ordena el cálculo del total"
printf 'public class Oferta {\n\n}\n' > Oferta.java
guarda "Empieza las ofertas"
printf '# Tienda\n\nEnvíos a toda la península.\nOfertas cada lunes.\n' > README.md
guarda "Explica las ofertas en el README"
printf 'puerto=8080\n' > tienda.properties
guarda "Añade la configuración"
git branch -q ofertas
git switch -q -c arreglos
printf '#!/usr/bin/env bash\n# Precio con IVA, sin decimales\nbase=$1\niva=21\necho $((base * (100 + iva) / 100))\n' > total.sh
guarda "Multiplica antes de dividir"
printf 'puerto=9999\n' > tienda.properties
guarda "Prueba otro puerto"
git switch -q -c carrito main
printf 'public class Carrito {\n\n    int productos;\n    double total;\n}\n' > Carrito.java
guarda "Añade el total al carrito"
printf 'public class Carrito {\n\n    int productos;\n    double total;\n    // A medias: falta vaciar el carrito\n}\n' > Carrito.java
