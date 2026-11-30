variable "criacao_por_membros" {
  description = "Se membros comuns podem criar repositórios (parametros.camadas.<camada>.criacao_por_membros)."
  type        = bool
}

variable "visibilidades_permitidas" {
  description = "Visibilidades permitidas na camada (parametros.camadas.<camada>.visibilidades)."
  type        = list(string)

  validation {
    condition     = alltrue([for v in var.visibilidades_permitidas : contains(["internal", "private"], v)])
    error_message = "visibilidades_permitidas só aceita internal e private; repositório público nunca é permitido (GOV-REPO-005)."
  }

  validation {
    condition     = !var.criacao_por_membros || length(var.visibilidades_permitidas) > 0
    error_message = "Com criacao_por_membros = true, informe ao menos uma visibilidade permitida."
  }
}
