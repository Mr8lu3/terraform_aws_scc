#=============================================================================
# IAM Module - Outputs
#=============================================================================

# Group Names
output "sales_group_name" {
  description = "Name of the SalesTeam IAM group"
  value       = aws_iam_group.sales.name
}

output "compliance_group_name" {
  description = "Name of the ComplianceTeam IAM group"
  value       = aws_iam_group.compliance.name
}

output "dtransformation_group_name" {
  description = "Name of the DTransformationTeam IAM group"
  value       = aws_iam_group.dtransformation.name
}

output "devops_group_name" {
  description = "Name of the DevOpsTeam IAM group"
  value       = aws_iam_group.devops.name
}

output "redteam_group_name" {
  description = "Name of the RedTeam IAM group"
  value       = aws_iam_group.redteam.name
}

output "administrative_group_name" {
  description = "Name of the AdministrativeTeam IAM group"
  value       = aws_iam_group.administrative.name
}

# Group ARNs
output "sales_group_arn" {
  description = "ARN of the SalesTeam IAM group"
  value       = aws_iam_group.sales.arn
}

output "compliance_group_arn" {
  description = "ARN of the ComplianceTeam IAM group"
  value       = aws_iam_group.compliance.arn
}

output "dtransformation_group_arn" {
  description = "ARN of the DTransformationTeam IAM group"
  value       = aws_iam_group.dtransformation.arn
}

output "devops_group_arn" {
  description = "ARN of the DevOpsTeam IAM group"
  value       = aws_iam_group.devops.arn
}

output "redteam_group_arn" {
  description = "ARN of the RedTeam IAM group"
  value       = aws_iam_group.redteam.arn
}

output "administrative_group_arn" {
  description = "ARN of the AdministrativeTeam IAM group"
  value       = aws_iam_group.administrative.arn
}

# Policy ARNs
output "sales_policy_arn" {
  description = "ARN of the SalesTeam IAM policy"
  value       = aws_iam_policy.sales.arn
}

output "compliance_policy_arn" {
  description = "ARN of the ComplianceTeam IAM policy"
  value       = aws_iam_policy.compliance.arn
}

output "dtransformation_policy_arn" {
  description = "ARN of the DTransformationTeam IAM policy"
  value       = aws_iam_policy.dtransformation.arn
}

output "devops_policy_arn" {
  description = "ARN of the DevOpsTeam IAM policy"
  value       = aws_iam_policy.devops.arn
}

output "redteam_policy_arn" {
  description = "ARN of the RedTeam IAM policy"
  value       = aws_iam_policy.redteam.arn
}

output "administrative_policy_arn" {
  description = "ARN of the AdministrativeTeam IAM policy"
  value       = aws_iam_policy.administrative.arn
}

# EC2 Instance Role
output "ec2_instance_role_arn" {
  description = "ARN of the EC2 instance role"
  value       = aws_iam_role.ec2_instance.arn
}

output "ec2_instance_role_name" {
  description = "Name of the EC2 instance role"
  value       = aws_iam_role.ec2_instance.name
}

output "ec2_instance_profile_arn" {
  description = "ARN of the EC2 instance profile"
  value       = aws_iam_instance_profile.ec2.arn
}

output "ec2_instance_profile_name" {
  description = "Name of the EC2 instance profile"
  value       = aws_iam_instance_profile.ec2.name
}
