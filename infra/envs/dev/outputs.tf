output "alb_url" {
  description = "URL publica del balanceador."
  value       = "http://${aws_lb.main.dns_name}"
}

output "bastion_public_ip" {
  description = "Direccion IP publica del Bastion."
  value       = module.compute.bastion_public_ip
}

output "app_private_ips" {
  description = "Direcciones IP privadas de aplicaciones."
  value       = module.compute.app_private_ips
}

output "target_group_arn" {
  description = "Identificador del Target Group."
  value       = aws_lb_target_group.app.arn
}
