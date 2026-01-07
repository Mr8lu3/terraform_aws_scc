#=============================================================================
# IAM Module - Users, Groups, Roles, Policies
# Secure Cloud Computing - Portfolio 2
#
# Principle of Least Privilege Implementation:
# - Each team has minimum required permissions
# - Separation of duties enforced
# - MFA required for AdministrativeTeam
#=============================================================================

#-----------------------------------------------------------------------------
# IAM Groups
#-----------------------------------------------------------------------------

resource "aws_iam_group" "sales" {
  name = "${var.project_name}-${var.environment}-SalesTeam"
}

resource "aws_iam_group" "compliance" {
  name = "${var.project_name}-${var.environment}-ComplianceTeam"
}

resource "aws_iam_group" "dtransformation" {
  name = "${var.project_name}-${var.environment}-DTransformationTeam"
}

resource "aws_iam_group" "devops" {
  name = "${var.project_name}-${var.environment}-DevOpsTeam"
}

resource "aws_iam_group" "redteam" {
  name = "${var.project_name}-${var.environment}-RedTeam"
}

resource "aws_iam_group" "administrative" {
  name = "${var.project_name}-${var.environment}-AdministrativeTeam"
}

#=============================================================================
# SalesTeam Policy - ReadOnly Access
#=============================================================================

resource "aws_iam_policy" "sales" {
  name        = "${var.project_name}-${var.environment}-SalesTeam-Policy"
  description = "ReadOnly access for SalesTeam"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadOnlyS3Access"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Resource = [
          var.customer_data_bucket_arn,
          "${var.customer_data_bucket_arn}/*"
        ]
      },
      {
        Sid    = "EC2DescribeAccess"
        Effect = "Allow"
        Action = [
          "ec2:Describe*"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchReadAccess"
        Effect = "Allow"
        Action = [
          "cloudwatch:GetMetricStatistics",
          "cloudwatch:ListMetrics",
          "cloudwatch:DescribeAlarms",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams",
          "logs:GetLogEvents"
        ]
        Resource = "*"
      },
      {
        Sid    = "ViewOwnUserInfo"
        Effect = "Allow"
        Action = [
          "iam:GetUser",
          "iam:ListMFADevices"
        ]
        Resource = "arn:aws:iam::*:user/$${aws:username}"
      }
    ]
  })

  tags = {
    Team = "SalesTeam"
  }
}

resource "aws_iam_group_policy_attachment" "sales" {
  group      = aws_iam_group.sales.name
  policy_arn = aws_iam_policy.sales.arn
}

#=============================================================================
# ComplianceTeam Policy - Audit Access
#=============================================================================

