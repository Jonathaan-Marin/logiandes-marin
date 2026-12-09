set -e

echo '=== Estado cluster ==='

sudo -u postgres /opt/patroni/bin/patronictl \
    -c /etc/patroni/patroni.yml list

ESTADO=$(sudo -u postgres psql -p 5432 -d postgres -Atqc 'SELECT pg_is_in_recovery();')

test $ESTADO = f

echo '=== Validacion archivado WAL ==='

ARCHIVE=$(sudo -u postgres psql -p 5432 -d postgres -Atqc 'SHOW archive_mode;')

test $ARCHIVE = on

sudo -u postgres pgbackrest --stanza=logiandes info

sudo -u postgres pgbackrest --stanza=logiandes check

echo '=== Creacion tabla exclusiva PITR ==='

TABLA=pitr_prueba_20261209_155100

sudo -u postgres psql -X -v ON_ERROR_STOP=1 -d logiandes \
    -c "CREATE TABLE $TABLA (id integer PRIMARY KEY, descripcion text NOT NULL, fecha timestamptz DEFAULT clock_timestamp());"

echo '=== Insercion de 100 registros ==='

sudo -u postgres psql -X -v ON_ERROR_STOP=1 -d logiandes \
    -c "INSERT INTO $TABLA (id, descripcion) SELECT i, concat(chr(80), chr(73), chr(84), chr(82), i) FROM generate_series(1,100) AS i;"

echo '=== Validacion registros originales ==='

ANTES=$(sudo -u postgres psql -X -Atqc "SELECT count(*) FROM $TABLA;" -d logiandes)

test $ANTES -eq 100

echo REGISTROS_ANTES=$ANTES

echo '=== Respaldo diferencial previo al incidente ==='

sudo -u postgres pgbackrest \
    --stanza=logiandes \
    --type=diff backup

echo '=== Punto temporal de recuperacion ==='

OBJETIVO=$(sudo -u postgres psql -X -Atqc 'SELECT clock_timestamp();' -d logiandes)

echo PITR_TARGET=$OBJETIVO

sleep 3

echo '=== Eliminacion controlada ==='

sudo -u postgres psql -X -v ON_ERROR_STOP=1 -d logiandes \
    -c "DELETE FROM $TABLA WHERE id BETWEEN 1 AND 30;"

DESPUES=$(sudo -u postgres psql -X -Atqc "SELECT count(*) FROM $TABLA;" -d logiandes)

test $DESPUES -eq 70

echo REGISTROS_DESPUES=$DESPUES

echo '=== Archivado WAL posterior al incidente ==='

sudo -u postgres psql -X -v ON_ERROR_STOP=1 -d postgres \
    -c 'SELECT pg_switch_wal();'

sudo -u postgres pgbackrest --stanza=logiandes check

sudo -u postgres psql -d postgres -c \
    'SELECT archived_count, failed_count, last_archived_wal, last_archived_time FROM pg_stat_archiver;'

echo '=== Estado final repositorio ==='

sudo -u postgres pgbackrest --stanza=logiandes info

echo '=== RESUMEN PITR ==='

echo TABLA=$TABLA
echo PITR_TARGET=$OBJETIVO
echo REGISTROS_ANTES=$ANTES
echo REGISTROS_DESPUES=$DESPUES
echo REGISTROS_ELIMINADOS=30