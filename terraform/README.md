# terraform — impor as regras (etapa 2)

A etapa 1 **audita**: o OPA lê o estado da org e diz o que está fora da política.
Esta pasta **impõe**: para cada regra com `modo.atual: impor` no catálogo, o Terraform
(provider [`integrations/github`](https://registry.terraform.io/providers/integrations/github/latest))
configura a org para que ela fique conforme.

A auditoria continua rodando depois: é ela que confirma que a regra imposta está valendo.

## Estrutura

```
terraform/
├── .tflint.hcl
├── compartilhados/
│   └── org-configuracoes/            dono único do github_organization_settings
├── modulos/                          um módulo por regra
│   ├── gov-org-002-permissao-base/
│   ├── gov-org-003-criacao-repos/
│   ├── gov-org-004-fork-privados/
│   ├── gov-sec-001-secret-scanning/
│   ├── gov-sec-002-dependabot/
│   ├── gov-act-002-sha-pinning/
│   ├── gov-act-003-token-leitura/
│   ├── gov-br-001-pull-request/
│   ├── gov-br-002-historico-protegido/
│   └── gov-br-003-ci-obrigatorio/
└── raiz/                             composição: provider, variáveis e uma chamada por regra
    ├── .terraform.lock.hcl           hashes do provider (versionado)
    ├── backend.tf                    local por padrão; exemplo de remoto com trava
    ├── main.tf
    ├── tests/raiz.tftest.hcl         testes com provider simulado (sem token)
    ├── tests-recusa/                 prova que o apply de uma simulação é recusado
    └── ...
```

Cada módulo tem `main.tf`, `variables.tf` (com `validation`), `outputs.tf`, `versions.tf` e um
`README.md` curto: a regra, o que impõe, os recursos e o que **não** cobre.

Versões: Terraform `~> 1.17.2` (o CI usa exatamente 1.17.2) e provider `integrations/github`
**6.13.0** fixo na raiz, com o `.terraform.lock.hcl` versionado.

## Regras cobertas

| regra | módulo | o que o Terraform faz |
|---|---|---|
| GOV-ORG-002 | `gov-org-002-permissao-base` | permissão base da org = a da camada |
| GOV-ORG-003 | `gov-org-003-criacao-repos` | criação de repositórios por membros conforme a camada; público nunca |
| GOV-ORG-004 | `gov-org-004-fork-privados` | desliga fork de repositórios privados |
| GOV-SEC-001 | `gov-sec-001-secret-scanning` | secret scanning e push protection **em repositórios novos** |
| GOV-SEC-002 | `gov-sec-002-dependabot` | grafo de dependências e alertas do Dependabot **em repositórios novos** |
| GOV-ACT-002 | `gov-act-002-sha-pinning` | liga "exigir SHA completo" nas Actions da org |
| GOV-ACT-003 | `gov-act-003-token-leitura` | token padrão dos workflows só leitura |
| GOV-BR-001 | `gov-br-001-pull-request` | ruleset da org: PR obrigatório, aprovações mínimas, descarta aprovações |
| GOV-BR-002 | `gov-br-002-historico-protegido` | ruleset da org: bloqueia force push e exclusão |
| GOV-BR-003 | `gov-br-003-ci-obrigatorio` | ruleset da org: checks obrigatórios |

As três regras de branch viram **três rulesets separados** (`politica-gov-br-001`, `-002`, `-003`):
o GitHub soma as regras de todos os rulesets que valem para a branch, e cada regra pode entrar
em `impor` na sua hora.

## Regras fora do Terraform (e por quê)

| regra | motivo |
|---|---|
| regras de `escopo: enterprise` (ex.: GOV-IAM-001, GOV-ORG-001, GOV-AUD-001) | configuração da **enterprise**, não da org; exige token de enterprise owner e fica com o time da enterprise |
| GOV-ACT-001 (actions aprovadas) | pode ser imposta pelo mesmo recurso da GOV-ACT-002; ainda não há lista aprovada no catálogo. Quando houver, entra como variável no módulo `gov-act-002-sha-pinning` (um só dono do recurso) |
| GOV-IAM-002 (acesso por time) | é por repositório; o recurso do provider (`github_repository_collaborators`) passaria a ser dono de **todos** os acessos de cada repositório |
| GOV-IAM-003, GOV-IAM-005 | nome de time e número de owners: não há configuração da org que impeça; seguem na auditoria |
| GOV-REPO-001, GOV-REPO-003, GOV-REPO-004, GOV-REPO-005 | são por repositório e exigiriam o Terraform ser dono de cada `github_repository`. A GOV-ORG-003 já impede criar repositório público; a GOV-REPO-005 segue na auditoria para os existentes |
| GOV-BR-004 (nome das branches) | a regra `branch_name_pattern` de ruleset só existe em enterprise |
| GOV-TOK-003 (aprovação para produção) | os environments são de cada repositório. O `hermes setup org` só os cria, **sem revisor**; quem põe revisores é o administrador do repositório. Segue na auditoria |
| GOV-LCY-*, GOV-PKG-001 | arquivar repositório e vincular pacote são ações, não configurações; seguem na auditoria |
| regras com `escopo: processo` | processo manual; não há o que configurar |

O gerador lista, no próprio `terraform.tfvars.json`, as regras em `impor` que o Terraform não
cobre (`regras_impostas_sem_terraform`), e o `plan` mostra essa lista na saída.

## Quem é dono do quê

| o quê | dono |
|---|---|
| configurações da org (permissão base, criação de repositórios, fork, segurança para novos repositórios) | **Terraform** (`org-configuracoes`) |
| permissões de Actions da org (SHA obrigatório, token padrão) | **Terraform** |
| rulesets **da org** `politica-gov-br-00x` | **Terraform** |
| rulesets `hermes-main` e `hermes-linhas` de cada repositório governado | **`hermes setup org`** |
| ruleset `hermes-org` do repositório `.github` | **`hermes setup org`** (por isso o `.github` é recusado em `repos_governados`) |
| ruleset `hermes-tags` do engine (tags `hermes/v*`) | **`hermes setup org`**, quando o engine é da mesma org |
| environments das etapas (dev, homolog, prod): criação | **`hermes setup org`** (cria vazio e não mexe nos existentes) |
| environments das Apps do Hermes (chave de entrega e de governança), com as branches que os alcançam | **`hermes setup org`** |
| **revisores** dos environments de produção | administrador de cada repositório (ninguém automatiza; a GOV-TOK-003 audita) |
| variables da org que o Hermes lê, squash/auto-merge e secret scanning dos repositórios governados | **`hermes setup org`** |
| alertas do Dependabot em repositórios que já existem | administrador de cada repositório (a GOV-SEC-002 audita) |
| valores dos secrets | quem administra a org; nem o Terraform nem o `setup org` gravam secret |
| configuração da enterprise | time da enterprise (fora daqui) |

O repositório de um não é tocado pelo outro: o Terraform não cria ruleset de tag nem de
repositório, e o `setup org` não cria ruleset de org.

### Quais repositórios os rulesets da org alcançam

Só os de `parametros.repos_governados`, pelo nome. `~ALL` e curingas são recusados: um repositório
que não publica o `Hermes CI` nunca mais conseguiria fazer merge. Saem da lista:

- `excecoes_repos`: fora de todas as regras (e também da auditoria);
- `excecoes_por_regra`: fora de uma regra só. Exemplo: um repositório em **modo desenvolvimento**
  tem 0 aprovações no `hermes-main`; sem exceção em `GOV-BR-001`, o ruleset da org exigiria a
  aprovação do mesmo jeito. Ponha-o em `excecoes_por_regra: {GOV-BR-001: [...]}` enquanto durar.

A lista deve acompanhar `governanca.repositorios` do `hermes-org.yml`. Nada os compara sozinho.

### O plano do GitHub

Ruleset de org existe a partir do plano **Team**. Com GOV-BR-001, 002 ou 003 imposta, o `plan` lê
o plano da org e falha antes de qualquer mudança se ele não servir (ou se o token não o vê).
`aplicacao_rulesets = "evaluate"` exige **Enterprise**.

Os rulesets da org e o `hermes-main` valem juntos; na prática vale o mais restrito. Se o
GitHub App da plataforma precisar passar por cima de um ruleset da org, informe-o em
`atores_bypass_rulesets` (num `.tfvars` local; o gerador não preenche isso).

### Um recurso, um dono

O `github_organization_settings` é um recurso **só por org**, e cinco regras mexem nele.
Para não ter três recursos brigando pela mesma org:

1. os módulos `gov-org-*` e `gov-sec-*` **não criam recurso**: só validam e calculam os campos
   da regra (saída `configuracoes`);
2. a raiz junta essas saídas e chama `compartilhados/org-configuracoes` **uma vez**;
3. lá, cada campo vem da regra imposta ou, se a regra não está imposta, do **valor atual da org**
   (lido pela API a cada `plan`). O Terraform não força nada que a política não pediu.

O mesmo vale para `github_actions_organization_permissions` (GOV-ACT-002) e
`github_actions_organization_workflow_permissions` (GOV-ACT-003): o que a regra não pede é lido
da API e mantido.

## Como gerar o tfvars a partir do catálogo

O gerador é Rego (`policy/tfvars.rego`), testado com `opa test`. Ele lê o catálogo e só coloca em
`regras_impostas` as regras com módulo e `modo.atual: impor`.

```sh
echo '{"organizacao": "acme"}' | opa eval --format raw --stdin-input \
  -d policy -d <pasta-privada>/catalogo.yml \
  'data.hermes.terraform.tfvars_json' > <pasta-privada>/terraform.tfvars.json
```

- O catálogo não guarda o login da org; ele vai no `input` (`organizacao`).
- `"simular_alvo": true` no `input` soma as regras com `modo.alvo: impor` às que já estão em
  `impor`: serve para ver, num `plan`, o que mudaria quando todas chegarem ao alvo. O `plan`
  funciona; o `apply` é recusado por cada recurso (`simulacao = true`). Limite: a recusa vale para
  criar e mudar; apagar não passa por ela, e por isso a simulação nunca tira uma regra já imposta.
  Não edite um tfvars de simulação à mão.
- O exemplo da org fictícia está em `exemplos/acme/terraform.tfvars.json` (`make tfvars-exemplo`).

> Catálogo, tfvars e state **reais** ficam numa pasta privada, fora deste repositório. O
> `.gitignore` ignora `*.tfvars`, `*.tfvars.json` e `*.tfstate*` (exceto o exemplo da acme).

## Como rodar o plan

Precisa de um token de **owner** da org (escopo `admin:org`; para os rulesets, também `repo`)
na variável `GITHUB_TOKEN`. Nada é gravado em arquivo do repositório.

```sh
export GITHUB_TOKEN=...                      # nunca em arquivo
PRIVADO=<pasta-privada>                      # ex.: um repositório privado de configuração

terraform -chdir=terraform/raiz init -backend-config="path=$PRIVADO/terraform.tfstate"
terraform -chdir=terraform/raiz plan -var-file="$PRIVADO/terraform.tfvars.json"
```

Na primeira vez, as configurações da org aparecem como "create": o recurso ainda não está no
state. Para ver só a diferença real, faça o primeiro plan com blocos `import` (num arquivo
local, não versionado), por exemplo:

```hcl
import {
  to = module.org_configuracoes[0].github_organization_settings.this
  id = "<id numérico da org>"                # gh api orgs/<org> --jq .id
}
import {
  to = module.gov_act_003[0].github_actions_organization_workflow_permissions.this
  id = "<org>"
}
```

Um `plan` com `import` não muda nada; só o `apply` grava.

## Como uma regra passa de auditar para impor

1. A regra fica em `modo.atual: auditar` e a auditoria roda. Corrija o que ela apontar.
2. Depois de **30 dias** em auditar sem surpresas, mude no catálogo privado para
   `modo.atual: impor`.
3. Gere o tfvars de novo e rode o `plan`. Confira que muda só o que a regra pede.
4. Peça revisão do `plan` (outra pessoa do time da plataforma) e só então rode o `apply`.
5. A próxima auditoria deve mostrar a regra como `conforme`.

Para voltar uma regra para `auditar`, mude o catálogo e gere o tfvars de novo:

- rulesets (GOV-BR-*) e o token (GOV-ACT-003): o `apply` remove o ruleset / volta ao padrão
  seguro;
- `org-configuracoes` e `gov-act-002` têm `prevent_destroy`, porque apagar esses recursos faz o
  provider gravar valores padrão na org. Se nenhuma regra usar mais o recurso, o `plan` falha de
  propósito; rode antes `terraform state rm '<endereço do recurso>'` para o Terraform só esquecer
  o recurso, sem mexer na org.

## Como rodar as verificações localmente

```sh
make terraform          # fmt, init -backend=false + validate em cada pasta, testes e tflint
```

Os testes (`terraform/raiz/tests`) usam `mock_provider`: não precisam de token nem de rede
além do download do provider.
