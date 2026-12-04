# GOV-BR-002 — Histórico protegido.
# Ruleset da org na branch padrão: bloqueia force push e exclusão.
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
    deletion         = true
    non_fast_forward = true
  }

  lifecycle {
    precondition {
      condition     = var.trava == ""
      error_message = "Este tfvars é de simulação (simulacao = true): serve só para plan. Gere o tfvars sem simular_alvo para aplicar."
    }
  }
}
