variable "name" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "cloudfront_domain" {
  description = "Domínio público opcional. Vazio usa o certificado padrão do CloudFront. Com domínio, o certificado ACM nasce em us-east-1."
  type        = string
  default     = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
