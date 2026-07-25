# AWS Secure Cloud Infrastructure — Terraform

A modular Terraform project that provisions a segmented, security-first AWS environment for an organization with six teams, each scoped to its own network placement and least-privilege IAM permissions.

Built to demonstrate practical, hands-on cloud security engineering: network segmentation, encryption at rest and in transit, least-privilege access control, and observability — all defined as code.

➡️ **[Full documentation, architecture diagram, and setup guide](terraform_aws_scc/README.md)**

## At a Glance

- **5 reusable modules** — VPC, Security Groups, IAM, Compute, Storage
- **Network segmentation** — public-facing teams vs. an isolated private subnet for the Compliance team
- **Least-privilege IAM** — a distinct policy per team (Sales, Compliance, Data Transformation, DevOps, Red Team, Administrative), with MFA enforced for admins
- **Encryption everywhere** — KMS-encrypted S3, HTTPS enforcement, encrypted EBS volumes
- **Auto-scaling web tier** — Application Load Balancer + Auto Scaling Group fronting EC2, with IMDSv2 enforced
- **Full audit trail** — VPC Flow Logs and CloudWatch Logs across the environment

## Tech Stack

`Terraform` · `AWS` (VPC, EC2, ALB, Auto Scaling, IAM, S3, KMS, CloudWatch)

## Repository Layout

```
terraform_aws_scc/    # Terraform root module, child modules, and full README
LICENSE                # Apache 2.0
```

## License

Licensed under the [Apache License 2.0](LICENSE).
