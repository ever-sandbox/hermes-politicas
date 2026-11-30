# GOV-ORG-004: proibido fazer fork de repositórios privados.
package hermes.checagens.org_fork_privados

import data.hermes.lib.comum

achados contains {"alvo": comum.alvo_org, "mensagem": comum.nao_verificavel("se membros podem fazer fork de repositórios privados")} if {
	object.get(input.org, "members_can_fork_private_repositories", null) == null
}

achados contains {"alvo": comum.alvo_org, "mensagem": "membros podem fazer fork de repositórios privados; desligue essa opção"} if {
	input.org.members_can_fork_private_repositories == true
}
