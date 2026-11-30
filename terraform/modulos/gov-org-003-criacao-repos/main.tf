# GOV-ORG-003 — Criação de repositórios.
# Não cria recurso: calcula os campos e entrega ao módulo compartilhado org-configuracoes.
locals {
  configuracoes = {
    members_can_create_repositories = var.criacao_por_membros
    # Nunca público, em nenhuma camada (GOV-REPO-005).
    members_can_create_public_repositories   = false
    members_can_create_private_repositories  = var.criacao_por_membros && contains(var.visibilidades_permitidas, "private")
    members_can_create_internal_repositories = var.criacao_por_membros && contains(var.visibilidades_permitidas, "internal")
  }
}
