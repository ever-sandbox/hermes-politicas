output "regra" {
  description = "ID da regra que este módulo impõe."
  value       = "GOV-SEC-002"
}

output "configuracoes" {
  description = "Campos do github_organization_settings que esta regra define."
  value       = local.configuracoes
}
