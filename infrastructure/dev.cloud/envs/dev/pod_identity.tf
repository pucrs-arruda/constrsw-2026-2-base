data "aws_iam_policy_document" "pods" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

locals {
  app_secret_arns = merge(
    {
      oauth     = module.identity.oauth_client_secret_arn
      employees = module.data.docdb_secret_arn
    },
    module.data.database_secret_arns,
  )
}

resource "aws_iam_role" "app" {
  for_each           = local.app_secret_arns
  name               = "${local.name}-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.pods.json
  tags               = local.tags
}

resource "aws_iam_role_policy" "app" {
  for_each = local.app_secret_arns
  name     = "read-secret"
  role     = aws_iam_role.app[each.key].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
        Resource = each.key == "keycloak" ? [each.value, module.data.keycloak_admin_secret_arn] : [each.value]
      },
      {
        Effect   = "Allow"
        Action   = ["kms:Decrypt", "kms:DescribeKey"]
        Resource = module.kms.key_arn
      }
    ]
  })
}

resource "aws_eks_pod_identity_association" "app" {
  for_each        = local.app_secret_arns
  cluster_name    = module.eks.cluster_name
  namespace       = "constrsw"
  service_account = each.key
  role_arn        = aws_iam_role.app[each.key].arn
}

resource "aws_iam_role" "aurora_bootstrap" {
  name               = "${local.name}-aurora-bootstrap"
  assume_role_policy = data.aws_iam_policy_document.pods.json
  tags               = local.tags
}

resource "aws_iam_role_policy" "aurora_bootstrap" {
  name = "read-database-secrets"
  role = aws_iam_role.aurora_bootstrap.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["secretsmanager:GetSecretValue", "secretsmanager:DescribeSecret"]
        Resource = concat(
          [module.data.aurora_master_secret_arn],
          values(module.data.database_secret_arns),
        )
      },
      {
        Effect   = "Allow"
        Action   = ["kms:Decrypt", "kms:DescribeKey"]
        Resource = module.kms.key_arn
      }
    ]
  })
}

resource "aws_eks_pod_identity_association" "aurora_bootstrap" {
  cluster_name    = module.eks.cluster_name
  namespace       = "constrsw"
  service_account = "aurora-bootstrap"
  role_arn        = aws_iam_role.aurora_bootstrap.arn
}

resource "aws_eks_pod_identity_association" "adot" {
  cluster_name    = module.eks.cluster_name
  namespace       = "observability"
  service_account = "adot-collector"
  role_arn        = module.observability.adot_role_arn
}
