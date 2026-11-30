# Dados de teste compartilhados (só usados pelos *_test.rego).
package hermes.testes.fixtures

parametros := {
	"camada": "green",
	"camadas": {
		"green": {"permissao_base": "read", "visibilidades": ["internal", "private"], "criacao_por_membros": false, "dias_sem_push": 365},
		"sandbox": {"permissao_base": "none", "visibilidades": ["internal", "private"], "criacao_por_membros": true, "dias_sem_push": 180},
		"archive": {"permissao_base": "none", "visibilidades": ["private"], "criacao_por_membros": false, "arquivados": true},
	},
	"verticais": ["vendas", "logistica", "cross"],
	"nome_repo_max": 30,
	"papeis_time": ["devs", "maintainers", "admins", "reviewers"],
	"max_owners": 2,
	"branch_padrao": "main",
	"aprovacoes_minimas": 1,
	"checks_obrigatorios": [],
	"prefixos_branch": ["main", "feature/", "fix/", "hotfix/", "release/"],
	"ambientes_producao": ["prod", "production", "producao"],
	"excecoes_repos": [".github"],
}

org := {
	"login": "acme",
	"default_repository_permission": "read",
	"members_can_create_repositories": false,
	"members_can_create_private_repositories": false,
	"members_can_create_internal_repositories": false,
	"members_can_create_public_repositories": false,
	"members_can_fork_private_repositories": false,
	"owners": ["ana", "bia"],
	"actions": {
		"default_workflow_permissions": "read",
		"can_approve_pull_request_reviews": false,
		"allowed_actions": "selected",
		"sha_pinning_required": null,
	},
}

# Um repositório que cumpre todas as checagens.
repo_ok := {
	"nome": "vendas-loja-api",
	"visibilidade": "private",
	"arquivado": false,
	"vazio": false,
	"descricao": "API da loja",
	"branch_padrao": "main",
	"pushed_at": "2026-11-20T10:00:00Z",
	"arquivos": {"readme": true, "codeowners": true, "gitignore": true},
	"colaboradores_diretos": [],
	"branches": ["main", "feature/x"],
	"regras_branch_padrao": {
		"pr_obrigatorio": true,
		"aprovacoes": 1,
		"code_owners": false,
		"descarta_aprovacoes": true,
		"conversas_resolvidas": false,
		"bloqueia_force_push": true,
		"bloqueia_exclusao": true,
		"checks_obrigatorios": ["Hermes CI"],
	},
	"workflows": [{"caminho": ".github/workflows/ci.yml", "usos": [
		"actions/checkout@11d5960a326750d5838078e36cf38b85af677262",
		"./.github/actions/x",
		"acme/eng/.github/workflows/ci.yml@hermes/v1.0.0",
	]}],
	"environments": [{"nome": "prod", "revisores": 1}],
	"seguranca": {
		"secret_scanning": true,
		"push_protection": true,
		"dependabot_alerts": true,
		"dependabot_security_updates": true,
	},
}

# Estado com uma org e um repositório que cumprem tudo.
estado(repos) := {
	"version": 1,
	"coletado_em": "2026-11-30T12:00:00Z",
	"org": org,
	"times": [{"slug": "vendas-loja-devs", "nome": "vendas-loja-devs"}],
	"pacotes": [{"nome": "loja-api", "tipo": "container", "visibilidade": "private", "repositorio": "vendas-loja-api"}],
	"repos": repos,
}

# Repositório conforme com alguns campos trocados.
repo_com(mudancas) := object.union(repo_ok, mudancas)

# Estado conforme com campos da org trocados.
estado_org(mudancas) := object.union(estado([repo_ok]), {"org": object.union(org, mudancas)})

regras_com(mudancas) := object.union(repo_ok.regras_branch_padrao, mudancas)
