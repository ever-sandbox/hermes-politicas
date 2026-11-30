package hermes.testes.repo_nome

import data.hermes.checagens.repo_nome
import data.hermes.testes.fixtures as f

test_conforme if {
	count(repo_nome.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_caracteres_invalidos if {
	count(repo_nome.achados) == 1 with input as f.estado([f.repo_com({"nome": "vendas-Loja_api"})]) with data.parametros as f.parametros
}

test_vertical_desconhecida if {
	count(repo_nome.achados) == 1 with input as f.estado([f.repo_com({"nome": "rh-folha-api"})]) with data.parametros as f.parametros
}

test_nome_longo if {
	repo_nome.achados == {{"alvo": "repo vendas-um-nome-grande-demais-para-a-regra", "mensagem": "nome com 41 caracteres; o máximo é 30"}} with input as f.estado([f.repo_com({"nome": "vendas-um-nome-grande-demais-para-a-regra"})])
		with data.parametros as f.parametros
}
