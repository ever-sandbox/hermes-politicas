# GOV-IAM-002: acesso a repositório é dado por time, não por pessoa.
package hermes.checagens.iam_colaboradores_diretos

import data.hermes.lib.comum

achados contains comum.duvida(comum.alvo_repo(repo), "os colaboradores diretos") if {
	some repo in comum.repos_auditados
	object.get(repo, "colaboradores_diretos", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	some repo in comum.repos_auditados
	is_array(repo.colaboradores_diretos)
	count(repo.colaboradores_diretos) > 0
	msg := sprintf("acesso dado direto a pessoas (%s); dê acesso por meio de um time", [concat(", ", sort(repo.colaboradores_diretos))])
}
