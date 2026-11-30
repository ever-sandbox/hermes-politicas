terraform {
  # O CI usa exatamente 1.17.2 (veja .github/workflows/ci.yml).
  required_version = "~> 1.17.2"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }
  }
}
