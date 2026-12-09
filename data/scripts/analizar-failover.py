import argparse
import csv
import json
import math
import psycopg

parser = argparse.ArgumentParser()
parser.add_argument("csv")
parser.add_argument("marca")
parser.add_argument("--primario", required=True)
args = parser.parse_args()

with open(args.csv, newline="") as f:
    filas = list(csv.DictReader(f))

with open(args.marca) as f:
    marca = json.load(f)

t0 = float(marca["monotonic"])
prueba = filas[0]["prueba_id"]

acks = [r for r in filas if r["estado"] == "ACK"]
errores = [r for r in filas if r["estado"] == "ERROR"]

recuperadas = [
    r for r in acks
    if float(r["fin_monotonic"]) >= t0
    and r["servidor"].split("/")[0] != args.primario
]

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

confirmadas = {int(r["id"]) for r in acks}
perdidas = confirmadas - almacenadas

print("=== RESULTADOS FAILOVER ===")
print(f"Prueba: {prueba}")
print(f"Modo: {marca['modo']}")
print(f"Primario original: {args.primario}")
print(f"Intentos: {len(filas)}")
print(f"Confirmadas: {len(acks)}")
print(f"Errores: {len(errores)}")
print(f"ACK perdidos: {len(perdidas)}")
print(f"IDs perdidos: {sorted(perdidas)}")
print(f"Registros sin ACK: {len(almacenadas - confirmadas)}")

if recuperadas:
    primera = min(
        recuperadas,
        key=lambda r: float(r["fin_monotonic"])
    )
    rto = float(primera["fin_monotonic"]) - t0
    print(f"Nuevo primario: {primera['servidor']}")
    print(f"RTO estimado: {rto:.3f} segundos")
else:
    print("RTO: No determinado")

if not perdidas:
    print("RPO observado: 0 segundos, sin ACK perdidos")
else:
    print("RPO temporal: requiere verificar ventana de perdida")

if acks:
    latencias = sorted(float(r["latencia_ms"]) for r in acks)
    p95 = latencias[math.ceil(len(latencias) * 0.95) - 1]
    print(f"Latencia p95: {p95:.3f} ms")

