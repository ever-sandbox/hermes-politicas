# Monta o relatório de conformidade a partir do catálogo (data) e do estado coletado (input).
package hermes.politicas

import data.hermes.lib.comum

status_possiveis := ["conforme", "parcial", "nao_conforme", "a_verificar", "nao_aplicavel"]

relatorio := {
	"version": 1,
	"gerado_em": input.coletado_em,
	"valido_ate": valido_ate,
	"org": input.org.login,
	"politica": {
		"codigo": data.politica.codigo,
		"versao": data.politica.versao,
	},
	"coleta": coleta,
	"resumo": resumo,
	"regras": regras,
}

# Relatório velho não prova nada: depois desta data, audite de novo.
validade_dias := object.get(comum.parametros, "validade_relatorio_dias", 7)

valido_ate := time.format([
	time.add_date(time.parse_rfc3339_ns(input.coletado_em), 0, 0, validade_dias),
	"UTC",
	"2006-01-02T15:04:05Z07:00",
])

coleta := {
	"completa": comum.motivo_coleta == null,
	"motivo": comum.motivo_coleta,
	"repos_total": comum.repos_total,
	"repos_coletados": comum.repos_coletados,
}

resumo := {s: n |
	some s in status_possiveis
	n := count([1 | some r in regras; r.status == s])
}

regras := [avaliacao[id] | some id in sort({r.id | some r in data.regras})]

avaliacao[regra.id] := resultado(regra) if some regra in data.regras

checagem_de(regra) := object.get(regra, "checagem", null)

# Regra sem checagem automática.
resultado(regra) := {
	"id": regra.id,
	"status": "a_verificar",
	"motivo": motivo_sem_checagem(regra.escopo),
	"achados": [],
} if {
	checagem_de(regra) == null
}

# Checagem citada no catálogo, mas que não existe nesta versão das políticas.
resultado(regra) := {
	"id": regra.id,
	"status": "a_verificar",
	"motivo": sprintf("checagem %s não existe nesta versão", [nome]),
	"achados": [],
} if {
	nome := checagem_de(regra)
	nome != null
	not checagem_existe(nome)
}

# Checagem existente que não vale para esta org.
resultado(regra) := {
	"id": regra.id,
	"status": "nao_aplicavel",
	"motivo": motivo,
	"achados": [],
} if {
	nome := checagem_de(regra)
	nome != null
	checagem_existe(nome)
	motivo := motivo_nao_aplicavel(regra)
}

# Checagem existente: conforme sem achados, nao_conforme se algum achado é certo e
# a_verificar se só faltaram dados.
resultado(regra) := {
	"id": regra.id,
	"status": status,
	"motivo": motivo_por_status[status],
	"achados": lista,
} if {
	nome := checagem_de(regra)
	nome != null
	checagem_existe(nome)
	not motivo_nao_aplicavel(regra)
	lista := achados_ordenados(achados_da_regra(regra))
	status := status_por_achados(lista)
}

checagem_existe(nome) if {
	is_string(nome)
	_ := data.hermes.checagens[nome].achados
}

# Por segurança, toda checagem depende da lista de repositórios, a não ser que declare
# "usa_repos := false".
usa_repos(nome) if object.get(data.hermes.checagens[nome], "usa_repos", true) == true

repos_olhados(nome) := object.get(data.hermes.checagens[nome], "repos_olhados", comum.repos_auditados)

# Repositórios fora de uma regra só (os de excecoes_repos ficam fora de todas).
excecoes_da_regra(regra) := {sprintf("repo %s", [nome]) |
	some nome in object.get(comum.parametros, ["excecoes_por_regra", regra.id], [])
}

motivo_nao_aplicavel(regra) := motivo if {
	motivo := data.hermes.checagens[checagem_de(regra)].nao_aplicavel
} else := "nenhum repositório para auditar nesta regra" if {
	nome := checagem_de(regra)
	usa_repos(nome)
	comum.coleta_completa
	fora := excecoes_da_regra(regra)
	restantes := {r.nome |
		some r in repos_olhados(nome)
		not comum.alvo_repo(r) in fora
	}
	count(restantes) == 0
}

achados_da_regra(regra) := proprios | incompleta(nome) if {
	nome := checagem_de(regra)
	fora := excecoes_da_regra(regra)
	proprios := {a |
		some a in data.hermes.checagens[nome].achados
		not a.alvo in fora
	}
}

incompleta(nome) := {comum.a_verificar(comum.alvo_org, sprintf("coleta incompleta: %s", [comum.motivo_coleta]))} if {
	usa_repos(nome)
	not comum.coleta_completa
} else := set()

status_por_achados([]) := "conforme"

status_por_achados(lista) := "nao_conforme" if {
	some a in lista
	a.status == "nao_conforme"
} else := "a_verificar" if count(lista) > 0

motivo_por_status := {
	"conforme": null,
	"nao_conforme": null,
	"a_verificar": "faltaram dados para concluir (veja os achados)",
}

achados_ordenados(conjunto) := [{"alvo": t[0], "mensagem": t[1], "status": t[2]} |
	some t in sort({[a.alvo, a.mensagem, object.get(a, "status", "nao_conforme")] | some a in conjunto})
]

motivo_sem_checagem("enterprise") := "exige enterprise"

motivo_sem_checagem("processo") := "processo manual"

motivo_sem_checagem(escopo) := "sem checagem automática" if not escopo in {"enterprise", "processo"}
