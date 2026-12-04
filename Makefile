# Comandos locais. Precisa do OPA 1.x no PATH (ou OPA=/caminho/opa) e, para "esquemas", do uv.
# Para os alvos de Terraform: terraform 1.17.x e tflint (ou TERRAFORM=/caminho, TFLINT=/caminho).
OPA ?= opa
CHECK_JSONSCHEMA ?= uvx check-jsonschema==0.39.0
TERRAFORM ?= terraform
TFLINT ?= tflint
TF_DIRS := $(sort $(wildcard terraform/modulos/*/) $(wildcard terraform/compartilhados/*/)) terraform/raiz/

.PHONY: tudo fmt check test exemplo tfvars-exemplo esquemas terraform tf-fmt tf-validate tf-test tf-lint

tudo: fmt check test exemplo tfvars-exemplo esquemas terraform

fmt:
	$(OPA) fmt --fail --diff policy

check:
	$(OPA) check --strict policy

test:
	$(OPA) test policy -v

exemplo:
	$(OPA) eval --format raw -d policy -d exemplos/acme/catalogo.yml -i exemplos/acme/estado.json 'data.hermes.politicas.relatorio' > exemplos/acme/conformidade.json

# Gera o terraform.tfvars.json de exemplo a partir do catálogo da acme.
tfvars-exemplo:
	echo '{"organizacao": "acme"}' | $(OPA) eval --format raw --stdin-input -d policy -d exemplos/acme/catalogo.yml 'data.hermes.terraform.tfvars_json' > exemplos/acme/terraform.tfvars.json

esquemas:
	$(CHECK_JSONSCHEMA) --check-metaschema schemas/catalogo.schema.json schemas/estado.schema.json schemas/conformidade.schema.json
	$(CHECK_JSONSCHEMA) --schemafile schemas/catalogo.schema.json exemplos/acme/catalogo.yml
	$(CHECK_JSONSCHEMA) --schemafile schemas/estado.schema.json exemplos/acme/estado.json
	$(CHECK_JSONSCHEMA) --schemafile schemas/conformidade.schema.json exemplos/acme/conformidade.json

terraform: tf-fmt tf-validate tf-test tf-lint

tf-fmt:
	$(TERRAFORM) fmt -check -recursive -diff terraform

# init sem backend e validate em cada módulo e na raiz (não fala com o GitHub).
tf-validate:
	@set -e; for d in $(TF_DIRS); do \
		echo "== $$d"; \
		$(TERRAFORM) -chdir=$$d init -backend=false -input=false -no-color > /dev/null; \
		$(TERRAFORM) -chdir=$$d validate -no-color; \
	done

# Testes da composição com o provider simulado (mock_provider).
tf-test:
	$(TERRAFORM) -chdir=terraform/raiz test -no-color -var-file=../../exemplos/acme/terraform.tfvars.json
	@echo "== simulação: o apply (simulado) tem de ser recusado por cada um dos 6 recursos"
	@saida=$$($(TERRAFORM) -chdir=terraform/raiz test -no-color -test-directory=tests-recusa -var-file=../../exemplos/acme/terraform.tfvars.json 2>&1) \
		&& { echo "$$saida"; echo "ERRO: a simulação foi aplicada"; exit 1; } \
		|| [ "$$(echo "$$saida" | grep -c 'var.trava is')" -eq 6 ] || { echo "$$saida"; exit 1; }

tf-lint:
	$(TFLINT) --chdir=terraform --recursive --config=$(CURDIR)/terraform/.tflint.hcl
