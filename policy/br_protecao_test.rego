package hermes.testes.br_protecao

import data.hermes.checagens.br_protecao
import data.hermes.testes.fixtures as f

test_conforme if {
	count(br_protecao.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_sem_protecao if {
	msgs := {a.mensagem | some a in br_protecao.achados} with input as f.estado([f.repo_com({"regras_branch_padrao": f.regras_com({"pr_obrigatorio": false, "aprovacoes": 0, "descarta_aprovacoes": false})})])
		with data.parametros as f.parametros
	msgs == {
		"a branch padrão não exige pull request",
		"pull request exige 0 aprovação(ões); o mínimo é 1",
		"aprovações não são descartadas quando chegam commits novos",
	}
}

test_regras_nulas if {
	some a in br_protecao.achados with input as f.estado([f.repo_com({"regras_branch_padrao": null})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}

test_campo_nulo if {
	some a in br_protecao.achados with input as f.estado([f.repo_com({"regras_branch_padrao": f.regras_com({"aprovacoes": null})})]) with data.parametros as f.parametros
	a.mensagem == "não foi possível verificar a regra aprovacoes da branch padrão (a coleta não trouxe a informação)"
}
