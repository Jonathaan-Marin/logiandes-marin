# Cierre de infraestructura - Tarea 4

Fecha: 11 de diciembre de 2026.

## Resultados

| Control | Resultado |
|---|---|
| OpenTofu apply | Correcto |
| Recursos administrados eliminados | 52 |
| Recursos administrados restantes | 0 |
| Instancias EC2 restantes | 0 |
| Volumenes EBS restantes | 0 |
| NAT Gateway restantes | 0 |
| VPC restantes del laboratorio | 0 |
| Elastic IP restantes del laboratorio | 0 |
| Objetos PostgreSQL conservados | 1431/1431 |
| Diferencias S3 | 0 |
| Bucket de estado OpenTofu | Conservado |
| Archivos de conservacion verificados | 66/66 |
| Claves portables verificadas | 2/2 |
| Copias cifradas verificadas | 2/2 |
| Snapshots EBS creados | 0 |
| Duracion del cierre | 108.1 segundos |

## Conservacion

Los respaldos originales de PostgreSQL permanecen disponibles
para la implementacion de la Tarea 5.

Se conservaron dos copias cifradas mediante AES-256,
con derivacion PBKDF2 de 600000 iteraciones.

Se verifico el descifrado de la copia secundaria y su
integridad mediante SHA256.

## Limitaciones

No se comprobo una restauracion integral de MinIO y Vault.
Las versiones historicas de MinIO no exportadas se perdieron
al eliminar los discos originales sin snapshots.

La comparacion S3 verifico claves, tamanos y ETag.
No se realizo una nueva descarga completa de los objetos.

Las claves privadas y credenciales se mantienen fuera de Git.

## Evidencias originales

- Destruccion_Definitiva_Tarea4_20261211_094601.txt
- OpenTofu_Destroy_Tarea4_20261211_094601.txt
- Proteccion_Corregida_20261211_093216.txt
- S3_Antes_Destruccion_Tarea4.csv
- S3_Despues_Destruccion_Tarea4.csv