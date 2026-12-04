# GOV-ACT-002 — Actions fixadas por SHA.
#
# O github_actions_organization_permissions é um só por org e também guarda a lista de
# actions permitidas (GOV-ACT-001) e quais repositórios podem rodar Actions. Esta regra só
# liga "sha_pinning_required"; o resto é lido da API e mantido como está.

data "github_rest_api" "permissoes" {
  endpoint = "orgs/${var.organizacao}/actions/permissions"
}

locals {
  atual                    = try(jsondecode(data.github_rest_api.permissoes.body), {})
  acoes_permitidas         = lookup(local.atual, "allowed_actions", "all")
  repositorios_habilitados = lookup(local.atual, "enabled_repositories", "all")
}

# Lista de actions permitidas (só existe quando allowed_actions = selected).
data "github_rest_api" "acoes_selecionadas" {
  count    = local.acoes_permitidas == "selected" ? 1 : 0
  endpoint = "orgs/${var.organizacao}/actions/permissions/selected-actions"
}

# Repositórios habilitados (só existe quando enabled_repositories = selected).
data "github_rest_api" "repos_selecionados" {
  count    = local.repositorios_habilitados == "selected" ? 1 : 0
  endpoint = "orgs/${var.organizacao}/actions/permissions/repositories?per_page=100"
}

locals {
  selecionadas = try(jsondecode(data.github_rest_api.acoes_selecionadas[0].body), null)
  repos        = try(jsondecode(data.github_rest_api.repos_selecionados[0].body), null)
}

resource "github_actions_organization_permissions" "this" {
  allowed_actions      = local.acoes_permitidas
  enabled_repositories = local.repositorios_habilitados
  sha_pinning_required = true

  dynamic "allowed_actions_config" {
    for_each = local.selecionadas == null ? [] : [local.selecionadas]
    content {
      github_owned_allowed = lookup(allowed_actions_config.value, "github_owned_allowed", false)
      verified_allowed     = lookup(allowed_actions_config.value, "verified_allowed", false)
      patterns_allowed     = lookup(allowed_actions_config.value, "patterns_allowed", [])
    }
  }

  dynamic "enabled_repositories_config" {
    for_each = local.repos == null ? [] : [local.repos]
    content {
      repository_ids = [for r in enabled_repositories_config.value.repositories : r.id]
    }
  }

  lifecycle {
    # Apagar este recurso volta a org para "todas as actions, todos os repositórios".
    # Para parar de gerenciar, use "terraform state rm" (veja o README).
    prevent_destroy = true

    precondition {
      condition     = var.trava == ""
      error_message = "Este tfvars é de simulação (simulacao = true): serve só para plan. Gere o tfvars sem simular_alvo para aplicar."
    }

    precondition {
      condition     = data.github_rest_api.permissoes.code == 200
      error_message = "Não foi possível ler as permissões de Actions da org (GET /orgs/<org>/actions/permissions). O token precisa ser de um owner (admin:org)."
    }

    precondition {
      condition     = local.repos == null || try(local.repos.total_count, 0) <= 100
      error_message = "A org tem mais de 100 repositórios selecionados para Actions; este módulo só lê a primeira página."
    }
  }
}
