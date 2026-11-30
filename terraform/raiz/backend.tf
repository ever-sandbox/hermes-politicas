# Backend local, com o caminho do state informado no init (fora deste repositório):
#
#   terraform -chdir=terraform/raiz init -backend-config="path=<pasta-privada>/terraform.tfstate"
#
# O state guarda dados da org (inclusive o e-mail de cobrança): nunca o versione.
# Sem -backend-config, o state fica em terraform/raiz/terraform.tfstate (ignorado pelo git).
terraform {
  backend "local" {}
}

# Para times, prefira um backend remoto com trava (lock). Exemplo com S3:
#
# terraform {
#   backend "s3" {
#     bucket       = "acme-terraform-state"
#     key          = "github/acme/politicas.tfstate"
#     region       = "us-east-1"
#     encrypt      = true
#     use_lockfile = true # trava nativa do S3 (Terraform >= 1.10)
#   }
# }
#
# Alternativas com trava: backend "azurerm" (lease do blob), "gcs" ou HCP Terraform (cloud {}).
