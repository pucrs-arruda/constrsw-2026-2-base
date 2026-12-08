data "aws_caller_identity" "current" {}

data "archive_file" "canary" {
  type        = "zip"
  output_path = "${path.module}/.build/canary.zip"

  source {
    content  = file("${path.module}/canary/index.js")
    filename = "nodejs/node_modules/index.js"
  }
}

locals {
  canaries = {
    spa   = "/"
    oauth = "/oauth/health"
    bff   = "/bff/health"
  }
}

resource "aws_prometheus_workspace" "this" {
  alias = var.name
  tags  = var.tags
}

resource "aws_xray_group" "this" {
  group_name        = var.name
  filter_expression = "responsetime >= 0"
  tags              = var.tags
}

resource "aws_cloudwatch_log_group" "apps" {
  name              = "/constrsw/dev/apps"
  retention_in_days = 14
  kms_key_id        = var.kms_key_arn
  tags              = var.tags
}

data "aws_iam_policy_document" "grafana_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["grafana.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }

    condition {
      test     = "StringLike"
      variable = "aws:SourceArn"
      values   = ["arn:aws:grafana:${var.aws_region}:${data.aws_caller_identity.current.account_id}:/workspaces/*"]
    }
  }
}

resource "aws_iam_role" "grafana" {
  name               = "${var.name}-grafana"
  assume_role_policy = data.aws_iam_policy_document.grafana_trust.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "grafana" {
  name = "read-telemetry"
  role = aws_iam_role.grafana.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "aps:QueryMetrics",
          "aps:GetSeries",
          "aps:GetLabels",
          "aps:GetMetricMetadata",
          "aps:ListWorkspaces",
        ]
        Resource = aws_prometheus_workspace.this.arn
      },
      {
        Effect   = "Allow"
        Action   = ["xray:Get*", "xray:BatchGet*"]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:DescribeLogGroups",
          "logs:GetLogEvents",
          "logs:FilterLogEvents",
          "logs:StartQuery",
          "logs:StopQuery",
          "logs:GetQueryResults",
        ]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = ["cloudwatch:GetMetricData", "cloudwatch:ListMetrics"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_grafana_workspace" "this" {
  name                     = var.name
  account_access_type      = "CURRENT_ACCOUNT"
  authentication_providers = ["AWS_SSO"]
  permission_type          = "CUSTOMER_MANAGED"
  data_sources             = ["PROMETHEUS", "XRAY", "CLOUDWATCH"]
  role_arn                 = aws_iam_role.grafana.arn
  tags                     = var.tags
}

data "aws_iam_policy_document" "adot_trust" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "adot" {
  name               = "${var.name}-adot"
  assume_role_policy = data.aws_iam_policy_document.adot_trust.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "adot" {
  name = "export-telemetry"
  role = aws_iam_role.adot.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["aps:RemoteWrite"]
        Resource = aws_prometheus_workspace.this.arn
      },
      {
        Effect = "Allow"
        Action = [
          "xray:PutTraceSegments",
          "xray:PutTelemetryRecords",
          "xray:GetSamplingRules",
          "xray:GetSamplingTargets",
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:DescribeLogStreams",
          "logs:PutLogEvents",
        ]
        Resource = "${aws_cloudwatch_log_group.apps.arn}:*"
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey",
        ]
        Resource = var.kms_key_arn
      }
    ]
  })
}

resource "aws_s3_bucket" "canaries" {
  bucket = "${var.name}-canaries-${data.aws_caller_identity.current.account_id}"
  tags   = var.tags
}

resource "aws_s3_bucket_public_access_block" "canaries" {
  bucket                  = aws_s3_bucket.canaries.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "canaries" {
  bucket = aws_s3_bucket.canaries.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
    bucket_key_enabled = true
  }
}

data "aws_iam_policy_document" "canary_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "canary" {
  name               = "${var.name}-canary"
  assume_role_policy = data.aws_iam_policy_document.canary_trust.json
  tags               = var.tags
}

resource "aws_iam_role_policy" "canary" {
  name = "publish-artifacts"
  role = aws_iam_role.canary.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:GetBucketLocation",
          "s3:ListBucket",
        ]
        Resource = [
          aws_s3_bucket.canaries.arn,
          "${aws_s3_bucket.canaries.arn}/*",
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
        ]
        Resource = "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/lambda/cwsyn-*"
      },
      {
        Effect   = "Allow"
        Action   = ["cloudwatch:PutMetricData"]
        Resource = "*"
        Condition = {
          StringEquals = {
            "cloudwatch:namespace" = "CloudWatchSynthetics"
          }
        }
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey",
        ]
        Resource = var.kms_key_arn
      }
    ]
  })
}

resource "aws_synthetics_canary" "public" {
  for_each             = local.canaries
  name                 = "${var.name}-${each.key}"
  artifact_s3_location = "s3://${aws_s3_bucket.canaries.bucket}/${each.key}/"
  execution_role_arn   = aws_iam_role.canary.arn
  runtime_version      = var.synthetics_runtime
  handler              = "index.handler"
  zip_file             = data.archive_file.canary.output_path
  start_canary         = true

  run_config {
    timeout_in_seconds = 60
    environment_variables = {
      TARGET_URL = "${var.public_base_url}${each.value}"
    }
  }

  schedule {
    expression = "rate(5 minutes)"
  }

  tags = var.tags

  depends_on = [aws_iam_role_policy.canary]
}
