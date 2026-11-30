variable "push_protection" {
  description = "Liga também o push protection (bloqueia o push que traz um segredo). A regra pede true."
  type        = bool
  default     = true

  validation {
    condition     = var.push_protection
    error_message = "GOV-SEC-001 pede secret scanning e push protection ligados."
  }
}
