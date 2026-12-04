# GOV-ACT-003: o token padrão dos workflows começa só com leitura.
package hermes.checagens.act_token

import data.hermes.lib.comum

# Só olha a org: não depende de a lista de repositórios estar completa.
usa_repos := false

default permissao := null

permissao := input.org.actions.default_workflow_permissions

achados contains comum.duvida(comum.alvo_org, "a permissão padrão do token dos workflows") if {
	permissao == null
}

achados contains {"alvo": comum.alvo_org, "mensagem": sprintf("o token padrão dos workflows tem permissão %s; deve ser read (só leitura)", [permissao])} if {
	permissao != null
	permissao != "read"
}
