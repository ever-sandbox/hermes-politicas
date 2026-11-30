package hermes.testes.sec_dependabot

import data.hermes.checagens.sec_dependabot
import data.hermes.testes.fixtures as f

test_conforme if {
	count(sec_dependabot.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_desligado if {
	sec_dependabot.achados == {{"alvo": "repo vendas-loja-api", "mensagem": "os alertas do Dependabot estão desligados"}} with input as f.estado([f.repo_com({"seguranca": object.union(f.repo_ok.seguranca, {"dependabot_alerts": false})})])
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in sec_dependabot.achados with input as f.estado([f.repo_com({"seguranca": null})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
