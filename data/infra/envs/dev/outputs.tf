output "bastion_public_ip" {
  description = "IP publica del Bastion."
  value       = module.compute.bastion_public_ip
}

output "private_ips" {
  description = "Direcciones privadas."
  value       = module.compute.private_ips
}

output "instance_ids" {
  description = "Identificadores de las instancias."
  value       = module.compute.instance_ids
}

output "vpc_id" {
  description = "Identificador de la VPC."
  value       = module.network.vpc_id
}
