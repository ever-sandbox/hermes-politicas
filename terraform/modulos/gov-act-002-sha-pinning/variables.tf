variable "organizacao" {
  description = "Login da org no GitHub."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9](?:[A-Za-z0-9-]{0,37}[A-Za-z0-9])?$", var.organizacao))
    error_message = "organizacao deve ser um login de org válido do GitHub."
  }
}
