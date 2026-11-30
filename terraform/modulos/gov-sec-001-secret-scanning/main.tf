# GOV-SEC-001 — Varredura de segredos.
# Não cria recurso: entrega os campos "para novos repositórios" ao org-configuracoes.
locals {
  configuracoes = {
    secret_scanning_enabled_for_new_repositories                 = true
    secret_scanning_push_protection_enabled_for_new_repositories = var.push_protection
  }
}
