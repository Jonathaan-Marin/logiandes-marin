# Infraestructura TLS

## Autoridad certificadora

- CA propia LogiAndes Storage Root CA.
- RSA 4096 bits para la CA.
- RSA 2048 bits para certificados finales.
- Firmas SHA256.
- Certificados con SAN DNS e IP segun servicio.

## Certificados

- Cuatro certificados servidor MinIO.
- Un certificado servidor Vault.
- Un certificado servidor KES.
- Cuatro certificados cliente MinIO-KES.
- Un certificado cliente administrativo KES.

Total: once certificados finales.

## Validaciones

- Cadena de confianza.
- Correspondencia certificado y clave privada.
- Vigencia.
- Subject Alternative Name.
- Uso servidor o cliente.
- Comunicaciones HTTPS y mTLS.

## Seguridad

La clave privada de la CA permanece fuera de Git.

Las claves privadas de los servicios deben tener
permisos restringidos.

No se deshabilita la verificacion TLS para acceder
a MinIO, Vault o KES.

La renovacion debe realizarse antes del vencimiento
y con una ventana de cambio documentada.
