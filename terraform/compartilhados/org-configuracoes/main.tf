# Dono único do github_organization_settings da org.
#
# Esse recurso é um só por org e o provider manda para a API todos os campos configurados.
# Para várias regras (ORG-002, ORG-003, ORG-004, SEC-001, SEC-002) mexerem nele sem conflito:
#   1. cada módulo de regra só calcula os campos dela (saída "configuracoes");
#   2. a raiz junta as saídas e chama este módulo uma vez;
#   3. aqui, o campo vem da regra quando ela está imposta e, quando não está, do valor ATUAL
#      da org (lido pela API a cada plan). Assim o Terraform não força nada que a política
#      não pediu e não briga com quem muda os outros campos pela tela.

data "github_rest_api" "org" {
  endpoint = "orgs/${var.organizacao}"
}

locals {
  atual = try(jsondecode(data.github_rest_api.org.body), {})

  # Repositório "internal" só existe em org de enterprise. Fora dela o provider nem envia o
  # campo, então impor o valor só geraria uma diferença eterna no plan.
  enterprise = try(local.atual.plan.name, "") == "enterprise"
  impostos = { for nome, valor in var.configuracoes : nome => valor
  if nome != "members_can_create_internal_repositories" || local.enterprise }

  # Valor final de cada campo: o da regra, se houver; senão, o atual.
  campo = { for nome in [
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
    "members_can_create_pages",
    "members_can_create_public_pages",
    "members_can_create_private_pages",
    "has_organization_projects",
    "has_repository_projects",
    "web_commit_signoff_required",
    "advanced_security_enabled_for_new_repositories",
  ] : nome => lookup(local.impostos, nome, lookup(local.atual, nome, null)) }
}

resource "github_organization_settings" "this" {
  # Obrigatório no provider; vem da API (só owners enxergam) para não ficar em arquivo nenhum.
  billing_email = sensitive(lookup(local.atual, "billing_email", ""))

  # Perfil da org: sempre o atual (a política não mexe nisso).
  name             = lookup(local.atual, "name", null)
  company          = lookup(local.atual, "company", null)
  blog             = lookup(local.atual, "blog", null)
  email            = lookup(local.atual, "email", null)
  location         = lookup(local.atual, "location", null)
  description      = lookup(local.atual, "description", null)
  twitter_username = lookup(local.atual, "twitter_username", null)

  default_repository_permission            = local.campo.default_repository_permission
  members_can_create_repositories          = local.campo.members_can_create_repositories
  members_can_create_public_repositories   = local.campo.members_can_create_public_repositories
  members_can_create_private_repositories  = local.campo.members_can_create_private_repositories
  members_can_create_internal_repositories = local.campo.members_can_create_internal_repositories
  members_can_fork_private_repositories    = local.campo.members_can_fork_private_repositories
  members_can_create_pages                 = local.campo.members_can_create_pages
  members_can_create_public_pages          = local.campo.members_can_create_public_pages
  members_can_create_private_pages         = local.campo.members_can_create_private_pages
  has_organization_projects                = local.campo.has_organization_projects
  has_repository_projects                  = local.campo.has_repository_projects
  web_commit_signoff_required              = local.campo.web_commit_signoff_required

  advanced_security_enabled_for_new_repositories               = local.campo.advanced_security_enabled_for_new_repositories
  secret_scanning_enabled_for_new_repositories                 = local.campo.secret_scanning_enabled_for_new_repositories
  secret_scanning_push_protection_enabled_for_new_repositories = local.campo.secret_scanning_push_protection_enabled_for_new_repositories
  dependency_graph_enabled_for_new_repositories                = local.campo.dependency_graph_enabled_for_new_repositories
  dependabot_alerts_enabled_for_new_repositories               = local.campo.dependabot_alerts_enabled_for_new_repositories
  dependabot_security_updates_enabled_for_new_repositories     = local.campo.dependabot_security_updates_enabled_for_new_repositories

  lifecycle {
    # Apagar este recurso faz o provider "voltar ao padrão" a org inteira (inclusive o e-mail
    # de cobrança). Para parar de gerenciar, use "terraform state rm" (veja o README).
    prevent_destroy = true

    precondition {
      condition     = var.trava == ""
      error_message = "Este tfvars é de simulação (simulacao = true): serve só para plan. Gere o tfvars sem simular_alvo para aplicar."
    }

    precondition {
      condition     = data.github_rest_api.org.code == 200
      error_message = "Não foi possível ler a org pela API (GET /orgs/<org>). Confira o token e o nome da org."
    }

    precondition {
      condition     = lookup(local.atual, "billing_email", null) != null
      error_message = "A API não devolveu o e-mail de cobrança: o token precisa ser de um owner da org (escopo admin:org)."
    }
  }
}
