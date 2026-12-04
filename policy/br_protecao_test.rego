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

status_dos_achados(fontes, extra) := {object.get(a, "status", "nao_conforme") |
	some a in br_protecao.achados with input as f.estado([f.repo_fontes(fontes)])
		with data.parametros as object.union(f.parametros, extra)
}

test_bypass_nao_e_conforme if {
	status_dos_achados([f.fonte_com({"bypass": [f.admin]})], {}) == {"nao_conforme"}
}

test_bypass_permitido_pelo_catalogo if {
	status_dos_achados([f.fonte_com({"bypass": [f.robo]})], {"bypass_permitidos": ["Integration:7"]}) == set()
	status_dos_achados([f.fonte_com({"bypass": [f.robo]})], {"bypass_permitidos": ["Integration:8"]}) == {"nao_conforme"}
}

test_bypass_invisivel_fica_a_verificar if {
	status_dos_achados([f.fonte_com({"bypass": null})], {}) == {"a_verificar"}
}

test_outra_fonte_sem_bypass_basta if {
	status_dos_achados([f.fonte_com({"bypass": [f.admin]}), f.fonte_com({"nome": "org"})], {}) == set()
}

test_estado_v1_fica_a_verificar if {
	status_v1 := {object.get(a, "status", "nao_conforme") |
		some a in br_protecao.achados with input as f.estado_v1([f.repo_ok]) with data.parametros as f.parametros
	}
	status_v1 == {"a_verificar"}
}

# Com bypass na fonte que exige 2 aprovações, sobra a que exige 0.
test_aprovacoes_contam_so_de_fonte_firme if {
	status_dos_achados([f.fonte_com({"bypass": [f.admin]}), f.fonte_com({"nome": "org", "aprovacoes": 0})], {}) == {"nao_conforme"}
}
