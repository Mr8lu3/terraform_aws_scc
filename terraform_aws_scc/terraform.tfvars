#=============================================================================
# Terraform Variables Values
# Secure Cloud Computing - Portfolio 2
#=============================================================================

# AWS Configuration
aws_region   = "us-east-1"
project_name = "scc-portfolio2"
environment  = "dev"

# VPC Configuration
vpc_cidr             = "10.0.0.0/16"
public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
enable_nat_gateway   = true
enable_flow_logs     = true

# Security Configuration
# IMPORTANT: Restrict this to your actual admin IPs in production!
admin_cidr_blocks = ["0.0.0.0/0"]

# Compute Configuration
instance_type        = "t2.micro"
asg_min_size         = 2
asg_max_size         = 6
asg_desired_capacity = 2
