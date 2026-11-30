package hermes.testes.br_force_push

import data.hermes.checagens.br_force_push
import data.hermes.testes.fixtures as f

test_conforme if {
	count(br_force_push.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_force_push_e_exclusao if {
	count(br_force_push.achados) == 2 with input as f.estado([f.repo_com({"regras_branch_padrao": f.regras_com({"bloqueia_force_push": false, "bloqueia_exclusao": false})})])
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in br_force_push.achados with input as f.estado([f.repo_com({"regras_branch_padrao": null})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
