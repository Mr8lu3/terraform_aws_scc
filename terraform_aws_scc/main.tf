#=============================================================================
# Secure Cloud Computing - Portfolio 2
# AWS Infrastructure with Terraform
#
# Student: Ricky Marques
# Student ID: MAR23566571
# Module: CMP020X308A
#=============================================================================

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Uncomment for production - use S3 backend for state management
  # backend "s3" {
  #   bucket         = "scc-terraform-state-bucket"
  #   key            = "portfolio2/terraform.tfstate"
  #   region         = "us-east-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-state-lock"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Module      = "SCC-Portfolio2"
    }
  }
}

# Get current AWS account ID
data "aws_caller_identity" "current" {}

# Get available AZs
data "aws_availability_zones" "available" {
  state = "available"
}

#=============================================================================
# VPC Module - Networking Infrastructure
#=============================================================================
module "vpc" {
  source = "./modules/vpc"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = slice(data.aws_availability_zones.available.names, 0, 2)
  enable_nat_gateway   = var.enable_nat_gateway
  enable_flow_logs     = var.enable_flow_logs
}

#=============================================================================
# Security Module - Security Groups
#=============================================================================
module "security" {
  source = "./modules/security"

  project_name   = var.project_name
  environment    = var.environment
  vpc_id         = module.vpc.vpc_id
  vpc_cidr       = var.vpc_cidr
  admin_cidr_blocks = var.admin_cidr_blocks
}

#=============================================================================
# IAM Module - Users, Groups, Roles, Policies
#=============================================================================
module "iam" {
  source = "./modules/iam"

  project_name            = var.project_name
  environment             = var.environment
  customer_data_bucket_arn = module.storage.customer_data_bucket_arn
  logs_bucket_arn         = module.storage.logs_bucket_arn
  kms_key_arn             = module.storage.kms_key_arn
}

#=============================================================================
# Storage Module - S3 Buckets and KMS
#=============================================================================
module "storage" {
  source = "./modules/storage"

  project_name = var.project_name
  environment  = var.environment
  account_id   = data.aws_caller_identity.current.account_id
}

#=============================================================================
# Compute Module - EC2, ASG, ALB
#=============================================================================
module "compute" {
  source = "./modules/compute"

  project_name          = var.project_name
  environment           = var.environment
  vpc_id                = module.vpc.vpc_id
  public_subnet_ids     = module.vpc.public_subnet_ids
  private_subnet_ids    = module.vpc.private_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id
  sales_security_group_id = module.security.sales_security_group_id
  instance_type         = var.instance_type
  min_size              = var.asg_min_size
  max_size              = var.asg_max_size
  desired_capacity      = var.asg_desired_capacity
  ec2_instance_profile_name = module.iam.ec2_instance_profile_name
  customer_data_bucket_name = module.storage.customer_data_bucket_name
}
