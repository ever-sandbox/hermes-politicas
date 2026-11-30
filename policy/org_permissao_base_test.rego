package hermes.testes.org_permissao_base

import data.hermes.checagens.org_permissao_base
import data.hermes.testes.fixtures as f

test_conforme if {
	count(org_permissao_base.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_permissao_diferente if {
	org_permissao_base.achados == {{"alvo": "org acme", "mensagem": "permissão base é write; para a camada green deve ser read"}} with input as f.estado_org({"default_repository_permission": "write"})
		with data.parametros as f.parametros
}

test_camada_sandbox_exige_none if {
	count(org_permissao_base.achados) == 1 with input as f.estado([f.repo_ok]) with data.parametros as object.union(f.parametros, {"camada": "sandbox"})
}

test_nulo_nao_verificavel if {
	some a in org_permissao_base.achados with input as f.estado_org({"default_repository_permission": null}) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
