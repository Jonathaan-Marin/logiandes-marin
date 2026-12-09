#!/bin/bash
set -euo pipefail

PITR=/var/lib/postgresql/16/pitr
SOCKET=/var/lib/postgresql/pitr-socket
BIN=/usr/lib/postgresql/16/bin
TABLA=pitr_prueba_20261209_155100

echo '=== 1. VALIDACION PREVIA ==='

sudo test -f "$PITR/recovery.signal"
sudo test -f "$PITR/global/pg_control"

if sudo -u postgres "$BIN/pg_ctl" -D "$PITR" status >/dev/null 2>&1; then
    echo 'La instancia PITR ya esta ejecutandose.'
    exit 2
fi

ESTADO=$(sudo -u postgres psql -X -Atqc \
    'SELECT pg_is_in_recovery();' -d postgres)

test "$ESTADO" = t

echo 'Replica original operativa.'

echo '=== 2. CORRECCION RESTORE_COMMAND ==='

sudo cp -a "$PITR/postgresql.auto.conf" \
    "$PITR/postgresql.auto.conf.pre-correccion"

sudo sed -i \
    '/^[[:space:]]*restore_command[[:space:]]*=/d' \
    "$PITR/postgresql.auto.conf"

sudo -u postgres tee -a "$PITR/postgresql.auto.conf" >/dev/null <<EOF

restore_command = 'pgbackrest --stanza=logiandes --pg1-path=$PITR --archive-async=y --spool-path=/var/spool/pgbackrest-pitr archive-get %f "%p"'
EOF

sudo grep '^restore_command' "$PITR/postgresql.auto.conf"

echo '=== 3. VALIDACION TIMELINE 5 ==='

HISTORIAL=$(sudo -u postgres mktemp /tmp/pitr-history.XXXXXX)

sudo -u postgres pgbackrest \
    --stanza=logiandes \
    --pg1-path="$PITR" \
    --archive-async=y \
    --spool-path=/var/spool/pgbackrest-pitr \
    archive-get 00000005.history "$HISTORIAL"

sudo test -s "$HISTORIAL"
sudo cat "$HISTORIAL"
sudo rm -f "$HISTORIAL"

echo 'Historial timeline 5 recuperado.'

limpiar() {
    if sudo -u postgres "$BIN/pg_ctl" \
        -D "$PITR" status >/dev/null 2>&1; then

        sudo -u postgres "$BIN/pg_ctl" \
            -D "$PITR" -m fast -w stop
    fi
}

trap limpiar EXIT

echo '=== 4. INICIO RECUPERACION PITR ==='

INICIO=$(python3 -c 'import time; print(time.monotonic())')

if ! sudo -u postgres "$BIN/pg_ctl" \
    -D "$PITR" \
    -l "$PITR/pitr-correccion.log" \
    -o "-c config_file=$PITR/pitr.conf -c data_directory=$PITR -c port=5434 -c listen_addresses='' -c unix_socket_directories=$SOCKET -c archive_mode=off -c primary_conninfo='' -c primary_slot_name='' -c synchronous_standby_names='' -c ssl=off" \
    -w -t 300 start; then

    sudo tail -n 100 "$PITR/pitr-correccion.log"
    exit 3
fi

echo '=== 5. ESPERANDO RECUPERACION WAL ==='

RECUPERADO=f

for i in $(seq 1 150); do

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
    sudo tail -n 100 "$PITR/pitr-correccion.log"
    exit 4
fi

echo '=== 6. VALIDACION REGISTROS RECUPERADOS ==='

TOTAL=$(sudo -u postgres psql \
    -h "$SOCKET" -p 5434 -X -Atqc \
    "SELECT count(*) FROM $TABLA;" -d logiandes)

RECUPERADOS=$(sudo -u postgres psql \
    -h "$SOCKET" -p 5434 -X -Atqc \
    "SELECT count(*) FROM $TABLA WHERE id BETWEEN 1 AND 30;" \
    -d logiandes)

VALIDOS=$(sudo -u postgres psql \
    -h "$SOCKET" -p 5434 -X -Atqc \
    "SELECT count(*) FROM $TABLA WHERE id BETWEEN 1 AND 100 AND descripcion = concat(chr(80),chr(73),chr(84),chr(82),id);" \
    -d logiandes)

FIN=$(python3 -c 'import time; print(time.monotonic())')

echo "REGISTROS_RESTAURADOS=$TOTAL"
echo "REGISTROS_ELIMINADOS_RECUPERADOS=$RECUPERADOS"
echo "REGISTROS_VALIDOS=$VALIDOS"

test "$TOTAL" -eq 100
test "$RECUPERADOS" -eq 30
test "$VALIDOS" -eq 100

echo '=== 7. MEDICION TIEMPOS ==='

python3 - "$INICIO" "$FIN" <<'PY'
import sys

recuperacion = float(sys.argv[2]) - float(sys.argv[1])
restauracion = 19.269

print(f"RESTAURACION_RESPALDO_SEGUNDOS={restauracion:.3f}")
print(f"RECUPERACION_WAL_Y_VALIDACION_SEGUNDOS={recuperacion:.3f}")
print(f"TIEMPO_OPERATIVO_ACUMULADO_SEGUNDOS={restauracion + recuperacion:.3f}")
PY

echo '=== 8. EVIDENCIA RECUPERACION TEMPORAL ==='

sudo grep -Ei \
    'recovery stopping|recovery target|archive recovery complete|redo done|selected new timeline' \
    "$PITR/pitr-correccion.log" || true

sudo -u postgres psql \
    -h "$SOCKET" -p 5434 -X -d postgres \
    -c 'SHOW data_directory;' \
    -c 'SHOW port;' \
    -c 'SHOW archive_mode;' \
    -c 'SHOW listen_addresses;' \
    -c 'SELECT pg_is_in_recovery();'

echo '=== 9. DETENCION INSTANCIA PITR ==='

sudo -u postgres "$BIN/pg_ctl" \
    -D "$PITR" -m fast -w stop

echo '=== 10. VALIDACION CLUSTER PRINCIPAL ==='

sudo -u postgres /opt/patroni/bin/patronictl \
    -c /etc/patroni/patroni.yml list

ORIGINAL=$(sudo -u postgres psql -X -Atqc \
    "SELECT count(*) FROM $TABLA;" -d logiandes)

test "$ORIGINAL" -eq 70

echo '=== RESUMEN FINAL PITR ==='

echo 'PITR_TARGET=2026-12-09 20:53:00.34474+00'
echo 'REGISTROS_ANTES_INCIDENTE=100'
echo "REGISTROS_CLUSTER_ORIGINAL=$ORIGINAL"
echo "REGISTROS_RESTAURADOS=$TOTAL"
echo "REGISTROS_RECUPERADOS=$RECUPERADOS"
echo 'INTEGRIDAD=OK'
echo 'PITR=EXITOSO'