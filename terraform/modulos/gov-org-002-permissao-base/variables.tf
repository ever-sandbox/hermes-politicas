variable "permissao_base" {
  description = "Permissão base da org para a camada (parametros.camadas.<camada>.permissao_base do catálogo)."
  type        = string
  nullable    = false

  validation {
    condition     = contains(["none", "read", "write", "admin"], var.permissao_base)
    error_message = "permissao_base deve ser none, read, write ou admin."
  }

  validation {
    condition     = var.permissao_base != "admin"
    error_message = "permissao_base admin daria poder de administrador a todos os membros; a política pede a menor permissão possível."
  }
}
