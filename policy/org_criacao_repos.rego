# GOV-ORG-003: criação de repositórios fica com os administradores (quando a camada não libera).
package hermes.checagens.org_criacao_repos

import data.hermes.lib.comum

# Só olha a org: não depende de a lista de repositórios estar completa.
usa_repos := false

campos := {
	"members_can_create_repositories": "repositórios",
	"members_can_create_private_repositories": "repositórios privados",
	"members_can_create_internal_repositories": "repositórios internos",
	"members_can_create_public_repositories": "repositórios públicos",
}

restrito if object.get(comum.config_camada, "criacao_por_membros", false) == false

achados contains comum.duvida(comum.alvo_org, sprintf("se membros podem criar %s", [descricao])) if {
	restrito
	some campo, descricao in campos
	not sem_internos(campo)
	object.get(input.org, campo, null) == null
}

achados contains {"alvo": comum.alvo_org, "mensagem": sprintf("membros podem criar %s; nesta camada só administradores criam", [descricao])} if {
	restrito
	some campo, descricao in campos
	input.org[campo] == true
}

# Repositório interno só existe em org de enterprise: fora dela a API não traz o campo.
sem_internos("members_can_create_internal_repositories") if {
	plano := object.get(input.org, "plano", null)
	is_string(plano)
	plano != "enterprise"
}
