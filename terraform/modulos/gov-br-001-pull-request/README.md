# GOV-BR-001 — Pull request com aprovação

**Regra:** a branch padrão só recebe mudanças por pull request aprovado; commits novos
descartam aprovações antigas.

**O que impõe:** um ruleset **da org** (`github_organization_ruleset`) na branch padrão
(`~DEFAULT_BRANCH`) dos repositórios incluídos, com pull request obrigatório,
`aprovacoes_minimas` aprovações e descarte de aprovações a cada push.

**Recursos:** `github_organization_ruleset.this`.

| variável | tipo | descrição |
|---|---|---|
| `aprovacoes_minimas` | number | de 1 a 10 |
| `metodos_merge` | list(string) | padrão: os três |
| `nome` | string | nome do ruleset (padrão `politica-<id>`) |
| `aplicacao` | string | `active`, `evaluate` (exige enterprise) ou `disabled` |
| `repos_incluidos` | list(string) | padrão `["~ALL"]` |
| `repos_excluidos` | list(string) | normalmente `excecoes_repos` do catálogo |
| `atores_bypass` | list(object) | quem pode passar por cima (ex.: o GitHub App da plataforma) |

**Não cobre:** o ruleset `hermes-main` de cada repositório, que continua do `hermes setup org`.
Os dois valem juntos (o GitHub aplica a soma das regras; vale a mais restrita). Rulesets de org
em repositórios privados exigem plano pago (Team ou Enterprise).
