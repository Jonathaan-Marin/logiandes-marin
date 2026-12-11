# KES - Gestion de claves

KES proporciona la interfaz KMS utilizada por MinIO.

## Configuracion implementada

- Endpoint HTTPS: kes.logiandes.internal:7373.
- Autenticacion mediante TLS mutuo.
- Cuatro identidades cliente MinIO.
- Una identidad administrativa.
- Vault KV v2 como almacenamiento persistente.
- Autenticacion AppRole hacia Vault.
- Prefijo de almacenamiento: logiandes.

## Claves

| Clave | Finalidad |
|---|---|
| clave-minio-interna | Operaciones internas MinIO |
| clave-respaldos | Bucket pg-backups |
| clave-documentos | Documentos originales |
| clave-documentos-2 | Rotacion de documentos |
| clave-evidencias | Bucket evidencias |

## Control de acceso

Las identidades MinIO pueden realizar las operaciones
criptograficas necesarias sobre sus claves autorizadas.

La eliminacion de claves esta restringida.

Los certificados privados, identidades derivadas,
AppRole Secret ID y credenciales reales no se publican.

## Rotacion

1. Crear una nueva clave.
2. Configurar la nueva clave predeterminada del bucket.
3. Cargar un objeto nuevo.
4. Comprobar los metadatos SSE-KMS.
5. Verificar lectura de objetos anteriores.

La rotacion no implica eliminar la clave anterior.

KES y Vault comparten un servidor en el laboratorio.
Esta dependencia constituye un riesgo residual.
