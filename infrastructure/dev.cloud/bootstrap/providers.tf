provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "constrsw"
      Environment = "dev.cloud"
      ManagedBy   = "terraform"
      Stack       = "bootstrap"
    }
  }
}
