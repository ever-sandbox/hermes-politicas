package hermes.testes.act_token

import data.hermes.checagens.act_token
import data.hermes.testes.fixtures as f

test_conforme if {
	count(act_token.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_write if {
	act_token.achados == {{"alvo": "org acme", "mensagem": "o token padrão dos workflows tem permissão write; deve ser read (só leitura)"}} with input as f.estado_org({"actions": object.union(f.org.actions, {"default_workflow_permissions": "write"})})
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in act_token.achados with input as f.estado_org({"actions": null}) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
