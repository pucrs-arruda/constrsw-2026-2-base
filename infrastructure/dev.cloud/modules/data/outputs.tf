output "aurora_endpoint" {
  value = aws_rds_cluster.aurora.endpoint
}

output "aurora_master_secret_arn" {
  value = aws_secretsmanager_secret.aurora_master.arn
}

output "database_secret_arns" {
  value = { for name, secret in aws_secretsmanager_secret.database : name => secret.arn }
}

output "docdb_endpoint" {
  value = aws_docdb_cluster.this.endpoint
}

output "docdb_secret_arn" {
  value = aws_secretsmanager_secret.docdb.arn
}

output "postgres_databases" {
  value = local.postgres_databases
}

output "keycloak_admin_secret_arn" {
  value = aws_secretsmanager_secret.keycloak_admin.arn
}
