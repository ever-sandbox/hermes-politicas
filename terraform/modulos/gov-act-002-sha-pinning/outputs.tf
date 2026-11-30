output "regra" {
  description = "ID da regra que este módulo impõe."
  value       = "GOV-ACT-002"
}

output "sha_pinning_required" {
  description = "Valor imposto para a exigência de SHA nas actions da org."
  value       = github_actions_organization_permissions.this.sha_pinning_required
}
