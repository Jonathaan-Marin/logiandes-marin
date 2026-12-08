output "vpc_id" {
  description = "Identificador de la VPC."
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "Bloque CIDR de la VPC."
  value       = aws_vpc.main.cidr_block
}

output "internet_gateway_id" {
  description = "Identificador del Internet Gateway."
  value       = aws_internet_gateway.main.id
}

output "public_subnet_ids" {
  description = "Identificadores de las subredes publicas."
  value       = aws_subnet.public[*].id
}

output "app_subnet_ids" {
  description = "Identificadores de las subredes APP."
  value       = aws_subnet.app[*].id
}

output "data_subnet_ids" {
  description = "Identificadores de las subredes DATA."
  value       = aws_subnet.data[*].id
}

output "availability_zones" {
  description = "Zonas de disponibilidad utilizadas."
  value       = var.availability_zones
}

output "alb_sg_id" {
  description = "Identificador del grupo de seguridad ALB."
  value       = aws_security_group.alb.id
}

output "bastion_sg_id" {
  description = "Identificador del grupo de seguridad Bastion."
  value       = aws_security_group.bastion.id
}

output "app_sg_id" {
  description = "Identificador del grupo de seguridad Aplicaciones."
  value       = aws_security_group.app.id
}

output "data_sg_id" {
  description = "Identificador del grupo de seguridad Datos."
  value       = aws_security_group.data.id
}
