# GOV-ORG-004 — Sem fork de privados

**Regra:** membros não podem fazer fork de repositórios privados.

**O que impõe:** `members_can_fork_private_repositories = false` na org, via
[`org-configuracoes`](../../compartilhados/org-configuracoes).

**Recursos:** nenhum (só calcula `configuracoes`).

| variável | tipo | descrição |
|---|---|---|
| `permitir_fork_privados` | bool | padrão `false`; qualquer outro valor é recusado |

**Não cobre:** forks que já existem (precisam ser apagados à mão) e a política de fork da
enterprise, que, quando definida, vale por cima da org.
