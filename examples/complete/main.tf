terraform {
  required_version = ">= 1.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.50"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "../../"

  name     = "example-prod"
  vpc_cidr = "10.20.0.0/16"
  azs      = ["us-east-1a", "us-east-1b", "us-east-1c"]

  # Prod gets one NAT gateway per AZ instead of the single shared one.
  single_nat_gateway = false

  enable_flow_logs         = true
  flow_logs_retention_days = 90

  tags = {
    Environment = "prod"
    ManagedBy   = "terraform"
    Repo        = "terraform-aws-vpc-baseline"
  }
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "nat_gateway_ids" {
  value = module.vpc.nat_gateway_ids
}
