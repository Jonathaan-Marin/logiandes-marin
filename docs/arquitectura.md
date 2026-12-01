Arquitectura de Soluciones en la Nube

Proyecto integrador • Entregable 1

Autor: Jonathaan Steven Marin Romero

Fecha: 1 de diciembre de 2026

Repositorio Git: [insertar URL real de logiandes-marin]

Versión 1.0 | Propuesta académica, no desplegada

# 1. Resumen del caso y alcance

LogiAndes opera servicios de carga y última milla en Quito, Guayaquil y Cuenca. Registra 18.000 pedidos diarios, con picos de 54.000, y dispone de 320 vehículos que reportan GPS cada 15 segundos. Su monolito y base de datos residen en un servidor físico en Quito; el respaldo semanal permanece en la misma oficina. En 2024 sufrió nueve horas de interrupción y lentitud navideña (Cárdenas, 2026a, p. 14).

Se propone migrar a AWS con servicios independientes, redundancia zonal y recuperación regional. El alcance incluye pedidos, despacho, rastreo, facturación, portal e integraciones con SRI, pagos y mapas. No incluye implementación, migración efectiva ni contratación de servicios.

## Carga y supuestos

18.000/86.400 = 0,208 pedidos/s de promedio; en temporada alta 0,625 pedidos/s. GPS: 320/15 = 21,33 eventos/s y hasta 1.843.200 eventos/día si todos operan 24 horas. Se probarán 64 eventos/s y tres veces la carga de referencia medida, incluyendo consultas, ráfagas y concurrencia; el promedio diario no dimensiona por sí solo el pico.

Los objetivos del material son propuestas de diseño, no SLA contratados. La región, costos, cuotas, latencia real y condiciones legales requieren validación.

## Requisitos funcionales

RF1: registrar y consultar pedidos por portal/API. RF2: reportar GPS y entregas desde móviles. RF3: asignar rutas y consultar mapas. RF4: generar, autorizar y conservar comprobantes ante SRI. RF5: cobrar y conciliar pagos. RF6: autenticar y autorizar clientes, conductores y operadores. RF5 se deriva del diagrama adjunto; RF6 es inferido.

# 2. Requisitos y características arquitectónicas

Las tres prioridades son disponibilidad, rendimiento y recuperabilidad. E indica obligación explícita del caso; I indica atributo inferido o meta propuesta. Las metas cuantitativas no se presentan como requisitos contractuales.

| Prior. | Atributo | Origen | Tipo | Métrica | Objetivo |
| --- | --- | --- | --- | --- | --- |
| 1 | Disponibilidad | RF1; continuidad 24/7 | I | Éxitos/válidas | ≥99,9% / 30d |
| 2 | Rendimiento | RF1; lentitud navideña | I | p95 / p99 | <400 ms / <1 s |
| 3 | Recuperabilidad | RF1; respaldo semanal | I | RTO / RPO pedidos | ≤30 min / ≤1 min |
| 4 | Escalabilidad | Pico 3× documentado | E | Carga sostenida | 3× con p95 objetivo |
| 5 | Elasticidad | Picos estacionales | I | Tiempo de escalado | <5 min |
| 6 | Seguridad y privacidad | LOPDP, RF6 | E | Datos cifrados y accesos auditados | 100% |
| 7 | Frescura GPS | RF2; reporte cada 15 s | I | Eventos visibles <30 s / válidos | ≥99% |
| 8 | Robustez | RF4; obligación SRI | I | Comprobantes perdidos | 0; conciliación |
| 9 | Observabilidad | Detección temprana | I | Tiempo detección | ≤5 min |

Tabla 1. Características priorizadas. Fuente: elaboración propia a partir de Cárdenas (2026a, pp. 14–15).

## Compensaciones y verificación

La redundancia incrementa costos; el cifrado y la inspección añaden latencia. Se prioriza la continuidad sobre el costo mínimo. Se acepta consistencia eventual en rastreo y facturación pendiente, pero no duplicar pedidos o cobros. Las pruebas k6 medirán percentiles y carga; las alarmas medirán frescura y detección; las revisiones de configuración comprobarán cifrado y auditoría.

