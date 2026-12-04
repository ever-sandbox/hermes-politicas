# Os valores vêm do terraform.tfvars.json gerado a partir do catálogo
# (policy/tfvars.rego). Veja terraform/README.md.

variable "organizacao" {
  description = "Login da org no GitHub."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9](?:[A-Za-z0-9-]{0,37}[A-Za-z0-9])?$", var.organizacao))
    error_message = "organizacao deve ser um login de org válido do GitHub."
  }
}

variable "politica" {
  description = "Código e versão da política de onde vieram os valores (só informativo)."
  type = object({
    codigo = string
    versao = string
  })
  default = { codigo = "?", versao = "?" }
}

variable "simulacao" {
  description = "true quando o tfvars foi gerado com simular_alvo (usa modo.alvo em vez de modo.atual). Só para plan."
  type        = bool
  default     = false
}

variable "regras_impostas" {
  description = "Regras com módulo Terraform cujo modo é impor, por ID. Só as que estão aqui são aplicadas."
  type = map(object({
    titulo = string
    nivel  = string
  }))
  default = {}

  validation {
    condition = alltrue([for id in keys(var.regras_impostas) : contains([
      "GOV-ORG-002", "GOV-ORG-003", "GOV-ORG-004",
      "GOV-SEC-001", "GOV-SEC-002",
      "GOV-ACT-002", "GOV-ACT-003",
      "GOV-BR-001", "GOV-BR-002", "GOV-BR-003",
    ], id)])
    error_message = "regras_impostas tem uma regra sem módulo Terraform. Veja a lista de regras cobertas em terraform/README.md."
  }
}

variable "regras_impostas_sem_terraform" {
  description = "Regras em modo impor que o Terraform não cobre (só informativo; vêm do gerador)."
  type        = list(string)
  default     = []
}

variable "camada" {
  description = "Camada da org (parametros.camada)."
  type        = string

  validation {
    condition     = contains(["green", "red", "sandbox", "archive"], var.camada)
    error_message = "camada deve ser green, red, sandbox ou archive."
  }
}

variable "permissao_base" {
  description = "parametros.camadas.<camada>.permissao_base."
  type        = string
  default     = null

  validation {
    condition     = !contains(keys(var.regras_impostas), "GOV-ORG-002") || var.permissao_base != null
    error_message = "GOV-ORG-002 está imposta, mas a camada da org não tem permissao_base no catálogo."
  }
}

variable "criacao_por_membros" {
  description = "parametros.camadas.<camada>.criacao_por_membros."
  type        = bool
  default     = false
}

variable "visibilidades_permitidas" {
  description = "parametros.camadas.<camada>.visibilidades."
  type        = list(string)
  default     = []
}

variable "aprovacoes_minimas" {
  description = "parametros.aprovacoes_minimas."
  type        = number
  default     = 1
}

variable "checks_obrigatorios" {
  description = "parametros.checks_obrigatorios."
  type        = list(string)
  default     = []

  validation {
    condition     = !contains(keys(var.regras_impostas), "GOV-BR-003") || length(var.checks_obrigatorios) > 0
    error_message = "GOV-BR-003 está imposta, mas parametros.checks_obrigatorios está vazio. Um ruleset precisa do nome exato de cada check."
  }
}

variable "repos_governados" {
  description = "parametros.repos_governados: os únicos repositórios que os rulesets da org alcançam."
  type        = list(string)
  default     = []

  validation {
    condition = length(var.repos_governados) > 0 || length(setintersection(
      keys(var.regras_impostas), ["GOV-BR-001", "GOV-BR-002", "GOV-BR-003"]
    )) == 0
    error_message = "Há regra GOV-BR imposta, mas parametros.repos_governados está vazio. Liste os repositórios: aplicar em todos travaria os que não usam o Hermes."
  }

  validation {
    condition     = alltrue([for r in var.repos_governados : can(regex("^[A-Za-z0-9._-]+$", r))])
    error_message = "repos_governados aceita só nomes de repositório. Curingas e ~ALL travariam repositórios que não usam o Hermes."
  }

  validation {
    condition     = !contains([for r in var.repos_governados : lower(r)], ".github")
    error_message = "O .github não entra em repos_governados: ele não publica o Hermes CI e o ruleset dele (hermes-org) é do hermes setup org."
  }
}

variable "repos_excecao" {
  description = "parametros.excecoes_repos: ficam fora de todas as regras."
  type        = list(string)
  default     = []
}

variable "excecoes_por_regra" {
  description = "parametros.excecoes_por_regra: repositórios fora de uma regra só, por ID da regra."
  type        = map(list(string))
  default     = {}

  validation {
    condition = alltrue([for id in setintersection(keys(var.regras_impostas), ["GOV-BR-001", "GOV-BR-002", "GOV-BR-003"]) :
      length(var.repos_governados) == 0 ||
      length(setsubtract(var.repos_governados, concat(var.repos_excecao, lookup(var.excecoes_por_regra, id, [])))) > 0
    ])
    error_message = "As exceções tiram todos os repositórios de uma regra GOV-BR imposta. Deixe a regra em auditar ou reveja as exceções."
  }
}

variable "checks_app" {
  description = "parametros.checks_app: id do App que publica cada check obrigatório."
  type        = map(number)
  default     = {}
}

# --- Não vêm do catálogo: ajuste num arquivo .tfvars local, se precisar. ---

variable "aplicacao_rulesets" {
  description = "enforcement dos rulesets da org: active, evaluate (exige enterprise) ou disabled."
  type        = string
  default     = "active"
}

variable "atores_bypass_rulesets" {
  description = "Quem pode passar por cima dos rulesets da org (ex.: o GitHub App da plataforma)."
  type = list(object({
    actor_type  = string
    actor_id    = optional(number)
    bypass_mode = optional(string, "always")
  }))
  default = []
}
