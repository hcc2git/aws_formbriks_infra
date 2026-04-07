terraform {
  required_version = ">= 1.0.0"

  backend "s3" {
    bucket  = "awsa-iac-state-nodelete" # Your shared bucket
    key     = "state_files/hc-formbricks/01-networking/terraform.tfstate" # Your unique save file
    region  = "eu-north-1"
    profile = "PowerUserAccess-809849146057"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = "eu-north-1"
  profile = "PowerUserAccess-809849146057"

  # The Identity Switch
  assume_role {
    role_arn = "arn:aws:iam::809849146057:role/TerraformExecutionRole"
  }

  default_tags {
    tags = {
      Owner       = var.prefix
      Environment = var.environment
      Project     = "formbricks"
      ManagedBy   = "terraform"
    }
  }
}
