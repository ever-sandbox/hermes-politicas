package hermes.testes.br_force_push

import data.hermes.checagens.br_force_push
import data.hermes.testes.fixtures as f

test_conforme if {
	count(br_force_push.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_force_push_e_exclusao if {
	count(br_force_push.achados) == 2 with input as f.estado([f.repo_com({"regras_branch_padrao": f.regras_com({"bloqueia_force_push": false, "bloqueia_exclusao": false})})])
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in br_force_push.achados with input as f.estado([f.repo_com({"regras_branch_padrao": null})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}

status_dos_achados(fontes, extra) := {object.get(a, "status", "nao_conforme") |
	some a in br_force_push.achados with input as f.estado([f.repo_fontes(fontes)])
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
		some a in br_force_push.achados with input as f.estado_v1([f.repo_ok]) with data.parametros as f.parametros
	}
	status_v1 == {"a_verificar"}
}

test_bypass_so_por_pull_request_nao_faz_force_push if {
	status_dos_achados([f.fonte_com({"bypass": [object.union(f.admin, {"modo": "pull_request"})]})], {}) == set()
}

test_protecao_classica_com_admin_livre if {
	status_dos_achados([f.fonte_com({"origem": "protecao_classica", "bypass": [{"tipo": "RepositoryAdmin", "id": null, "modo": "always"}]})], {}) == {"nao_conforme"}
}
