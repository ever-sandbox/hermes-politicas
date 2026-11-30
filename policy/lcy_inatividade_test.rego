package hermes.testes.lcy_inatividade

import data.hermes.checagens.lcy_inatividade
import data.hermes.testes.fixtures as f

test_conforme if {
	count(lcy_inatividade.achados) == 0 with input as f.estado([f.repo_com({"pushed_at": "2025-12-01T12:00:00Z"})]) with data.parametros as f.parametros
}

test_inativo if {
	lcy_inatividade.achados == {{"alvo": "repo vendas-loja-api", "mensagem": "sem push há 366 dias (limite da camada green: 365); arquive ou justifique"}} with input as f.estado([f.repo_com({"pushed_at": "2025-11-29T12:00:00Z"})])
		with data.parametros as f.parametros
}

test_referencia_e_coletado_em if {
	count(lcy_inatividade.achados) == 0 with input as object.union(f.estado([f.repo_com({"pushed_at": "2025-11-29T12:00:00Z"})]), {"coletado_em": "2026-01-01T00:00:00Z"})
		with data.parametros as f.parametros
}

test_nulo_nao_verificavel if {
	some a in lcy_inatividade.achados with input as f.estado([f.repo_com({"pushed_at": null})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
