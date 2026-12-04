# GOV-BR-003: merge na branch padrão só com os checks obrigatórios verdes.
package hermes.checagens.br_checks

import data.hermes.lib.branch
import data.hermes.lib.comum

exigidos := {c | some c in object.get(comum.parametros, "checks_obrigatorios", [])}

achados contains comum.duvida(comum.alvo_repo(repo), "os checks obrigatórios da branch padrão") if {
	some repo in comum.repos_auditados
	object.get(repo, "regras_branch_padrao", null) == null
}

achados contains comum.duvida(comum.alvo_repo(repo), "os checks obrigatórios da branch padrão") if {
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

# --- A proteção que vale mesmo para quem tem bypass, e o App que publica o check ---

# App exigido por check (parametros.checks_app: {"<check>": <id do App>}). Sem isso, qualquer
# App ou token com escrita em status publica o check.
app_do_check := object.get(comum.parametros, "checks_app", {})

# Os checks exigidos pelo catálogo ou, sem lista, qualquer um.
default olhados := {"(qualquer)"}

olhados := exigidos if count(exigidos) > 0

tem_check(fontes, "(qualquer)") if {
	count(exigidos) == 0
	some f in fontes
	count(f.checks) > 0
}

tem_check(fontes, contexto) if {
	some f in fontes
	some c in f.checks
	c.contexto == contexto
	app_certo(c)
}

app_certo(c) if not app_do_check[c.contexto]

app_certo(c) if object.get(c, "app_id", null) == app_do_check[c.contexto]

# Só depois que a soma das regras traz o check: senão já há um achado mais direto.
soma_traz(checks, "(qualquer)") if count(checks) > 0

soma_traz(checks, contexto) if contexto in checks

achados contains comum.duvida(comum.alvo_repo(repo), "quem pode passar por cima dos checks da branch padrão (bypass) e qual App os publica") if {
	some repo in comum.repos_auditados
	some contexto in olhados
	soma_traz(repo.regras_branch_padrao.checks_obrigatorios, contexto)
	branch.fontes(repo) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf("o check %s não está preso ao App %d: outro App pode publicá-lo", [contexto, app_do_check[contexto]])} if {
	some repo in comum.repos_auditados
	some contexto in olhados
	soma_traz(repo.regras_branch_padrao.checks_obrigatorios, contexto)
	is_array(branch.fontes(repo))
	not tem_check(branch.fontes(repo), contexto)
}

achados contains comum.duvida(comum.alvo_repo(repo), sprintf("quem pode passar por cima do check %s (bypass)", [contexto])) if {
	some repo in comum.repos_auditados
	some contexto in olhados
	not tem_check(branch.firmes(repo, "checks"), contexto)
	tem_check(branch.possiveis(repo, "checks"), contexto)
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf("o check %s pode ser contornado (%s); tire o bypass ou liste-o em bypass_permitidos", [contexto, branch.quem_contorna(repo, "checks")])} if {
	some repo in comum.repos_auditados
	some contexto in olhados
	soma_traz(repo.regras_branch_padrao.checks_obrigatorios, contexto)
	tem_check(branch.fontes(repo), contexto)
	not tem_check(branch.possiveis(repo, "checks"), contexto)
}
