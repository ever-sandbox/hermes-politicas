# GOV-ORG-002 — Permissão base

**Regra:** a permissão base da org é a definida para a sua camada.

**O que impõe:** `default_repository_permission` da org = `parametros.camadas.<camada>.permissao_base`.

**Recursos:** nenhum. O módulo só valida e calcula o valor (`configuracoes`); quem aplica é o
[`compartilhados/org-configuracoes`](../../compartilhados/org-configuracoes), dono único do
`github_organization_settings`.

| variável | tipo | descrição |
|---|---|---|
| `permissao_base` | string | `none`, `read` ou `write` (`admin` é recusado) |

**Não cobre:** permissões dadas a times ou pessoas em cada repositório (isso é GOV-IAM-002).
