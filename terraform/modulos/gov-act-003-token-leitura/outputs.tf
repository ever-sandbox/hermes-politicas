output "regra" {
  description = "ID da regra que este módulo impõe."
  value       = "GOV-ACT-003"
}

output "default_workflow_permissions" {
  description = "Permissão padrão imposta ao GITHUB_TOKEN."
  value       = github_actions_organization_workflow_permissions.this.default_workflow_permissions
}
