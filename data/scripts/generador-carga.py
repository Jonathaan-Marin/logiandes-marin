import argparse
import csv
import os
import time
import uuid
import math
from datetime import datetime, timezone
from pathlib import Path

import psycopg

parser = argparse.ArgumentParser()
parser.add_argument("--duracion", type=int, default=120)
parser.add_argument("--intervalo", type=float, default=0.2)
parser.add_argument("--modo", default="prueba")
args = parser.parse_args()

prueba_id = str(uuid.uuid4())
directorio = Path.home() / "logiandes-load" / "evidencias"
directorio.mkdir(parents=True, exist_ok=True)

archivo = directorio / f"{args.modo}_{prueba_id}.csv"

dsn = (
    "host=10.0.11.10 port=5432 "
    "dbname=logiandes user=logiandes_app "
    "sslmode=verify-full connect_timeout=3 "
    "options='-c statement_timeout=3000'"
)

inicio = time.monotonic()
identificador = 0
correctas = 0
fallidas = 0
latencias = []
conexion = None

print(f"Prueba: {prueba_id}", flush=True)
print(f"Modo: {args.modo}", flush=True)

with archivo.open("x", newline="") as f:
    registro = csv.writer(f)
    registro.writerow([
        "prueba_id", "id", "fecha_utc",
        "inicio_monotonic", "fin_monotonic",
        "estado", "latencia_ms", "servidor", "error"
    ])

    try:
        while time.monotonic() - inicio < args.duracion:
            identificador += 1
            t0 = time.monotonic()
            servidor = ""
            error = ""

            try:
                if conexion is None or conexion.closed:
                    conexion = psycopg.connect(dsn)

                with conexion.cursor() as cur:
                    cur.execute(
                        """INSERT INTO transacciones_carga
                        (prueba_id, id, datos)
                        VALUES (%s, %s, %s)
                        RETURNING inet_server_addr()::text""",
                        (prueba_id, identificador, "LogiAndes")
                    )
                    servidor = cur.fetchone()[0]

                conexion.commit()
                t1 = time.monotonic()
                estado = "ACK"
                correctas += 1
                latencias.append((t1 - t0) * 1000)

            except psycopg.Error as e:
                t1 = time.monotonic()
                estado = "ERROR"
                error = str(e).replace("\n", " ")
                fallidas += 1

                if conexion is not None:
                    conexion.close()
                    conexion = None

            latencia = (t1 - t0) * 1000

            registro.writerow([
                prueba_id, identificador,
                datetime.now(timezone.utc).isoformat(),
                t0, t1, estado,
                round(latencia, 3), servidor, error
            ])

            f.flush()
            os.fsync(f.fileno())

            print(
                f"ID={identificador} {estado} "
                f"{latencia:.2f} ms {servidor}",
                flush=True
            )

            time.sleep(args.intervalo)

    finally:
        if conexion is not None:
            conexion.close()

print("\n=== RESULTADOS ===")
print(f"Prueba ID: {prueba_id}")
print(f"Intentos: {identificador}")
print(f"Confirmadas: {correctas}")
print(f"Fallidas: {fallidas}")

if latencias:
    latencias.sort()
    p95 = latencias[math.ceil(len(latencias) * 0.95) - 1]
    print(f"Latencia p95: {p95:.3f} ms")

print(f"Evidencia CSV: {archivo}")