# 3. Objetivos de servicio y recuperación

Ventana móvil de 30 días para todos los SLO. Eventos válidos: solicitudes autorizadas y bien formadas; se incluyen timeouts y errores del servidor. Los eventos sin respuesta cuentan como malos. Presupuesto = (1 − SLO) × N eventos válidos.

| Servicio | SLI: eventos buenos / válidos | SLO | Presupuesto | RTO / RPO |
| --- | --- | --- | --- | --- |
| Pedidos | Respuestas correctas sin 5xx ni timeout / solicitudes | 99,9% | 0,1% N | 30 min / 1 min |
| Rastreo | GPS visible <30 s / reportes válidos | 99% | 1% N | 1 h / 15 min |
| Facturación | Solicitudes persistidas y confirmadas como pendientes / válidas | 99,9% | 0,1% N | 1 h / 1 min |
| Portal | Carga funcional exitosa / visitas válidas | 99,5% | 0,5% N | 30 min / no aplica |
| Pedidos: latencia | Respuestas <400 ms / válidas | 95% | 5% N | Igual a pedidos |

Tabla 2. SLI y SLO propuestos. Para 540.000 pedidos en 30 días, el presupuesto de disponibilidad es 540 eventos. El equivalente temporal de 99,9% es 43,2 min si se mide disponibilidad por tiempo; no equivale necesariamente al presupuesto por solicitudes. El p99 <1 s se verifica adicionalmente.

## Almacenes y objetivos de recuperación

| Almacén | RTO | RPO | Justificación |
| --- | --- | --- | --- |
| RDS PostgreSQL | ≤20 min | ≤1 min | Pedidos y libro de facturación; deja 10 min para reactivar API. |
| DynamoDB GPS | ≤45 min | ≤15 min | Posiciones nuevas reemplazan las anteriores; deja 15 min para API. |
| S3 documentos | ≤8 h | ≤24 h | Evidencia de entrega; XML fiscal se reconstruye desde registro y SRI. |
| SQS / outbox | ≤45 min | ≤1 min | Reconstrucción desde outbox replicado; no depender de réplica de cola. |

Los RTO/RPO son objetivos ante desastre regional, pendientes de pruebas. El RPO de 1 min admite pérdida potencial; para comprobantes emitidos se exige reconciliar con SRI y pasarela antes de cerrar el incidente. No se garantiza pérdida cero ante cualquier desastre.

## 3.1 Coherencia de disponibilidad

Modelo ilustrativo de operación normal: entrada ALB/WAF 99,99%; cada réplica de aplicación 99,5%; RDS 99,95%; DynamoDB y S3 99,99%; SQS 99,99%. No son SLA verificados. Con dos réplicas independientes: A = 1 − (1 − 0,995)² = 99,9975%.

| Ruta crítica | Cálculo estimado | Disponibilidad | SLO |
| --- | --- | --- | --- |
| Pedidos | 0,9999 × 0,999975 × 0,9995 | 99,9375% | 99,9% |
| Rastreo | 0,9999 × 0,999975 × 0,9999 | 99,9775% | 99% frescura |
| Facturación: aceptación | 0,9999 × 0,999975 × 0,9995 | 99,9375% | 99,9% |
| Portal con pedidos | 0,999975 × 0,999374... | ≈99,935% | 99,5% |

La aceptación de facturación usa el servicio de pedidos y su outbox transaccional; SQS, SRI y pagos no bloquean la confirmación. La autorización fiscal y el cobro se miden por separado: antigüedad de pendientes, reconciliación diaria y cero duplicados. No se promete disponibilidad del proveedor externo. El SLO de frescura requiere además verificar el retardo de ingestión; el cálculo de disponibilidad no lo demuestra.

El modelo supone independencia y excluye fallas correlacionadas, DNS, identidad y red del cliente. La autenticación de sesiones usa tokens firmados localmente; el inicio de sesión requiere identidad disponible. Antes de aprobar los SLO se medirán estas dependencias y se recalculará el presupuesto. Un desastre de 30 min consume gran parte de los 43,2 min mensuales de referencia.

