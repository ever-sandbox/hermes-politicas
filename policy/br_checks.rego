# GOV-BR-003: merge na branch padrão só com os checks obrigatórios verdes.
package hermes.checagens.br_checks

import data.hermes.lib.comum

exigidos := {c | some c in object.get(comum.parametros, "checks_obrigatorios", [])}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("os checks obrigatórios da branch padrão")} if {
	some repo in comum.repos_auditados
	object.get(repo, "regras_branch_padrao", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("os checks obrigatórios da branch padrão")} if {
	some repo in comum.repos_auditados
	is_object(repo.regras_branch_padrao)
	object.get(repo.regras_branch_padrao, "checks_obrigatorios", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": "a branch padrão não exige nenhum check (CI) antes do merge"} if {
	count(exigidos) == 0
	some repo in comum.repos_auditados
	checks := repo.regras_branch_padrao.checks_obrigatorios
	is_array(checks)
	count(checks) == 0
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf("a branch padrão não exige o check %s", [faltando])} if {
	some repo in comum.repos_auditados
	checks := repo.regras_branch_padrao.checks_obrigatorios
	is_array(checks)
	some faltando in exigidos
	not faltando in checks
}
