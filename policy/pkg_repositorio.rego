# GOV-PKG-001: todo pacote publicado está ligado a um repositório.
package hermes.checagens.pkg_repositorio

import data.hermes.lib.comum

# Só olha a org: não depende de a lista de repositórios estar completa.
usa_repos := false

achados contains comum.duvida(comum.alvo_org, "os pacotes") if {
	object.get(input, "pacotes", null) == null
}

achados contains {"alvo": sprintf("pacote %s", [pacote.nome]), "mensagem": sprintf("pacote (%s) sem repositório vinculado; ligue-o ao repositório que o publica", [pacote.tipo])} if {
	some pacote in object.get(input, "pacotes", [])
	object.get(pacote, "repositorio", null) == null
}

achados contains comum.duvida(comum.alvo_org, "se todos os tipos de pacote foram lidos") if {
	object.get(input, "coleta", null) == null
}

achados contains comum.duvida(comum.alvo_org, sprintf("os pacotes do tipo %s", [tipo])) if {
	some tipo in object.get(input, ["coleta", "pacotes_nao_lidos"], [])
}
