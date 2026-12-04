# Testes da composição sem tocar no GitHub: o provider é simulado (mock_provider) e as
# leituras da API (github_rest_api) recebem respostas fixas.
#
#   terraform -chdir=terraform/raiz test -var-file=../../exemplos/acme/terraform.tfvars.json

mock_provider "github" {}

override_data {
  target = module.org_configuracoes[0].data.github_rest_api.org
  values = {
    code = 200
    body = "{\"login\":\"acme\",\"billing_email\":\"cobranca@acme.example\",\"default_repository_permission\":\"write\",\"members_can_create_repositories\":true,\"members_can_fork_private_repositories\":true,\"members_can_create_pages\":false}"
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
  target = module.gov_act_002[0].data.github_rest_api.permissoes
  values = {
    code = 200
    body = "{\"enabled_repositories\":\"all\",\"allowed_actions\":\"selected\"}"
  }
}

override_data {
  target = module.gov_act_002[0].data.github_rest_api.acoes_selecionadas[0]
  values = {
    code = 200
    body = "{\"github_owned_allowed\":true,\"verified_allowed\":false,\"patterns_allowed\":[\"acme/*\"]}"
  }
}

override_data {
  target = data.github_rest_api.plano[0]
  values = {
    code = 200
    body = "{\"plan\":{\"name\":\"team\"}}"
  }
}

run "exemplo_acme" {
  command = plan

  assert {
    condition     = jsonencode(output.regras_aplicadas) == jsonencode(["GOV-ACT-003", "GOV-ORG-002", "GOV-ORG-004"])
    error_message = "O exemplo da acme deveria impor ORG-002, ORG-004 e ACT-003."
  }

  assert {
    condition     = module.org_configuracoes[0].campos_impostos == { default_repository_permission = "read", members_can_fork_private_repositories = false }
    error_message = "Campos impostos na org diferentes do esperado."
  }

  assert {
    condition     = length(module.gov_br_001) == 0 && length(module.gov_act_002) == 0
    error_message = "Regras em auditar não podem criar recursos."
  }
}

run "campos_nao_impostos_ficam_como_estao" {
  command = plan

  assert {
    condition     = module.org_configuracoes[0].campos_finais.default_repository_permission == "read"
    error_message = "A permissão base deveria vir da regra (a org simulada está com write)."
  }

  assert {
    condition     = module.org_configuracoes[0].campos_finais.members_can_create_repositories == true
    error_message = "Campo de regra em auditar (ORG-003) deveria manter o valor atual da org."
  }

  assert {
    condition     = module.org_configuracoes[0].campos_finais.members_can_create_pages == false
    error_message = "Campo fora da política deveria manter o valor atual da org."
  }

  assert {
    # members_can_create_repositories não é imposto (ORG-003 em auditar): mantém o valor atual.
    condition     = output.campos_da_org_impostos == { default_repository_permission = "read", members_can_fork_private_repositories = false }
    error_message = "Campos de regras em auditar não deveriam aparecer."
  }
}

run "todas_as_regras" {
  command = plan

  variables {
    regras_impostas = {
      "GOV-ORG-002" = { titulo = "t", nivel = "DEVE" }
      "GOV-ORG-003" = { titulo = "t", nivel = "DEVE" }
      "GOV-ORG-004" = { titulo = "t", nivel = "DEVE" }
      "GOV-SEC-001" = { titulo = "t", nivel = "DEVE" }
      "GOV-SEC-002" = { titulo = "t", nivel = "DEVE" }
      "GOV-ACT-002" = { titulo = "t", nivel = "DEVE" }
      "GOV-ACT-003" = { titulo = "t", nivel = "DEVE" }
      "GOV-BR-001"  = { titulo = "t", nivel = "DEVE" }
      "GOV-BR-002"  = { titulo = "t", nivel = "DEVE" }
      "GOV-BR-003"  = { titulo = "t", nivel = "DEVE" }
    }
    checks_obrigatorios = ["ci"]
    repos_governados    = ["vendas-loja-api", "vendas-loja-front"]
  }

  assert {
    condition     = length(output.regras_aplicadas) == 10
    error_message = "Todas as regras com módulo deveriam entrar."
  }

  assert {
    condition     = output.campos_da_org_impostos.members_can_create_public_repositories == false
    error_message = "Criação de repositório público nunca pode ser liberada."
  }

  assert {
    condition     = module.gov_act_002[0].sha_pinning_required == true
    error_message = "ACT-002 deveria exigir SHA."
  }

  assert {
    condition     = length(module.gov_br_001) == 1 && length(module.gov_br_002) == 1 && length(module.gov_br_003) == 1
    error_message = "Cada regra de branch deveria criar o seu ruleset."
  }
}

run "regra_sem_modulo_e_recusada" {
  command = plan

  variables {
    regras_impostas = { "GOV-TOK-003" = { titulo = "t", nivel = "DEVE" } }
  }

  expect_failures = [var.regras_impostas]
}

run "sem_regras_nao_gerencia_nada" {
  command = plan

  variables {
    regras_impostas = {}
  }

  assert {
    condition     = length(module.org_configuracoes) == 0 && length(output.regras_aplicadas) == 0
    error_message = "Sem regra imposta, nada deveria ser gerenciado."
  }
}

run "ci_obrigatorio_exige_checks" {
  command = plan

  variables {
    regras_impostas     = { "GOV-BR-003" = { titulo = "t", nivel = "DEVE" } }
    checks_obrigatorios = []
    repos_governados    = ["vendas-loja-api"]
  }

  expect_failures = [var.checks_obrigatorios]
}

run "permissao_base_exige_valor" {
  command = plan

  variables {
    regras_impostas = { "GOV-ORG-002" = { titulo = "t", nivel = "DEVE" } }
    permissao_base  = null
  }

  expect_failures = [var.permissao_base]
}

# --- Escopo dos rulesets ---

run "ruleset_so_alcanca_os_governados" {
  command = plan

  variables {
    regras_impostas = {
      "GOV-BR-001" = { titulo = "t", nivel = "DEVE" }
      "GOV-BR-003" = { titulo = "t", nivel = "DEVE" }
    }
    checks_obrigatorios = ["ci"]
    repos_governados    = ["b", "a", "fora", "em-dev"]
    repos_excecao       = ["fora"]
    excecoes_por_regra  = { "GOV-BR-001" = ["em-dev"] }
  }

  assert {
    condition     = jsonencode(output.repos_por_regra) == jsonencode({ "GOV-BR-001" = ["a", "b"], "GOV-BR-003" = ["a", "b", "em-dev"] })
    error_message = "Os rulesets deveriam alcançar só os governados, menos as exceções gerais e as da regra."
  }
}

run "ruleset_sem_governados_e_recusado" {
  command = plan

  variables {
    regras_impostas  = { "GOV-BR-002" = { titulo = "t", nivel = "DEVE" } }
    repos_governados = []
  }

  expect_failures = [var.repos_governados]
}

run "repo_da_org_nao_e_governado" {
  command = plan

  variables {
    repos_governados = [".github"]
  }

  expect_failures = [var.repos_governados]
}

run "regra_sem_repositorio_que_sobre_e_recusada" {
  command = plan

  variables {
    regras_impostas    = { "GOV-BR-002" = { titulo = "t", nivel = "DEVE" } }
    repos_governados   = ["a"]
    excecoes_por_regra = { "GOV-BR-002" = ["a"] }
  }

  expect_failures = [var.excecoes_por_regra]
}

run "todos_os_repositorios_e_recusado" {
  command = plan

  variables {
    regras_impostas  = { "GOV-BR-002" = { titulo = "t", nivel = "DEVE" } }
    repos_governados = ["~ALL"]
  }

  expect_failures = [var.repos_governados]
}

# --- Plano da org ---

run "ruleset_exige_plano_pago" {
  command = plan

  override_data {
    target = data.github_rest_api.plano[0]
    values = {
      code = 200
      body = "{\"plan\":{\"name\":\"free\"}}"
    }
  }

  variables {
    regras_impostas  = { "GOV-BR-002" = { titulo = "t", nivel = "DEVE" } }
    repos_governados = ["a"]
  }

  expect_failures = [data.github_rest_api.plano[0]]
}

run "plano_invisivel_e_recusado" {
  command = plan

  override_data {
    target = data.github_rest_api.plano[0]
    values = {
      code = 200
      body = "{\"login\":\"acme\"}"
    }
  }

  variables {
    regras_impostas  = { "GOV-BR-002" = { titulo = "t", nivel = "DEVE" } }
    repos_governados = ["a"]
  }

  expect_failures = [data.github_rest_api.plano[0]]
}

run "evaluate_exige_enterprise" {
  command = plan

  variables {
    regras_impostas    = { "GOV-BR-002" = { titulo = "t", nivel = "DEVE" } }
    repos_governados   = ["a"]
    aplicacao_rulesets = "evaluate"
  }

  expect_failures = [data.github_rest_api.plano[0]]
}

# --- Simulação: o plan funciona, o apply é recusado (aqui, contra o provider simulado) ---

run "simulacao_permite_plan" {
  command = plan

  variables {
    simulacao = true
    regras_impostas = {
      "GOV-ORG-002" = { titulo = "t", nivel = "DEVE" }
      "GOV-BR-002"  = { titulo = "t", nivel = "DEVE" }
    }
    repos_governados = ["a"]
  }

  assert {
    condition     = length(output.regras_aplicadas) == 2
    error_message = "O plan da simulação deveria mostrar as regras."
  }
}
