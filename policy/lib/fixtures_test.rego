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
	"plano": "team",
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

# Ruleset que cumpre tudo, sem bypass.
fonte_ok := {
	"origem": "ruleset",
	"nome": "hermes-main",
	"bypass": [],
	"pr_obrigatorio": true,
	"aprovacoes": 1,
	"code_owners": false,
	"descarta_aprovacoes": true,
	"conversas_resolvidas": false,
	"bloqueia_force_push": true,
	"bloqueia_exclusao": true,
	"checks": [{"contexto": "Hermes CI", "app_id": null}],
}

# Repositório conforme em que as regras da branch vêm destas fontes.
repo_fontes(fontes) := repo_com({"regras_branch_padrao": regras_com({"fontes": fontes})})

fonte_com(mudancas) := object.union(fonte_ok, mudancas)

admin := {"tipo": "OrganizationAdmin", "id": null, "modo": "always"}

robo := {"tipo": "Integration", "id": 7, "modo": "always"}

prod_ok := {"nome": "prod", "revisores": 1, "impede_autoaprovacao": true, "admins_podem_pular": false}

# Tag do engine protegida, usada em workflow reutilizável.
referencia_ok := {
	"alvo": "acme/eng",
	"ref": "hermes/v1.0.0",
	"tipo": "tag",
	"protecoes": [{"nome": "hermes-tags", "regras": ["deletion", "update"], "bypass": []}],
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
		"fontes": [fonte_ok],
		"fontes_nao_lidas": [],
	},
	"workflows": [{"caminho": ".github/workflows/ci.yml", "usos": [
		"actions/checkout@11d5960a326750d5838078e36cf38b85af677262",
		"./.github/actions/x",
		"acme/eng/.github/workflows/ci.yml@hermes/v1.0.0",
	]}],
	"actions": [{"caminho": ".github/actions/x/action.yml", "usos": []}],
	"environments": [prod_ok],
	"seguranca": {
		"secret_scanning": true,
		"push_protection": true,
		"dependabot_alerts": true,
		"dependabot_security_updates": true,
	},
}

# Estado com uma org e um repositório que cumprem tudo.
estado(repos) := {
	"version": 2,
	"coletado_em": "2026-11-30T12:00:00Z",
	"coleta": {"repos_total": count(repos), "repos_coletados": count(repos), "visao_de_administrador": true, "pacotes_nao_lidos": []},
	"org": org,
	"times": [{"slug": "vendas-loja-devs", "nome": "vendas-loja-devs"}],
	"pacotes": [{"nome": "loja-api", "tipo": "container", "visibilidade": "private", "repositorio": "vendas-loja-api"}],
	"repos": repos,
	"referencias": [referencia_ok],
}

# O mesmo estado, na version 1 (sem coleta, fontes, actions e referencias).
estado_v1(repos) := object.union(
	json.remove(estado(repos), ["coleta", "referencias"]),
	{"version": 1, "repos": [json.remove(r, ["actions", "regras_branch_padrao/fontes", "regras_branch_padrao/fontes_nao_lidas"]) | some r in repos]},
)

# Coleta que viu só parte dos repositórios.
estado_parcial(repos, total) := object.union(estado(repos), {"coleta": {"repos_total": total, "repos_coletados": count(repos)}})

# Repositório conforme com alguns campos trocados.
repo_com(mudancas) := object.union(repo_ok, mudancas)

# Estado conforme com campos da org trocados.
estado_org(mudancas) := object.union(estado([repo_ok]), {"org": object.union(org, mudancas)})

regras_com(mudancas) := object.union(repo_ok.regras_branch_padrao, mudancas)
