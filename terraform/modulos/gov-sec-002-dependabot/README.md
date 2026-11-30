# GOV-SEC-002 — Alertas de dependências

**Regra:** os alertas do Dependabot ficam ligados em todo repositório.

**O que impõe:** liga o grafo de dependências e os alertas do Dependabot **para repositórios
novos** (`dependency_graph_enabled_for_new_repositories` e
`dependabot_alerts_enabled_for_new_repositories`), via
[`org-configuracoes`](../../compartilhados/org-configuracoes).

**Recursos:** nenhum (só calcula `configuracoes`).

| variável | tipo | descrição |
|---|---|---|
| `atualizacoes_de_seguranca` | bool | padrão `false`; `true` liga também os PRs automáticos de correção |

**Não cobre:** repositórios que já existem (mesmo motivo da GOV-SEC-001: use uma code security
configuration da org; o `github_repository_dependabot_security_updates` do provider cuida só dos
PRs automáticos, não dos alertas). A auditoria (`sec_dependabot`) mostra quem está desligado.
