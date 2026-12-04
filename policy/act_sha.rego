# GOV-ACT-002: actions e workflows de terceiros fixados por SHA completo.
package hermes.checagens.act_sha

import data.hermes.lib.comum

achados contains comum.duvida(comum.alvo_repo(repo), o_que) if {
	some repo in comum.repos_auditados
	some campo, o_que in {"workflows": "os workflows", "actions": "as actions do próprio repositório (action.yml)"}
	object.get(repo, campo, null) == null
}

# Workflows e action.yml do repositório, com o que cada um usa.
arquivos(repo) := array.concat(lista(repo, "workflows"), lista(repo, "actions"))

lista(repo, campo) := v if {
	v := object.get(repo, campo, [])
	is_array(v)
} else := []

achados contains comum.duvida(comum.alvo_repo(repo), sprintf("as actions usadas em %s", [arq.caminho])) if {
	some repo in comum.repos_auditados
	some arq in arquivos(repo)
	object.get(arq, "usos", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf("%s usa %s sem fixar por SHA completo (40 caracteres)", [arq.caminho, uso])} if {
	some repo in comum.repos_auditados
	some arq in arquivos(repo)
	some uso in object.get(arq, "usos", [])
	de_terceiro(uso)
	not fixado_por_sha(uso)
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf("%s usa a imagem %s sem fixar por digest (@sha256:...)", [arq.caminho, uso])} if {
	some repo in comum.repos_auditados
	some arq in arquivos(repo)
	some uso in object.get(arq, "usos", [])
	startswith(uso, "docker://")
	not regex.match(`@sha256:[0-9a-f]{64}$`, uso)
}

# Action local ("./...") é lida na própria coleta (action.yml); docker:// e o workflow
# reutilizável da própria org têm regra própria abaixo e acima.
de_terceiro(uso) if {
	not startswith(uso, "./")
	not startswith(uso, "docker://")
	not reutilizavel_da_org(uso)
}

reutilizavel_da_org(uso) if {
	startswith(lower(uso), sprintf("%s/", [lower(comum.org_login)]))
	contains(uso, "/.github/workflows/")
}

fixado_por_sha(uso) if {
	partes := split(uso, "@")
	count(partes) > 1
	regex.match(`^[0-9a-f]{40}$`, partes[count(partes) - 1])
}

# --- Workflow reutilizável da própria org ---
#
# O GitHub aceita a chamada por tag mesmo com SHA obrigatório. Vale aqui se a tag não anda:
# um ruleset ativo bloqueia mover e apagar, sem bypass fora dos permitidos.

referencia(uso) := r if {
	partes := split(uso, "@")
	count(partes) > 1
	alvo := concat("/", array.slice(split(lower(partes[0]), "/"), 0, 2))
	ref := concat("@", array.slice(partes, 1, count(partes)))
	some r in object.get(input, "referencias", [])
	lower(r.alvo) == alvo
	r.ref == ref
}

# As regras que a tag precisa: sem mover e sem apagar.
regras_da_tag := {"update", "deletion"}

protegida(protecoes) if {
	every regra in regras_da_tag {
		some p in protecoes
		regra in p.regras
		comum.sem_bypass(p.bypass)
	}
}

# O que falta saber para chamar a tag de protegida.
talvez_protegida(protecoes) if protecoes == null

talvez_protegida(protecoes) if {
	every regra in regras_da_tag {
		some p in protecoes
		regra in p.regras
		sem_bypass_ou_incerto(p.bypass)
	}
}

sem_bypass_ou_incerto(null)

sem_bypass_ou_incerto(atores) if comum.sem_bypass(atores)

situacao(uso) := "sha" if {
	fixado_por_sha(uso)
} else := "incerta" if {
	not referencia(uso)
} else := "incerta" if {
	referencia(uso).tipo == null
} else := "branch" if {
	referencia(uso).tipo == "branch"
} else := "protegida" if {
	protegida(referencia(uso).protecoes)
} else := "incerta" if {
	talvez_protegida(referencia(uso).protecoes)
} else := "movel"

achados contains comum.duvida(comum.alvo_repo(repo), sprintf("se %s (em %s) aponta para uma tag protegida", [uso, arq.caminho])) if {
	some repo in comum.repos_auditados
	some arq in arquivos(repo)
	some uso in object.get(arq, "usos", [])
	reutilizavel_da_org(uso)
	situacao(uso) == "incerta"
}

explicacao := {
	"branch": "%s usa %s por branch, que muda sozinha; use uma tag protegida ou o SHA completo",
	"movel": "%s usa %s por uma tag que pode ser movida ou apagada; proteja a tag com um ruleset ou use o SHA completo",
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf(explicacao[situacao(uso)], [arq.caminho, uso])} if {
	some repo in comum.repos_auditados
	some arq in arquivos(repo)
	some uso in object.get(arq, "usos", [])
	reutilizavel_da_org(uso)
}
