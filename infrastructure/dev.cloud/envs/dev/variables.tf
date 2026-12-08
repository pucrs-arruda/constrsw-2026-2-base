variable "aws_region" {
  description = "Região do projeto, confirmada como us-east-2."
  type        = string
  default     = "us-east-2"

  validation {
    condition     = var.aws_region == "us-east-2"
    error_message = "A região do projeto é us-east-2."
  }
}

variable "kubernetes_version" {
  type    = string
  default = "1.35"
}

variable "cloudfront_domain" {
  description = "Domínio opcional do CloudFront. Vazio mantém o certificado padrão e não cria ACM."
  type        = string
  default     = ""
}

variable "aurora_engine_version" {
  type    = string
  default = "16.8"
}
