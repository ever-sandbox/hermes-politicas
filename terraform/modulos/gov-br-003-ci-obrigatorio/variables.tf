variable "nome" {
  description = "Nome do ruleset da org."
  type        = string
  default     = "politica-gov-br-003"

  validation {
    condition     = length(var.nome) > 0 && length(var.nome) <= 100
    error_message = "nome deve ter de 1 a 100 caracteres."
  }
}

variable "aplicacao" {
  description = "active (vale), evaluate (só registra; exige enterprise) ou disabled."
  type        = string
  default     = "active"

  validation {
    condition     = contains(["active", "evaluate", "disabled"], var.aplicacao)
    error_message = "aplicacao deve ser active, evaluate ou disabled."
  }
}

variable "repos_incluidos" {
  description = "Nomes dos repositórios onde a regra vale (os governados, um a um)."
  type        = list(string)

  validation {
    condition     = length(var.repos_incluidos) > 0
    error_message = "Nenhum repositório sobrou para esta regra: confira parametros.repos_governados e as exceções no catálogo."
  }

  validation {
    condition     = alltrue([for r in var.repos_incluidos : can(regex("^[A-Za-z0-9._-]+$", r))])
    error_message = "repos_incluidos aceita só nomes de repositório. Curingas e ~ALL travariam repositórios que não usam o Hermes."
  }
}

variable "atores_bypass" {
  description = "Quem pode passar por cima da regra (ex.: o GitHub App da plataforma). actor_type: RepositoryRole, Team, Integration, OrganizationAdmin ou DeployKey."
  type = list(object({
    actor_type  = string
    actor_id    = optional(number)
    bypass_mode = optional(string, "always")
  }))
  default = []

  validation {
    condition = alltrue([for a in var.atores_bypass :
      contains(["RepositoryRole", "Team", "Integration", "OrganizationAdmin", "DeployKey"], a.actor_type)
      && contains(["always", "pull_request", "exempt"], a.bypass_mode)
    ])
    error_message = "atores_bypass: actor_type ou bypass_mode inválido."
  }

  validation {
    condition = alltrue([for a in var.atores_bypass :
      contains(["OrganizationAdmin", "DeployKey"], a.actor_type) ? a.actor_id == null : a.actor_id != null
    ])
    error_message = "atores_bypass: OrganizationAdmin e DeployKey não levam actor_id; os outros tipos exigem actor_id."
  }
}

variable "checks_obrigatorios" {
  description = "Nomes dos status checks exigidos (parametros.checks_obrigatorios)."
  type        = list(string)

  validation {
    condition     = length(var.checks_obrigatorios) > 0 && alltrue([for c in var.checks_obrigatorios : length(trimspace(c)) > 0])
    error_message = "Para impor GOV-BR-003 a org precisa dizer quais checks exige: preencha parametros.checks_obrigatorios no catálogo. Um ruleset não consegue exigir \"ao menos um check qualquer\"."
  }
}

variable "branch_atualizada" {
  description = "Exige que o PR esteja atualizado com a branch padrão antes do merge."
  type        = bool
  default     = false
}

variable "trava" {
  description = "Vazia = pode aplicar. Na simulação a raiz passa um valor que só existe no apply, e o recurso se recusa a ser gravado."
  type        = string
  default     = ""
}

variable "checks_app" {
  description = "App que publica cada check (id), para ninguém mais poder publicá-lo. Ausente = qualquer um."
  type        = map(number)
  default     = {}
}