resource "aws_iam_policy" "compliance" {
  name        = "${var.project_name}-${var.environment}-ComplianceTeam-Policy"
  description = "Audit access for ComplianceTeam - Read-only security and logs"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CloudTrailReadAccess"
        Effect = "Allow"
        Action = [
          "cloudtrail:LookupEvents",
          "cloudtrail:DescribeTrails",
          "cloudtrail:GetTrailStatus",
          "cloudtrail:ListTrails"
        ]
        Resource = "*"
      },
      {
        Sid    = "ConfigReadAccess"
        Effect = "Allow"
        Action = [
          "config:Describe*",
          "config:Get*",
          "config:List*"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchLogsReadAccess"
        Effect = "Allow"
        Action = [
          "logs:Describe*",
          "logs:Get*",
          "logs:FilterLogEvents",
          "logs:StartQuery",
          "logs:StopQuery",
          "logs:GetQueryResults"
        ]
        Resource = "*"
      },
      {
        Sid    = "IAMReadAccess"
        Effect = "Allow"
        Action = [
          "iam:GetPolicy",
          "iam:GetPolicyVersion",
          "iam:GetRole",
          "iam:GetRolePolicy",
          "iam:GetUser",
          "iam:GetUserPolicy",
          "iam:GetGroup",
          "iam:GetGroupPolicy",
          "iam:ListPolicies",
          "iam:ListRoles",
          "iam:ListUsers",
          "iam:ListGroups",
          "iam:ListAttachedRolePolicies",
          "iam:ListAttachedUserPolicies",
          "iam:ListAttachedGroupPolicies"
        ]
        Resource = "*"
      },
      {
        Sid    = "S3BucketPolicyReadAccess"
        Effect = "Allow"
        Action = [
          "s3:GetBucketPolicy",
          "s3:GetBucketAcl",
          "s3:GetBucketLogging",
          "s3:GetEncryptionConfiguration",
          "s3:GetBucketVersioning",
          "s3:ListAllMyBuckets"
        ]
        Resource = "*"
      },
      {
        Sid    = "VPCSecurityReadAccess"
        Effect = "Allow"
        Action = [
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeNetworkAcls",
          "ec2:DescribeFlowLogs",
          "ec2:DescribeVpcs",
          "ec2:DescribeSubnets",
          "ec2:DescribeRouteTables"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Team = "ComplianceTeam"
  }
}

resource "aws_iam_group_policy_attachment" "compliance" {
  group      = aws_iam_group.compliance.name
  policy_arn = aws_iam_policy.compliance.arn
}

#=============================================================================
# DTransformationTeam Policy - Read/Write S3 Access
#=============================================================================

resource "aws_iam_policy" "dtransformation" {
  name        = "${var.project_name}-${var.environment}-DTransformationTeam-Policy"
  description = "Read/Write access to S3 for data processing"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "S3ReadWriteAccess"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Resource = [
          var.customer_data_bucket_arn,
          "${var.customer_data_bucket_arn}/*"
        ]
      },
      {
        Sid    = "KMSAccess"
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:GenerateDataKeyWithoutPlaintext",
          "kms:DescribeKey"
        ]
        Resource = var.kms_key_arn
        Condition = {
          StringEquals = {
            "kms:ViaService" = "s3.us-east-1.amazonaws.com"
          }
        }
      },
      {
        Sid    = "EC2DescribeAccess"
        Effect = "Allow"
        Action = [
          "ec2:Describe*"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchMetricsAccess"
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData",
          "cloudwatch:GetMetricData",
          "cloudwatch:GetMetricStatistics",
          "cloudwatch:ListMetrics"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Team = "DTransformationTeam"
  }
}

resource "aws_iam_group_policy_attachment" "dtransformation" {
  group      = aws_iam_group.dtransformation.name
  policy_arn = aws_iam_policy.dtransformation.arn
}

#=============================================================================
# DevOpsTeam Policy - Infrastructure Management
#=============================================================================

