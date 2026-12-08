terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = ">= 5.96.0"
      configuration_aliases = [aws.us_east_1]
    }
  }
}
