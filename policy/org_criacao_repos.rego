# GOV-ORG-003: criação de repositórios fica com os administradores (quando a camada não libera).
package hermes.checagens.org_criacao_repos

import data.hermes.lib.comum

campos := {
	"members_can_create_repositories": "repositórios",
	"members_can_create_private_repositories": "repositórios privados",
	"members_can_create_internal_repositories": "repositórios internos",
	"members_can_create_public_repositories": "repositórios públicos",
}

restrito if object.get(comum.config_camada, "criacao_por_membros", false) == false

achados contains {"alvo": comum.alvo_org, "mensagem": comum.nao_verificavel(sprintf("se membros podem criar %s", [descricao]))} if {
	restrito
	some campo, descricao in campos
	object.get(input.org, campo, null) == null
}

achados contains {"alvo": comum.alvo_org, "mensagem": sprintf("membros podem criar %s; nesta camada só administradores criam", [descricao])} if {
	restrito
	some campo, descricao in campos
	input.org[campo] == true
}
