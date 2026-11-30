# GOV-ORG-002 — Permissão base.
# Não cria recurso: calcula o valor e entrega ao módulo compartilhado org-configuracoes,
# o único dono do github_organization_settings da org.
locals {
  configuracoes = {
    default_repository_permission = var.permissao_base
  }
}
