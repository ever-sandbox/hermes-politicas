# Composição: uma chamada por regra imponível. Cada módulo só entra (count = 1) quando a
# regra está em var.regras_impostas, ou seja, com modo.atual = impor no catálogo.

locals {
  impor = { for id in [
    "GOV-ORG-002", "GOV-ORG-003", "GOV-ORG-004",
    "GOV-SEC-001", "GOV-SEC-002",
    "GOV-ACT-002", "GOV-ACT-003",
    "GOV-BR-001", "GOV-BR-002", "GOV-BR-003",
  ] : id => contains(keys(var.regras_impostas), id) }
}

# --- Organização (campos do github_organization_settings) ---

module "gov_org_002" {
  source = "../modulos/gov-org-002-permissao-base"
  count  = local.impor["GOV-ORG-002"] ? 1 : 0

  permissao_base = var.permissao_base
}

module "gov_org_003" {
  source = "../modulos/gov-org-003-criacao-repos"
  count  = local.impor["GOV-ORG-003"] ? 1 : 0

  criacao_por_membros      = var.criacao_por_membros
  visibilidades_permitidas = var.visibilidades_permitidas
}

module "gov_org_004" {
  source = "../modulos/gov-org-004-fork-privados"
  count  = local.impor["GOV-ORG-004"] ? 1 : 0
}

# --- Segurança (campos "para novos repositórios" do github_organization_settings) ---

module "gov_sec_001" {
  source = "../modulos/gov-sec-001-secret-scanning"
  count  = local.impor["GOV-SEC-001"] ? 1 : 0
}

module "gov_sec_002" {
  source = "../modulos/gov-sec-002-dependabot"
  count  = local.impor["GOV-SEC-002"] ? 1 : 0
}

# Um único dono do github_organization_settings: junta o que as regras acima calcularam.
locals {
  configuracoes_org = merge(concat(
    [{}],
    module.gov_org_002[*].configuracoes,
    module.gov_org_003[*].configuracoes,
    module.gov_org_004[*].configuracoes,
    module.gov_sec_001[*].configuracoes,
    module.gov_sec_002[*].configuracoes,
  )...)
}

module "org_configuracoes" {
  source = "../compartilhados/org-configuracoes"
  count  = length(keys(local.configuracoes_org)) > 0 ? 1 : 0

  organizacao   = var.organizacao
  configuracoes = local.configuracoes_org
}

# --- GitHub Actions ---

module "gov_act_002" {
  source = "../modulos/gov-act-002-sha-pinning"
  count  = local.impor["GOV-ACT-002"] ? 1 : 0

  organizacao = var.organizacao
}

module "gov_act_003" {
  source = "../modulos/gov-act-003-token-leitura"
  count  = local.impor["GOV-ACT-003"] ? 1 : 0

  organizacao = var.organizacao
}

# --- Branches e pull requests (um ruleset da org por regra) ---

module "gov_br_001" {
  source = "../modulos/gov-br-001-pull-request"
  count  = local.impor["GOV-BR-001"] ? 1 : 0

  aprovacoes_minimas = var.aprovacoes_minimas
  repos_excluidos    = var.repos_excecao
  aplicacao          = var.aplicacao_rulesets
  atores_bypass      = var.atores_bypass_rulesets
}

module "gov_br_002" {
  source = "../modulos/gov-br-002-historico-protegido"
  count  = local.impor["GOV-BR-002"] ? 1 : 0

  repos_excluidos = var.repos_excecao
  aplicacao       = var.aplicacao_rulesets
  atores_bypass   = var.atores_bypass_rulesets
}

module "gov_br_003" {
  source = "../modulos/gov-br-003-ci-obrigatorio"
  count  = local.impor["GOV-BR-003"] ? 1 : 0

  checks_obrigatorios = var.checks_obrigatorios
  repos_excluidos     = var.repos_excecao
  aplicacao           = var.aplicacao_rulesets
  atores_bypass       = var.atores_bypass_rulesets
}