## Política de presupuesto

Al consumir 50% del presupuesto se investiga la causa; al agotarlo se suspenden cambios no urgentes y se prioriza estabilidad. CloudWatch registra errores, latencia, retraso de cola y alarmas; los SLI se calculan desde telemetría de cliente y API.

# 4. Vistas de arquitectura C4

## 4.1 Contexto — nivel 1

Figura 1. Contexto C4. Fuente: elaboración propia a partir de la figura de referencia. Azul: persona; verde: sistema propio; naranja: sistema externo, punto único de falla de su función.

Clientes y operadores acceden por HTTPS; conductores reportan GPS y entregas mediante HTTPS con almacenamiento local temporal si no hay conectividad. Se elige HTTPS en lugar de MQTT para simplificar el primer entregable. SRI, pagos y mapas permanecen fuera del control de LogiAndes.

![Contexto](diagramas/contexto.png)
## 4.2 Contenedores — nivel 2

Figura 2. Contenedores C4. Fuente: elaboración propia. R: redundancia zonal prevista; P: recuperación regional pendiente de validación. Naranja: dependencia externa única de su función. Las imágenes se generan desde el mismo modelo de relaciones que workspace.dsl.

![Contenedores](diagramas/contenedores.png)
## 4.3 Despliegue y flujos

Región primaria propuesta: São Paulo (sa-east-1), dos zonas; secundaria: Virginia (us-east-1), sujeta a evaluación legal y de latencia. ALB público con WAF y TLS; ECS en subredes privadas, RDS sin acceso público, endpoints privados cuando proceda y salida redundante por zona. Cada servicio sin estado dispone de dos tareas como mínimo y capacidad suficiente por zona para soportar el pico tras perder la otra. Health checks cada 10 s, umbral 3; autoescalado por CPU, solicitudes y atraso de cola.

Pedidos confirma únicamente después de persistir pedido y evento outbox en una transacción. Un publicador del servicio envía a SQS; facturación consume con idempotencia, registra estados y reintenta con backoff y jitter. DLQ para errores persistentes, conciliación de pagos y SRI; no se confirma autorización fiscal antes de recibirla. Rastreo utiliza claves vehículo/tiempo y deduplicación. Mapas usa timeout, caché y última ruta conocida señalada como degradada.

Persisten dependencias únicas funcionales: SRI, pasarela, mapas y región primaria hasta conmutar. Los errores de software, configuración y credenciales pueden afectar ambas zonas. CloudWatch, IAM, KMS, identidad OIDC y DNS se consideran servicios de soporte; su disponibilidad y recuperación deben verificarse. ADR-0001 sustenta servicios y datos; ADR-0002 recuperación; ADR-0003 despliegue y seguridad; ADR-0004 outbox y resiliencia externa.

# 5. Revisión Well-Architected

Método: autoevaluación documental basada en las preguntas guía de Cárdenas (2026a, p. 3) y los pilares AWS. No se utilizó AWS Well-Architected Tool ni la lista oficial de laboratorio, que no fue suministrada. HRI: amenaza grave a continuidad, integridad o cumplimiento sin control probado; MRI: impacto moderado o control parcial. Se evalúa el diseño inicial, no una implementación.

