output "oauth_client_secret_arn" {
  value = aws_secretsmanager_secret.oauth_client.arn
}
