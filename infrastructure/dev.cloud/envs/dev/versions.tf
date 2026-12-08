terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.96.0"
    }
  }

  backend "s3" {
    key          = "constrsw/dev.cloud/terraform.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}
