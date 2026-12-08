variable "admin_cidr" {
  description = "Direccion IPv4 publica del administrador en formato /32."
  type        = string

  validation {
    condition = (
      can(cidrnetmask(var.admin_cidr)) &&
      endswith(var.admin_cidr, "/32")
    )
    error_message = "Debe proporcionar una direccion IPv4 con prefijo /32."
  }
}

resource "aws_security_group" "bastion" {
  name        = "${local.name_prefix}-sg-bastion"
  description = "Acceso SSH administrativo"
  vpc_id      = aws_vpc.main.id
  tags        = local.common_tags
}

resource "aws_security_group" "app" {
  name        = "${local.name_prefix}-sg-app"
  description = "Acceso controlado a aplicaciones"
  vpc_id      = aws_vpc.main.id
  tags        = local.common_tags
}

resource "aws_security_group" "data" {
  name        = "${local.name_prefix}-sg-data"
  description = "Acceso restringido a datos"
  vpc_id      = aws_vpc.main.id
  tags        = local.common_tags
}

resource "aws_vpc_security_group_ingress_rule" "admin_bastion" {
  security_group_id = aws_security_group.bastion.id
  cidr_ipv4         = var.admin_cidr
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "bastion_app" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.bastion.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_ingress_rule" "app_data" {
  security_group_id            = aws_security_group.data.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "bastion_app" {
  security_group_id            = aws_security_group.bastion.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_data" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.data.id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

# Tarea 3 - Acceso administrativo a datos

resource "aws_vpc_security_group_ingress_rule" "bastion_data" {
  security_group_id            = aws_security_group.data.id
  referenced_security_group_id = aws_security_group.bastion.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "bastion_data" {
  security_group_id            = aws_security_group.bastion.id
  referenced_security_group_id = aws_security_group.data.id
  from_port                    = 22
  to_port                      = 22
  ip_protocol                  = "tcp"
}

# Comunicacion interna del cluster

resource "aws_vpc_security_group_ingress_rule" "cluster_internal" {
  for_each = toset(["5432", "2379", "2380", "8008"])

  security_group_id            = aws_security_group.data.id
  referenced_security_group_id = aws_security_group.data.id
  from_port                    = tonumber(each.value)
  to_port                      = tonumber(each.value)
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "cluster_internal" {
  for_each = toset(["5432", "2379", "2380", "8008"])

  security_group_id            = aws_security_group.data.id
  referenced_security_group_id = aws_security_group.data.id
  from_port                    = tonumber(each.value)
  to_port                      = tonumber(each.value)
  ip_protocol                  = "tcp"
}

# HAProxy - Verificacion de estado Patroni

resource "aws_vpc_security_group_ingress_rule" "app_patroni" {
  security_group_id            = aws_security_group.data.id
  referenced_security_group_id = aws_security_group.app.id
  from_port                    = 8008
  to_port                      = 8008
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_patroni" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.data.id
  from_port                    = 8008
  to_port                      = 8008
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "package_https" {
  for_each = var.enable_nat ? toset(["app", "data"]) : toset([])

  security_group_id = each.value == "app" ? aws_security_group.app.id : aws_security_group.data.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "data_s3" {
  security_group_id = aws_security_group.data.id
  prefix_list_id    = aws_vpc_endpoint.s3.prefix_list_id
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
}

