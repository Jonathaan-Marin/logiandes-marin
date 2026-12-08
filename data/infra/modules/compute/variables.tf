variable "ami_id" {
  description = "AMI Ubuntu Server."
  type        = string
}

variable "public_key" {
  description = "Clave publica SSH."
  type        = string
}

variable "public_subnet_ids" {
  description = "Subredes publicas."
  type        = list(string)
}

variable "app_subnet_ids" {
  description = "Subredes de aplicaciones."
  type        = list(string)
}

variable "data_subnet_ids" {
  description = "Subredes privadas de datos."
  type        = list(string)
}

variable "bastion_sg_id" {
  description = "Security Group Bastion."
  type        = string
}

variable "app_sg_id" {
  description = "Security Group Aplicaciones."
  type        = string
}

variable "data_sg_id" {
  description = "Security Group Datos."
  type        = string
}

variable "db_instance_profile" {
  description = "Perfil IAM para los nodos PostgreSQL."
  type        = string
}
