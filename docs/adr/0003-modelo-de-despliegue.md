# ADR-0003: Desplegar en nube pública multizona

Estado: Propuesto
Fecha: 2026-12-01

## Contexto
Sitio Quito único, apagones y LOPDP; disponibilidad 99,9%.

## Alternativas consideradas
Local: control de residencia, riesgo de sitio y CAPEX. Híbrido: retiene datos locales, complejidad WAN.

## Decisión
Adoptaremos AWS São Paulo en dos AZ y Virginia como DR condicionado a evaluación de transferencia internacional. ALB/WAF, ECS privado, IAM/KMS, OIDC, CloudWatch y IaC con estados separados por entorno.

## Consecuencias (+/−)
Menor riesgo físico y operación gestionada; costo redundante, latencia internacional y dependencia de proveedor.

## Cumplimiento
Pruebas desde tres ciudades, revisión legal previa, prueba de AZ, verificación de cifrado, permisos y alarmas.
