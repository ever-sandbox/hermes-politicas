# GOV-BR-001: a branch padrão só muda por pull request aprovado.
package hermes.checagens.br_protecao

import data.hermes.lib.comum

minimo := object.get(comum.parametros, "aprovacoes_minimas", 1)

booleanos := {
	"pr_obrigatorio": "a branch padrão não exige pull request",
	"descarta_aprovacoes": "aprovações não são descartadas quando chegam commits novos",
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("as regras da branch padrão")} if {
	some repo in comum.repos_auditados
	object.get(repo, "regras_branch_padrao", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel(sprintf("a regra %s da branch padrão", [campo]))} if {
	some repo in comum.repos_auditados
	is_object(repo.regras_branch_padrao)
	some campo in (object.keys(booleanos) | {"aprovacoes"})
	object.get(repo.regras_branch_padrao, campo, null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	some repo in comum.repos_auditados
	some campo, msg in booleanos
	repo.regras_branch_padrao[campo] == false
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	some repo in comum.repos_auditados
	n := repo.regras_branch_padrao.aprovacoes
	is_number(n)
	n < minimo
	msg := sprintf("pull request exige %d aprovação(ões); o mínimo é %d", [n, minimo])
}
