# GOV-SEC-001: varredura de segredos e bloqueio no push ligados.
package hermes.checagens.sec_secret_scanning

import data.hermes.lib.comum

campos := {
	"secret_scanning": "a varredura de segredos (secret scanning) está desligada",
	"push_protection": "o bloqueio de segredos no push (push protection) está desligado",
}

achados contains comum.duvida(comum.alvo_repo(repo), "as opções de segurança") if {
	some repo in comum.repos_auditados
	object.get(repo, "seguranca", null) == null
}

achados contains comum.duvida(comum.alvo_repo(repo), sprintf("a opção %s", [campo])) if {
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