resource "aws_iam_policy" "devops" {
  name        = "${var.project_name}-${var.environment}-DevOpsTeam-Policy"
  description = "EC2, ASG, ALB management for DevOps"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EC2Management"
        Effect = "Allow"
        Action = [
          "ec2:StartInstances",
          "ec2:StopInstances",
          "ec2:RebootInstances",
          "ec2:TerminateInstances",
          "ec2:Describe*",
          "ec2:CreateTags",
          "ec2:DeleteTags"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "ec2:ResourceTag/Project" = var.project_name
          }
        }
      },
      {
        Sid    = "EC2DescribeAll"
        Effect = "Allow"
        Action = [
          "ec2:Describe*"
        ]
        Resource = "*"
      },
      {
        Sid    = "AutoScalingManagement"
        Effect = "Allow"
        Action = [
          "autoscaling:Describe*",
          "autoscaling:UpdateAutoScalingGroup",
          "autoscaling:SetDesiredCapacity",
          "autoscaling:TerminateInstanceInAutoScalingGroup",
          "autoscaling:AttachInstances",
          "autoscaling:DetachInstances"
        ]
        Resource = "*"
      },
      {
        Sid    = "ELBManagement"
        Effect = "Allow"
        Action = [
          "elasticloadbalancing:Describe*",
          "elasticloadbalancing:RegisterTargets",
          "elasticloadbalancing:DeregisterTargets",
          "elasticloadbalancing:ModifyTargetGroup",
          "elasticloadbalancing:ModifyLoadBalancerAttributes"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudWatchFullAccess"
        Effect = "Allow"
        Action = [
          "cloudwatch:*",
          "logs:*"
        ]
        Resource = "*"
      },
      {
        Sid    = "SSMAccess"
        Effect = "Allow"
        Action = [
          "ssm:SendCommand",
          "ssm:GetCommandInvocation",
          "ssm:ListCommands",
          "ssm:StartSession",
          "ssm:TerminateSession"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Team = "DevOpsTeam"
  }
}

resource "aws_iam_group_policy_attachment" "devops" {
  group      = aws_iam_group.devops.name
  policy_arn = aws_iam_policy.devops.arn
}

#=============================================================================
# RedTeam Policy - Security Configuration Read Access
#=============================================================================

resource "aws_iam_policy" "redteam" {
  name        = "${var.project_name}-${var.environment}-RedTeam-Policy"
  description = "Security configuration read access for security testing"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "SecurityGroupReadAccess"
        Effect = "Allow"
        Action = [
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeSecurityGroupRules",
          "ec2:DescribeNetworkAcls",
          "ec2:DescribeRouteTables",
          "ec2:DescribeVpcs",
          "ec2:DescribeSubnets",
          "ec2:DescribeInstances",
          "ec2:DescribeFlowLogs"
        ]
        Resource = "*"
      },
      {
        Sid    = "IAMSecurityReadAccess"
        Effect = "Allow"
        Action = [
          "iam:GetAccountPasswordPolicy",
          "iam:GetPolicy",
          "iam:GetPolicyVersion",
          "iam:ListPolicies",
          "iam:ListUsers",
          "iam:ListGroups",
          "iam:ListRoles",
          "iam:ListAttachedUserPolicies",
          "iam:ListAttachedGroupPolicies",
          "iam:ListAttachedRolePolicies",
          "iam:GetRole",
          "iam:GetUser",
          "iam:GetGroup"
        ]
        Resource = "*"
      },
      {
        Sid    = "S3SecurityReadAccess"
        Effect = "Allow"
        Action = [
          "s3:GetBucketPolicy",
          "s3:GetBucketAcl",
          "s3:GetEncryptionConfiguration",
          "s3:GetBucketPublicAccessBlock",
          "s3:GetBucketVersioning",
          "s3:GetBucketLogging",
          "s3:ListAllMyBuckets"
        ]
        Resource = "*"
      },
      {
        Sid    = "SecurityServicesReadAccess"
        Effect = "Allow"
        Action = [
          "guardduty:Get*",
          "guardduty:List*",
          "securityhub:Get*",
          "securityhub:List*",
          "inspector2:List*",
          "inspector2:Get*",
          "access-analyzer:List*",
          "access-analyzer:Get*"
        ]
        Resource = "*"
      },
      {
        Sid    = "CloudTrailReadAccess"
        Effect = "Allow"
        Action = [
          "cloudtrail:LookupEvents",
          "cloudtrail:DescribeTrails",
          "cloudtrail:GetTrailStatus"
        ]
        Resource = "*"
      }
    ]
  })

  tags = {
    Team = "RedTeam"
  }
}

resource "aws_iam_group_policy_attachment" "redteam" {
  group      = aws_iam_group.redteam.name
  policy_arn = aws_iam_policy.redteam.arn
}

#=============================================================================
# AdministrativeTeam Policy - IAM and Billing (MFA Required)
#=============================================================================

