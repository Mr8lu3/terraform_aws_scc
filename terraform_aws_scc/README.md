# AWS Secure Cloud Infrastructure — Terraform

A modular Terraform project that provisions a secure, scalable AWS environment for an organization with 6 distinct teams, each with its own network placement and least-privilege access requirements.

---

## Project Overview

This project models a realistic multi-team AWS environment and codifies it end-to-end with Terraform: networking, security groups, IAM, compute, and storage are each isolated into their own module and composed together in the root configuration.

The focus is on applying core cloud security principles in a real deployable stack:

- **Defense in depth** — network segmentation, security groups scoped per team, and encryption layered on top of IAM controls
- **Least privilege** — every team gets a purpose-built IAM policy instead of broad, shared permissions
- **Secure by default** — encryption at rest and in transit, IMDSv2, MFA enforcement, and full traffic logging are built into the base configuration, not bolted on afterward

## Architecture

```
Internet → Internet Gateway
            ↓
VPC (10.0.0.0/16)
├─ Public Subnets (10.0.1.0/24, 10.0.2.0/24)
│  ├─ Application Load Balancer
│  ├─ Auto Scaling Group → EC2 (2–6 instances)
│  └─ NAT Gateway
│
├─ Private Subnets (10.0.10.0/24, 10.0.11.0/24)
│  └─ ComplianceTeam (Isolated)
│
├─ S3 Bucket (KMS Encrypted)
├─ CloudWatch Logs
└─ VPC Flow Logs
```

## Team Configuration

| Team | Subnet | IAM Permissions |
|------|--------|-----------------|
| SalesTeam | Public (IGW) | ReadOnly |
| ComplianceTeam | Private (NAT) | Audit Access |
| DTransformationTeam | Public | Read/Write S3 |
| DevOpsTeam | Public | EC2/ASG/ALB Management |
| RedTeam | Public | Security Config Read |
| AdministrativeTeam | Public | IAM/Billing (MFA Required) |

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0.0
- [AWS CLI](https://aws.amazon.com/cli/) configured with credentials
- AWS account with appropriate permissions

## Project Structure

```
terraform_aws_scc/
├── main.tf                    # Root module - orchestration
├── variables.tf               # Input variables
├── outputs.tf                 # Output values
├── terraform.tfvars           # Variable values
├── README.md                  # This file
└── modules/
    ├── vpc/                   # VPC, subnets, IGW, NAT, Flow Logs
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── security/               # Security groups for all teams
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── iam/                    # IAM users, groups, policies, roles
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── compute/                # EC2, ASG, ALB, Launch Template
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── user_data.sh
    └── storage/                # S3 buckets, KMS keys
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

## Quick Start

### 1. Initialize Terraform

```bash
cd terraform_aws_scc
terraform init
```

### 2. Review the Plan

```bash
terraform plan
```

### 3. Apply the Configuration

```bash
terraform apply
```

### 4. Access the Application

After deployment, the ALB DNS name will be displayed:

```bash
terraform output alb_dns_name
```

Visit: `http://<ALB_DNS_NAME>`

## Configuration

Edit `terraform.tfvars` to customize:

```hcl
# AWS Configuration
aws_region   = "us-east-1"
project_name = "scc-portfolio2"
environment  = "dev"

# VPC Configuration
vpc_cidr             = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]

# Auto Scaling Configuration
asg_min_size         = 2
asg_max_size         = 6
asg_desired_capacity = 2
```

## Security Features

- **Encryption at Rest**: S3 with KMS, encrypted EBS volumes
- **Encryption in Transit**: HTTPS enforcement on S3
- **Network Isolation**: Private subnets for ComplianceTeam
- **Least Privilege IAM**: Team-specific policies
- **MFA Enforcement**: Required for AdministrativeTeam
- **VPC Flow Logs**: All traffic captured for analysis
- **IMDSv2**: Required on EC2 instances (SSRF protection)

## Testing

### Test Auto Scaling

```bash
# Generate load with Apache Bench
ab -n 50000 -c 200 http://$(terraform output -raw alb_dns_name)/

# Monitor ASG
watch -n 5 'aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names $(terraform output -raw autoscaling_group_name)'
```

### Test IAM Permissions

```bash
# Create test user
aws iam create-user --user-name sales-test
aws iam add-user-to-group --user-name sales-test \
  --group-name $(terraform output -json iam_group_names | jq -r '.sales')
```

## Cleanup

```bash
terraform destroy
```

## Cost Estimation

| Resource | Monthly Cost |
|----------|--------------|
| EC2 t2.micro (x2) | Free Tier |
| NAT Gateway | ~$32 |
| ALB | ~$16 |
| Data Transfer | ~$1 |
| CloudWatch Logs | ~$2.50 |
| **Total** | **~$52/month** |

## License

Licensed under the Apache License 2.0 — see [LICENSE](../LICENSE).
