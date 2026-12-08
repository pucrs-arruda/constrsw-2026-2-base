variable "name" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "public_base_url" {
  description = "URL HTTPS do CloudFront, sem barra final."
  type        = string
}

variable "synthetics_runtime" {
  type    = string
  default = "syn-nodejs-puppeteer-19.1"
}

variable "tags" {
  type    = map(string)
  default = {}
}