resource "aws_iam_policy" "administrative" {
  name        = "${var.project_name}-${var.environment}-AdministrativeTeam-Policy"
  description = "IAM and billing management with MFA requirement"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "IAMUserManagementWithMFA"
        Effect = "Allow"
        Action = [
          "iam:CreateUser",
          "iam:DeleteUser",
          "iam:UpdateUser",
          "iam:CreateAccessKey",
          "iam:DeleteAccessKey",
          "iam:UpdateAccessKey",
          "iam:CreateLoginProfile",
          "iam:DeleteLoginProfile",
          "iam:UpdateLoginProfile",
          "iam:AddUserToGroup",
          "iam:RemoveUserFromGroup",
          "iam:ListUsers",
          "iam:ListGroups",
          "iam:GetUser",
          "iam:GetGroup"
        ]
        Resource = "*"
        Condition = {
          Bool = {
            "aws:MultiFactorAuthPresent" = "true"
          }
        }
      },
      {
        Sid    = "IAMGroupManagementWithMFA"
        Effect = "Allow"
        Action = [
          "iam:CreateGroup",
          "iam:DeleteGroup",
          "iam:UpdateGroup",
          "iam:AttachGroupPolicy",
          "iam:DetachGroupPolicy"
        ]
        Resource = "*"
        Condition = {
          Bool = {
            "aws:MultiFactorAuthPresent" = "true"
          }
        }
      },
      {
        Sid    = "BillingReadAccess"
        Effect = "Allow"
        Action = [
          "aws-portal:ViewBilling",
          "aws-portal:ViewUsage",
          "ce:GetCostAndUsage",
          "ce:GetCostForecast",
          "ce:GetReservationUtilization",
          "budgets:ViewBudget",
          "budgets:DescribeBudgets"
        ]
        Resource = "*"
      },
      {
        Sid    = "OrganizationsReadAccess"
        Effect = "Allow"
        Action = [
          "organizations:DescribeOrganization",
          "organizations:ListAccounts"
        ]
        Resource = "*"
      },
      {
        Sid    = "SupportAccess"
        Effect = "Allow"
        Action = [
          "support:*"
        ]
        Resource = "*"
      },
      {
        Sid    = "DenyWithoutMFA"
        Effect = "Deny"
        Action = [
          "iam:CreateUser",
          "iam:DeleteUser",
          "iam:CreateGroup",
          "iam:DeleteGroup",
          "iam:AttachGroupPolicy",
          "iam:DetachGroupPolicy"
        ]
        Resource = "*"
        Condition = {
          BoolIfExists = {
            "aws:MultiFactorAuthPresent" = "false"
          }
        }
      }
    ]
  })

  tags = {
    Team = "AdministrativeTeam"
  }
}

resource "aws_iam_group_policy_attachment" "administrative" {
  group      = aws_iam_group.administrative.name
  policy_arn = aws_iam_policy.administrative.arn
}

#=============================================================================
# EC2 Instance Role (for instances to access AWS services)
#=============================================================================

resource "aws_iam_role" "ec2_instance" {
  name = "${var.project_name}-${var.environment}-ec2-instance-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-${var.environment}-ec2-instance-role"
  }
}

resource "aws_iam_role_policy" "ec2_instance" {
  name = "${var.project_name}-${var.environment}-ec2-instance-policy"
  role = aws_iam_role.ec2_instance.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "CloudWatchLogsAccess"
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Sid    = "CloudWatchMetricsAccess"
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData"
        ]
        Resource = "*"
      },
      {
        Sid    = "S3ReadAccess"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.customer_data_bucket_arn,
          "${var.customer_data_bucket_arn}/*"
        ]
      },
      {
        Sid    = "EC2DescribeAccess"
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances",
          "ec2:DescribeTags"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach SSM managed policy for Session Manager access
resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2_instance.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.project_name}-${var.environment}-ec2-instance-profile"
  role = aws_iam_role.ec2_instance.name

  tags = {
    Name = "${var.project_name}-${var.environment}-ec2-instance-profile"
  }
}
