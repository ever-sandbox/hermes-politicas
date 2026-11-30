# GOV-REPO-001: nome do repositório no padrão <vertical>-<produto>-<componente>.
package hermes.checagens.repo_nome

import data.hermes.lib.comum

verticais := {v | some v in object.get(comum.parametros, "verticais", [])}

maximo := object.get(comum.parametros, "nome_repo_max", 64)

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": "nome fora do padrão: use só letras minúsculas, números e hífens (ex.: vendas-loja-api)"} if {
	some repo in comum.repos_auditados
	not regex.match(`^[a-z0-9]+(-[a-z0-9]+)*$`, repo.nome)
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": sprintf("nome com %d caracteres; o máximo é %d", [count(repo.nome), maximo])} if {
	some repo in comum.repos_auditados
	count(repo.nome) > maximo
}

achados contains {"alvo": comum.alvo_repo(repo), "mensagem": msg} if {
	some repo in comum.repos_auditados
	not split(repo.nome, "-")[0] in verticais
	msg := sprintf("nome deve começar pela vertical (%s), no padrão <vertical>-<produto>-<componente>", [concat(", ", sort(verticais))])
}
