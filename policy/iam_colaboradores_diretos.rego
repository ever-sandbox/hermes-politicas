# GOV-IAM-002: acesso a repositório é dado por time, não por pessoa.
package hermes.checagens.iam_colaboradores_diretos

import data.hermes.lib.comum

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("os colaboradores diretos")} if {
	some repo in comum.repos_auditados
	repo.colaboradores_diretos == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	some repo in comum.repos_auditados
	is_array(repo.colaboradores_diretos)
	count(repo.colaboradores_diretos) > 0
	msg := sprintf("acesso dado direto a pessoas (%s); dê acesso por meio de um time", [concat(", ", sort(repo.colaboradores_diretos))])
}
