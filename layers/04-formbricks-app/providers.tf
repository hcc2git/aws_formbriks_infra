terraform {
  required_version = ">= 1.0.0"

  backend "s3" {
    bucket  = "awsa-iac-state-nodelete"
    key     = "state_files/hc-formbricks/04-app/terraform.tfstate"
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
  assume_role {
    role_arn = "arn:aws:iam::809849146057:role/TerraformExecutionRole"
  }
}

# IMPORT EVERYTHING
data "terraform_remote_state" "networking" {
  backend = "s3"
  config = {
    bucket = "awsa-iac-state-nodelete"
    key    = "state_files/hc-formbricks/01-networking/terraform.tfstate"
    region = "eu-north-1"
  }
}

data "terraform_remote_state" "compute" {
  backend = "s3"
  config = {
    bucket = "awsa-iac-state-nodelete"
    key    = "state_files/hc-formbricks/02-compute-cluster/terraform.tfstate"
    region = "eu-north-1"
  }
}

data "terraform_remote_state" "data" {
  backend = "s3"
  config = {
    bucket = "awsa-iac-state-nodelete"
    key    = "state_files/hc-formbricks/03-data-tier/terraform.tfstate"
    region = "eu-north-1"
  }
}
