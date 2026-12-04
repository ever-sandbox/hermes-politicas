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

**O que muda com a exigência ligada** (documentação do GitHub, "Disabling or limiting GitHub
Actions for your organization"):

- toda **action** precisa de SHA completo, inclusive as da própria org e as do GitHub
  (`actions/checkout@v4` para de rodar);
- **workflow reutilizável pode continuar por tag** ("Reusable workflows can still be referenced
  by tag"). Os callers do Hermes (`uses: <engine>/.github/workflows/ci.yml@hermes/vX.Y.Z`) não
  quebram.

**Antes de impor:**

1. Zere os achados da auditoria `act_sha`. Ela lê os workflows e os `action.yml` do repositório;
   o que uma action de **terceiro** usa por dentro ninguém vê: teste numa org de homologação.
2. Proteja a tag do engine. Tag pode ser movida, e é ela que todos executam: o `hermes setup org`
   cria o ruleset `hermes-tags` (`hermes/v*` não pode ser movida nem apagada, sem bypass) quando
   o engine é da mesma org. Engine de outra org: proteja lá ou chame pelo SHA. A auditoria só
   aceita a chamada por tag se a tag estiver protegida.

**Não cobre:** a lista de actions permitidas (GOV-ACT-001) e a leitura dos workflows de cada
repositório (a auditoria `act_sha` continua fazendo isso).

**Cuidado:** apagar o recurso volta a org para "todas as actions". Para parar de gerenciar:
`terraform state rm 'module.gov_act_002[0].github_actions_organization_permissions.this'`.
