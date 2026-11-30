output "regra" {
  description = "ID da regra que este módulo impõe."
  value       = "GOV-BR-001"
}

output "ruleset_id" {
  description = "ID do ruleset criado na org."
  value       = github_organization_ruleset.this.ruleset_id
}
