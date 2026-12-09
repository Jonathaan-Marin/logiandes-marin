#!/bin/bash
set -euo pipefail

PITR=/var/lib/postgresql/16/pitr
SOCKET=/var/lib/postgresql/pitr-socket
SPOOL=/var/spool/pgbackrest-pitr
BIN=/usr/lib/postgresql/16/bin
TABLA=pitr_prueba_20261209_155100
TARGET='2026-12-09 20:53:00.34474+00'
BACKUP=20261209-192214F_20261209-205255D

echo '=== 11.11 VALIDACION PREVIA ==='

test ! -e "$PITR"
test ! -e "$SOCKET"
test ! -e "$SPOOL"

if ss -lnt | grep -q ':5434 '; then
    echo 'Puerto 5434 ocupado.'
    exit 2
fi

ESTADO=$(sudo -u postgres psql -X -Atqc \
    'SELECT pg_is_in_recovery();' -d postgres)

test "$ESTADO" = t

ORIGINAL=$(sudo -u postgres psql -X -Atqc \
    "SELECT count(*) FROM $TABLA;" -d logiandes)

test "$ORIGINAL" -eq 70

echo "Registros actuales replica: $ORIGINAL"

DISCO=$(df -B1 --output=avail /var/lib/postgresql | tail -n 1)
TAMANO=$(sudo du -sb /var/lib/postgresql/16/patroni | cut -f1)
MEMORIA=$(awk '/MemAvailable:/ {print $2}' /proc/meminfo)

test "$DISCO" -gt $((TAMANO * 3 + 2147483648))
test "$MEMORIA" -gt 524288

sudo -u postgres pgbackrest --stanza=logiandes info

echo '=== 11.12 DIRECTORIOS AISLADOS ==='

sudo install -d -o postgres -g postgres -m 700 "$PITR"
sudo install -d -o postgres -g postgres -m 700 "$SOCKET"
sudo install -d -o postgres -g postgres -m 700 "$SPOOL"

limpiar() {
    if sudo -u postgres "$BIN/pg_ctl" -D "$PITR" status >/dev/null 2>&1; then
        sudo -u postgres "$BIN/pg_ctl" \
            -D "$PITR" -m fast -w stop
    fi
}

trap limpiar EXIT

echo '=== 11.13 RESTAURACION DESDE S3 ==='

INICIO=$(python3 -c 'import time; print(time.monotonic())')

sudo -u postgres pgbackrest \
    --stanza=logiandes \
    --pg1-path="$PITR" \
    --spool-path="$SPOOL" \
    --set="$BACKUP" \
    --type=time \
    --target="$TARGET" \
    --target-timeline=5 \
    --target-action=promote \
    restore

echo '=== 11.14 CONFIGURACION AISLADA ==='

sudo test -f "$PITR/recovery.signal"

sudo rm -f "$PITR/standby.signal"

# Configuracion exclusiva para la instancia restaurada.
# No se modifica la configuracion de Patroni.

sudo -u postgres tee "$PITR/pitr.conf" >/dev/null <<EOF
data_directory = '$PITR'
hba_file = '$PITR/pitr_hba.conf'
ident_file = '$PITR/pitr_ident.conf'
listen_addresses = ''
port = 5434
unix_socket_directories = '$SOCKET'
unix_socket_permissions = 0700
shared_buffers = 64MB
work_mem = 2MB
maintenance_work_mem = 32MB
max_connections = 50
max_worker_processes = 8
max_wal_senders = 10
max_prepared_transactions = 0
max_locks_per_transaction = 64
hot_standby = on
wal_level = replica
archive_mode = off
archive_command = ''
synchronous_standby_names = ''
synchronous_commit = local
primary_conninfo = ''
primary_slot_name = ''
ssl = off
logging_collector = off
EOF

sudo -u postgres tee "$PITR/pitr_hba.conf" >/dev/null <<EOF
local all postgres peer
local all all reject
EOF

sudo -u postgres touch "$PITR/pitr_ident.conf"

# Aislar parametros heredados de la instancia original.
# Los parametros de recuperacion se conservan.

sudo -u postgres tee -a "$PITR/postgresql.auto.conf" >/dev/null <<EOF

data_directory = '$PITR'
hba_file = '$PITR/pitr_hba.conf'
ident_file = '$PITR/pitr_ident.conf'
listen_addresses = ''
port = 5434
unix_socket_directories = '$SOCKET'
unix_socket_permissions = 0700
archive_mode = off
archive_command = ''
primary_conninfo = ''
primary_slot_name = ''
synchronous_standby_names = ''
synchronous_commit = local
shared_buffers = 64MB
ssl = off
restore_command = 'pgbackrest --stanza=logiandes --pg1-path=$PITR --spool-path=$SPOOL --archive-async=n archive-get %f %p'
EOF

