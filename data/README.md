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

