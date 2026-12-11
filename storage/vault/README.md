# Vault persistente

Vault almacena las claves utilizadas por KES.

## Implementacion

- Modo persistente, no desarrollo.
- Almacenamiento Raft de un nodo.
- Unidad EBS dedicada.
- Listener HTTPS local.
- Motor KV v2 denominado kes.
- Autenticacion AppRole para KES.
- Tres participaciones de unseal.
- Umbral de recuperacion: dos participaciones.

## Procedimiento de unseal

1. Consultar vault status.
2. Confirmar la identidad TLS del servidor.
3. Obtener dos participaciones mediante custodia autorizada.
4. Ejecutar vault operator unseal de forma interactiva.
5. Introducir las participaciones por separado.
6. Confirmar que Vault ya no esta sellado.
7. Validar la comunicacion KES-Vault.
8. Verificar lectura de objetos cifrados.

No introducir las participaciones en scripts publicados.

## Recuperacion

Conservar de forma independiente:

- Snapshot Raft protegido.
- Participaciones de unseal.
- Material criptografico requerido.
- Configuracion y certificados.
- Procedimiento documentado de recuperacion.

La recuperacion integral de Vault desde snapshot
debe validarse antes de eliminar la infraestructura.

La configuracion adjunta es una plantilla sanitizada,
no una copia exacta del archivo activo.
