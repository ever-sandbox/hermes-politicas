# GOV-LCY-004: na org de arquivo, todo repositório fica arquivado e privado.
package hermes.checagens.lcy_archive

import data.hermes.lib.comum

achados contains comum.duvida(comum.alvo_repo(repo), "se o repositório está arquivado") if {
	comum.camada == "archive"
	some repo in comum.repos_nao_excecao
	object.get(repo, "arquivado", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": "repositório não está arquivado; na org de arquivo todos devem estar"} if {
	comum.camada == "archive"
	some repo in comum.repos_nao_excecao
	repo.arquivado == false
}

achados contains comum.duvida(comum.alvo_repo(repo), "a visibilidade") if {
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

nao_aplicavel := sprintf("só vale na camada archive (a da org é %v)", [comum.camada]) if {
	comum.camada != null
	comum.camada != "archive"
}

# Aqui os arquivados também contam.
repos_olhados := comum.repos_nao_excecao

achados contains comum.duvida(comum.alvo_org, "a camada da org (parametros.camada)") if comum.camada == null
