output "politica" {
  description = "Política de onde vieram os valores."
  value       = var.politica
}

output "camada" {
  description = "Camada da org usada para calcular os valores."
  value       = var.camada
}

output "simulacao" {
  description = "true se este plan usa modo.alvo (simulação), e não modo.atual."
  value       = var.simulacao
}

output "regras_aplicadas" {
  description = "Regras que este Terraform está impondo."
  value       = sort([for id, sim in local.impor : id if sim])
}

output "regras_impostas_sem_terraform" {
  description = "Regras em modo impor que o Terraform não cobre (seguem só na auditoria ou com outro dono)."
  value       = var.regras_impostas_sem_terraform
}

output "campos_da_org_impostos" {
  description = "Campos do github_organization_settings definidos pelas regras impostas."
  value       = local.configuracoes_org
}

output "rulesets" {
  description = "IDs dos rulesets da org criados pelas regras de branch."
  value = merge(
    { for m in module.gov_br_001 : m.regra => m.ruleset_id },
    { for m in module.gov_br_002 : m.regra => m.ruleset_id },
    { for m in module.gov_br_003 : m.regra => m.ruleset_id },
  )
}

output "repos_por_regra" {
  description = "Repositórios alcançados por cada ruleset da org."
  value       = { for id, repos in local.repos_da_regra : id => repos if local.impor[id] }
}

output "plano_da_org" {
  description = "Plano do GitHub lido da org (só quando alguma regra cria ruleset)."
  value       = one([for d in data.github_rest_api.plano : try(jsondecode(d.body).plan.name, null)])
}
