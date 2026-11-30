package hermes.testes.org_criacao_repos

import data.hermes.checagens.org_criacao_repos
import data.hermes.testes.fixtures as f

test_conforme if {
	count(org_criacao_repos.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_membros_criam if {
	org_criacao_repos.achados == {{"alvo": "org acme", "mensagem": "membros podem criar repositórios públicos; nesta camada só administradores criam"}} with input as f.estado_org({"members_can_create_public_repositories": true})
		with data.parametros as f.parametros
}

test_sandbox_libera if {
	count(org_criacao_repos.achados) == 0 with input as f.estado_org({"members_can_create_repositories": true})
		with data.parametros as object.union(f.parametros, {"camada": "sandbox"})
}

test_nulo_nao_verificavel if {
	some a in org_criacao_repos.achados with input as f.estado_org({"members_can_create_repositories": null}) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
