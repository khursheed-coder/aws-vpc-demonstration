#!/bin/bash
# setup-server.sh — Bootstrap script for EC2 instances (use as User Data in Launch Template)
# This script runs automatically when each EC2 instance launches.

# Get the instance's private IP and AZ for identification
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
PRIVATE_IP=$(curl -s http://169.254.169.254/latest/meta-data/local-ipv4)
AZ=$(curl -s http://169.254.169.254/latest/meta-data/placement/availability-zone)

# Update packages
yum update -y 2>/dev/null || apt-get update -y 2>/dev/null

# Create a simple HTML page identifying this instance
mkdir -p /home/ec2-user/app
cat > /home/ec2-user/app/index.html <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>AWS VPC Demo</title>
  <style>
    body { font-family: Arial, sans-serif; max-width: 600px; margin: 80px auto; padding: 20px; }
    .card { background: #f0f4ff; border-radius: 8px; padding: 24px; border-left: 5px solid #4a90e2; }
    h1 { color: #1a1a2e; }
    .badge { display: inline-block; background: #4a90e2; color: white; padding: 4px 12px; border-radius: 12px; font-size: 14px; }
  </style>
</head>
<body>
  <div class="card">
    <h1>🚀 Hello from AWS!</h1>
    <p><strong>Instance ID:</strong> $INSTANCE_ID</p>
    <p><strong>Private IP:</strong> $PRIVATE_IP</p>
    <p><strong>Availability Zone:</strong> <span class="badge">$AZ</span></p>
    <p>This server is running in a <strong>private subnet</strong>, behind an Application Load Balancer.</p>
  </div>
</body>
</html>
EOF

# Start Python HTTP server on port 8000 (runs as background service)
cd /home/ec2-user/app
nohup python3 -m http.server 8000 > /var/log/http-server.log 2>&1 &

echo "Server started on port 8000 — Instance: $INSTANCE_ID ($AZ)"
