# GOV-SEC-001 — Varredura de segredos

**Regra:** secret scanning e push protection ficam ligados em todo repositório.

**O que impõe:** liga secret scanning e push protection **para repositórios novos** da org
(`secret_scanning_enabled_for_new_repositories` e
`secret_scanning_push_protection_enabled_for_new_repositories`), via
[`org-configuracoes`](../../compartilhados/org-configuracoes).

**Recursos:** nenhum (só calcula `configuracoes`).

| variável | tipo | descrição |
|---|---|---|
| `push_protection` | bool | padrão `true`; `false` é recusado |

**Não cobre:**

- **Repositórios que já existem.** O provider só liga isso por repositório através do
  `github_repository`, o que faria o Terraform ser dono de cada repositório (conflito com o
  `hermes setup org` e com os times). Para os existentes, use uma *code security configuration*
  da org (tela de segurança da org ou API) — o provider `integrations/github` 6.13 ainda não tem
  recurso para ela. A auditoria (`sec_secret_scanning`) continua mostrando quem está desligado.
- Em repositórios privados ou internos, secret scanning exige a licença de Secret Protection
  (GitHub Advanced Security). Sem ela o GitHub ignora o pedido.
- O GitHub marcou esses campos "para novos repositórios" como legados em favor das code security
  configurations; confira no plan e na auditoria se o valor ficou gravado.
