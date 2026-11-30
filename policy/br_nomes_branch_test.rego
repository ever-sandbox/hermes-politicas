package hermes.testes.br_nomes_branch

import data.hermes.checagens.br_nomes_branch
import data.hermes.testes.fixtures as f

test_conforme if {
	count(br_nomes_branch.achados) == 0 with input as f.estado([f.repo_com({"branches": ["main", "feature/a", "fix/b", "hotfix/c", "release/1.2"]})]) with data.parametros as f.parametros
}

test_fora_do_padrao if {
	msgs := {a.mensagem | some a in br_nomes_branch.achados} with input as f.estado([f.repo_com({"branches": ["main", "teste", "feature/", "mainline"]})])
		with data.parametros as f.parametros
	count(msgs) == 3
}

test_nulo_nao_verificavel if {
	some a in br_nomes_branch.achados with input as f.estado([f.repo_com({"branches": null})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
