# Revision Well-Architected - Entregable 3

## Resultados

Las pruebas de failover cumplieron los objetivos
de RTO <= 30 minutos y RPO <= 1 minuto para pedidos.

La recuperacion PITR recupero 100 de 100 registros.

No se ha demostrado el SLO mensual ni la latencia API.

## Riesgos identificados

| Riesgo | Prioridad propuesta | Accion |
|---|---|---|
| HAProxy unico | Alta | Implementar redundancia del endpoint |
| Perdida de replicas sincronas | Alta | Monitorear quorum y disponibilidad |
| Perdida de clave pgBackRest | Alta | Custodia independiente y segura |
| PITR en la misma instancia EC2 | Media | Probar recuperacion en otra instancia |
| Version antigua de etcd | Media | Actualizar a una version soportada |
| Credenciales y CA del laboratorio | Media | Separar autoridades y automatizar rotacion |
| Costos de infraestructura activa | Media | Revisar presupuesto y liberar recursos |

## Seguimiento

- Monitorear latencia, replicacion y archivado WAL.
- Validar respaldos y recuperacion periodicamente.
- Repetir PITR con medicion continua de extremo a extremo.
- Migrar el repositorio de respaldos segun la Tarea 4.
- Verificar integridad despues de la migracion.

Estas prioridades son una evaluacion tecnica del
laboratorio, no una certificacion oficial de AWS.