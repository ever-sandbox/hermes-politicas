# GOV-TOK-003: deploy em produção passa por aprovação de alguém.
package hermes.checagens.tok_ambiente_producao

import data.hermes.lib.comum

producao := {lower(n) | some n in object.get(comum.parametros, "ambientes_producao", [])}

achados contains comum.duvida(comum.alvo_repo(repo), "os environments") if {
	some repo in comum.repos_auditados
	object.get(repo, "environments", null) == null
}

achados contains comum.duvida(comum.alvo_repo(repo), sprintf("os revisores do environment %s", [env.nome])) if {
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

ambientes_de_producao(repo) := [env | some env in repo.environments; lower(env.nome) in producao]

# Sem environment de produção não há o que provar: pode ser um repositório que não publica
# (biblioteca, docs) ou um que publica sem passar por aprovação.
achados contains comum.a_verificar(comum.alvo_repo(repo), msg) if {
	some repo in comum.repos_auditados
	is_array(object.get(repo, "environments", null))
	count(ambientes_de_producao(repo)) == 0
	msg := sprintf("nenhum environment de produção (%s); crie um com revisor ou, se o repositório não publica em produção, liste-o em excecoes_por_regra", [concat(", ", sort(producao))])
}

# Aprovação que a própria pessoa se dá, ou que o administrador pula, não é aprovação de alguém.
# O catálogo pode aceitar cada caso (producao_permite_autoaprovacao, producao_permite_bypass_admin).
exigencias := {
	"impede_autoaprovacao": {
		"aceita": object.get(comum.parametros, "producao_permite_autoaprovacao", false),
		"ruim": false,
		"mensagem": "quem dispara o deploy no environment de produção %s pode aprovar o próprio deploy",
		"duvida": "se o environment %s impede a autoaprovação",
	},
	"admins_podem_pular": {
		"aceita": object.get(comum.parametros, "producao_permite_bypass_admin", false),
		"ruim": true,
		"mensagem": "administradores podem pular a aprovação do environment de produção %s",
		"duvida": "se administradores podem pular a aprovação do environment %s",
	},
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf(e.mensagem, [env.nome])} if {
	some repo in comum.repos_auditados
	some env in ambientes_de_producao(repo)
	env.revisores > 0
	some campo, e in exigencias
	e.aceita == false
	env[campo] == e.ruim
}

achados contains comum.duvida(comum.alvo_repo(repo), sprintf(e.duvida, [env.nome])) if {
	some repo in comum.repos_auditados
	some env in ambientes_de_producao(repo)
	env.revisores > 0
	some campo, e in exigencias
	e.aceita == false
	object.get(env, campo, null) == null
}
