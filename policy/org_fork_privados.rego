# GOV-ORG-004: proibido fazer fork de repositórios privados.
package hermes.checagens.org_fork_privados

import data.hermes.lib.comum

# Só olha a org: não depende de a lista de repositórios estar completa.
usa_repos := false

achados contains comum.duvida(comum.alvo_org, "se membros podem fazer fork de repositórios privados") if {
	object.get(input.org, "members_can_fork_private_repositories", null) == null
}

achados contains {"alvo": comum.alvo_org, "mensagem": "membros podem fazer fork de repositórios privados; desligue essa opção"} if {
	input.org.members_can_fork_private_repositories == true
}
