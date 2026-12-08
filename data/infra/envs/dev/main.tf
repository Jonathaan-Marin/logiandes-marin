provider "aws" {
  region = "us-east-2"
}

locals {
  public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
}

module "network" {
  source = "../../modules/network"

  project_name       = "logiandes-tarea3"
  environment        = "dev"
  availability_zones = ["us-east-2a", "us-east-2b", "us-east-2c"]
  admin_cidr         = var.admin_cidr
  enable_nat         = var.enable_nat
}

module "compute" {
  db_instance_profile = aws_iam_instance_profile.pgbackrest.name
  source              = "../../modules/compute"

  ami_id            = var.ami_id
  public_key        = local.public_key
  public_subnet_ids = module.network.public_subnet_ids
  app_subnet_ids    = module.network.app_subnet_ids
  data_subnet_ids   = module.network.data_subnet_ids
  bastion_sg_id     = module.network.bastion_sg_id
  app_sg_id         = module.network.app_sg_id
  data_sg_id        = module.network.data_sg_id
}

