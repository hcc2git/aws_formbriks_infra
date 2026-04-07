data "terraform_remote_state" "networking" {
  backend = "s3"
  config = {
    bucket = "hc-terraform-state-809849146057"
    key    = "layers/01-networking/terraform.tfstate"
    region = "eu-north-1"
  }
}
