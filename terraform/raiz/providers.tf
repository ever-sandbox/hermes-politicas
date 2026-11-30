# O token vem da variável de ambiente GITHUB_TOKEN (nunca de arquivo).
# Precisa ser de um owner da org (escopo admin:org; para os rulesets, também repo).
provider "github" {
  owner = var.organizacao
}
