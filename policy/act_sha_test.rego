package hermes.testes.act_sha

import data.hermes.checagens.act_sha
import data.hermes.testes.fixtures as f

test_conforme if {
	count(act_sha.achados) == 0 with input as f.estado([f.repo_com({"workflows": [{"caminho": "w.yml", "usos": [
		"actions/checkout@11d5960a326750d5838078e36cf38b85af677262",
		"./.github/actions/local",
		"docker://alpine:3.20",
		"ACME/eng/.github/workflows/ci.yml@main",
	]}]})])
		with data.parametros as f.parametros
}

test_tag_e_branch if {
	msgs := {a.mensagem | some a in act_sha.achados} with input as f.estado([f.repo_com({"workflows": [{"caminho": "w.yml", "usos": [
		"actions/setup-node@v4",
		"outra-org/x/.github/workflows/ci.yml@main",
		"actions/cache@11d5960",
		"semref/action",
	]}]})])
		with data.parametros as f.parametros
	count(msgs) == 4
}

test_nulo_nao_verificavel if {
	some a in act_sha.achados with input as f.estado([f.repo_com({"workflows": null})]) with data.parametros as f.parametros
	startswith(a.mensagem, "não foi possível verificar")
}
