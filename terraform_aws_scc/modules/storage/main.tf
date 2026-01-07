#=============================================================================
# Storage Module - S3 and KMS
# Secure Cloud Computing - Portfolio 2
#
# Security Features:
# - KMS encryption for S3 bucket
# - Bucket versioning enabled
# - Public access blocked
# - Access logging enabled
# - Lifecycle policies for cost optimization
#=============================================================================

#-----------------------------------------------------------------------------
# KMS Key for S3 Encryption
#-----------------------------------------------------------------------------

resource "aws_kms_key" "s3" {
  description             = "KMS key for S3 bucket encryption - ${var.project_name}"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = {
    Name    = "${var.project_name}-${var.environment}-s3-kms-key"
    Purpose = "S3 Encryption"
  }
}

resource "aws_kms_alias" "s3" {
  name          = "alias/${var.project_name}-${var.environment}-s3"
  target_key_id = aws_kms_key.s3.key_id
}

#-----------------------------------------------------------------------------
# S3 Bucket for Access Logs
#-----------------------------------------------------------------------------

resource "aws_s3_bucket" "logs" {
  bucket = "${var.project_name}-${var.environment}-logs-${var.account_id}"

  tags = {
    Name    = "${var.project_name}-${var.environment}-logs"
    Purpose = "Access Logs Storage"
  }
}

resource "aws_s3_bucket_public_access_block" "logs" {
  bucket = aws_s3_bucket.logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "logs" {
  bucket = aws_s3_bucket.logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

#-----------------------------------------------------------------------------
# Customer Data S3 Bucket
#-----------------------------------------------------------------------------

resource "aws_s3_bucket" "customer_data" {
  bucket = "${var.project_name}-${var.environment}-customer-data-${var.account_id}"

  tags = {
    Name        = "${var.project_name}-${var.environment}-customer-data"
    Purpose     = "Customer Data Storage"
    Encryption  = "KMS"
    Sensitivity = "High"
  }
}

#-----------------------------------------------------------------------------
# Block All Public Access
#-----------------------------------------------------------------------------

resource "aws_s3_bucket_public_access_block" "customer_data" {
  bucket = aws_s3_bucket.customer_data.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

#-----------------------------------------------------------------------------
# Enable Versioning
#-----------------------------------------------------------------------------

resource "aws_s3_bucket_versioning" "customer_data" {
  bucket = aws_s3_bucket.customer_data.id
  versioning_configuration {
    status = "Enabled"
  }
}

#-----------------------------------------------------------------------------
# Server-Side Encryption with KMS
#-----------------------------------------------------------------------------

resource "aws_s3_bucket_server_side_encryption_configuration" "customer_data" {
  bucket = aws_s3_bucket.customer_data.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = aws_kms_key.s3.arn
      sse_algorithm     = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

#-----------------------------------------------------------------------------
# Access Logging
#-----------------------------------------------------------------------------

resource "aws_s3_bucket_logging" "customer_data" {
  bucket = aws_s3_bucket.customer_data.id

  target_bucket = aws_s3_bucket.logs.id
  target_prefix = "s3-access-logs/"
}

#-----------------------------------------------------------------------------
# Lifecycle Policy for Cost Optimization
#-----------------------------------------------------------------------------

resource "aws_s3_bucket_lifecycle_configuration" "customer_data" {
  bucket = aws_s3_bucket.customer_data.id

  rule {
    id     = "transition-to-ia"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    noncurrent_version_transition {
      noncurrent_days = 30
      storage_class   = "STANDARD_IA"
    }

    noncurrent_version_transition {
      noncurrent_days = 90
      storage_class   = "GLACIER"
    }

    noncurrent_version_expiration {
      noncurrent_days = 365
    }
  }

  rule {
    id     = "abort-incomplete-uploads"
    status = "Enabled"

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

#-----------------------------------------------------------------------------
# Bucket Policy - Enforce Encryption and HTTPS
#-----------------------------------------------------------------------------

resource "aws_s3_bucket_policy" "customer_data" {
  bucket = aws_s3_bucket.customer_data.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "DenyUnencryptedObjectUploads"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.customer_data.arn}/*"
        Condition = {
          StringNotEquals = {
            "s3:x-amz-server-side-encryption" = "aws:kms"
          }
        }
      },
      {
        Sid       = "DenyWrongKMSKey"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:PutObject"
        Resource  = "${aws_s3_bucket.customer_data.arn}/*"
        Condition = {
          StringNotEquals = {
            "s3:x-amz-server-side-encryption-aws-kms-key-id" = aws_kms_key.s3.arn
          }
        }
      },
      {
        Sid       = "DenyInsecureTransport"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          aws_s3_bucket.customer_data.arn,
          "${aws_s3_bucket.customer_data.arn}/*"
        ]
        Condition = {
          Bool = {
            "aws:SecureTransport" = "false"
          }
        }
      }
    ]
  })
}
