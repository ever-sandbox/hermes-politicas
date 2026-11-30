package hermes.testes.br_checks

import data.hermes.checagens.br_checks
import data.hermes.testes.fixtures as f

test_conforme if {
	count(br_checks.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_nenhum_check if {
	br_checks.achados == {{"alvo": "repo vendas-loja-api", "mensagem": "a branch padrão não exige nenhum check (CI) antes do merge"}} with input as f.estado([f.repo_com({"regras_branch_padrao": f.regras_com({"checks_obrigatorios": []})})])
		with data.parametros as f.parametros
}

test_check_exigido_faltando if {
	br_checks.achados == {{"alvo": "repo vendas-loja-api", "mensagem": "a branch padrão não exige o check seguranca"}} with input as f.estado([f.repo_ok])
		with data.parametros as object.union(f.parametros, {"checks_obrigatorios": ["Hermes CI", "seguranca"]})
}

test_nulo_nao_verificavel if {
	some a in br_checks.achados with input as f.estado([f.repo_com({"regras_branch_padrao": f.regras_com({"checks_obrigatorios": null})})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
