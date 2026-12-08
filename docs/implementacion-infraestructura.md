# LogiAndes - Implementacion de infraestructura AWS

## Infraestructura desplegada
- Region: us-east-2 (Ohio).
- Recursos desplegados: 39.
- VPC: 10.0.0.0/16.
- Dos zonas de disponibilidad.
- Dos instancias EC2 privadas y un Bastion.
- Application Load Balancer con Health Checks.
- Subredes publicas, privadas y aisladas.

## Seguridad
- Autenticacion SSH mediante claves.
- Acceso privado mediante ProxyJump.
- Acceso root y autenticacion por contrasena deshabilitados.
- Backend remoto S3 con versionado y bloqueo.
- Cifrado AES-GCM y PBKDF2 mediante OpenTofu.

## Resultados de funcionamiento
- Solicitudes iniciales: 20.
- Solicitudes exitosas: 20.
- Distribucion de carga: 50% por nodo.

## Resultados de resiliencia
- Solicitudes totales: 295.
- Solicitudes exitosas: 287.
- Solicitudes fallidas HTTP 502: 8.
- Disponibilidad observada: 97.29%.
- Latencia minima: 123 ms.
- Latencia maxima: 646 ms.
- Latencia promedio: 162.40 ms.
- Latencia p95: 227 ms.
- Latencia p99: 367 ms.
- Intervalo entre errores: 14.158 segundos.
- Intervalo observado entre estados unhealthy y healthy: 40.672 segundos.
- Recuperacion de ambos nodos confirmada.

## Limitaciones
- Diferencia horaria entre Windows y Amazon Linux.
- Tiempo exacto de deteccion inferior a 30 segundos no verificado.
- HTTP utilizado exclusivamente para el laboratorio.
- EC2 utilizado como alternativa experimental a ECS Fargate.
- Los resultados no representan disponibilidad mensual.
