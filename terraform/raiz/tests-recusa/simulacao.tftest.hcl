# Este teste TEM de falhar: aplica uma simulação contra o provider simulado (nada sai da máquina)
# e o "make tf-test" confere que cada recurso se recusou a ser gravado.

mock_provider "github" {}

override_data {
  target = module.org_configuracoes[0].data.github_rest_api.org
  values = {
    code = 200
    body = "{\"login\":\"acme\",\"billing_email\":\"cobranca@acme.example\"}"
  }
}

override_data {
  target = module.gov_act_002[0].data.github_rest_api.permissoes
  values = {
    code = 200
    body = "{\"enabled_repositories\":\"all\",\"allowed_actions\":\"all\"}"
  }
}

override_data {
  target = module.gov_act_003[0].data.github_rest_api.workflow
  values = {
    code = 200
    body = "{\"default_workflow_permissions\":\"write\",\"can_approve_pull_request_reviews\":true}"
  }
}

override_data {
  target = data.github_rest_api.plano[0]
  values = {
    code = 200
    body = "{\"plan\":{\"name\":\"team\"}}"
  }
}

run "aplicar_simulacao_e_recusado" {
  command = apply

  variables {
    simulacao = true
    regras_impostas = {
      "GOV-ORG-002" = { titulo = "t", nivel = "DEVE" }
      "GOV-ACT-002" = { titulo = "t", nivel = "DEVE" }
      "GOV-ACT-003" = { titulo = "t", nivel = "DEVE" }
      "GOV-BR-001"  = { titulo = "t", nivel = "DEVE" }
      "GOV-BR-002"  = { titulo = "t", nivel = "DEVE" }
      "GOV-BR-003"  = { titulo = "t", nivel = "DEVE" }
    }
    checks_obrigatorios = ["ci"]
    repos_governados    = ["a"]
  }
}
