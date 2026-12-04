# GOV-ACT-003 — Token só leitura.
# Impõe a permissão padrão "read" do GITHUB_TOKEN. A outra opção do mesmo recurso
# (Actions poder aprovar pull requests) é lida da API e mantida como está.

data "github_rest_api" "workflow" {
  endpoint = "orgs/${var.organizacao}/actions/permissions/workflow"
}

locals {
  atual = try(jsondecode(data.github_rest_api.workflow.body), {})
}

resource "github_actions_organization_workflow_permissions" "this" {
  organization_slug                = var.organizacao
  default_workflow_permissions     = "read"
  can_approve_pull_request_reviews = lookup(local.atual, "can_approve_pull_request_reviews", false)

  lifecycle {
    precondition {
      condition     = var.trava == ""
      error_message = "Este tfvars é de simulação (simulacao = true): serve só para plan. Gere o tfvars sem simular_alvo para aplicar."
    }

    precondition {
      condition     = data.github_rest_api.workflow.code == 200
      error_message = "Não foi possível ler a permissão do token dos workflows (GET /orgs/<org>/actions/permissions/workflow). O token precisa ser de um owner (admin:org)."
    }
  }
}
