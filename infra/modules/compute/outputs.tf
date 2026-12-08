output "bastion_public_ip" {
  description = "Direccion IP publica del Bastion."
  value       = aws_instance.bastion.public_ip
}

output "app_private_ips" {
  description = "Direcciones IP privadas de aplicaciones."
  value       = aws_instance.app[*].private_ip
}

output "app_instance_ids" {
  description = "Identificadores de instancias de aplicaciones."
  value       = aws_instance.app[*].id
}

output "bastion_instance_id" {
  description = "Identificador de instancia Bastion."
  value       = aws_instance.bastion.id
}
