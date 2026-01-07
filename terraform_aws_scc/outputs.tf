#=============================================================================
# Output Values
#=============================================================================

#-----------------------------------------------------------------------------
# VPC Outputs
#-----------------------------------------------------------------------------

output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc.private_subnet_ids
}

output "nat_gateway_ip" {
  description = "Elastic IP of the NAT Gateway"
  value       = module.vpc.nat_gateway_ip
}

#-----------------------------------------------------------------------------
# Security Group Outputs
#-----------------------------------------------------------------------------

output "alb_security_group_id" {
  description = "ID of the ALB security group"
  value       = module.security.alb_security_group_id
}

output "security_group_ids" {
  description = "Map of all security group IDs by team"
  value = {
    alb             = module.security.alb_security_group_id
    sales           = module.security.sales_security_group_id
    compliance      = module.security.compliance_security_group_id
    dtransformation = module.security.dtransformation_security_group_id
    devops          = module.security.devops_security_group_id
    redteam         = module.security.redteam_security_group_id
    administrative  = module.security.administrative_security_group_id
  }
}

#-----------------------------------------------------------------------------
# IAM Outputs
#-----------------------------------------------------------------------------

output "iam_group_names" {
  description = "Names of IAM groups by team"
  value = {
    sales           = module.iam.sales_group_name
    compliance      = module.iam.compliance_group_name
    dtransformation = module.iam.dtransformation_group_name
    devops          = module.iam.devops_group_name
    redteam         = module.iam.redteam_group_name
    administrative  = module.iam.administrative_group_name
  }
}

output "ec2_instance_role_arn" {
  description = "ARN of the EC2 instance role"
  value       = module.iam.ec2_instance_role_arn
}

#-----------------------------------------------------------------------------
# Storage Outputs
#-----------------------------------------------------------------------------

output "customer_data_bucket_name" {
  description = "Name of the customer data S3 bucket"
  value       = module.storage.customer_data_bucket_name
}

output "customer_data_bucket_arn" {
  description = "ARN of the customer data S3 bucket"
  value       = module.storage.customer_data_bucket_arn
}

output "logs_bucket_name" {
  description = "Name of the logs S3 bucket"
  value       = module.storage.logs_bucket_name
}

output "kms_key_arn" {
  description = "ARN of the KMS key for S3 encryption"
  value       = module.storage.kms_key_arn
}

#-----------------------------------------------------------------------------
# Compute Outputs
#-----------------------------------------------------------------------------

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.compute.alb_dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = module.compute.alb_zone_id
}

output "autoscaling_group_name" {
  description = "Name of the Auto Scaling Group"
  value       = module.compute.autoscaling_group_name
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = module.compute.target_group_arn
}

#-----------------------------------------------------------------------------
# Summary Output
#-----------------------------------------------------------------------------

output "deployment_summary" {
  description = "Summary of the deployment"
  value = <<-EOT

    ============================================================
    Secure Cloud Computing - Portfolio 2 Deployment Summary
    ============================================================

    VPC ID:              ${module.vpc.vpc_id}
    Region:              ${var.aws_region}
    Environment:         ${var.environment}

    ALB DNS Name:        ${module.compute.alb_dns_name}

    S3 Bucket:           ${module.storage.customer_data_bucket_name}

    Auto Scaling Group:  ${module.compute.autoscaling_group_name}
      - Min Size:        ${var.asg_min_size}
      - Max Size:        ${var.asg_max_size}
      - Desired:         ${var.asg_desired_capacity}

    Access the application at:
    http://${module.compute.alb_dns_name}

    ============================================================
  EOT
}
