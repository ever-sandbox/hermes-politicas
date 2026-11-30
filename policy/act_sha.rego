# GOV-ACT-002: actions e workflows de terceiros fixados por SHA completo.
package hermes.checagens.act_sha

import data.hermes.lib.comum

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("os workflows")} if {
	some repo in comum.repos_auditados
	object.get(repo, "workflows", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel(sprintf("as actions usadas em %s", [wf.caminho]))} if {
	some repo in comum.repos_auditados
	some wf in object.get(repo, "workflows", [])
	object.get(wf, "usos", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	some repo in comum.repos_auditados
	some wf in object.get(repo, "workflows", [])
	some uso in object.get(wf, "usos", [])
	de_terceiro(uso)
	not fixado_por_sha(uso)
	msg := sprintf("%s usa %s sem fixar por SHA completo (40 caracteres)", [wf.caminho, uso])
}

# Action local ("./...") e imagem Docker ("docker://...") não entram nesta regra.
# Workflow reutilizável da própria org também não.
de_terceiro(uso) if {
	not startswith(uso, "./")
	not startswith(uso, "docker://")
	not reutilizavel_da_org(uso)
}

reutilizavel_da_org(uso) if {
	startswith(lower(uso), sprintf("%s/", [lower(comum.org_login)]))
	contains(uso, "/.github/workflows/")
}

fixado_por_sha(uso) if {
	partes := split(uso, "@")
	count(partes) > 1
	regex.match(`^[0-9a-f]{40}$`, partes[count(partes) - 1])
}
