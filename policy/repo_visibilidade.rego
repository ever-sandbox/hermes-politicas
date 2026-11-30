# GOV-REPO-005: visibilidade permitida pela camada; nunca público.
package hermes.checagens.repo_visibilidade

import data.hermes.lib.comum

permitidas := {v | some v in object.get(comum.config_camada, "visibilidades", [])}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("a visibilidade")} if {
	some repo in comum.repos_auditados
	object.get(repo, "visibilidade", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": "repositório público; nenhum repositório pode ser público"} if {
	some repo in comum.repos_auditados
	repo.visibilidade == "public"
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	some repo in comum.repos_auditados
	repo.visibilidade != null
	repo.visibilidade != "public"
	not repo.visibilidade in permitidas
	msg := sprintf("visibilidade %s não é permitida na camada %s (permitidas: %s)", [repo.visibilidade, comum.camada, concat(", ", sort(permitidas))])
}
