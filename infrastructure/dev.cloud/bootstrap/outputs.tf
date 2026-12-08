output "aws_region" {
  description = "Região em que o bootstrap foi aplicado."
  value       = var.aws_region
}

output "state_bucket" {
  description = "Bucket do state. Grave em TF_STATE_BUCKET."
  value       = aws_s3_bucket.state.bucket
}

output "state_kms_key_arn" {
  description = "Chave KMS do state. Grave em TF_STATE_KMS_KEY_ID."
  value       = aws_kms_key.state.arn
}

output "plan_role_arn" {
  value = aws_iam_role.plan.arn
}

output "apply_role_arn" {
  value = aws_iam_role.apply.arn
}

output "deploy_role_arn" {
  value = aws_iam_role.deploy.arn
}

output "github_oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.github.arn
}
