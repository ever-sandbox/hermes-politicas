output "campos_impostos" {
  description = "Campos da org que as regras impostas definem, com o valor imposto (members_can_create_internal_repositories só em org de enterprise)."
  value       = local.impostos
}

output "campos_finais" {
  description = "Valor final de cada campo de política da org: o da regra imposta ou, se não houver, o atual."
  value       = local.campo
}
