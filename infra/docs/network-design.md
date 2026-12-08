# LogiAndes - Plan de direccionamiento IP

## Entorno

- Ambiente: DEV
- Proveedor: AWS
- Region propuesta: us-east-1
- VPC: 10.0.0.0/16
- Zonas de disponibilidad: 2

## Subredes

| Subred | CIDR | Tipo | Zona |
|---|---|---|---|
| public-a | 10.0.1.0/24 | Publica | A |
| public-b | 10.0.2.0/24 | Publica | B |
| app-a | 10.0.11.0/24 | Privada | A |
| app-b | 10.0.12.0/24 | Privada | B |
| data-a | 10.0.21.0/24 | Aislada | A |
| data-b | 10.0.22.0/24 | Aislada | B |

## Flujos autorizados

| Origen | Destino | Puerto |
|---|---|---|
| Internet | ALB | TCP 80 |
| Administrador /32 | Bastion | TCP 22 |
| Bastion | APP | TCP 22 |
| ALB | APP | TCP 8080 |
| APP | DATA | TCP 5432 |

## Decisiones de arquitectura

- Dos zonas de disponibilidad.
- Dos instancias EC2 de aplicaciones.
- Bastion como unico punto de ingreso SSH.
- Instancias APP sin direccion IP publica.
- Subredes DATA sin salida directa a Internet.
- Application Load Balancer publico.
- Sin NAT Gateway para reducir costos del laboratorio.
- Servicio HTTP de prueba en puerto 8080.
- Endpoint de salud /healthz.
- HTTPS pendiente de dominio y certificado.
- EC2 como alternativa de laboratorio a ECS Fargate.

## Estado

Diseno local pendiente de despliegue y validacion en AWS.
