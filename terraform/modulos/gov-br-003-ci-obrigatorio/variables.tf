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
  description = "Repositórios (nomes ou padrões) onde a regra vale. ~ALL = todos."
  type        = list(string)
  default     = ["~ALL"]

  validation {
    condition     = length(var.repos_incluidos) > 0
    error_message = "Informe ao menos um repositório ou ~ALL."
  }
}

variable "repos_excluidos" {
  description = "Repositórios fora da regra (normalmente parametros.excecoes_repos do catálogo)."
  type        = list(string)
  default     = []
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
