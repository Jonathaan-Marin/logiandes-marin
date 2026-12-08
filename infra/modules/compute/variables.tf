variable "project_name" {
  description = "Nombre del proyecto."
  type        = string
}

variable "environment" {
  description = "Entorno de despliegue."
  type        = string
}

variable "ami_id" {
  description = "Identificador AMI Amazon Linux 2023."
  type        = string
}

variable "instance_type" {
  description = "Tipo de instancia EC2."
  type        = string
  default     = "t3.micro"
}

variable "public_subnet_ids" {
  description = "Identificadores de subredes publicas."
  type        = list(string)
}

variable "app_subnet_ids" {
  description = "Identificadores de subredes privadas."
  type        = list(string)
}

variable "bastion_sg_id" {
  description = "Grupo de seguridad Bastion."
  type        = string
}

variable "app_sg_id" {
  description = "Grupo de seguridad Aplicaciones."
  type        = string
}

variable "public_key" {
  description = "Clave publica SSH del administrador."
  type        = string
}

variable "app_user_data" {
  description = "Configuracion cloud-init de aplicaciones."
  type        = string
}

variable "bastion_user_data" {
  description = "Configuracion cloud-init del Bastion."
  type        = string
}
