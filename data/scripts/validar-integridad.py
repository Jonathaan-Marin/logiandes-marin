import argparse
import csv
import psycopg

parser = argparse.ArgumentParser()
parser.add_argument("archivo")
args = parser.parse_args()

with open(args.archivo, newline="") as f:
    filas = list(csv.DictReader(f))

prueba = filas[0]["prueba_id"]

confirmadas = {
    int(r["id"]) for r in filas if r["estado"] == "ACK"
}

dsn = (
    "host=10.0.11.10 port=5432 "
    "dbname=logiandes user=logiandes_app "
    "sslmode=verify-full connect_timeout=3"
)

with psycopg.connect(dsn) as conn:
    with conn.cursor() as cur:
        cur.execute(
            "SELECT id FROM transacciones_carga WHERE prueba_id = %s",
            (prueba,)
        )
        almacenadas = {r[0] for r in cur.fetchall()}

perdidas = confirmadas - almacenadas
adicionales = almacenadas - confirmadas

print("=== VALIDACION DE INTEGRIDAD ===")
print(f"Prueba ID: {prueba}")
print(f"ACK registrados: {len(confirmadas)}")
print(f"Registros PostgreSQL: {len(almacenadas)}")
print(f"ACK perdidos: {len(perdidas)}")
print(f"Registros sin ACK: {len(adicionales)}")
print(f"IDs perdidos: {sorted(perdidas)}")
print(f"Integridad: {'OK' if confirmadas == almacenadas else 'REVISAR'}")
