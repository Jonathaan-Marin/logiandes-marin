import argparse
import json
import time
from datetime import datetime, timezone
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("--modo", required=True)
args = parser.parse_args()

directorio = Path.home() / "logiandes-load" / "evidencias"
directorio.mkdir(parents=True, exist_ok=True)

marca = {
    "modo": args.modo,
    "fecha_utc": datetime.now(timezone.utc).isoformat(),
    "monotonic": time.monotonic()
}

archivo = directorio / f"marca_{args.modo}.json"

with archivo.open("x") as f:
    json.dump(marca, f, indent=4)

print(json.dumps(marca, indent=4))
print(f"Evidencia: {archivo}")
