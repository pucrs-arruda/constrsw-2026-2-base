output "distribution_id" {
  value = aws_cloudfront_distribution.this.id
}

output "distribution_domain_name" {
  value = aws_cloudfront_distribution.this.domain_name
}

output "spa_bucket" {
  value = aws_s3_bucket.spa.bucket
}

output "certificate_arn" {
  value = try(aws_acm_certificate.cloudfront[0].arn, null)
}

output "certificate_validation_records" {
  value = try(aws_acm_certificate.cloudfront[0].domain_validation_options, [])
}

output "alb_parameter_name" {
  value = aws_ssm_parameter.alb_dns.name
}
