# GOV-BR-002 — Histórico protegido

**Regra:** a branch padrão bloqueia force push e exclusão.

**O que impõe:** um ruleset da org na branch padrão (`~DEFAULT_BRANCH`) com `deletion` e
`non_fast_forward` ligados.

**Recursos:** `github_organization_ruleset.this`.

| variável | tipo | descrição |
|---|---|---|
| `nome` | string | nome do ruleset (padrão `politica-<id>`) |
| `aplicacao` | string | `active`, `evaluate` (exige enterprise) ou `disabled` |
| `repos_incluidos` | list(string) | **obrigatório**: nomes dos repositórios governados; curinga e `~ALL` são recusados |
| `trava` | string | preenchida pela raiz na simulação: o recurso se recusa a ser gravado |
| `atores_bypass` | list(object) | quem pode passar por cima (ex.: o GitHub App da plataforma) |

**Não cobre:** outras branches (ex.: `release/*`), que seguem as regras de cada repositório, e o
ruleset `hermes-main` do `hermes setup org`.
