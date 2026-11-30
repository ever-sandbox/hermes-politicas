package hermes.testes.iam_nome_times

import data.hermes.checagens.iam_nome_times
import data.hermes.testes.fixtures as f

test_conforme if {
	count(iam_nome_times.achados) == 0 with input as f.estado([f.repo_ok]) with data.parametros as f.parametros
}

test_nomes_fora_do_padrao if {
	alvos := {a.alvo | some a in iam_nome_times.achados} with input as object.union(f.estado([]), {"times": [
		{"slug": "plataforma", "nome": "Plataforma"},
		{"slug": "rh-folha-devs", "nome": "rh"},
		{"slug": "vendas-loja-chefes", "nome": "x"},
		{"slug": "vendas-loja-devs", "nome": "ok"},
	]})
		with data.parametros as f.parametros
	alvos == {"time plataforma", "time rh-folha-devs", "time vendas-loja-chefes"}
}

test_nulo_nao_verificavel if {
	some a in iam_nome_times.achados with input as object.union(f.estado([]), {"times": null}) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
