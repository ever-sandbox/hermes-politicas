package hermes.testes.tok_ambiente_producao

import data.hermes.checagens.tok_ambiente_producao
import data.hermes.testes.fixtures as f

test_conforme if {
	count(tok_ambiente_producao.achados) == 0 with input as f.estado([f.repo_com({"environments": [{"nome": "prod", "revisores": 1}, {"nome": "dev", "revisores": 0}]})]) with data.parametros as f.parametros
}

test_producao_sem_revisor if {
	tok_ambiente_producao.achados == {{"alvo": "repo vendas-loja-api", "mensagem": "o environment de produção Production não exige aprovação de nenhum revisor"}} with input as f.estado([f.repo_com({"environments": [{"nome": "Production", "revisores": 0}]})])
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in tok_ambiente_producao.achados with input as f.estado([f.repo_com({"environments": [{"nome": "prod", "revisores": null}]})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
