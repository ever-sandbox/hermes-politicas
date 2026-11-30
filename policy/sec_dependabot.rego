# GOV-SEC-002: alertas do Dependabot ligados.
package hermes.checagens.sec_dependabot

import data.hermes.lib.comum

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("os alertas do Dependabot")} if {
	some repo in comum.repos_auditados
	object.get(repo, "seguranca", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("os alertas do Dependabot")} if {
	some repo in comum.repos_auditados
	is_object(repo.seguranca)
	object.get(repo.seguranca, "dependabot_alerts", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": "os alertas do Dependabot estão desligados"} if {
	some repo in comum.repos_auditados
	repo.seguranca.dependabot_alerts == false
}
