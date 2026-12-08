provider "aws" {
  region = "us-east-2"
}

locals {
  public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
}

module "network" {
  source = "../../modules/network"

  project_name       = "logiandes"
  environment        = "dev"
  availability_zones = ["us-east-2a", "us-east-2b"]
  admin_cidr         = var.admin_cidr
}

module "compute" {
  source = "../../modules/compute"

  project_name      = "logiandes"
  environment       = "dev"
  ami_id            = var.ami_id
  instance_type     = var.instance_type
  public_subnet_ids = module.network.public_subnet_ids
  app_subnet_ids    = module.network.app_subnet_ids
  bastion_sg_id     = module.network.bastion_sg_id
  app_sg_id         = module.network.app_sg_id
  public_key        = local.public_key

  app_user_data = templatefile("${path.module}/cloud-init.yaml", {
    public_key = local.public_key
  })

  bastion_user_data = templatefile("${path.module}/bastion-cloud-init.yaml", {
    public_key = local.public_key
  })
}
