# GOV-REPO-004: branch padrão com o nome definido na política.
package hermes.checagens.repo_branch_padrao

import data.hermes.lib.comum

esperada := object.get(comum.parametros, "branch_padrao", "main")

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("a branch padrão")} if {
	some repo in comum.repos_auditados
	object.get(repo, "branch_padrao", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf("branch padrão é %s; deve ser %s", [repo.branch_padrao, esperada])} if {
	some repo in comum.repos_auditados
	repo.branch_padrao != null
	repo.branch_padrao != esperada
}
