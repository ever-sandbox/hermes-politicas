variable "nome" {
  description = "Nome do ruleset da org."
  type        = string
  default     = "politica-gov-br-001"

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

variable "aprovacoes_minimas" {
  description = "Aprovações mínimas no pull request (parametros.aprovacoes_minimas)."
  type        = number

  validation {
    condition     = var.aprovacoes_minimas >= 1 && var.aprovacoes_minimas <= 10 && floor(var.aprovacoes_minimas) == var.aprovacoes_minimas
    error_message = "aprovacoes_minimas deve ser um inteiro de 1 a 10 (a regra pede pull request aprovado)."
  }
}

variable "metodos_merge" {
  description = "Métodos de merge aceitos. O padrão não restringe; o ruleset de cada repositório pode restringir mais."
  type        = list(string)
  default     = ["merge", "squash", "rebase"]

  validation {
    condition     = length(var.metodos_merge) > 0 && alltrue([for m in var.metodos_merge : contains(["merge", "squash", "rebase"], m)])
    error_message = "metodos_merge aceita merge, squash e rebase (ao menos um)."
  }
}
