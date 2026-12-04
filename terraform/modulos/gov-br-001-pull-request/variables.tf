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

variable "trava" {
  description = "Vazia = pode aplicar. Na simulação a raiz passa um valor que só existe no apply, e o recurso se recusa a ser gravado."
  type        = string
  default     = ""
}
