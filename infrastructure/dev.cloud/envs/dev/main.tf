locals {
  name = "constrsw-dev"
  tags = {
    Project     = "constrsw"
    Environment = "dev.cloud"
    ManagedBy   = "terraform"
  }

  ecr_repositories = [
    "constrsw/oauth",
    "constrsw/api",
    "constrsw/employees",
    "constrsw/classes",
    "constrsw/courses",
    "constrsw/lessons",
    "constrsw/professors",
    "constrsw/reservations",
    "constrsw/resources",
    "constrsw/rooms",
    "constrsw/students",
    "constrsw/keycloak",
  ]
}

data "aws_iam_role" "apply" {
  name = "constrsw-dev-terraform-apply"
}

data "aws_iam_role" "deploy" {
  name = "constrsw-dev-deploy"
}

module "network" {
  source = "../../modules/network"

  name         = local.name
  cluster_name = local.name
  tags         = local.tags
}

module "kms" {
  source = "../../modules/kms"

  name = local.name
  tags = local.tags
}

module "eks" {
  source = "../../modules/eks"

  cluster_name       = local.name
  kubernetes_version = var.kubernetes_version
  vpc_id             = module.network.vpc_id
  subnet_ids         = concat(module.network.public_subnet_ids, module.network.private_subnet_ids)
  kms_key_arn        = module.kms.key_arn
  apply_role_arn     = data.aws_iam_role.apply.arn
  deploy_role_arn    = data.aws_iam_role.deploy.arn
  ecr_repositories   = local.ecr_repositories
  tags               = local.tags
}

module "data" {
  source = "../../modules/data"

  name                      = local.name
  vpc_id                    = module.network.vpc_id
  private_subnet_ids        = module.network.private_subnet_ids
  cluster_security_group_id = module.eks.cluster_security_group_id
  kms_key_arn               = module.kms.key_arn
  aurora_engine_version     = var.aurora_engine_version
  tags                      = local.tags
}

module "identity" {
  source = "../../modules/identity"

  name        = local.name
  kms_key_arn = module.kms.key_arn
  tags        = local.tags
}

module "edge" {
  source = "../../modules/edge"

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  name              = local.name
  kms_key_arn       = module.kms.key_arn
  cloudfront_domain = var.cloudfront_domain
  tags              = local.tags
}

module "observability" {
  source = "../../modules/observability"

  name            = local.name
  aws_region      = var.aws_region
  kms_key_arn     = module.kms.key_arn
  public_base_url = "https://${module.edge.distribution_domain_name}"
  tags            = local.tags
}
