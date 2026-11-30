# GOV-ACT-003 — Token só leitura

**Regra:** o token padrão dos workflows começa com permissão só de leitura.

**O que impõe:** `default_workflow_permissions = read` na org. Workflows que precisam de mais
pedem no próprio arquivo (`permissions:`).

**Recursos:**

- `data.github_rest_api.workflow` — lê o valor atual de "Actions pode aprovar pull requests",
  que fica no mesmo recurso e é mantido como está;
- `github_actions_organization_workflow_permissions.this`.

| variável | tipo | descrição |
|---|---|---|
| `organizacao` | string | login da org |

**Não cobre:** o `permissions:` de cada workflow e a configuração por repositório (um repositório
pode ser mais restrito, nunca mais aberto que a org).

Apagar o recurso (regra volta para `auditar`) faz o provider gravar `read` e "não aprova PR",
que são os valores seguros; por isso não há `prevent_destroy` aqui.
