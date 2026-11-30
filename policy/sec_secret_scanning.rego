# GOV-SEC-001: varredura de segredos e bloqueio no push ligados.
package hermes.checagens.sec_secret_scanning

import data.hermes.lib.comum

campos := {
	"secret_scanning": "a varredura de segredos (secret scanning) está desligada",
	"push_protection": "o bloqueio de segredos no push (push protection) está desligado",
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("as opções de segurança")} if {
	some repo in comum.repos_auditados
	object.get(repo, "seguranca", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel(sprintf("a opção %s", [campo]))} if {
	some repo in comum.repos_auditados
	is_object(repo.seguranca)
	some campo, _ in campos
	object.get(repo.seguranca, campo, null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	some repo in comum.repos_auditados
	some campo, msg in campos
	repo.seguranca[campo] == false
}
