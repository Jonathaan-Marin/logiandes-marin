# ADR-0004: Desacoplar facturación y pagos

Estado: Propuesto
Fecha: 2026-12-01

## Contexto
SRI lento bloquea portal; no perder comprobantes ni duplicar cobros.

## Alternativas consideradas
Llamada síncrona: confirmación inmediata, falla en cascada. Cola sin outbox: simple, riesgo de escritura doble inconsistente.

## Decisión
Adoptaremos outbox transaccional, SQS y consumidor idempotente con DLQ, timeout, backoff con jitter y circuit breaker. Mapas tendrá bulkhead y fallback.

## Consecuencias (+/−)
Pedidos disponibles aun con SRI caído; estado pendiente visible, consistencia eventual y necesidad de conciliación.

## Cumplimiento
Simular SRI caído, repetir mensajes y callbacks; verificar cero duplicados y reconciliar pendientes al recuperar.
