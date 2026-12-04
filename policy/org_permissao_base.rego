# GOV-ORG-002: permissão base dos membros conforme a camada da org.
package hermes.checagens.org_permissao_base

import data.hermes.lib.comum

# Só olha a org: não depende de a lista de repositórios estar completa.
usa_repos := false

esperada := object.get(comum.config_camada, "permissao_base", null)

achados contains comum.duvida(comum.alvo_org, "a permissão base da org") if {
	object.get(input.org, "default_repository_permission", null) == null
}

achados contains comum.duvida(comum.alvo_org, "a permissão base esperada (camada sem permissao_base nos parâmetros)") if {
	esperada == null
}

achados contains {"alvo": comum.alvo_org, "mensagem": msg} if {
	atual := input.org.default_repository_permission
	atual != null
	esperada != null
	atual != esperada
	msg := sprintf("permissão base é %s; para a camada %s deve ser %s", [atual, comum.camada, esperada])
}