echo '=== 11.15 INICIO POSTGRESQL PITR ==='

sudo -u postgres "$BIN/pg_ctl" \
    -D "$PITR" \
    -l "$PITR/pitr-startup.log" \
    -o "-c config_file=$PITR/pitr.conf -c data_directory=$PITR -c port=5434 -c listen_addresses='' -c unix_socket_directories=$SOCKET -c archive_mode=off -c primary_conninfo='' -c primary_slot_name='' -c synchronous_standby_names='' -c ssl=off" \
    -w -t 300 start

echo '=== ESPERANDO FINALIZACION RECUPERACION ==='

RECUPERADO=f

for i in $(seq 1 300); do

    ESTADO=$(sudo -u postgres psql \
        -h "$SOCKET" -p 5434 -X -Atqc \
        'SELECT pg_is_in_recovery();' \
        -d postgres 2>/dev/null || true)

    if test "$ESTADO" = f; then
        RECUPERADO=t
        break
    fi

    sleep 2
done

if test "$RECUPERADO" != t; then
    sudo tail -n 80 "$PITR/pitr-startup.log"
    echo 'No se completo la recuperacion PITR.'
    exit 3
fi

echo '=== 11.16 VALIDACION DE DATOS ==='

TOTAL=$(sudo -u postgres psql \
    -h "$SOCKET" -p 5434 -X -Atqc \
    "SELECT count(*) FROM $TABLA;" \
    -d logiandes)

ELIMINADOS=$(sudo -u postgres psql \
    -h "$SOCKET" -p 5434 -X -Atqc \
    "SELECT count(*) FROM $TABLA WHERE id BETWEEN 1 AND 30;" \
    -d logiandes)

VALIDOS=$(sudo -u postgres psql \
    -h "$SOCKET" -p 5434 -X -Atqc \
    "SELECT count(*) FROM $TABLA WHERE id BETWEEN 1 AND 100 AND descripcion = concat(chr(80),chr(73),chr(84),chr(82),id);" \
    -d logiandes)

FIN=$(python3 -c 'import time; print(time.monotonic())')

echo "REGISTROS_RESTAURADOS=$TOTAL"
echo "REGISTROS_ELIMINADOS_RECUPERADOS=$ELIMINADOS"
echo "REGISTROS_CON_CONTENIDO_VALIDO=$VALIDOS"

test "$TOTAL" -eq 100
test "$ELIMINADOS" -eq 30
test "$VALIDOS" -eq 100

echo '=== 11.17 TIEMPO DE RECUPERACION ==='

python3 -c "print('RTO_PITR_SEGUNDOS=%.3f' % ($FIN - $INICIO))"

echo '=== EVIDENCIA DEL PUNTO DE RECUPERACION ==='

sudo grep -Ei \
    'recovery stopping|recovery target|archive recovery complete|redo done|selected new timeline' \
    "$PITR/pitr-startup.log" || true

echo '=== VALIDACION INSTANCIA AISLADA ==='

sudo -u postgres psql \
    -h "$SOCKET" -p 5434 -X -d postgres \
    -c 'SHOW data_directory;' \
    -c 'SHOW port;' \
    -c 'SHOW archive_mode;' \
    -c 'SELECT pg_is_in_recovery();'

echo '=== 11.18 DETENCION INSTANCIA TEMPORAL ==='

sudo -u postgres "$BIN/pg_ctl" \
    -D "$PITR" -m fast -w stop

echo '=== 11.19 VALIDACION CLUSTER ORIGINAL ==='

sudo -u postgres /opt/patroni/bin/patronictl \
    -c /etc/patroni/patroni.yml list

ORIGINAL=$(sudo -u postgres psql -X -Atqc \
    "SELECT count(*) FROM $TABLA;" \
    -d logiandes)

test "$ORIGINAL" -eq 70

echo "REGISTROS_CLUSTER_ORIGINAL=$ORIGINAL"

echo '=== RESUMEN FINAL PITR ==='

echo "BACKUP=$BACKUP"
echo "PITR_TARGET=$TARGET"
echo "REGISTROS_ORIGINALES=100"
echo "REGISTROS_POST_INCIDENTE=70"
echo "REGISTROS_RESTAURADOS=$TOTAL"
echo "REGISTROS_RECUPERADOS=$ELIMINADOS"
echo 'INTEGRIDAD=OK'
echo 'PITR=EXITOSO'