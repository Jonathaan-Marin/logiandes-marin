# LogiAndes - Tarea 3

## Ruta seleccionada
Ruta A: Patroni + etcd sobre maquinas virtuales AWS.

## Componentes
- PostgreSQL 16 o superior.
- Patroni y etcd de tres miembros.
- HAProxy para acceso RW y RO.
- pgBackRest con almacenamiento AWS S3.
- TLS obligatorio y autenticacion SCRAM-SHA-256.

## Red
- VPC: 10.0.0.0/16.
- Datos A: 10.0.21.0/24.
- Datos B: 10.0.22.0/24.
- Datos C: 10.0.23.0/24.

## Objetivos
- RTO: <= 30 minutos.
- RPO: <= 1 minuto.
- Comparar replicacion asincrona y sincrona ANY 1.
- Validar respaldo continuo y restauracion PITR.



## Entregable 3 - Resultados

- PostgreSQL 16, Patroni y etcd en tres zonas AWS.
- HAProxy con endpoints RW y RO.
- TLS obligatorio y autenticacion SCRAM-SHA-256.
- Replicacion sincrona ANY 1 en modo estricto.
- pgBackRest con repositorio S3 cifrado.
- Archivado continuo WAL y respaldos programados.
- Failover asincrono y sincrono validados.
- PITR: 100 registros restaurados, integridad 100%.

### Resultados medidos

| Indicador | Asincrono | Sincrono ANY 1 |
|---|---:|---:|
| RTO estimado (s) | 32.900 | 35.492 |
| RPO observado (s) | 0 | 0 |
| p95 SQL (ms) | 5.321 | 8.484 |
| ACK perdidos | 0 | 0 |

PITR: 22.918 segundos de tiempo operativo acumulado,
excluyendo el diagnostico del primer intento.

### Documentacion

- [Arquitectura implementada](diagramas/arquitectura-tarea3.svg)
- [Resultados tecnicos](resultados-recuperacion.md)
- [ADR modo de replicacion](adr/0004-modo-de-replicacion.md)
- [Graficas](evidencias/graficas/)
- [Evidencias PITR](evidencias/pitr/)
- [Scripts de pruebas](scripts/)
