# LogiAndes - Entregable 4

## Objetivo

Implementar almacenamiento de objetos distribuido con TLS,
cifrado SSE-KMS, gestion de claves y minimo privilegio.

## Arquitectura propuesta

- MinIO distribuido: cuatro nodos y cuatro unidades.
- Erasure Coding: EC:2.
- HashiCorp Vault con almacenamiento persistente.
- KES como intermediario de gestion de claves.
- PostgreSQL 16 y pgBackRest.
- AWS us-east-2 como entorno academico.
- OpenTofu para infraestructura como codigo.

## Buckets previstos

| Bucket | Versionado | Cuota propuesta | Clave KMS |
|---|---|---|---|
| pg-backups | Habilitado | 8 GiB | clave-respaldos |
| documentos | Habilitado | 5 GiB | clave-documentos |
| evidencias | Habilitado | 3 GiB | clave-evidencias |

## Pruebas requeridas

- Comunicaciones TLS.
- Tolerancia a la perdida de un nodo.
- Acceso permitido y denegado por servicio.
- Prohibicion de borrado para la cuenta de respaldos.
- Cifrado SSE-KMS.
- Rotacion de claves sin perdida de acceso.
- Migracion de respaldos de la Tarea 3.
- Verificacion y restauracion PostgreSQL.

## Seguridad

Las claves privadas, contrasenas, tokens y claves de
desellado se almacenan fuera del repositorio.

## Estado

Planificacion inicial. Versiones y configuraciones
pendientes de validacion antes del despliegue.

## Entregable anterior

https://github.com/Jonathaan-Marin/logiandes-marin/tree/entregable-3
