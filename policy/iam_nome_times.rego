# GOV-IAM-003: times seguem <vertical>-<produto>-<papel>.
package hermes.checagens.iam_nome_times

import data.hermes.lib.comum

# Só olha a org: não depende de a lista de repositórios estar completa.
usa_repos := false

verticais := {v | some v in object.get(comum.parametros, "verticais", [])}

papeis := {p | some p in object.get(comum.parametros, "papeis_time", [])}

achados contains comum.duvida(comum.alvo_org, "os times") if {
	object.get(input, "times", null) == null
}

achados contains {"alvo": sprintf("time %s", [time.slug]), "mensagem": msg} if {
	some time in object.get(input, "times", [])
	not nome_valido(time.slug)
	msg := sprintf("nome fora do padrão <vertical>-<produto>-<papel> (verticais: %s; papéis: %s)", [concat(", ", sort(verticais)), concat(", ", sort(papeis))])
}

nome_valido(slug) if {
	regex.match(`^[a-z0-9]+(-[a-z0-9]+)*$`, slug)
	partes := split(slug, "-")
	count(partes) >= 3
	partes[0] in verticais
	partes[count(partes) - 1] in papeis
}
