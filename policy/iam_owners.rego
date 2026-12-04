# GOV-IAM-005: poucas pessoas com papel de owner na org.
package hermes.checagens.iam_owners

import data.hermes.lib.comum

# Só olha a org: não depende de a lista de repositórios estar completa.
usa_repos := false

maximo := object.get(comum.parametros, "max_owners", 5)

achados contains comum.duvida(comum.alvo_org, "os owners da org") if {
	object.get(input.org, "owners", null) == null
}

achados contains {"alvo": comum.alvo_org, "mensagem": msg} if {
	is_array(input.org.owners)
	count(input.org.owners) > maximo
	msg := sprintf("a org tem %d owners; o máximo permitido é %d", [count(input.org.owners), maximo])
}
