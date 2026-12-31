# La web de la clínica en marcha con una imagen vieja, aunque `latest` ya señala a la nueva
set -e
if docker container inspect cap03-web cap03-sala 2> /dev/null | grep -q '"Id"'; then
    echo 'Ya tienes contenedores de esta práctica. Para empezar otra vez, bórralos: docker rm -f cap03-web cap03-sala' >&2
    exit 1
fi
pagina() {
    cat > pagina.html <<FIN
<!DOCTYPE html>
<html lang="es">
<head><meta charset="utf-8"><title>$1</title></head>
<body>
    <h1>Clínica Huellas</h1>
    <p>$1</p>
</body>
</html>
FIN
    chmod 644 pagina.html
    docker cp -q pagina.html cap03-base:/usr/share/nginx/html/index.html
    docker commit --change "LABEL cap03=$2" cap03-base "cap03-web:$2" > /dev/null
    rm pagina.html
}
docker create --name cap03-base nginx:1.30-alpine > /dev/null
pagina 'Horario de verano: de 9 a 14 h.' 1.0
pagina 'Horario de invierno: de 9 a 20 h.' 1.1
docker rm cap03-base > /dev/null
docker tag cap03-web:1.0 cap03-web:latest
docker run -d --name cap03-web -p 127.0.0.1:8093:80 cap03-web:latest > /dev/null || {
    docker rm -f cap03-web > /dev/null 2>&1
    echo 'No se ha podido arrancar cap03-web. Si el puerto 8093 está ocupado, mira con docker ps qué contenedor lo usa, libéralo y vuelve a lanzar el script.' >&2
    exit 1
}
docker tag cap03-web:1.1 cap03-web:latest
cat > respuestas.txt <<'FIN'
en_marcha=
latest=
FIN
