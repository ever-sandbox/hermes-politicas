variable "organizacao" {
  description = "Login da org no GitHub."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9](?:[A-Za-z0-9-]{0,37}[A-Za-z0-9])?$", var.organizacao))
    error_message = "organizacao deve ser um login de org válido do GitHub."
  }
}

variable "configuracoes" {
  description = "Campos do github_organization_settings que as regras impostas definem (junção das saídas \"configuracoes\" dos módulos de regra). O que não estiver aqui fica com o valor atual da org."
  type        = any

  validation {
    condition = alltrue([for campo in keys(var.configuracoes) : contains([
      "default_repository_permission",
      "members_can_create_repositories",
      "members_can_create_public_repositories",
      "members_can_create_private_repositories",
      "members_can_create_internal_repositories",
      "members_can_fork_private_repositories",
      "secret_scanning_enabled_for_new_repositories",
      "secret_scanning_push_protection_enabled_for_new_repositories",
      "dependency_graph_enabled_for_new_repositories",
      "dependabot_alerts_enabled_for_new_repositories",
      "dependabot_security_updates_enabled_for_new_repositories",
    ], campo)])
    error_message = "configuracoes tem um campo que nenhuma regra pode impor por aqui."
  }

  validation {
    condition     = length(keys(var.configuracoes)) > 0
    error_message = "configuracoes vazio: sem regra imposta, este módulo não deve ser chamado."
  }
}

variable "trava" {
  description = "Vazia = pode aplicar. Na simulação a raiz passa um valor que só existe no apply, e o recurso se recusa a ser gravado."
  type        = string
  default     = ""
}
