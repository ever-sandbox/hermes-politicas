# GOV-BR-004: branches seguem os prefixos combinados (feature/, fix/, ...).
package hermes.checagens.br_nomes_branch

import data.hermes.lib.comum

prefixos := object.get(comum.parametros, "prefixos_branch", [])

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("os nomes das branches")} if {
	some repo in comum.repos_auditados
	object.get(repo, "branches", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	some repo in comum.repos_auditados
	some branch in object.get(repo, "branches", [])
	not nome_permitido(branch)
	msg := sprintf("branch %s fora do padrão (permitidos: %s)", [branch, concat(", ", prefixos)])
}

# Prefixo terminado em "/" vale para qualquer nome que comece com ele; os demais exigem nome igual.
nome_permitido(branch) if {
	some prefixo in prefixos
	endswith(prefixo, "/")
	startswith(branch, prefixo)
	count(branch) > count(prefixo)
}

nome_permitido(branch) if {
	some prefixo in prefixos
	not endswith(prefixo, "/")
	branch == prefixo
}
