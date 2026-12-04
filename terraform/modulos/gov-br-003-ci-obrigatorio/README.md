# GOV-BR-003 — CI obrigatório

**Regra:** o merge na branch padrão exige os checks obrigatórios verdes.

**O que impõe:** um ruleset da org na branch padrão (`~DEFAULT_BRANCH`) exigindo cada check de
`checks_obrigatorios`.

**Recursos:** `github_organization_ruleset.this`.

| variável | tipo | descrição |
|---|---|---|
| `checks_obrigatorios` | list(string) | **obrigatório e não vazio** |
| `checks_app` | map(number) | id do App que publica cada check; sem isso qualquer App com escrita em status publica |
| `branch_atualizada` | bool | padrão `false` |
| `nome` | string | nome do ruleset (padrão `politica-<id>`) |
| `aplicacao` | string | `active`, `evaluate` (exige enterprise) ou `disabled` |
| `repos_incluidos` | list(string) | **obrigatório**: nomes dos repositórios governados; curinga e `~ALL` são recusados |
| `trava` | string | preenchida pela raiz na simulação: o recurso se recusa a ser gravado |
| `atores_bypass` | list(object) | quem pode passar por cima (ex.: o GitHub App da plataforma) |

**Não cobre:** o caso "pelo menos um check, qualquer que seja", que a auditoria aceita quando
`checks_obrigatorios` está vazio; um ruleset precisa do nome exato do check. Só imponha quando
todos os repositórios incluídos publicam esses checks — senão nenhum PR consegue entrar. A raiz só
passa os repositórios de `repos_governados`, menos as exceções.
