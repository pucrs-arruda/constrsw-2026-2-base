output "aws_region" {
  value = var.aws_region
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "node_role_name" {
  value = module.eks.node_role_name
}

output "aurora_endpoint" {
  value = module.data.aurora_endpoint
}

output "docdb_endpoint" {
  value = module.data.docdb_endpoint
}

output "amp_remote_write_url" {
  value = module.observability.amp_remote_write_url
}

output "grafana_endpoint" {
  value = module.observability.grafana_endpoint
}

output "cloudfront_domain_name" {
  value = module.edge.distribution_domain_name
}

output "spa_bucket" {
  value = module.edge.spa_bucket
}

output "ecr_repository_urls" {
  value = module.eks.ecr_repository_urls
}
