variable "permitir_fork_privados" {
  description = "Fica sempre false: a regra existe para bloquear o fork de repositórios privados."
  type        = bool
  default     = false

  validation {
    condition     = var.permitir_fork_privados == false
    error_message = "GOV-ORG-004 não permite fork de repositórios privados. Para uma exceção, registre-a (GOV-EXC-001) e tire a regra do modo impor."
  }
}
