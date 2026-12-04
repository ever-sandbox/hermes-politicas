# GOV-BR-003 — CI obrigatório.
# Ruleset da org na branch padrão: o merge exige os checks obrigatórios verdes.
resource "github_organization_ruleset" "this" {
  name        = var.nome
  target      = "branch"
  enforcement = var.aplicacao

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
    repository_name {
      include = var.repos_incluidos
      exclude = []
    }
  }

  dynamic "bypass_actors" {
    for_each = var.atores_bypass
    content {
      actor_type  = bypass_actors.value.actor_type
      actor_id    = bypass_actors.value.actor_id
      bypass_mode = bypass_actors.value.bypass_mode
    }
  }

  rules {
    required_status_checks {
      strict_required_status_checks_policy = var.branch_atualizada

      dynamic "required_check" {
        for_each = toset(var.checks_obrigatorios)
        content {
          context        = required_check.value
          integration_id = lookup(var.checks_app, required_check.value, null)
        }
      }
    }
  }

  lifecycle {
    precondition {
      condition     = var.trava == ""
      error_message = "Este tfvars é de simulação (simulacao = true): serve só para plan. Gere o tfvars sem simular_alvo para aplicar."
    }
  }
}
