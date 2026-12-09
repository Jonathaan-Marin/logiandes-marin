# ADR 0004 - Modo de replicacion PostgreSQL

## Estado

Aceptado para la arquitectura del laboratorio.

## Contexto

LogiAndes requiere proteger la informacion de pedidos
y mantener la continuidad operativa ante fallos.

Objetivos definidos:

- RTO de pedidos <= 30 minutos.
- RPO de pedidos <= 1 minuto.

Se evaluaron dos modalidades de replicacion mediante
interrupciones abruptas del primario bajo carga.

## Alternativas

### Replicacion asincrona

Ventajas:

- Menor latencia de escritura.
- Menor dependencia inmediata de las replicas.

Desventajas:

- Posible perdida de transacciones confirmadas
  ante una interrupcion del primario.

### Replicacion sincrona ANY 1

Ventajas:

- Confirmacion de escritura en al menos una replica.
- Mayor proteccion de transacciones confirmadas.
- Tolerancia al fallo de una replica mientras exista
  otra replica elegible para confirmar escrituras.

Desventajas:

- Mayor latencia de escritura.
- Dependencia de conectividad entre nodos.
- Posible bloqueo de escrituras sin replicas
  disponibles cuando se utiliza modo estricto.

## Decision

Adoptar replicacion sincrona por quorum ANY 1
con synchronous_commit=on y modo estricto.

Configuracion Patroni:

- synchronous_mode: quorum
- synchronous_mode_strict: true
- synchronous_node_count: 1

## Justificacion

La prueba sincrona obtuvo:

- RTO estimado: 35.492 segundos.
- RPO observado: 0 segundos.
- Latencia p95 SQL: 8.484 ms.
- Transacciones confirmadas: 1277.
- ACK perdidos: 0.

La prueba asincrona obtuvo:

- RTO estimado: 32.900 segundos.
- RPO observado: 0 segundos.
- Latencia p95 SQL: 5.321 ms.

El incremento observado de latencia se considera
aceptable para el laboratorio frente al beneficio
de proteger las transacciones confirmadas.

No se considera demostrada la latencia de la API
ni la disponibilidad mensual mediante estas pruebas.

## Consecuencias

- Monitorear disponibilidad de replicas y quorum.
- Monitorear latencia y retraso de replicacion.
- Mantener respaldos cifrados y archivado continuo WAL.
- Ejecutar pruebas periodicas de failover y PITR.
- Evaluar redundancia de HAProxy antes de produccion.
- No modificar automaticamente el modo estricto
  sin evaluar el riesgo de perdida de datos.

## Evidencias

- data/evidencias/asincrono/
- data/evidencias/sincrono/
- data/evidencias/pitr/
- data/patroni/sincrono.yml
- data/resultados-recuperacion.md
