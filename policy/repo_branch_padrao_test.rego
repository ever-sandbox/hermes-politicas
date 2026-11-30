package hermes.testes.repo_branch_padrao

import data.hermes.checagens.repo_branch_padrao
import data.hermes.testes.fixtures as f

test_conforme if {
	count(repo_branch_padrao.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_master if {
	repo_branch_padrao.achados == {{"alvo": "repo vendas-loja-api", "mensagem": "branch padrão é master; deve ser main"}} with input as f.estado([f.repo_com({"branch_padrao": "master"})])
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in repo_branch_padrao.achados with input as f.estado([f.repo_com({"branch_padrao": null})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
