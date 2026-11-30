# Monta o relatório de conformidade a partir do catálogo (data) e do estado coletado (input).
package hermes.politicas

status_possiveis := ["conforme", "parcial", "nao_conforme", "a_verificar", "nao_aplicavel"]

relatorio := {
	"version": 1,
	"gerado_em": input.coletado_em,
	"org": input.org.login,
	"politica": {
		"codigo": data.politica.codigo,
		"versao": data.politica.versao,
	},
	"resumo": resumo,
	"regras": regras,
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

# Checagem existente: conforme sem achados, nao_conforme com achados.
resultado(regra) := {
	"id": regra.id,
	"status": status_por_achados(lista),
	"motivo": null,
	"achados": lista,
} if {
	nome := checagem_de(regra)
	nome != null
	checagem_existe(nome)
	lista := achados_ordenados(data.hermes.checagens[nome].achados)
}

checagem_existe(nome) if {
	is_string(nome)
	_ := data.hermes.checagens[nome].achados
}

status_por_achados(lista) := "conforme" if count(lista) == 0

status_por_achados(lista) := "nao_conforme" if count(lista) > 0

achados_ordenados(conjunto) := [{"alvo": par[0], "mensagem": par[1]} |
	some par in sort({[a.alvo, a.mensagem] | some a in conjunto})
]

motivo_sem_checagem("enterprise") := "exige enterprise"

motivo_sem_checagem("processo") := "processo manual"

motivo_sem_checagem(escopo) := "sem checagem automática" if not escopo in {"enterprise", "processo"}
