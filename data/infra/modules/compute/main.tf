locals {
  common_tags = {
    Project     = "LogiAndes"
    Environment = "dev"
    Task        = "Tarea3"
    ManagedBy   = "OpenTofu"
  }

  instances = {
    bastion = {
      type      = "t3.micro"
      subnet_id = var.public_subnet_ids[0]
      sg_id     = var.bastion_sg_id
      ip        = "10.0.1.10"
      public_ip = true
      disk      = 10
    }

    haproxy = {
      type      = "t3.small"
      subnet_id = var.app_subnet_ids[0]
      sg_id     = var.app_sg_id
      ip        = "10.0.11.10"
      public_ip = false
      disk      = 10
    }

    db-01 = {
      type      = "t3.medium"
      subnet_id = var.data_subnet_ids[0]
      sg_id     = var.data_sg_id
      ip        = "10.0.21.10"
      public_ip = false
      disk      = 20
    }

    db-02 = {
      type      = "t3.medium"
      subnet_id = var.data_subnet_ids[1]
      sg_id     = var.data_sg_id
      ip        = "10.0.22.10"
      public_ip = false
      disk      = 20
    }

    db-03 = {
      type      = "t3.medium"
      subnet_id = var.data_subnet_ids[2]
      sg_id     = var.data_sg_id
      ip        = "10.0.23.10"
      public_ip = false
      disk      = 20
    }
  }
}

resource "aws_key_pair" "admin" {
  key_name   = "logiandes-tarea3-admin"
  public_key = var.public_key
  tags       = local.common_tags
}

resource "aws_instance" "nodes" {
  for_each = local.instances

  ami                         = var.ami_id
  instance_type               = each.value.type
  subnet_id                   = each.value.subnet_id
  private_ip                  = each.value.ip
  associate_public_ip_address = each.value.public_ip
  vpc_security_group_ids      = [each.value.sg_id]
  key_name                    = aws_key_pair.admin.key_name

  user_data = templatefile("${path.module}/cloud-init.yaml", {
    forwarding = each.key == "bastion" ? "local" : "no"
  })

  iam_instance_profile = startswith(each.key, "db-") ? var.db_instance_profile : null

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = each.value.disk
    encrypted             = true
    delete_on_termination = true
  }

  credit_specification {
    cpu_credits = "standard"
  }

  tags = merge(local.common_tags, {
    Name = "logiandes-tarea3-${each.key}"
  })
}


