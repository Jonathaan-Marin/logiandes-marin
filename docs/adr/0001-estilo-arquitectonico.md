# ADR-0001: Adoptar arquitectura basada en servicios

Estado: Propuesto
Fecha: 2026-12-01

## Contexto
Picos 3×, p95 <400 ms y aislamiento de GPS/facturación.

## Alternativas consideradas
Monolito modular: simple y barato, pero escala y falla como unidad. Microservicios finos: aislamiento máximo, mayor complejidad operativa.

## Decisión
Adoptaremos servicios de grano grueso para pedidos/despacho, rastreo y facturación, con portal separado y datos según patrón de acceso.

## Consecuencias (+/−)
Escalado independiente y menor radio de impacto; más redes, contratos y consistencia eventual. RDS compartido entre pedidos y facturación con esquemas y permisos separados mantiene acoplamiento residual.

## Cumplimiento
Prueba k6 3×; verificar que rastreo saturado no degrada pedidos y que no existen accesos directos del portal a datos.
