# Una tienda con cuatro líos: un cambio que sobra, algo preparado de más, un commit incompleto y otro equivocado
dia=1
guarda() {
    GIT_AUTHOR_DATE="2026-12-0${dia}T10:00:00+0100" GIT_COMMITTER_DATE="2026-12-0${dia}T10:00:00+0100" git commit -q -m "$1"
    dia=$((dia + 1))
}
git init -q -b main
printf 'puerto=8080\nidioma=es\n' > tienda.properties
git add tienda.properties
guarda "Añade la configuración"
printf 'public class Precio {\n\n    static final double IVA = 0.21;\n}\n' > Precio.java
git add Precio.java
guarda "Añade el IVA"
printf 'public class Precio {\n\n    static final double IVA = 0.31;\n}\n' > Precio.java
git add Precio.java
guarda "Cambia el IVA"
printf 'public class Ticket {\n\n    Resumen resumen;\n}\n' > Ticket.java
git add Ticket.java
guarda "Añade el tiket"

printf 'public class Resumen {\n}\n' > Resumen.java
printf 'puerto=9999\nidioma=klingon\n' > tienda.properties
echo 'Ideas para enero' > ideas.txt
git add ideas.txt
