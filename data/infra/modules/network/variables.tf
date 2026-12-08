variable "project_name" {
  description = "Nombre del proyecto."
  type        = string
}

variable "environment" {
  description = "Nombre del entorno de infraestructura."
  type        = string
}

variable "vpc_cidr" {
  description = "Bloque CIDR de la VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Tres zonas de disponibilidad diferentes."
  type        = list(string)

  validation {
    condition = (
      length(var.availability_zones) == 3 &&
      length(distinct(var.availability_zones)) == 3
    )
    error_message = "Se requieren tres zonas diferentes."
  }
}

variable "public_subnet_cidrs" {
  description = "Bloques CIDR de las subredes publicas."
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Se requieren dos subredes publicas."
  }
}

variable "app_subnet_cidrs" {
  description = "Bloques CIDR de las subredes de aplicaciones."
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]

  validation {
    condition     = length(var.app_subnet_cidrs) == 2
    error_message = "Se requieren dos subredes APP."
  }
}

variable "data_subnet_cidrs" {
  description = "Bloques CIDR de las subredes de datos."
  type        = list(string)
  default     = ["10.0.21.0/24", "10.0.22.0/24", "10.0.23.0/24"]

  validation {
    condition     = length(var.data_subnet_cidrs) == 3
    error_message = "Se requieren tres subredes DATA."
  }
}

