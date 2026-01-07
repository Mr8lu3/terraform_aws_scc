#!/bin/bash
#=============================================================================
# EC2 Instance User Data Script
# Secure Cloud Computing - Portfolio 2
#
# This script:
# - Updates the system
# - Installs Apache web server
# - Installs CloudWatch agent
# - Configures logging to CloudWatch
# - Creates a custom web page with instance metadata
#=============================================================================

set -e

# Variables from Terraform
PROJECT_NAME="${project_name}"
ENVIRONMENT="${environment}"
BUCKET_NAME="${bucket_name}"

# Logging
exec > >(tee /var/log/user-data.log|logger -t user-data -s 2>/dev/console) 2>&1
echo "Starting user data script at $(date)"

#-----------------------------------------------------------------------------
# System Updates
#-----------------------------------------------------------------------------
echo "Updating system packages..."
yum update -y

#-----------------------------------------------------------------------------
# Install Apache Web Server
#-----------------------------------------------------------------------------
echo "Installing Apache..."
yum install -y httpd

# Start and enable Apache
systemctl start httpd
systemctl enable httpd

#-----------------------------------------------------------------------------
# Install CloudWatch Agent
#-----------------------------------------------------------------------------
echo "Installing CloudWatch Agent..."
yum install -y amazon-cloudwatch-agent

# Create CloudWatch agent configuration
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json << 'EOF'
{
  "agent": {
    "metrics_collection_interval": 60,
    "run_as_user": "root"
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/httpd/access_log",
            "log_group_name": "/aws/ec2/${project_name}/httpd/access",
            "log_stream_name": "{instance_id}",
            "retention_in_days": 7
          },
          {
            "file_path": "/var/log/httpd/error_log",
            "log_group_name": "/aws/ec2/${project_name}/httpd/error",
            "log_stream_name": "{instance_id}",
            "retention_in_days": 7
          },
          {
            "file_path": "/var/log/messages",
            "log_group_name": "/aws/ec2/${project_name}/system/messages",
            "log_stream_name": "{instance_id}",
            "retention_in_days": 7
          }
        ]
      }
    }
  },
  "metrics": {
    "namespace": "SCC-Portfolio2",
    "metrics_collected": {
      "cpu": {
        "measurement": ["cpu_usage_idle", "cpu_usage_user", "cpu_usage_system"],
        "metrics_collection_interval": 60
      },
      "disk": {
        "measurement": ["used_percent"],
        "metrics_collection_interval": 60,
        "resources": ["/"]
      },
      "mem": {
        "measurement": ["mem_used_percent"],
        "metrics_collection_interval": 60
      }
    }
  }
}
EOF

# Start CloudWatch agent
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
  -s

systemctl enable amazon-cloudwatch-agent

#-----------------------------------------------------------------------------
# Get Instance Metadata (IMDSv2)
#-----------------------------------------------------------------------------
echo "Fetching instance metadata..."
TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600" 2>/dev/null)
INSTANCE_ID=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id 2>/dev/null)
AVAILABILITY_ZONE=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/placement/availability-zone 2>/dev/null)
INSTANCE_TYPE=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-type 2>/dev/null)
LOCAL_IP=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4 2>/dev/null)

#-----------------------------------------------------------------------------
# Create Custom Web Page
#-----------------------------------------------------------------------------
echo "Creating web page..."
cat > /var/www/html/index.html << EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SCC Portfolio 2 - AWS Infrastructure</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #232f3e 0%, #1a252f 100%);
            color: #ffffff;
            margin: 0;
            padding: 20px;
            min-height: 100vh;
        }
        .container {
            max-width: 800px;
            margin: 0 auto;
            background: rgba(255, 255, 255, 0.1);
            border-radius: 10px;
            padding: 30px;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.3);
        }
        h1 {
            color: #ff9900;
            text-align: center;
            margin-bottom: 30px;
        }
        h2 {
            color: #ff9900;
            border-bottom: 2px solid #ff9900;
            padding-bottom: 10px;
        }
        .info-grid {
            display: grid;
            grid-template-columns: 1fr 2fr;
            gap: 10px;
            margin-bottom: 20px;
        }
        .label {
            font-weight: bold;
            color: #ff9900;
        }
        .value {
            color: #ffffff;
            background: rgba(0, 0, 0, 0.2);
            padding: 5px 10px;
            border-radius: 5px;
            font-family: monospace;
        }
        .footer {
            text-align: center;
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid rgba(255, 153, 0, 0.3);
            color: #888;
        }
        .aws-logo {
            text-align: center;
            font-size: 24px;
            margin-bottom: 20px;
        }
        .status {
            background: #28a745;
            color: white;
            padding: 5px 15px;
            border-radius: 20px;
            display: inline-block;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="aws-logo">☁️ AWS Infrastructure</div>
        <h1>Secure Cloud Computing<br>Portfolio 2</h1>

        <p style="text-align: center;">
            <span class="status">✓ Instance Healthy</span>
        </p>

        <h2>Instance Information</h2>
        <div class="info-grid">
            <div class="label">Instance ID:</div>
            <div class="value">$INSTANCE_ID</div>

            <div class="label">Availability Zone:</div>
            <div class="value">$AVAILABILITY_ZONE</div>

            <div class="label">Instance Type:</div>
            <div class="value">$INSTANCE_TYPE</div>

            <div class="label">Private IP:</div>
            <div class="value">$LOCAL_IP</div>
        </div>

        <h2>Project Information</h2>
        <div class="info-grid">
            <div class="label">Project:</div>
            <div class="value">$PROJECT_NAME</div>

            <div class="label">Environment:</div>
            <div class="value">$ENVIRONMENT</div>

            <div class="label">S3 Bucket:</div>
            <div class="value">$BUCKET_NAME</div>
        </div>

        <h2>Security Features</h2>
        <ul>
            <li>✓ IMDSv2 Required (SSRF Protection)</li>
            <li>✓ EBS Encryption Enabled</li>
            <li>✓ Security Group Configured</li>
            <li>✓ CloudWatch Logging Enabled</li>
            <li>✓ IAM Instance Profile (No Access Keys)</li>
        </ul>

        <div class="footer">
            <p>Student: Ricky Marques | ID: MAR23566571</p>
            <p>Module: Secure Cloud Computing - CMP020X308A</p>
            <p>Generated at: $(date)</p>
        </div>
    </div>
</body>
</html>
EOF

# Set permissions
chmod 644 /var/www/html/index.html

#-----------------------------------------------------------------------------
# Health Check Endpoint
#-----------------------------------------------------------------------------
echo "Creating health check endpoint..."
cat > /var/www/html/health << EOF
OK
EOF

chmod 644 /var/www/html/health

#-----------------------------------------------------------------------------
# Complete
#-----------------------------------------------------------------------------
echo "User data script completed successfully at $(date)"
