variable "state_passphrase" {
  description = "Clave de cifrado del estado."
  type        = string
  sensitive   = true
  nullable    = false

  validation {
    condition     = length(var.state_passphrase) >= 32
    error_message = "La clave debe tener al menos 32 caracteres."
  }
}

variable "admin_cidr" {
  description = "IP publica administrativa con prefijo /32."
  type        = string
}

variable "ssh_public_key_path" {
  description = "Ruta de la clave publica SSH."
  type        = string
}

variable "ami_id" {
  description = "AMI Ubuntu Server."
  type        = string
}

variable "enable_nat" {
  description = "Habilitar NAT temporal."
  type        = bool
  default     = false
}
