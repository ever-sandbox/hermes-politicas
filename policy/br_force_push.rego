# GOV-BR-002: ninguém reescreve nem apaga a branch padrão.
package hermes.checagens.br_force_push

import data.hermes.lib.comum

campos := {
	"bloqueia_force_push": "a branch padrão aceita force push",
	"bloqueia_exclusao": "a branch padrão pode ser apagada",
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("as regras da branch padrão")} if {
	some repo in comum.repos_auditados
	object.get(repo, "regras_branch_padrao", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel(sprintf("a regra %s da branch padrão", [campo]))} if {
	some repo in comum.repos_auditados
	is_object(repo.regras_branch_padrao)
	some campo, _ in campos
	object.get(repo.regras_branch_padrao, campo, null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	some repo in comum.repos_auditados
	some campo, msg in campos
	repo.regras_branch_padrao[campo] == false
}
