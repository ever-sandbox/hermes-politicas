# De onde vem a proteção da branch padrão e se alguém passa por cima dela.
# Não é uma checagem: fica fora de data.hermes.checagens.
package hermes.lib.branch

import data.hermes.lib.comum

fontes(repo) := object.get(repo.regras_branch_padrao, "fontes", null)

# Atores que contornam o aspecto ("pr", "checks" ou "historico") desta fonte; null = não se sabe.
atores(fonte, _) := null if fonte.bypass == null

atores(fonte, aspecto) := [a | some a in fonte.bypass; contorna(a, fonte, aspecto)] if is_array(fonte.bypass)

contorna(_, _, "pr")

# Na proteção clássica, "pull_request" só libera do pull request.
contorna(ator, _, "checks") if not so_pull_request(ator)

contorna(_, fonte, "checks") if fonte.origem == "ruleset"

# Quem só contorna pelo pull request não faz force push nem apaga a branch.
contorna(ator, _, "historico") if not so_pull_request(ator)

so_pull_request(ator) if ator.modo == "pull_request"

# Fontes que ninguém (fora dos permitidos) contorna.
firmes(repo, aspecto) := [f | some f in fontes(repo); comum.sem_bypass(atores(f, aspecto))]

# As firmes e as que o token não deixa saber.
possiveis(repo, aspecto) := [f |
	some f in fontes(repo)
	talvez_firme(atores(f, aspecto))
]

talvez_firme(null)

talvez_firme(lista) if comum.sem_bypass(lista)

quem_contorna(repo, aspecto) := concat("; ", sort({texto |
	some f in fontes(repo)
	lista := atores(f, aspecto)
	is_array(lista)
	not comum.sem_bypass(lista)
	texto := sprintf("%s: %s", [f.nome, comum.descricao_atores(lista)])
}))

algum(lista, campo) if {
	some f in lista
	f[campo] == true
}
