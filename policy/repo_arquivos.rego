# GOV-REPO-003: todo repositório tem README, CODEOWNERS, .gitignore e descrição.
package hermes.checagens.repo_arquivos

import data.hermes.lib.comum

arquivos := {
	"readme": "README",
	"codeowners": "CODEOWNERS",
	"gitignore": ".gitignore",
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel("os arquivos obrigatórios")} if {
	some repo in comum.repos_auditados
	object.get(repo, "arquivos", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": comum.nao_verificavel(sprintf("se existe %s", [nome]))} if {
	some repo in comum.repos_auditados
	is_object(repo.arquivos)
	some chave, nome in arquivos
	object.get(repo.arquivos, chave, null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf("falta o arquivo %s", [nome])} if {
	some repo in comum.repos_auditados
	some chave, nome in arquivos
	repo.arquivos[chave] == false
}

# Na API do GitHub, descrição ausente vem como null: aqui isso conta como "sem descrição".
achados contains {"alvo": comum.alvo_repo(repo), "mensagem": "falta a descrição do repositório"} if {
	some repo in comum.repos_auditados
	object.get(repo, "descricao", null) == null
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": "falta a descrição do repositório"} if {
	some repo in comum.repos_auditados
	is_string(repo.descricao)
	trim_space(repo.descricao) == ""
}
