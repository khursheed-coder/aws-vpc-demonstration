# Terraform — Infrastructure as Code

This folder contains Terraform configuration to deploy the entire VPC architecture automatically instead of clicking through the AWS Console.

## What it creates

- VPC with DNS enabled
- 2 Public Subnets + 2 Private Subnets across 2 AZs
- Internet Gateway
- 2 NAT Gateways (one per AZ) with Elastic IPs
- Route Tables (public → IGW, private → NAT)
- Security Groups for ALB, Bastion Host, and EC2
- Application Load Balancer + Target Group + Listener

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) v1.0+
- AWS CLI configured: `aws configure`

## Usage

```bash
cd terraform/

# 1. Initialize providers
terraform init

# 2. Preview changes
terraform plan -var="trusted_ip=<your-ip>/32"

# 3. Apply (creates all resources)
terraform apply -var="trusted_ip=<your-ip>/32"

# 4. Get the ALB DNS (open in browser)
terraform output alb_dns_name
```

## Cleanup

```bash
terraform destroy -var="trusted_ip=<your-ip>/32"
```

> ⚠️ This will delete all resources. NAT Gateways will be removed, stopping hourly charges.

## Variables

| Variable | Default | Description |
|---|---|---|
| `aws_region` | `us-east-1` | AWS region |
| `project_name` | `prod-vpc-demo` | Resource name prefix |
| `vpc_cidr` | `10.0.0.0/16` | VPC CIDR block |
| `trusted_ip` | *(required)* | Your IP for SSH to bastion |

> Note: Auto Scaling Group and EC2 Launch Template are not included in Terraform — configure those manually following [docs/02-auto-scaling-group.md](../docs/02-auto-scaling-group.md).
