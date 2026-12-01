# ADR-0002: Diferenciar recuperación por criticidad

Estado: Propuesto
Fecha: 2026-12-01

## Contexto
Pedidos RTO 30 min/RPO 1 min; GPS 1 h/15 min; documentos 8 h/24 h.

## Alternativas consideradas
Backup/restore: menor costo, recuperación lenta. Activo-activo: menor interrupción, mayor costo y conflictos.

## Decisión
Adoptaremos warm standby para pedidos, portal y facturación; pilot light para GPS y backup/restore para documentos. RDS réplica regional asíncrona, PITR y copias inmutables; GPS replicado; S3 versionado y copia diaria.

## Consecuencias (+/−)
Balance costo/continuidad; lag regional puede exceder RPO. Cola reconstruida desde outbox; reconciliación fiscal y de pagos.

## Cumplimiento
Game day trimestral: detectar, aislar escritor primario, promover réplica, reconfigurar DNS, escalar, validar y reconciliar; failback con resincronización y escritor único.
