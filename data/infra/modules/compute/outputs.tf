output "bastion_public_ip" {
  description = "IP publica del Bastion."
  value       = aws_instance.nodes["bastion"].public_ip
}

output "private_ips" {
  description = "Direcciones privadas de las instancias."
  value = {
    for name, instance in aws_instance.nodes :
    name => instance.private_ip
  }
}

output "instance_ids" {
  description = "Identificadores de las instancias."
  value = {
    for name, instance in aws_instance.nodes :
    name => instance.id
  }
}
