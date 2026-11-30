package hermes.testes.repo_visibilidade

import data.hermes.checagens.repo_visibilidade
import data.hermes.testes.fixtures as f

test_conforme if {
	count(repo_visibilidade.achados) == 0 with input as f.estado([f.repo_ok, f.repo_com({"nome": "vendas-loja-front", "visibilidade": "internal"})]) with data.parametros as f.parametros
}

test_publico if {
	repo_visibilidade.achados == {{"alvo": "repo vendas-loja-api", "mensagem": "repositório público; nenhum repositório pode ser público"}} with input as f.estado([f.repo_com({"visibilidade": "public"})])
		with data.parametros as f.parametros
}

test_internal_em_camada_red if {
	count(repo_visibilidade.achados) == 1 with input as f.estado([f.repo_com({"visibilidade": "internal"})])
		with data.parametros as object.union(f.parametros, {"camada": "archive"})
}

test_nulo_nao_verificavel if {
	some a in repo_visibilidade.achados with input as f.estado([f.repo_com({"visibilidade": null})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
