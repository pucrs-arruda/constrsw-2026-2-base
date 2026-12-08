variable "aws_region" {
  description = "Região do projeto, confirmada como us-east-2."
  type        = string
  default     = "us-east-2"

  validation {
    condition     = var.aws_region == "us-east-2"
    error_message = "A região do projeto é us-east-2."
  }
}

variable "github_repository" {
  description = "Repositório base no GitHub (owner/nome) autorizado a assumir os papéis OIDC."
  type        = string
  default     = "pucrs-arruda/constrsw-2026-2-base"
}

variable "github_environment" {
  description = "Environment do GitHub que protege apply e rollout."
  type        = string
  default     = "dev.cloud"
}
