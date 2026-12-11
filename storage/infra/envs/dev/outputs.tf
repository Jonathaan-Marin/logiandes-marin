output "bastion_public_ip" {
  description = "Bastion public IPv4"
  value       = aws_instance.servers["bastion"].public_ip
}

output "servers" {
  description = "Server inventory"
  value = {
    for name, server in aws_instance.servers :
    name => {
      id         = server.id
      private_ip = server.private_ip
      zone       = server.availability_zone
      type       = server.instance_type
    }
  }
}

output "minio_volumes" {
  description = "MinIO EBS volume identifiers"
  value = {
    for name, volume in aws_ebs_volume.minio :
    name => volume.id
  }
}

output "vault_volume" {
  description = "Persistent Vault EBS volume"
  value       = aws_ebs_volume.vault.id
}

output "vpc_id" {
  description = "Storage VPC identifier"
  value       = aws_vpc.storage.id
}
