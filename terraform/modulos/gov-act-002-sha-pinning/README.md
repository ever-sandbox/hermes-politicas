# GOV-ACT-002 — Actions fixadas por SHA

**Regra:** actions e workflows de terceiros são referenciados pelo SHA completo do commit.

**O que impõe:** liga `sha_pinning_required` nas permissões de Actions da org. Com isso o
GitHub recusa rodar um workflow que use uma action por tag ou branch.

**Recursos:**

- `data.github_rest_api` — lê `GET /orgs/<org>/actions/permissions` e, quando for o caso, a lista
  de actions permitidas e de repositórios habilitados;
- `github_actions_organization_permissions.this` — com `prevent_destroy`.

O recurso é um só por org e também guarda a lista de actions permitidas (GOV-ACT-001) e quais
repositórios rodam Actions. Este módulo **mantém esses valores como estão hoje** (lidos da API)
e só liga a exigência de SHA. Se um dia a GOV-ACT-001 for imposta, ela entra neste mesmo
módulo, como variável, para não haver dois donos do mesmo recurso.

| variável | tipo | descrição |
|---|---|---|
| `organizacao` | string | login da org |

**Antes de impor:** confira na sandbox se os workflows reutilizáveis da própria org chamados
por tag (ex.: `acme/eng/.github/workflows/ci.yml@v1`) continuam aceitos. Se não, eles também
precisam passar a usar SHA.

**Não cobre:** a lista de actions permitidas (GOV-ACT-001) e a leitura dos workflows de cada
repositório (a auditoria `act_sha` continua fazendo isso).

**Cuidado:** apagar o recurso volta a org para "todas as actions". Para parar de gerenciar:
`terraform state rm 'module.gov_act_002[0].github_actions_organization_permissions.this'`.
