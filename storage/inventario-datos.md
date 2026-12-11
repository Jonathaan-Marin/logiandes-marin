# Inventario y clasificacion de datos - LogiAndes

## 1. Inventario

| Datos | Clasificacion | Almacenamiento | Residencia propuesta |
|---|---|---|---|
| Clientes y contactos | Personal y confidencial | PostgreSQL | Ecuador |
| Pedidos y entregas | Confidencial | PostgreSQL | Ecuador |
| Guias y facturas | Personal y tributaria | documentos | Ecuador |
| Fotografias y firmas | Personal y confidencial | documentos | Ecuador |
| Seguimiento GPS | Personal cuando sea identificable | Base operativa | Ecuador |
| Respaldos PostgreSQL | Confidencial | pg-backups | Ecuador y DR autorizado |
| Evidencias tecnicas | Uso interno | evidencias | Segun clasificacion |
| Claves criptograficas | Critica | Vault y KES | Custodia controlada |

## 2. Politicas de retencion propuestas

| Datos | Retencion propuesta | Justificacion |
|---|---|---|
| Clientes | Relacion contractual y obligaciones aplicables | Finalidad del tratamiento |
| Pedidos | Segun obligaciones comerciales y legales | Trazabilidad |
| Facturas y guias | Plazo tributario legal aplicable | Cumplimiento |
| Fotografias y firmas | 12 meses, sujeto a revision | Evidencia de entrega |
| Seguimiento GPS | 90 dias, sujeto a revision | Control operativo |
| Respaldos | 2 completos, 7 diferenciales y WAL requerido | Recuperacion |
| Evidencias tecnicas | 12 meses, sujeto a revision | Auditoria |
| Claves KMS | Mientras existan datos dependientes | Recuperabilidad |

Los plazos de 90 dias y 12 meses son propuestas
operativas, no plazos legales obligatorios.

La retencion de pgBackRest representa una politica
propuesta. La expiracion automatica permanece
deshabilitada en el laboratorio.

## 3. Buckets implementados

| Bucket | Cuota | Versionado | Clave KMS |
|---|---:|---|---|
| pg-backups | 8 GiB | Habilitado | clave-respaldos |
| documentos | 5 GiB | Habilitado | clave-documentos-2 |
| evidencias | 3 GiB | Habilitado | clave-evidencias |

Capacidad bruta: 40 GiB.
Capacidad teorica con EC:2: 20 GiB.
Cuotas agregadas: 16 GiB.
Margen teorico: 4 GiB antes de sobrecargas.

## 4. Responsabilidades

- Administrador de almacenamiento: buckets y cuotas.
- Administrador de seguridad: IAM, Vault, KES y TLS.
- Administrador de base de datos: backup y recuperacion.
- Responsable de proteccion de datos: cumplimiento.
- Auditor: revision de evidencias y accesos autorizados.

## 5. Eliminacion segura

La eliminacion de datos debera considerar versiones,
respaldos, obligaciones legales y bloqueos de retencion.

Las claves no se destruiran mientras sean necesarias
para recuperar informacion vigente.

Las cuentas de servicio no deben ejecutar eliminaciones
generales de respaldos.

La cuenta operativa de pgBackRest dispone de una
excepcion limitada al objeto de metadatos latest.

Las eliminaciones por retencion requieren un proceso
administrativo independiente y autorizado.
