# hermes-politicas

Regras de governança do GitHub escritas como código.

Aqui ficam:

- o **formato** do catálogo de políticas e dos arquivos que circulam (`schemas/`);
- as **checagens**, escritas em [Rego](https://www.openpolicyagent.org/docs/latest/policy-language/) para o OPA (`policy/`);
- a **imposição** das regras com Terraform, um módulo por regra (`terraform/`);
- um **exemplo completo** com uma org fictícia, a `acme` (`exemplos/acme/`).

Cada regra tem dois modos: **auditar** (só lê e aponta o que está fora) e **impor** (o
Terraform configura a org para ficar conforme). O catálogo diz o modo de hoje (`modo.atual`)
e aonde se quer chegar (`modo.alvo`).

As regras não dependem do Hermes. O Hermes só coleta o estado da org e chama o OPA;
qualquer ferramenta (ou você, no terminal) pode avaliar as mesmas regras com `opa eval`.

> **Importante:** este repositório é público. Catálogos reais, com nomes de orgs,
> times, pessoas ou qualquer dado interno, **não entram aqui**. Guarde-os em um local
> privado. O `.gitignore` já ignora `*.local.yml` e a pasta `local/` para evitar acidentes.

## Os três arquivos

| Arquivo | Quem escreve | O que é | Esquema |
|---|---|---|---|
| `catalogo.yml` | pessoas | a política: código, versão, parâmetros e a lista de regras | `schemas/catalogo.schema.json` |
| `estado.json` | o coletor (`hermes politicas auditar`), só leitura | retrato da org: configurações, times, pacotes e repositórios | `schemas/estado.schema.json` |
| `conformidade.json` | o OPA | resultado: cada regra com `status`, `motivo` e `achados` | `schemas/conformidade.schema.json` |

Status possíveis de uma regra: `conforme`, `parcial`, `nao_conforme`, `a_verificar` e `nao_aplicavel`.

- Regra com `checagem: null` fica `a_verificar` (motivo: "exige enterprise", "processo manual" ou "sem checagem automática", conforme o `escopo`).
- Regra que cita uma checagem que ainda não existe fica `a_verificar`.
- Checagem sem achados: `conforme`. Com algum achado certo: `nao_conforme`.
- Quando a coleta não traz um dado (vem `null`), a checagem gera um achado "não foi possível verificar …", com
  `status: a_verificar`. Se só houver achados assim, a regra fica `a_verificar`: nem conforme, nem não conforme.
- **Coleta parcial nunca vira conforme.** Se o total de repositórios da org é diferente do coletado (ou não é
  conhecido), as regras que olham repositórios ficam, no máximo, `a_verificar`. O que está errado continua
  aparecendo como `nao_conforme`.
- Regra que não vale para a org (camada sem `dias_sem_push`, camada que não é `archive`, nenhum repositório para
  olhar): `nao_aplicavel`.

### Versões e validade

- `estado.json` está na `version: 2`. A `version: 1` (hermes antigo) continua sendo lida, mas não diz se a coleta
  está completa: as regras de repositório ficam `a_verificar`.
- `conformidade.json` segue na `version: 1`, com campos novos opcionais: `valido_ate` (depois disso o relatório está
  velho), `coleta` (completa ou não, e por quê), `status` em cada achado e `proveniencia` (versão do engine, commit
  e hash das regras, hash do catálogo e do estado; quem grava é o `hermes politicas auditar`).

### Parâmetros do catálogo que mudam o resultado

| parâmetro | padrão | para quê |
|---|---|---|
| `excecoes_repos` | `[]` | repositórios fora de todas as regras |
| `excecoes_por_regra` | `{}` | repositórios fora de uma regra só, ex.: `{GOV-TOK-003: [vendas-loja-lib]}` |
| `bypass_permitidos` | `[]` | quem pode ter bypass nas proteções: `Tipo` ou `Tipo:id` (ex.: `Integration:123`) |
| `checks_app` | `{}` | id do App que publica cada check, ex.: `{"Hermes CI": 15368}` (15368 = GitHub Actions) |
| `producao_permite_autoaprovacao` | `false` | aceita environment de produção em que a pessoa aprova o próprio deploy |
| `producao_permite_bypass_admin` | `false` | aceita administrador pulando a aprovação de produção |
| `validade_relatorio_dias` | `7` | prazo do `valido_ate` |
| `repos_governados` | `[]` | os únicos repositórios que os rulesets da org (Terraform) alcançam |

## Como avaliar

```sh
opa eval --format json \
  -d policy \
  -d catalogo.yml \
  -i estado.json \
  'data.hermes.politicas.relatorio'
```

Com o exemplo deste repositório:

```sh
opa eval --format raw -d policy -d exemplos/acme/catalogo.yml -i exemplos/acme/estado.json 'data.hermes.politicas.relatorio'
```

## Como rodar localmente

Precisa do [OPA 1.x](https://github.com/open-policy-agent/opa/releases), do [uv](https://docs.astral.sh/uv/)
(para validar os esquemas) e, para a pasta `terraform/`, do Terraform 1.17.x e do [tflint](https://github.com/terraform-linters/tflint).

```sh
opa fmt --fail --diff policy   # formatação
opa check --strict policy      # compila tudo (Rego v1)
opa test policy -v             # testes
make exemplo                   # regera exemplos/acme/conformidade.json
make tfvars-exemplo            # regera exemplos/acme/terraform.tfvars.json
make esquemas                  # valida os exemplos contra os esquemas
make terraform                 # terraform fmt, validate, testes e tflint
make tudo                      # tudo acima, na ordem do CI
```

Se algum binário não estiver no PATH: `make tudo OPA=/caminho/opa TERRAFORM=/caminho/terraform TFLINT=/caminho/tflint`.

O CI (`.github/workflows/ci.yml`, check **politicas**) roda os mesmos passos e falha se o
`exemplos/acme/conformidade.json` ou o `exemplos/acme/terraform.tfvars.json` commitados
estiverem diferentes dos gerados.

## Checagens disponíveis

| checagem | regra | o que verifica |
|---|---|---|
| `iam_colaboradores_diretos` | GOV-IAM-002 | repositórios com acesso dado direto a pessoas |
| `iam_nome_times` | GOV-IAM-003 | times no padrão `<vertical>-<produto>-<papel>` |
| `iam_owners` | GOV-IAM-005 | número de owners acima de `max_owners` |
| `org_permissao_base` | GOV-ORG-002 | permissão base igual à da camada |
| `org_criacao_repos` | GOV-ORG-003 | membros criando repositórios quando a camada não libera |
| `org_fork_privados` | GOV-ORG-004 | fork de repositórios privados liberado |
| `repo_nome` | GOV-REPO-001 | nome em minúsculas com hífens, tamanho máximo e vertical no início |
| `repo_arquivos` | GOV-REPO-003 | README, CODEOWNERS, .gitignore e descrição |
| `repo_branch_padrao` | GOV-REPO-004 | nome da branch padrão |
| `repo_visibilidade` | GOV-REPO-005 | visibilidade permitida pela camada; nunca público |
| `br_protecao` | GOV-BR-001 | pull request obrigatório, aprovações mínimas, descarte de aprovações, sem bypass (rulesets e proteção clássica) |
| `br_force_push` | GOV-BR-002 | force push e exclusão bloqueados, sem bypass |
| `br_checks` | GOV-BR-003 | checks obrigatórios exigidos (ou ao menos um), sem bypass e, se pedido, presos ao App |
| `br_nomes_branch` | GOV-BR-004 | branches fora dos prefixos combinados |
| `act_sha` | GOV-ACT-002 | actions sem SHA completo (inclusive dentro de `action.yml` do repositório), `docker://` sem digest e workflow reutilizável da própria org por branch ou tag não protegida |
| `act_token` | GOV-ACT-003 | token padrão dos workflows diferente de só leitura |
| `sec_secret_scanning` | GOV-SEC-001 | secret scanning e push protection ligados |
| `sec_dependabot` | GOV-SEC-002 | alertas do Dependabot ligados |
| `tok_ambiente_producao` | GOV-TOK-003 | environment de produção ausente (`a_verificar`), sem revisor, com autoaprovação ou pulável por administrador |
| `lcy_inatividade` | GOV-LCY-001 / GOV-LCY-003 | repositório sem push além do limite da camada (referência: `coletado_em`) |
| `lcy_archive` | GOV-LCY-004 | na camada `archive`, repositório não arquivado ou não privado |
| `pkg_repositorio` | GOV-PKG-001 | pacote sem repositório vinculado; tipo de pacote não lido fica `a_verificar` |

Repositórios arquivados só entram em `lcy_archive`. Repositórios listados em
`parametros.excecoes_repos` não entram em nenhuma checagem.

## Como adicionar uma checagem

1. Crie `policy/<nome>.rego` com `package hermes.checagens.<nome>`.
2. Exponha `achados`, um conjunto de objetos `{"alvo": "...", "mensagem": "..."}`.
   Leia o estado em `input` e os parâmetros em `data.parametros` (os auxiliares de
   `policy/lib/comum.rego` ajudam: repositórios auditados, camada, mensagem de "não foi possível verificar").
   Escreva a mensagem em português simples, dizendo o que está errado e o que fazer.
   Datas sempre comparadas com `input.coletado_em`, nunca com a hora atual.
   Dado que faltou: use `comum.duvida(alvo, "o quê")`, que marca o achado como `a_verificar`.
   Se a checagem só olha a org, declare `usa_repos := false`; sem isso, coleta parcial de
   repositórios a deixa `a_verificar`. Se a regra não vale para a org, defina `nao_aplicavel`
   com o motivo.
3. Crie `policy/<nome>_test.rego` (`package hermes.testes.<nome>`) com pelo menos um caso
   conforme, um não conforme e um com dado `null`.
4. No catálogo, aponte a regra para a checagem: `checagem: <nome>`.
5. Rode `make tudo` e faça commit do `exemplos/acme/conformidade.json` regerado.

O `policy/relatorio.rego` não muda: ele encontra a checagem pelo nome.

## Impor as regras (Terraform)

As regras em `modo.atual: impor` são aplicadas com Terraform, na pasta [`terraform/`](terraform/README.md):
um módulo por regra, uma composição em `terraform/raiz` e um gerador de `terraform.tfvars.json`
a partir do catálogo (`policy/tfvars.rego`, `package hermes.terraform`).

```sh
echo '{"organizacao": "acme"}' | opa eval --format raw --stdin-input \
  -d policy -d exemplos/acme/catalogo.yml 'data.hermes.terraform.tfvars_json'
```

O [README do Terraform](terraform/README.md) explica quais regras são cobertas e quais ficam
fora (com o motivo), quem é dono do quê (Terraform x `hermes setup org`), como rodar o `plan`
e como uma regra passa de `auditar` para `impor` (30 dias em auditar antes).
