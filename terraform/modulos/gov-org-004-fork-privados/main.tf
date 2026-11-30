# GOV-ORG-004 — Sem fork de privados.
# Não cria recurso: entrega o campo ao módulo compartilhado org-configuracoes.
locals {
  configuracoes = {
    members_can_fork_private_repositories = var.permitir_fork_privados
  }
}
