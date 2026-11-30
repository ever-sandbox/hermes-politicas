# GOV-ORG-003 — Criação de repositórios

**Regra:** só administradores criam repositórios, salvo nas camadas que liberam.

**O que impõe** (via [`org-configuracoes`](../../compartilhados/org-configuracoes)):

| campo da org | valor |
|---|---|
| `members_can_create_repositories` | `criacao_por_membros` da camada |
| `members_can_create_public_repositories` | sempre `false` |
| `members_can_create_private_repositories` | `true` só se a camada libera e permite `private` |
| `members_can_create_internal_repositories` | `true` só se a camada libera e permite `internal` (só enterprise) |

**Recursos:** nenhum (só calcula `configuracoes`).

| variável | tipo | descrição |
|---|---|---|
| `criacao_por_membros` | bool | a camada libera criação por membros? |
| `visibilidades_permitidas` | list(string) | `internal` e/ou `private` |

**Não cobre:** repositórios que já existem (a visibilidade deles é auditada pela GOV-REPO-005)
nem a criação feita por owners.
