package hermes.testes.iam_colaboradores_diretos

import data.hermes.checagens.iam_colaboradores_diretos
import data.hermes.testes.fixtures as f

test_conforme if {
	count(iam_colaboradores_diretos.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_colaborador_direto if {
	iam_colaboradores_diretos.achados == {{"alvo": "repo vendas-loja-api", "mensagem": "acesso dado direto a pessoas (beto, fulano); dê acesso por meio de um time"}} with input as f.estado([f.repo_com({"colaboradores_diretos": ["fulano", "beto"]})])
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in iam_colaboradores_diretos.achados with input as f.estado([f.repo_com({"colaboradores_diretos": null})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}

test_ignora_arquivado_e_excecao if {
	count(iam_colaboradores_diretos.achados) == 0 with input as f.estado([
		f.repo_com({"arquivado": true, "colaboradores_diretos": ["x"]}),
		f.repo_com({"nome": ".github", "colaboradores_diretos": ["x"]}),
	])
		with data.parametros as f.parametros
}
