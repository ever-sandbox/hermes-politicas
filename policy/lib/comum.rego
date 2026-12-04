# Funções e conjuntos usados por várias checagens.
# Não é uma checagem: fica fora de data.hermes.checagens.
package hermes.lib.comum

default parametros := {}

parametros := data.parametros

camada := object.get(parametros, "camada", null)

# Configuração da camada da org auditada (ex.: green, red, sandbox, archive).
config_camada := object.get(object.get(parametros, "camadas", {}), camada, {})

excecoes := {nome | some nome in object.get(parametros, "excecoes_repos", [])}

org_login := object.get(object.get(input, "org", {}), "login", "?")

alvo_org := sprintf("org %s", [org_login])

alvo_repo(repo) := sprintf("repo %s", [repo.nome])

# Repos que entram na auditoria: não arquivados e fora das exceções.
repos_auditados contains repo if {
	some repo in object.get(input, "repos", [])
	repo.arquivado != true
	not repo.nome in excecoes
}

# Todos os repos fora das exceções, inclusive os arquivados.
repos_nao_excecao contains repo if {
	some repo in object.get(input, "repos", [])
	not repo.nome in excecoes
}

nao_verificavel(o_que) := sprintf("não foi possível verificar %s (a coleta não trouxe a informação)", [o_que])

# Achado de dado que faltou: a regra fica a_verificar, nunca conforme nem não conforme.
a_verificar(alvo, mensagem) := {"alvo": alvo, "mensagem": mensagem, "status": "a_verificar"}

duvida(alvo, o_que) := a_verificar(alvo, nao_verificavel(o_que))

# --- Completude da coleta ---

repos_coletados := count(object.get(input, "repos", []))

repos_total := object.get(input, ["coleta", "repos_total"], null)

motivo_coleta := "o estado não diz se a coleta está completa (estado version 1, de um hermes antigo); atualize o hermes e colete de novo" if {
	object.get(input, "coleta", null) == null
} else := "o token não vê quantos repositórios a org tem; use um token que administre a org" if {
	repos_total == null
} else := sprintf("a coleta viu %d de %d repositórios da org; use um token que veja todos", [repos_coletados, repos_total]) if {
	repos_coletados != repos_total
} else := null

coleta_completa if motivo_coleta == null

# --- Bypass: quem pode passar por cima de uma proteção ---

# "Tipo" vale para qualquer ator do tipo; "Tipo:id" só para aquele.
bypass_permitidos := {b | some b in object.get(parametros, "bypass_permitidos", [])}

permitido(ator) if ator.tipo in bypass_permitidos

permitido(ator) if sprintf("%s:%v", [ator.tipo, ator.id]) in bypass_permitidos

# Nenhum ator da lista está fora dos permitidos (lista null = não se sabe).
sem_bypass(atores) if {
	is_array(atores)
	every ator in atores { permitido(ator) }
}

descricao_atores(atores) := concat(", ", sort({nome | some a in atores; not permitido(a); nome := nome_ator(a)}))

nome_ator(ator) := ator.tipo if {
	object.get(ator, "id", null) == null
} else := sprintf("%s %v", [ator.tipo, ator.id])
