locals {
  servers = {
    bastion = {
      type    = "t3.micro"
      group   = "bastion"
      zone    = 0
      public  = true
      root_gb = 10
    }
    minio01 = {
      type    = "t3.small"
      group   = "minio"
      zone    = 0
      public  = false
      root_gb = 10
    }
    minio02 = {
      type    = "t3.small"
      group   = "minio"
      zone    = 1
      public  = false
      root_gb = 10
    }
    minio03 = {
      type    = "t3.small"
      group   = "minio"
      zone    = 2
      public  = false
      root_gb = 10
    }
    minio04 = {
      type    = "t3.small"
      group   = "minio"
      zone    = 0
      public  = false
      root_gb = 10
    }
    kms = {
      type    = "t3.small"
      group   = "kms"
      zone    = 1
      public  = false
      root_gb = 10
    }
    postgres = {
      type    = "t3.small"
      group   = "postgres"
      zone    = 2
      public  = false
      root_gb = 20
    }
  }

  minio_servers = {
    for name, server in local.servers :
    name => server if server.group == "minio"
  }
}

resource "aws_key_pair" "storage" {
  key_name   = "logiandes-storage-deploy"
  public_key = var.ssh_public_key
}

resource "aws_instance" "servers" {
  for_each = local.servers

  ami                         = var.ami_id
  instance_type               = each.value.type
  key_name                    = aws_key_pair.storage.key_name
  associate_public_ip_address = each.value.public

  subnet_id = each.value.public ? aws_subnet.public.id : aws_subnet.private[each.value.zone].id

  vpc_security_group_ids = [
    aws_security_group.services[each.value.group].id
  ]

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  credit_specification {
    cpu_credits = "standard"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = each.value.root_gb
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name = "logiandes-storage-${each.key}"
    Role = each.value.group
  }
}

resource "aws_ebs_volume" "minio" {
  for_each = local.minio_servers

  availability_zone = aws_instance.servers[each.key].availability_zone
  size              = 10
  type              = "gp3"
  encrypted         = true

  tags = {
    Name = "logiandes-${each.key}-data"
  }
}

resource "aws_volume_attachment" "minio" {
  for_each = local.minio_servers

  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.minio[each.key].id
  instance_id = aws_instance.servers[each.key].id
}

resource "aws_ebs_volume" "vault" {
  availability_zone = aws_instance.servers["kms"].availability_zone
  size              = 5
  type              = "gp3"
  encrypted         = true

  tags = {
    Name = "logiandes-vault-data"
  }
}

resource "aws_volume_attachment" "vault" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.vault.id
  instance_id = aws_instance.servers["kms"].id
}
