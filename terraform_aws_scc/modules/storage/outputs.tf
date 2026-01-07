#=============================================================================
# Storage Module - Outputs
#=============================================================================

# Customer Data Bucket
output "customer_data_bucket_name" {
  description = "Name of the customer data S3 bucket"
  value       = aws_s3_bucket.customer_data.id
}

output "customer_data_bucket_arn" {
  description = "ARN of the customer data S3 bucket"
  value       = aws_s3_bucket.customer_data.arn
}

output "customer_data_bucket_domain_name" {
  description = "Domain name of the customer data S3 bucket"
  value       = aws_s3_bucket.customer_data.bucket_domain_name
}

# Logs Bucket
output "logs_bucket_name" {
  description = "Name of the logs S3 bucket"
  value       = aws_s3_bucket.logs.id
}

output "logs_bucket_arn" {
  description = "ARN of the logs S3 bucket"
  value       = aws_s3_bucket.logs.arn
}

# KMS Key
output "kms_key_id" {
  description = "ID of the KMS key"
  value       = aws_kms_key.s3.key_id
}

output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = aws_kms_key.s3.arn
}

output "kms_key_alias" {
  description = "Alias of the KMS key"
  value       = aws_kms_alias.s3.name
}
