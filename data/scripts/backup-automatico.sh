#!/bin/bash
set -euo pipefail

TIPO="${1:-diff}"

case "$TIPO" in
    full|diff) ;;
    *) exit 1 ;;
esac

ESTADO=$(psql -p 5432 -d postgres -Atqc \
    "SELECT pg_is_in_recovery();")

if [ "$ESTADO" = "f" ]; then
    echo "$(date -Is) - Iniciando respaldo $TIPO"
    pgbackrest --stanza=logiandes --type="$TIPO" backup
else
    echo "$(date -Is) - Nodo replica. Respaldo omitido."
fi
