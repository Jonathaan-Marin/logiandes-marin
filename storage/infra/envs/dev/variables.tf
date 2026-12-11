variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-2"
}

variable "state_passphrase" {
  description = "OpenTofu encryption passphrase"
  type        = string
  sensitive   = true
}

variable "admin_cidr" {
  description = "Authorized administrator IPv4 CIDR"
  type        = string
}

variable "ssh_public_key" {
  description = "Public SSH deployment key"
  type        = string
}

variable "ami_id" {
  description = "Ubuntu Server 24.04 amd64 AMI"
  type        = string
  default     = "ami-05ae021d2a6f8d5a2"
}
