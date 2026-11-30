package hermes.testes.relatorio

import data.hermes.politicas
import data.hermes.testes.fixtures as f

politica := {"codigo": "POL-ACME-GH-001", "titulo": "Teste", "versao": "1.0", "data": "2026-11-16"}

regra(id, escopo, checagem) := {
	"id": id,
	"dominio": "X",
	"titulo": "t",
	"nivel": "DEVE",
	"porque": "p",
	"texto": "t",
	"verificacao": "v",
	"escopo": escopo,
	"modo": {"atual": "auditar", "alvo": "impor"},
	"checagem": checagem,
}

regras_teste := [
	regra("GOV-ORG-004", "org", "org_fork_privados"),
	regra("GOV-AUD-001", "enterprise", null),
	regra("GOV-EXC-001", "processo", null),
	regra("GOV-ACT-001", "org", null),
	regra("GOV-XYZ-001", "repo", "nao_existe"),
	regra("GOV-IAM-005", "org", "iam_owners"),
	regra("GOV-IAM-002", "repo", "iam_colaboradores_diretos"),
]

estado_teste := object.union(
	f.estado([
		f.repo_com({"nome": "vendas-b-api", "colaboradores_diretos": ["x"]}),
		f.repo_com({"nome": "vendas-a-api", "colaboradores_diretos": ["y"]}),
	]),
	{"org": object.union(f.org, {"members_can_fork_private_repositories": true})},
)

rel := r if {
	r := politicas.relatorio with input as estado_teste
		with data.parametros as f.parametros
		with data.politica as politica
		with data.regras as regras_teste
}

por_id[r.id] := r if some r in rel.regras

test_cabecalho if {
	rel.version == 1
	rel.gerado_em == "2026-11-30T12:00:00Z"
	rel.org == "acme"
	rel.politica == {"codigo": "POL-ACME-GH-001", "versao": "1.0"}
}

test_regras_ordenadas_por_id if {
	ids := [r.id | some r in rel.regras]
	ids == sort(ids)
	count(ids) == 7
}

test_sem_checagem_enterprise if {
	por_id["GOV-AUD-001"] == {"id": "GOV-AUD-001", "status": "a_verificar", "motivo": "exige enterprise", "achados": []}
}

test_sem_checagem_processo if {
	por_id["GOV-EXC-001"].status == "a_verificar"
	por_id["GOV-EXC-001"].motivo == "processo manual"
}

test_sem_checagem_outro_escopo if {
	por_id["GOV-ACT-001"].status == "a_verificar"
	por_id["GOV-ACT-001"].motivo == "sem checagem automática"
}

test_checagem_inexistente if {
	por_id["GOV-XYZ-001"].status == "a_verificar"
	por_id["GOV-XYZ-001"].motivo == "checagem nao_existe não existe nesta versão"
}

test_conforme if {
	por_id["GOV-IAM-005"] == {"id": "GOV-IAM-005", "status": "conforme", "motivo": null, "achados": []}
}

test_nao_conforme if {
	por_id["GOV-ORG-004"].status == "nao_conforme"
	por_id["GOV-ORG-004"].motivo == null
	count(por_id["GOV-ORG-004"].achados) == 1
}

test_achados_ordenados_por_alvo if {
	[a.alvo | some a in por_id["GOV-IAM-002"].achados] == ["repo vendas-a-api", "repo vendas-b-api"]
}

test_resumo_conta_os_cinco_status if {
	rel.resumo == {"conforme": 1, "parcial": 0, "nao_conforme": 2, "a_verificar": 4, "nao_aplicavel": 0}
}

test_catalogo_vazio if {
	r := politicas.relatorio with input as estado_teste
		with data.parametros as f.parametros
		with data.politica as politica
		with data.regras as []
	r.regras == []
	r.resumo == {"conforme": 0, "parcial": 0, "nao_conforme": 0, "a_verificar": 0, "nao_aplicavel": 0}
}
