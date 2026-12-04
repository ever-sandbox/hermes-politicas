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

status_dos_achados(fontes, extra) := {object.get(a, "status", "nao_conforme") |
	some a in br_checks.achados with input as f.estado([f.repo_fontes(fontes)])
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
		some a in br_checks.achados with input as f.estado_v1([f.repo_ok]) with data.parametros as f.parametros
	}
	status_v1 == {"a_verificar"}
}

test_check_preso_ao_app if {
	exige := {"checks_obrigatorios": ["Hermes CI"], "checks_app": {"Hermes CI": 15368}}
	preso := f.fonte_com({"checks": [{"contexto": "Hermes CI", "app_id": 15368}]})
	status_dos_achados([preso], exige) == set()
	status_dos_achados([f.fonte_ok], exige) == {"nao_conforme"}
	status_dos_achados([f.fonte_ok], {"checks_obrigatorios": ["Hermes CI"]}) == set()
}
