# GOV-BR-001: a branch padrão só muda por pull request aprovado.
package hermes.checagens.br_protecao

import data.hermes.lib.branch
import data.hermes.lib.comum

minimo := object.get(comum.parametros, "aprovacoes_minimas", 1)

booleanos := {
	"pr_obrigatorio": "a branch padrão não exige pull request",
	"descarta_aprovacoes": "aprovações não são descartadas quando chegam commits novos",
}

achados contains comum.duvida(comum.alvo_repo(repo), "as regras da branch padrão") if {
	some repo in comum.repos_auditados
	object.get(repo, "regras_branch_padrao", null) == null
}

achados contains comum.duvida(comum.alvo_repo(repo), sprintf("a regra %s da branch padrão", [campo])) if {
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

# --- A proteção que vale mesmo para quem tem bypass ---

cumpre(fontes) if {
	branch.algum(fontes, "pr_obrigatorio")
	branch.algum(fontes, "descarta_aprovacoes")
	some f in fontes
	f.aprovacoes >= minimo
}

# Só depois que a soma das regras atende: senão já há um achado mais direto.
soma_atende(regras) if {
	regras.pr_obrigatorio == true
	regras.descarta_aprovacoes == true
	regras.aprovacoes >= minimo
}

achados contains comum.duvida(comum.alvo_repo(repo), "quem pode passar por cima das regras da branch padrão (bypass)") if {
	some repo in comum.repos_auditados
	soma_atende(repo.regras_branch_padrao)
	branch.fontes(repo) == null
}

achados contains comum.duvida(comum.alvo_repo(repo), "quem pode passar por cima das regras da branch padrão (bypass)") if {
	some repo in comum.repos_auditados
	soma_atende(repo.regras_branch_padrao)
	not cumpre(branch.firmes(repo, "pr"))
	cumpre(branch.possiveis(repo, "pr"))
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	some repo in comum.repos_auditados
	soma_atende(repo.regras_branch_padrao)
	is_array(branch.fontes(repo))
	not cumpre(branch.possiveis(repo, "pr"))
	msg := sprintf("o pull request aprovado pode ser contornado (%s); tire o bypass ou liste-o em bypass_permitidos", [branch.quem_contorna(repo, "pr")])
}
