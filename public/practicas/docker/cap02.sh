# La copia de seguridad y la base de datos de la clínica, las dos paradas por un fallo
docker run -d --name cap02-copia alpine:3.25 sh -c 'echo "Copia de seguridad de la clínica Huellas"; echo "Buscando las fichas…"; echo "ERROR: no existe /datos/fichas.csv" >&2; exit 3' > /dev/null
docker run -d --name cap02-bd postgres:18-alpine > /dev/null
docker wait cap02-copia cap02-bd > /dev/null  # hasta que se paren las dos
cat > respuestas.txt <<'FIN'
codigo=
archivo=
FIN
cat > bd.env <<'FIN'
# Base de datos de las citas
POSTGRES_PASSWORD=huellas-2027
POSTGRES_DB=huellas
FIN
cat > citas.sql <<'FIN'
create table citas (id int primary key, mascota text, dia date);
insert into citas values (1, 'Luna', '2027-01-11'), (2, 'Toby', '2027-01-11'), (3, 'Nala', '2027-01-12');
FIN
