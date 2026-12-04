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

# --- Falsos conformes ---

regras_repo := [
	regra("GOV-IAM-002", "repo", "iam_colaboradores_diretos"),
	regra("GOV-BR-001", "repo", "br_protecao"),
	regra("GOV-ACT-002", "repo", "act_sha"),
	regra("GOV-LCY-004", "repo", "lcy_archive"),
	regra("GOV-IAM-005", "org", "iam_owners"),
]

avaliar(estado, parametros) := {r.id: r |
	some r in politicas.relatorio.regras with input as estado
		with data.parametros as parametros
		with data.politica as politica
		with data.regras as regras_repo
}

test_coleta_completa_fica_conforme if {
	rs := avaliar(f.estado([f.repo_ok]), f.parametros)
	rs["GOV-IAM-002"].status == "conforme"
	rs["GOV-BR-001"].status == "conforme"
	rs["GOV-ACT-002"].status == "conforme"
}

test_coleta_parcial_nunca_fica_conforme if {
	every estado in [f.estado_parcial([f.repo_ok], 2), f.estado_parcial([], 3), f.estado_parcial([f.repo_ok], null), f.estado_v1([f.repo_ok])] {
		rs := avaliar(estado, f.parametros)
		every id in ["GOV-IAM-002", "GOV-BR-001", "GOV-ACT-002"] {
			rs[id].status == "a_verificar"
			rs[id].motivo != null
			some a in rs[id].achados
			startswith(a.mensagem, "coleta incompleta")
		}
		rs["GOV-IAM-005"].status == "conforme" # só olha a org
	}
}

test_coleta_parcial_nao_esconde_o_que_esta_errado if {
	rs := avaliar(f.estado_parcial([f.repo_com({"colaboradores_diretos": ["x"]})], 2), f.parametros)
	rs["GOV-IAM-002"].status == "nao_conforme"
}

test_dado_nulo_fica_a_verificar if {
	rs := avaliar(f.estado([f.repo_com({"colaboradores_diretos": null})]), f.parametros)
	rs["GOV-IAM-002"].status == "a_verificar"
	rs["GOV-IAM-002"].achados[0].status == "a_verificar"
	misto := avaliar(f.estado([f.repo_com({"colaboradores_diretos": null}), f.repo_com({"nome": "vendas-b", "colaboradores_diretos": ["x"]})]), f.parametros)
	misto["GOV-IAM-002"].status == "nao_conforme"
}

test_org_sem_repositorios_nao_aplicavel if {
	rs := avaliar(f.estado([]), f.parametros)
	rs["GOV-IAM-002"].status == "nao_aplicavel"
	rs["GOV-LCY-004"].status == "nao_aplicavel"
}

test_org_de_arquivo_conta_os_arquivados if {
	rs := avaliar(f.estado([f.repo_com({"arquivado": true})]), object.union(f.parametros, {"camada": "archive"}))
	rs["GOV-LCY-004"].status == "conforme"
	rs["GOV-IAM-002"].status == "nao_aplicavel"
}

test_excecao_vale_so_para_a_regra if {
	repos := [f.repo_com({"colaboradores_diretos": ["x"], "regras_branch_padrao": f.regras_com({"aprovacoes": 0})}), f.repo_com({"nome": "vendas-b"})]
	rs := avaliar(f.estado(repos), object.union(f.parametros, {"excecoes_por_regra": {"GOV-BR-001": ["vendas-loja-api"]}}))
	rs["GOV-BR-001"].status == "conforme"
	rs["GOV-IAM-002"].status == "nao_conforme"
}

test_validade_e_coleta_no_cabecalho if {
	rel.valido_ate == "2026-12-07T12:00:00Z"
	rel.coleta == {"completa": true, "motivo": null, "repos_total": 2, "repos_coletados": 2}
	r := politicas.relatorio.valido_ate with input as estado_teste
		with data.parametros as object.union(f.parametros, {"validade_relatorio_dias": 30})
		with data.politica as politica
		with data.regras as []
	r == "2026-12-30T12:00:00Z"
}
