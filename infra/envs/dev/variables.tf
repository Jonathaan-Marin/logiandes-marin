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
