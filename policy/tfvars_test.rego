package hermes.testes.tfvars

import data.hermes.terraform

catalogo := {
	"politica": {"codigo": "POL-ACME-GH-001", "versao": "1.0"},
	"parametros": {
		"camada": "green",
		"camadas": {"green": {"permissao_base": "read", "visibilidades": ["internal", "private"], "criacao_por_membros": false}},
		"aprovacoes_minimas": 2,
		"checks_obrigatorios": ["ci"],
		"excecoes_repos": [".github"],
		"repos_governados": ["vendas-loja-api"],
		"excecoes_por_regra": {"GOV-BR-001": ["vendas-loja-api"]},
		"checks_app": {"ci": 15368},
	},
	"regras": [
		{"id": "GOV-ORG-002", "titulo": "Permissão base", "nivel": "DEVE", "modo": {"atual": "impor", "alvo": "impor"}},
		{"id": "GOV-BR-001", "titulo": "Pull request com aprovação", "nivel": "DEVE", "modo": {"atual": "auditar", "alvo": "impor"}},
		{"id": "GOV-TOK-003", "titulo": "Aprovação para produção", "nivel": "DEVE", "modo": {"atual": "impor", "alvo": "impor"}},
		{"id": "GOV-REPO-001", "titulo": "Nomes", "nivel": "DEVE", "modo": {"atual": "auditar", "alvo": "auditar"}},
	],
}

test_so_entram_regras_impostas_com_modulo if {
	t := terraform.tfvars with data.politica as catalogo.politica
		with data.parametros as catalogo.parametros
		with data.regras as catalogo.regras
		with input as {"organizacao": "acme"}

	t.organizacao == "acme"
	t.simulacao == false
	t.regras_impostas == {"GOV-ORG-002": {"titulo": "Permissão base", "nivel": "DEVE"}}
	t.regras_impostas_sem_terraform == ["GOV-TOK-003"]
}

test_parametros_da_camada if {
	t := terraform.tfvars with data.politica as catalogo.politica
		with data.parametros as catalogo.parametros
		with data.regras as catalogo.regras
		with input as {}

	t.camada == "green"
	t.permissao_base == "read"
	t.criacao_por_membros == false
	t.visibilidades_permitidas == ["internal", "private"]
	t.aprovacoes_minimas == 2
	t.checks_obrigatorios == ["ci"]
	t.repos_excecao == [".github"]
	t.repos_governados == ["vendas-loja-api"]
	t.excecoes_por_regra == {"GOV-BR-001": ["vendas-loja-api"]}
	t.checks_app == {"ci": 15368}
	not t.organizacao
}

test_simulacao_usa_modo_alvo if {
	t := terraform.tfvars with data.politica as catalogo.politica
		with data.parametros as catalogo.parametros
		with data.regras as catalogo.regras
		with input as {"organizacao": "acme", "simular_alvo": true}

	t.simulacao == true
	object.keys(t.regras_impostas) == {"GOV-ORG-002", "GOV-BR-001"}
}

test_camada_desconhecida_vira_null if {
	t := terraform.tfvars with data.politica as catalogo.politica
		with data.parametros as object.union(catalogo.parametros, {"camada": "red"})
		with data.regras as catalogo.regras
		with input as {}

	t.permissao_base == null
	t.visibilidades_permitidas == []
}

test_json_formatado if {
	j := terraform.tfvars_json with data.politica as catalogo.politica
		with data.parametros as catalogo.parametros
		with data.regras as catalogo.regras
		with input as {"organizacao": "acme"}

	json.unmarshal(j).organizacao == "acme"
	contains(j, "\n  \"")
}

test_simulacao_nao_tira_regra_ja_imposta if {
	t := terraform.tfvars with data.politica as catalogo.politica
		with data.parametros as catalogo.parametros
		with data.regras as [{"id": "GOV-ORG-002", "titulo": "t", "nivel": "DEVE", "modo": {"atual": "impor", "alvo": "auditar"}}]
		with input as {"organizacao": "acme", "simular_alvo": true}
	object.keys(t.regras_impostas) == {"GOV-ORG-002"}
}
