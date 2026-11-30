# GOV-PKG-001: todo pacote publicado está ligado a um repositório.
package hermes.checagens.pkg_repositorio

import data.hermes.lib.comum

achados contains {"alvo": comum.alvo_org, "mensagem": comum.nao_verificavel("os pacotes")} if {
	object.get(input, "pacotes", null) == null
}

achados contains {"alvo": sprintf("pacote %s", [pacote.nome]), "mensagem": sprintf("pacote (%s) sem repositório vinculado; ligue-o ao repositório que o publica", [pacote.tipo])} if {
	some pacote in object.get(input, "pacotes", [])
	object.get(pacote, "repositorio", null) == null
}
