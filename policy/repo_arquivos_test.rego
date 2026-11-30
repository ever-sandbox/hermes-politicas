package hermes.testes.repo_arquivos

import data.hermes.checagens.repo_arquivos
import data.hermes.testes.fixtures as f

test_conforme if {
	count(repo_arquivos.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_faltando if {
	msgs := {a.mensagem | some a in repo_arquivos.achados} with input as f.estado([f.repo_com({"descricao": null, "arquivos": {"readme": false, "codeowners": true, "gitignore": false}})])
		with data.parametros as f.parametros
	msgs == {"falta o arquivo README", "falta o arquivo .gitignore", "falta a descrição do repositório"}
}

test_descricao_vazia if {
	count(repo_arquivos.achados) == 1 with input as f.estado([f.repo_com({"descricao": "  "})]) with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in repo_arquivos.achados with input as f.estado([f.repo_com({"arquivos": {"readme": null, "codeowners": true, "gitignore": true}})]) with data.parametros as f.parametros
	a.mensagem == "não foi possível verificar se existe README (a coleta não trouxe a informação)"
}
