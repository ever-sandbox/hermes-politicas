package hermes.testes.act_sha

import data.hermes.checagens.act_sha
import data.hermes.testes.fixtures as f

test_conforme if {
	count(act_sha.achados) == 0 with input as f.estado([f.repo_com({"workflows": [{"caminho": "w.yml", "usos": [
		"actions/checkout@11d5960a326750d5838078e36cf38b85af677262",
		"./.github/actions/local",
		"docker://alpine@sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa",
		"ACME/eng/.github/workflows/ci.yml@hermes/v1.0.0",
		"acme/eng/.github/workflows/ci.yml@11d5960a326750d5838078e36cf38b85af677262",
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

mensagens(usos, referencias) := {m |
	some a in act_sha.achados with input as object.union(
		f.estado([f.repo_com({"workflows": [{"caminho": "w.yml", "usos": usos}]})]),
		{"referencias": referencias},
	)
		with data.parametros as f.parametros
	m := sprintf("%s|%s", [object.get(a, "status", "nao_conforme"), a.mensagem])
}

test_docker_sem_digest if {
	mensagens(["docker://alpine:3.20"], []) == {"nao_conforme|w.yml usa a imagem docker://alpine:3.20 sem fixar por digest (@sha256:...)"}
}

uso_da_org := "acme/eng/.github/workflows/ci.yml@hermes/v1.0.0"

test_reutilizavel_da_org_por_branch if {
	r := {"alvo": "acme/eng", "ref": "main", "tipo": "branch", "protecoes": null}
	some m in mensagens(["acme/eng/.github/workflows/ci.yml@main"], [r])
	startswith(m, "nao_conforme|")
	contains(m, "por branch")
}

test_reutilizavel_da_org_por_tag_movel if {
	every protecoes in [
		[],
		[{"nome": "so-apagar", "regras": ["deletion"], "bypass": []}],
		[{"nome": "furado", "regras": ["deletion", "update"], "bypass": [f.admin]}],
	] {
		some m in mensagens([uso_da_org], [object.union(f.referencia_ok, {"protecoes": protecoes})])
		startswith(m, "nao_conforme|")
		contains(m, "movida ou apagada")
	}
}

test_reutilizavel_da_org_sem_dado if {
	every refs in [
		[],
		[object.union(f.referencia_ok, {"tipo": null, "protecoes": null})],
		[object.union(f.referencia_ok, {"protecoes": null})],
		[object.union(f.referencia_ok, {"protecoes": [{"nome": "x", "regras": ["deletion", "update"], "bypass": null}]})],
	] {
		ms := mensagens([uso_da_org], refs)
		count(ms) == 1
		every m in ms { startswith(m, "a_verificar|") }
	}
}

test_bypass_permitido_na_tag if {
	r := object.union(f.referencia_ok, {"protecoes": [{"nome": "x", "regras": ["deletion", "update"], "bypass": [f.robo]}]})
	count(act_sha.achados) == 0 with input as object.union(f.estado([f.repo_ok]), {"referencias": [r]})
		with data.parametros as object.union(f.parametros, {"bypass_permitidos": ["Integration:7"]})
}

test_action_composta if {
	act_sha.achados == {{"alvo": "repo vendas-loja-api", "mensagem": ".github/actions/x/action.yml usa terceiro/x@v1 sem fixar por SHA completo (40 caracteres)"}} with input as f.estado([f.repo_com({"actions": [{"caminho": ".github/actions/x/action.yml", "usos": ["terceiro/x@v1"]}]})])
		with data.parametros as f.parametros
}

test_actions_nao_lidas if {
	every mudanca in [{"actions": null}, {"actions": [{"caminho": "action.yml", "usos": null}]}] {
		some a in act_sha.achados with input as f.estado([f.repo_com(mudanca)]) with data.parametros as f.parametros
		a.status == "a_verificar"
	}
}
