# GOV-TOK-003: deploy em produção passa por aprovação de alguém.
package hermes.checagens.tok_ambiente_producao

import data.hermes.lib.comum

producao := {lower(n) | some n in object.get(comum.parametros, "ambientes_producao", [])}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("os environments")} if {
	some repo in comum.repos_auditados
	object.get(repo, "environments", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel(sprintf("os revisores do environment %s", [env.nome]))} if {
	some repo in comum.repos_auditados
	some env in object.get(repo, "environments", [])
	lower(env.nome) in producao
	object.get(env, "revisores", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf("o environment de produção %s não exige aprovação de nenhum revisor", [env.nome])} if {
	some repo in comum.repos_auditados
	some env in object.get(repo, "environments", [])
	lower(env.nome) in producao
	env.revisores == 0
}
