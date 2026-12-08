variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "cluster_security_group_id" {
  type = string
}

variable "kms_key_arn" {
  type = string
}

variable "aurora_engine_version" {
  description = "Versão do Aurora PostgreSQL. Auto-pause exige uma versão com Serverless v2 min_capacity 0."
  type        = string
  default     = "16.6"
}

variable "aurora_auto_pause" {
  description = "Liga auto-pause (min_capacity 0) quando a versão do motor permitir."
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