| ID | Pilar | Hallazgo | Nivel | Acción | Tarea |
| --- | --- | --- | --- | --- | --- |
| R01 | Fiabilidad | Servidor y región; failover no probado | HRI | ECS/ALB multizona; prueba pérdida AZ | T2 |
| R02 | Fiabilidad | RPO/RTO y copias regionales sin prueba | HRI | Réplica, PITR, copia inmutable y game day | T3–4 |
| R03 | Fiabilidad | SRI/pagos pueden fallar o duplicar | HRI | Outbox, DLQ, idempotencia y conciliación | T3 |
| R04 | Seguridad | Transferencia internacional sin evaluación | HRI | Evaluar LOPDP, contratos y minimización | T2 |
| R05 | Seguridad | Permisos y secretos no comprobados | HRI | IAM mínimo, MFA, KMS, secretos y auditoría | T2–3 |
| R06 | Rendimiento | Pico 3× y latencia no probados | HRI | k6, escalado, capacidad por zona | T4 |
| R07 | Rendimiento | Cuota/latencia de mapas | MRI | Caché, bulkhead, timeout y fallback | T3 |
| R08 | Costos | Warm standby sin presupuesto | MRI | Etiquetas, alertas y estimación mensual | T2–4 |
| R09 | Operación | Despliegue manual y rollback no probado | HRI | IaC, CI/CD, revisión y rollback | T2 |
| R10 | Operación | Alarmas y runbooks no validados | MRI | Alarmas SLI y simulacro de incidentes | T4 |
| R11 | Sostenibilidad | Capacidad ociosa y retención excesiva | MRI | Ajustar recursos y ciclo de vida | T4 |

Tabla 3. Registro de riesgos. Fuente: elaboración propia. T2 corresponde a cómputo redundante; T3 y T4 son asignaciones propuestas, sujetas al calendario del curso.

## 5.1 Plan de mejora y trazabilidad

| Atributo | Riesgo | ADR | Evidencia de cierre |
| --- | --- | --- | --- |
| Disponibilidad | R01,R09 | 1,3 | Pérdida AZ y rollback; SLI ≥99,9% |
| Rendimiento | R06,R07 | 1,3 | k6 p95 <400 ms; p99 <1 s |
| Recuperabilidad | R02 | 2 | Game day: RTO/RPO medidos |
| Escalabilidad / elasticidad | R06,R08 | 1,3 | 3× carga; escalado <5 min |
| Seguridad | R04,R05 | 3 | Cifrado 100%, revisión legal e IAM |
| Frescura | R06 | 1 | 99% GPS visible <30 s |
| Robustez | R03,R07 | 4 | SRI caído, replay sin duplicados |
| Observabilidad | R10 | 3 | Alarma ≤5 min |
| Costo / sostenibilidad | R08,R11 | 2,3 | Revisión de consumo y retención |

Tabla 4. Matriz de trazabilidad. Los responsables propuestos son arquitectura/DevOps para R01,R02,R06,R08,R09,R10,R11; desarrollo para R03,R07; seguridad y responsable de protección de datos para R04,R05. Los HRI deben cerrarse o aceptarse formalmente antes de producción.

Criterios de prueba: desconectar una tarea y una zona en entorno de prueba; verificar capacidad sobreviviente, medir SLI y registrar tiempo de detección. Restaurar una copia aislada y comparar último registro consistente. Simular indisponibilidad SRI y comprobar que pedidos continúan, los pendientes se recuperan y no se duplican cobros. No se han ejecutado estas pruebas.

# 6. Decisiones arquitectónicas

## ADR-0001 · Adoptar arquitectura basada en servicios

Estado: Propuesto | Fecha: 2026-12-01

Contexto: Picos 3×, p95 <400 ms y aislamiento de GPS/facturación.

Alternativas: Monolito modular: simple y barato, pero escala y falla como unidad. Microservicios finos: aislamiento máximo, mayor complejidad operativa.

Decisión: Adoptaremos servicios de grano grueso para pedidos/despacho, rastreo y facturación, con portal separado y datos según patrón de acceso.

Consecuencias (+/−): Escalado independiente y menor radio de impacto; más redes, contratos y consistencia eventual. RDS compartido entre pedidos y facturación con esquemas y permisos separados mantiene acoplamiento residual.

Cumplimiento: Prueba k6 3×; verificar que rastreo saturado no degrada pedidos y que no existen accesos directos del portal a datos.

## ADR-0002 · Diferenciar recuperación por criticidad

Estado: Propuesto | Fecha: 2026-12-01

Contexto: Pedidos RTO 30 min/RPO 1 min; GPS 1 h/15 min; documentos 8 h/24 h.

