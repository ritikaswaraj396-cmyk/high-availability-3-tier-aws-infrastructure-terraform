terraform {
  backend "s3" {
    bucket       = "ritika-3tier-terraform-state"
    key          = "aws-3tier/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-south-1"
}