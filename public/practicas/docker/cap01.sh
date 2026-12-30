# La web vieja de la clínica, en marcha, y la página nueva sin publicar
docker run -d --name cap01-vieja -p 127.0.0.1:8091:80 nginx:1.30-alpine > /dev/null || {
    docker rm -f cap01-vieja > /dev/null 2>&1
    echo 'No se ha podido arrancar cap01-vieja. Si el puerto 8091 está ocupado, libéralo y vuelve a lanzar el script.' >&2
    exit 1
}
cat > index.html <<'FIN'
<!DOCTYPE html>
<html lang="es">
<head><meta charset="utf-8"><title>Clínica Huellas</title></head>
<body>
    <h1>Clínica Huellas</h1>
    <p>Web cerrada por obras.</p>
</body>
</html>
FIN
chmod 644 index.html
docker cp -q index.html cap01-vieja:/usr/share/nginx/html/index.html
cat > index.html <<'FIN'
<!DOCTYPE html>
<html lang="es">
<head><meta charset="utf-8"><title>Clínica Huellas</title></head>
<body>
    <h1>Clínica Huellas</h1>
    <p>Abrimos de lunes a viernes, de 9 a 20 h. Urgencias, las 24 horas.</p>
</body>
</html>
FIN
