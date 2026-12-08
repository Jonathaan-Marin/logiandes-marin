variable "state_passphrase" {
  description = "Frase secreta para el cifrado del estado OpenTofu."
  type        = string
  sensitive   = true
  nullable    = false

  validation {
    condition     = length(var.state_passphrase) >= 32
    error_message = "La frase secreta debe tener al menos 32 caracteres."
  }
}

variable "admin_cidr" {
  description = "Direccion IPv4 publica del administrador con prefijo /32."
  type        = string
}

variable "ssh_public_key_path" {
  description = "Ruta local de la clave publica SSH."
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
