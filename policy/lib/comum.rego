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
