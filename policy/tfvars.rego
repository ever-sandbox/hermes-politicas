# Gera o terraform.tfvars.json da pasta terraform/raiz a partir do catálogo.
# Não é uma checagem: fica fora de data.hermes.checagens.
#
#   echo '{"organizacao": "acme"}' | opa eval --format raw --stdin-input \
#     -d policy -d catalogo.yml 'data.hermes.terraform.tfvars_json'
#
# input (opcional):
#   organizacao   login da org (o catálogo não guarda o login)
#   simular_alvo  true para somar modo.alvo a modo.atual (só para plan: o apply é recusado)
package hermes.terraform

import data.hermes.lib.comum

# Regras que têm módulo em terraform/modulos.
regras_com_modulo := {
	"GOV-ORG-002", "GOV-ORG-003", "GOV-ORG-004",
	"GOV-SEC-001", "GOV-SEC-002",
	"GOV-ACT-002", "GOV-ACT-003",
	"GOV-BR-001", "GOV-BR-002", "GOV-BR-003",
}

simular if input.simular_alvo == true

# A simulação soma o alvo ao que já está imposto: nunca tira uma regra (o que apagaria recursos).
vale_impor(regra) if regra.modo.atual == "impor"

vale_impor(regra) if {
	simular
	regra.modo.alvo == "impor"
}

impostas contains regra if {
	some regra in data.regras
	vale_impor(regra)
}

regras_impostas := {regra.id: {"titulo": regra.titulo, "nivel": regra.nivel} |
	some regra in impostas
	regra.id in regras_com_modulo
}

regras_impostas_sem_terraform := sort([regra.id |
	some regra in impostas
	not regra.id in regras_com_modulo
])

base := {
	"politica": {
		"codigo": data.politica.codigo,
		"versao": data.politica.versao,
	},
	"simulacao": simular,
	"regras_impostas": regras_impostas,
	"regras_impostas_sem_terraform": regras_impostas_sem_terraform,
	"camada": comum.camada,
	"permissao_base": object.get(comum.config_camada, "permissao_base", null),
	"criacao_por_membros": object.get(comum.config_camada, "criacao_por_membros", false),
	"visibilidades_permitidas": object.get(comum.config_camada, "visibilidades", []),
	"aprovacoes_minimas": object.get(comum.parametros, "aprovacoes_minimas", 1),
	"checks_obrigatorios": object.get(comum.parametros, "checks_obrigatorios", []),
	"checks_app": object.get(comum.parametros, "checks_app", {}),
	"repos_governados": object.get(comum.parametros, "repos_governados", []),
	"excecoes_por_regra": object.get(comum.parametros, "excecoes_por_regra", {}),
	"repos_excecao": object.get(comum.parametros, "excecoes_repos", []),
}

default simular := false

tfvars := object.union(base, {"organizacao": input.organizacao}) if {
	is_string(input.organizacao)
} else := base

# Mesmo conteúdo, já formatado para gravar em arquivo.
tfvars_json := json.marshal_with_options(tfvars, {"pretty": true, "indent": "  "})
