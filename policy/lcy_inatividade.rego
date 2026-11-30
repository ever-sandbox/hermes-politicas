# GOV-LCY-001 / GOV-LCY-003: repositório parado há muito tempo deve ser arquivado.
# A data de referência é input.coletado_em (o resultado não muda se reavaliado depois).
package hermes.checagens.lcy_inatividade

import data.hermes.lib.comum

limite := object.get(comum.config_camada, "dias_sem_push", null)

ns_por_dia := 86400000000000

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("a data do último push")} if {
	limite != null
	some repo in comum.repos_auditados
	object.get(repo, "pushed_at", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	limite != null
	some repo in comum.repos_auditados
	repo.pushed_at != null
	dias := floor((time.parse_rfc3339_ns(input.coletado_em) - time.parse_rfc3339_ns(repo.pushed_at)) / ns_por_dia)
	dias > limite
	msg := sprintf("sem push há %d dias (limite da camada %s: %d); arquive ou justifique", [dias, comum.camada, limite])
}
