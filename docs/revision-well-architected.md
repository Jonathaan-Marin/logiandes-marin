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
