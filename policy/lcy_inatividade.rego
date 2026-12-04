# GOV-LCY-001 / GOV-LCY-003: repositório parado há muito tempo deve ser arquivado.
# A data de referência é input.coletado_em (o resultado não muda se reavaliado depois).
package hermes.checagens.lcy_inatividade

import data.hermes.lib.comum

limite := object.get(comum.config_camada, "dias_sem_push", null)

ns_por_dia := 86400000000000

achados contains comum.duvida(comum.alvo_repo(repo), "a data do último push") if {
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

# Camada conhecida, mas sem prazo: a regra não vale para ela.
nao_aplicavel := sprintf("a camada %s não tem dias_sem_push", [comum.camada]) if {
	limite == null
	camada_conhecida
}

camada_conhecida if comum.camada in object.keys(object.get(comum.parametros, "camadas", {}))

achados contains comum.duvida(comum.alvo_org, "o prazo sem push (a camada da org não está em parametros.camadas)") if {
	not camada_conhecida
}
