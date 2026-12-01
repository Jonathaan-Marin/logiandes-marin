workspace "LogiAndes" {
 model {
  cliente = person "Cliente corporativo" "Crea y consulta pedidos"
  conductor = person "Conductor" "Reporta GPS y entregas"
  operador = person "Operador de despacho" "Asigna rutas"
  sri = softwareSystem "SRI" "Autoriza comprobantes" "External"
  pagos = softwareSystem "Pasarela de pagos" "Procesa cobros" "External"
  mapas = softwareSystem "Proveedor de mapas" "Calcula rutas" "External"
  sys = softwareSystem "LogiAndes" "Plataforma logística" {
   entrada = container "Entrada" "R: redundante o recuperación pendiente" "ALB + WAF"
   portal = container "Portal" "R: redundante o recuperación pendiente" "React / ECS"
   ped = container "Pedidos y despacho" "R: redundante o recuperación pendiente" "Java / ECS"
   gps = container "Rastreo" "R: redundante o recuperación pendiente" "Java / ECS"
   fac = container "Facturación" "R: redundante o recuperación pendiente" "Java / ECS"
   db = container "Base transaccional" "R: redundante o recuperación pendiente" "RDS PostgreSQL Multi-AZ"
   track = container "Datos GPS" "R: redundante o recuperación pendiente" "DynamoDB"
   queue = container "Cola y DLQ" "R: redundante o recuperación pendiente" "SQS"
   obj = container "Documentos" "R: redundante o recuperación pendiente" "S3 versionado"
   dr = container "Recuperación regional" "P: redundante o recuperación pendiente" "RDS réplica / ECS / copias"
   obs = container "Observabilidad" "R: redundante o recuperación pendiente" "CloudWatch"
  }
  cliente -> sys "Crea y consulta pedidos" "HTTPS"
  conductor -> sys "Reporta GPS y entregas" "HTTPS"
  operador -> sys "Asigna rutas" "HTTPS"
  sys -> sri "Autoriza comprobantes" "HTTPS/SOAP"
  sys -> pagos "Procesa cobros" "HTTPS"
  sys -> mapas "Calcula rutas" "HTTPS"
  cliente -> entrada "Pedidos / consultas" "HTTPS"
  conductor -> entrada "GPS / entregas" "HTTPS"
  operador -> entrada "Despacho" "HTTPS"
  entrada -> portal "Web" "HTTPS"
  entrada -> ped "API" "HTTPS"
  entrada -> gps "API GPS" "HTTPS"
  portal -> entrada "Consume API" "HTTPS"
  ped -> db "Pedidos / outbox" "SQL/TLS"
  ped -> queue "Publica outbox" "HTTPS"
  gps -> track "Posiciones" "HTTPS"
  ped -> obj "Entrega" "HTTPS"
  ped -> mapas "Rutas / fallback" "HTTPS"
  fac -> queue "Consume / confirma" "HTTPS"
  fac -> db "Estado / idempotencia" "SQL/TLS"
  fac -> sri "Autoriza" "HTTPS/SOAP"
  fac -> pagos "Cobra / concilia" "HTTPS"
  fac -> obj "XML / PDF" "HTTPS"
  db -> dr "Réplica asíncrona" "TLS"
  track -> dr "Replicación" "HTTPS"
  obj -> dr "Copia versionada" "HTTPS"
  ped -> obs "Métricas" "HTTPS"
  gps -> obs "Métricas" "HTTPS"
  fac -> obs "Métricas" "HTTPS"
 }
 views {
  systemContext sys "Contexto" {
   include *
   autoLayout tb
  }
  container sys "Contenedores" {
   include *
   autoLayout tb
  }
 }
}