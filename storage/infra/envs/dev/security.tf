locals {
  security_groups = toset([
    "bastion",
    "minio",
    "kms",
    "postgres"
  ])

  service_rules = {
    ssh_minio = {
      source = "bastion"
      target = "minio"
      port   = 22
    }
    ssh_kms = {
      source = "bastion"
      target = "kms"
      port   = 22
    }
    ssh_postgres = {
      source = "bastion"
      target = "postgres"
      port   = 22
    }
    minio_cluster = {
      source = "minio"
      target = "minio"
      port   = 9000
    }
    minio_admin = {
      source = "bastion"
      target = "minio"
      port   = 9000
    }
    minio_console = {
      source = "bastion"
      target = "minio"
      port   = 9001
    }
    minio_postgres = {
      source = "postgres"
      target = "minio"
      port   = 9000
    }
    kes_minio = {
      source = "minio"
      target = "kms"
      port   = 7373
    }
    kes_admin = {
      source = "bastion"
      target = "kms"
      port   = 7373
    }
    vault_admin = {
      source = "bastion"
      target = "kms"
      port   = 8200
    }
  }
}

resource "aws_security_group" "services" {
  for_each = local.security_groups

  name        = "logiandes-storage-${each.key}"
  description = "Security group for ${each.key}"
  vpc_id      = aws_vpc.storage.id
}

resource "aws_vpc_security_group_ingress_rule" "admin" {
  security_group_id = aws_security_group.services["bastion"].id
  cidr_ipv4         = var.admin_cidr
  ip_protocol       = "tcp"
  from_port         = 22
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "services" {
  for_each = local.service_rules

  security_group_id            = aws_security_group.services[each.value.target].id
  referenced_security_group_id = aws_security_group.services[each.value.source].id
  ip_protocol                  = "tcp"
  from_port                    = each.value.port
  to_port                      = each.value.port
}

resource "aws_vpc_security_group_egress_rule" "services" {
  for_each = local.security_groups

  security_group_id = aws_security_group.services[each.key].id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
