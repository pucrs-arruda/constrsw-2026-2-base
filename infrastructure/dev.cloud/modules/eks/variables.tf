variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.35"
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Sub-redes públicas e privadas usadas pelo cluster e pelo ALB."
  type        = list(string)
}

variable "kms_key_arn" {
  type = string
}

variable "apply_role_arn" {
  type = string
}

variable "deploy_role_arn" {
  type = string
}

variable "ecr_repositories" {
  type = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
