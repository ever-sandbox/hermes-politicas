# org-configuracoes (compartilhado)

Não é uma regra: é o **dono único** do `github_organization_settings` da org.

## Por que existe

O `github_organization_settings` é um recurso só por org, e cinco regras mexem nele
(GOV-ORG-002, GOV-ORG-003, GOV-ORG-004, GOV-SEC-001 e GOV-SEC-002). Três recursos iguais
apontando para a mesma org brigariam entre si a cada `apply` (drift). Por isso:

1. cada módulo de regra só **calcula e valida** os campos dela e os expõe na saída `configuracoes`;
2. a raiz junta as saídas das regras impostas e chama este módulo **uma vez**;
3. aqui, cada campo vem da regra quando ela está imposta e, quando não está, do **valor atual da
   org**, lido pela API (`GET /orgs/<org>`) a cada `plan`.

Resultado: o Terraform só força o que a política pediu. Mudanças feitas pela tela em campos que
nenhuma regra impõe não viram diferença no `plan`.

## Recursos

- `data.github_rest_api.org` — leitura de `GET /orgs/<org>` (precisa de token de owner).
- `github_organization_settings.this` — com `prevent_destroy`.

| variável | tipo | descrição |
|---|---|---|
| `organizacao` | string | login da org |
| `configuracoes` | any (objeto) | campos impostos pelas regras; só campos conhecidos são aceitos |

## Cuidados

- O provider exige `billing_email`. Ele é lido da API e marcado como sensível; não vai para
  nenhum arquivo do repositório (mas fica no state — guarde o state em local privado).
- **Apagar** este recurso faz o provider gravar valores padrão na org (inclusive um e-mail de
  cobrança de exemplo). Por isso ele tem `prevent_destroy`. Se todas as regras de org voltarem
  para `auditar`, o `plan` vai falhar de propósito; rode antes
  `terraform state rm 'module.org_configuracoes[0].github_organization_settings.this'`
  para o Terraform só esquecer o recurso, sem mexer na org.
- `members_can_create_internal_repositories` só é imposto em org de enterprise (fora dela o
  provider nem envia o campo, e impor o valor só criaria uma diferença eterna no `plan`).
