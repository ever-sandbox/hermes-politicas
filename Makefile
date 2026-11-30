# Comandos locais. Precisa do OPA 1.x no PATH (ou OPA=/caminho/opa) e, para "esquemas", do uv.
OPA ?= opa
CHECK_JSONSCHEMA ?= uvx check-jsonschema==0.39.0

.PHONY: tudo fmt check test exemplo esquemas

tudo: fmt check test exemplo esquemas

fmt:
	$(OPA) fmt --fail --diff policy

check:
	$(OPA) check --strict policy

test:
	$(OPA) test policy -v

exemplo:
	$(OPA) eval --format raw -d policy -d exemplos/acme/catalogo.yml -i exemplos/acme/estado.json 'data.hermes.politicas.relatorio' > exemplos/acme/conformidade.json

esquemas:
	$(CHECK_JSONSCHEMA) --check-metaschema schemas/catalogo.schema.json schemas/estado.schema.json schemas/conformidade.schema.json
	$(CHECK_JSONSCHEMA) --schemafile schemas/catalogo.schema.json exemplos/acme/catalogo.yml
	$(CHECK_JSONSCHEMA) --schemafile schemas/estado.schema.json exemplos/acme/estado.json
	$(CHECK_JSONSCHEMA) --schemafile schemas/conformidade.schema.json exemplos/acme/conformidade.json
