# GOV-BR-002: ninguém reescreve nem apaga a branch padrão.
package hermes.checagens.br_force_push

import data.hermes.lib.branch
import data.hermes.lib.comum

campos := {
	"bloqueia_force_push": "a branch padrão aceita force push",
	"bloqueia_exclusao": "a branch padrão pode ser apagada",
}

achados contains comum.duvida(comum.alvo_repo(repo), "as regras da branch padrão") if {
	some repo in comum.repos_auditados
	object.get(repo, "regras_branch_padrao", null) == null
}

achados contains comum.duvida(comum.alvo_repo(repo), sprintf("a regra %s da branch padrão", [campo])) if {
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

# --- A proteção que vale mesmo para quem tem bypass ---

achados contains comum.duvida(comum.alvo_repo(repo), sprintf("quem pode passar por cima da regra %s (bypass)", [campo])) if {
	some repo in comum.repos_auditados
	some campo, _ in campos
	repo.regras_branch_padrao[campo] == true
	branch.fontes(repo) == null
}

achados contains comum.duvida(comum.alvo_repo(repo), sprintf("quem pode passar por cima da regra %s (bypass)", [campo])) if {
	some repo in comum.repos_auditados
	some campo, _ in campos
	repo.regras_branch_padrao[campo] == true
	not branch.algum(branch.firmes(repo, "historico"), campo)
	branch.algum(branch.possiveis(repo, "historico"), campo)
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf("%s por quem tem bypass (%s); tire o bypass ou liste-o em bypass_permitidos", [msg, branch.quem_contorna(repo, "historico")])} if {
	some repo in comum.repos_auditados
	some campo, msg in campos
	repo.regras_branch_padrao[campo] == true
	is_array(branch.fontes(repo))
	not branch.algum(branch.possiveis(repo, "historico"), campo)
}
