# MinIO distribuido - LogiAndes

## Infraestructura implementada

- Cuatro nodos MinIO.
- Una unidad EBS de 10 GiB por nodo.
- Sistema de archivos XFS.
- Capacidad bruta: 40 GiB.
- Capacidad teorica EC:2: 20 GiB.
- Comunicaciones HTTPS mediante CA propia.
- API S3: puerto 9000.
- Consola administrativa: puerto 9001.

## Buckets

| Bucket | Cuota | Versionado |
|---|---:|---|
| pg-backups | 8 GiB | Habilitado |
| documentos | 5 GiB | Habilitado |
| evidencias | 3 GiB | Habilitado |

Las cuotas agregadas son 16 GiB.

## Despliegue

1. Aprovisionar los cuatro servidores mediante OpenTofu.
2. Identificar y montar las unidades de almacenamiento.
3. Instalar los binarios verificados.
4. Configurar resolucion de nombres y certificados TLS.
5. Preparar el usuario de servicio minio.
6. Configurar el entorno y la unidad systemd.
7. Iniciar los cuatro nodos.
8. Validar disponibilidad mediante HTTPS.
9. Configurar buckets, cuotas y politicas IAM.
10. Integrar KES y habilitar SSE-KMS.

Los archivos de este directorio son plantillas documentales.
Las credenciales y certificados privados se suministran
mediante procedimientos seguros fuera del repositorio.

## Tolerancia a fallas

Se detuvo un nodo y se verifico continuidad de lectura
y escritura con tres nodos disponibles.

Posteriormente se recuperaron los cuatro nodos.

La prueba no constituye una certificacion de disponibilidad
productiva ni una validacion completa de healing.
