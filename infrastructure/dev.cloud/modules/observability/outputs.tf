output "amp_workspace_arn" {
  value = aws_prometheus_workspace.this.arn
}

output "amp_remote_write_url" {
  value = "${aws_prometheus_workspace.this.prometheus_endpoint}api/v1/remote_write"
}

output "grafana_endpoint" {
  value = aws_grafana_workspace.this.endpoint
}

output "adot_role_arn" {
  value = aws_iam_role.adot.arn
}

output "log_group_name" {
  value = aws_cloudwatch_log_group.apps.name
}

output "xray_group_name" {
  value = aws_xray_group.this.group_name
}
