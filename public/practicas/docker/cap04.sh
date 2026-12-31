# La base de datos de las fichas, en marcha y con sus datos en un volumen sin nombre, y la carpeta de la web
set -e
if docker container inspect cap04-bd cap04-web 2> /dev/null | grep -q '"Id"' || docker volume inspect cap04-datos > /dev/null 2>&1; then
    echo 'Ya tienes cosas de esta práctica. Para empezar otra vez, bórralas: docker rm -f -v cap04-bd cap04-web; docker volume rm cap04-datos' >&2
    exit 1
fi
cat > bd.env <<'FIN'
# Base de datos de las fichas
POSTGRES_PASSWORD=huellas-2027
POSTGRES_DB=huellas
FIN
mkdir web
cat > web/index.html <<'FIN'
<!DOCTYPE html>
<html lang="es">
<head><meta charset="utf-8"><title>Clínica Huellas</title></head>
<body>
    <h1>Clínica Huellas</h1>
    <p>Horario: de 9 a 14 h.</p>
</body>
</html>
FIN
docker run -d --name cap04-bd --env-file bd.env postgres:19-alpine > /dev/null
echo 'Esperando a la base de datos…'
# Por red solo responde cuando ha terminado de crear la base de datos
for i in $(seq 60); do
    docker exec cap04-bd pg_isready -q -h 127.0.0.1 && break
    sleep 1
done
docker exec -i cap04-bd psql -q -v ON_ERROR_STOP=1 -U postgres -d huellas <<'FIN'
create table mascotas (id int primary key, nombre text, especie text);
insert into mascotas values (1, 'Luna', 'perro'), (2, 'Toby', 'perro'), (3, 'Nala', 'gato'), (4, 'Kira', 'gato'), (5, 'Coco', 'loro');
FIN
