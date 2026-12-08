# ADR 0005 - Infraestructura de laboratorio AWS

## Estado
Aceptado para el entorno DEV.

## Contexto
La Tarea 1 propone una arquitectura basada en ECS Fargate.
La Tarea 2 requiere implementar infraestructura reproducible
y realizar pruebas de disponibilidad y seguridad.

## Decision
- Utilizar OpenTofu para gestionar la infraestructura.
- Implementar dos instancias EC2 privadas en distintas zonas.
- Utilizar un Bastion para el acceso administrativo.
- Implementar un Application Load Balancer.
- Utilizar S3 como backend remoto cifrado y con bloqueo.
- Reservar subredes aisladas para la futura base de datos.
- Utilizar HTTP exclusivamente para las pruebas del laboratorio.

## Justificacion
Reducir la complejidad y los costos del laboratorio,
permitiendo validar conectividad, seguridad y resiliencia.

## Consecuencias
- Infraestructura reproducible mediante codigo.
- Distribucion de carga entre dos nodos.
- Recuperacion de nodos validada experimentalmente.
- HTTPS y ECS Fargate pendientes para produccion.
- Base de datos y NAT Gateway no desplegados.
- Tiempo exacto de deteccion del fallo no verificado.
