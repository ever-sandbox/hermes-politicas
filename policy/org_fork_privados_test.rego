package hermes.testes.org_fork_privados

import data.hermes.checagens.org_fork_privados
import data.hermes.testes.fixtures as f

test_conforme if {
	count(org_fork_privados.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_fork_liberado if {
	count(org_fork_privados.achados) == 1 with input as f.estado_org({"members_can_fork_private_repositories": true}) with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in org_fork_privados.achados with input as f.estado_org({"members_can_fork_private_repositories": null}) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
