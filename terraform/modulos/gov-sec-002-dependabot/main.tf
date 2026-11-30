# GOV-SEC-002 — Alertas de dependências.
# Não cria recurso: entrega os campos "para novos repositórios" ao org-configuracoes.
locals {
  configuracoes = merge(
    {
      # Os alertas dependem do grafo de dependências.
      dependency_graph_enabled_for_new_repositories  = true
      dependabot_alerts_enabled_for_new_repositories = true
    },
    var.atualizacoes_de_seguranca ? { dependabot_security_updates_enabled_for_new_repositories = true } : {},
  )
}
