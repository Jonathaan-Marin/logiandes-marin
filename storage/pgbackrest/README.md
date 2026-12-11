# Integracion pgBackRest y MinIO

## Versiones del laboratorio

- PostgreSQL 16.
- pgBackRest 2.50.
- Repositorio compatible S3 mediante MinIO.
- Bucket pg-backups.
- TLS con CA propia.
- Cifrado de repositorio AES-256-CBC.
- Cifrado de objetos SSE-KMS.

## Migracion

Se migraron 1431 objetos del repositorio AWS S3
procedente de la Tarea 3.

Se verificaron tamanos, SHA256, cifrado y versiones.

## Recuperacion

Se realizaron dos restauraciones:

1. Restauracion PITR del repositorio migrado.
2. Restauracion de un nuevo backup completo en MinIO.

Backup de la segunda restauracion:

20261210-205228F

Resultados:

- 1290 archivos restaurados.
- 30.3 MB restaurados.
- 6.698 segundos de restauracion de archivos.
- 100 registros recuperados.
- Un registro de control recuperado.
- SHA256 coincidentes para las tablas evaluadas.
- Verificacion satisfactoria de ambos repositorios.

## Operaciones

Usar el archivo de configuracion autorizado:

    sudo -u postgres pgbackrest --config=RUTA --stanza=logiandes info

    sudo -u postgres pgbackrest --config=RUTA --stanza=logiandes check

    sudo -u postgres pgbackrest --config=RUTA --stanza=logiandes --type=full --no-expire-auto backup

    sudo -u postgres pgbackrest --config=RUTA --stanza=logiandes verify

Para restaurar se debe preparar un directorio aislado,
un puerto independiente y controles de integridad.

En pgBackRest 2.50 no combinar type=immediate con
target-timeline.

## IAM

La cuenta original no dispone de eliminacion de respaldos.

La cuenta operativa tiene una excepcion limitada al
objeto de metadatos latest de su propio repositorio.

La eliminacion de versiones permanece denegada.

La expiracion automatica no se ejecuta durante el backup
del laboratorio.

Las politicas IAM no constituyen inmutabilidad WORM.
