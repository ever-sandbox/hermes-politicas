# GOV-LCY-004: na org de arquivo, todo repositório fica arquivado e privado.
package hermes.checagens.lcy_archive

import data.hermes.lib.comum

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("se o repositório está arquivado")} if {
	comum.camada == "archive"
	some repo in comum.repos_nao_excecao
	object.get(repo, "arquivado", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": "repositório não está arquivado; na org de arquivo todos devem estar"} if {
	comum.camada == "archive"
	some repo in comum.repos_nao_excecao
	repo.arquivado == false
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("a visibilidade")} if {
	comum.camada == "archive"
	some repo in comum.repos_nao_excecao
	object.get(repo, "visibilidade", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf("repositório está %s; na org de arquivo deve ser private", [repo.visibilidade])} if {
	comum.camada == "archive"
	some repo in comum.repos_nao_excecao
	repo.visibilidade != null
	repo.visibilidade != "private"
}
