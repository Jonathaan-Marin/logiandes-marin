# Resultados de alta disponibilidad y recuperacion

## Comparacion de replicacion

| Indicador | Asincrona | Sincrona ANY 1 |
|---|---:|---:|
| Intentos | 901 | 1382 |
| Transacciones confirmadas | 812 | 1277 |
| Errores | 89 | 105 |
| ACK perdidos | 0 | 0 |
| RTO estimado (s) | 32.900 | 35.492 |
| RPO observado (s) | 0 | 0 |
| Latencia p95 SQL (ms) | 5.321 | 8.484 |
| Reintegracion pg_rewind | Exitosa | Exitosa |

## Interpretacion

El modo sincrono incremento el RTO estimado en 7.88%
y la latencia p95 en 59.44%.

Ambos modos cumplieron los objetivos de recuperacion
de pedidos: RTO <= 30 minutos y RPO <= 1 minuto.

La ausencia de ACK perdidos en la prueba asincrona
no garantiza ausencia de perdida en futuros fallos.

La replicacion sincrona ANY 1 exige confirmacion
de al menos una replica sincrona.

El modo estricto evita degradacion automatica
a replicacion asincrona, pero puede bloquear
escrituras si no existe una replica disponible.

## Restauracion PITR

- Repositorio: AWS S3.
- Herramienta: pgBackRest 2.50.
- Cifrado: AES-256-CBC.
- Backup: 20261209-192214F_20261209-205255D.
- Objetivo UTC: 2026-12-09 20:53:00.34474+00.
- Registros originales: 100.
- Registros posteriores al incidente: 70.
- Registros restaurados: 100.
- Registros eliminados recuperados: 30.
- Integridad del contenido: 100%.
- Restauracion del respaldo: 19.269 segundos.
- Recuperacion WAL y validacion: 3.649 segundos.
- Tiempo operativo acumulado: 22.918 segundos.

La recuperacion se realizo en DB03, en un directorio
independiente, mediante un socket Unix privado
y puerto 5434, sin publicar servicios por red.

El cluster original permanecio en timeline 5.
La instancia restaurada genero timeline 6 y fue
detenida tras validar los resultados.

## Incidente durante restauracion

El primer inicio fallo por incompatibilidad entre
archive-async=n y spool-path.

Se corrigio restore_command utilizando archive-async=y
y un spool independiente.

No fue necesario repetir la descarga del respaldo.

## Limitaciones

- Los RTO de failover son estimaciones desde la marca
  anterior a la solicitud de interrupcion AWS.
- El tiempo PITR acumulado excluye el diagnostico
  y no representa un RTO continuo de extremo a extremo.
- Las pruebas tuvieron diferentes cantidades de intentos.
- La latencia SQL no equivale a la latencia API.
- Las tasas de exito durante fallos inducidos no
  representan el SLO mensual de disponibilidad.
- HAProxy constituye un punto unico de fallo.
- El laboratorio utiliza PostgreSQL autogestionado,
  no el servicio RDS propuesto en la arquitectura final.