Alternativas: Backup/restore: menor costo, recuperación lenta. Activo-activo: menor interrupción, mayor costo y conflictos.

Decisión: Adoptaremos warm standby para pedidos, portal y facturación; pilot light para GPS y backup/restore para documentos. RDS réplica regional asíncrona, PITR y copias inmutables; GPS replicado; S3 versionado y copia diaria.

Consecuencias (+/−): Balance costo/continuidad; lag regional puede exceder RPO. Cola reconstruida desde outbox; reconciliación fiscal y de pagos.

Cumplimiento: Game day trimestral: detectar, aislar escritor primario, promover réplica, reconfigurar DNS, escalar, validar y reconciliar; failback con resincronización y escritor único.

## ADR-0003 · Desplegar en nube pública multizona

Estado: Propuesto | Fecha: 2026-12-01

Contexto: Sitio Quito único, apagones y LOPDP; disponibilidad 99,9%.

Alternativas: Local: control de residencia, riesgo de sitio y CAPEX. Híbrido: retiene datos locales, complejidad WAN.

Decisión: Adoptaremos AWS São Paulo en dos AZ y Virginia como DR condicionado a evaluación de transferencia internacional. ALB/WAF, ECS privado, IAM/KMS, OIDC, CloudWatch y IaC con estados separados por entorno.

Consecuencias (+/−): Menor riesgo físico y operación gestionada; costo redundante, latencia internacional y dependencia de proveedor.

Cumplimiento: Pruebas desde tres ciudades, revisión legal previa, prueba de AZ, verificación de cifrado, permisos y alarmas.

## ADR-0004 · Desacoplar facturación y pagos

Estado: Propuesto | Fecha: 2026-12-01

Contexto: SRI lento bloquea portal; no perder comprobantes ni duplicar cobros.

Alternativas: Llamada síncrona: confirmación inmediata, falla en cascada. Cola sin outbox: simple, riesgo de escritura doble inconsistente.

Decisión: Adoptaremos outbox transaccional, SQS y consumidor idempotente con DLQ, timeout, backoff con jitter y circuit breaker. Mapas tendrá bulkhead y fallback.

Consecuencias (+/−): Pedidos disponibles aun con SRI caído; estado pendiente visible, consistencia eventual y necesidad de conciliación.

Cumplimiento: Simular SRI caído, repetir mensajes y callbacks; verificar cero duplicados y reconciliar pendientes al recuperar.

# 7. Conclusiones y próximos pasos

La propuesta elimina el servidor físico único como dependencia central y separa la facturación de la aceptación de pedidos. La redundancia multizona y la recuperación regional responden a los modos de falla del caso, mientras que los SLI y ADR permiten verificar las decisiones. Persisten riesgos de fallas correlacionadas, transferencia internacional, latencia y pérdida de datos durante replicación asíncrona.

La siguiente etapa implementará cómputo redundante con balanceador y IaC. Después se validarán persistencia, mensajería, recuperación y pruebas de carga según el calendario del curso. No se declara cumplimiento de SLO ni cierre de riesgos hasta obtener evidencias.

## Referencias

Cárdenas, J. A. (2026a). Marcos de referencia y atributos de calidad en la nube [Presentación]. Universidad de Las Américas.

Cárdenas, J. A. (2026b). Patrones de alta disponibilidad, resiliencia y recuperación ante desastres [Presentación]. Universidad de Las Américas.

Amazon Web Services. (2024). AWS Well-Architected Framework. https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html

Richards, M., & Ford, N. (2025). Fundamentos de la arquitectura de software (2.ª ed.). O’Reilly Media.

Kleppmann, M. (2024). Diseño de aplicaciones intensivas en datos. O’Reilly Media.

Ley Orgánica de Protección de Datos Personales. (2021). Registro Oficial Suplemento 459, Ecuador.

Brown, S. (2023). The C4 model for visualising software architecture. https://c4model.com

Nota: referencias bibliográficas tomadas de los materiales académicos; no se realizó consulta externa. Se utilizó asistencia de IA para estructurar y redactar la propuesta; requiere revisión del autor.
