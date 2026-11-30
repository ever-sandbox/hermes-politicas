package hermes.testes.iam_owners

import data.hermes.checagens.iam_owners
import data.hermes.testes.fixtures as f

test_conforme if {
	count(iam_owners.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_owners_demais if {
	iam_owners.achados == {{"alvo": "org acme", "mensagem": "a org tem 3 owners; o máximo permitido é 2"}} with input as f.estado_org({"owners": ["a", "b", "c"]})
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in iam_owners.achados with input as f.estado_org({"owners": null}) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
