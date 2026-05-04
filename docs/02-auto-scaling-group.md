# Step 2: Deploy the Application with Auto Scaling

## Why Auto Scaling?

Auto Scaling automatically adjusts the number of EC2 instances based on demand. It ensures:
- **High Availability**: Replaces unhealthy instances automatically
- **Cost Efficiency**: Scales down when traffic is low
- **Resilience**: Distributes instances across multiple AZs

---

## Part A: Create a Launch Template

A Launch Template defines the configuration for each EC2 instance the Auto Scaling Group will launch.

### Navigate to Launch Templates
**EC2 Console → Launch Templates → Create launch template**

### Configuration

| Setting | Value |
|---|---|
| Launch template name | `prod-server-template` |
| AMI | Amazon Linux 2023 (or Ubuntu 22.04) |
| Instance type | `t2.micro` (free tier eligible) |
| Key pair | Select your existing `.pem` key pair |
| Network | Do NOT specify subnet here (ASG handles it) |

### Security Group for Private Instances

Create a new security group with these inbound rules:

| Type | Protocol | Port | Source |
|---|---|---|---|
| SSH | TCP | 22 | Bastion Host SG |
| Custom TCP | TCP | 8000 | ALB Security Group |

Outbound: Allow all traffic (for NAT Gateway internet access)

### User Data (Optional Bootstrap Script)

You can add a startup script to auto-configure your server:

```bash
#!/bin/bash
yum update -y
# or for Ubuntu: apt-get update -y
echo "<h1>Hello from $(hostname -f)</h1>" > /home/ec2-user/index.html
cd /home/ec2-user
python3 -m http.server 8000 &
```

---

## Part B: Create the Auto Scaling Group

### Navigate to Auto Scaling Groups
**EC2 Console → Auto Scaling Groups → Create Auto Scaling group**

### Step-by-Step

**Step 1 — Choose launch template:**
- Name: `aws-prod-example`
- Launch template: Select `prod-server-template`

**Step 2 — Choose instance launch options:**
- VPC: Select `my-prod-vpc`
- Availability Zones and subnets: Select **both private subnets**
  - `private-subnet-az1 (10.0.2.0/24)`
  - `private-subnet-az2 (10.0.3.0/24)`

**Step 3 — Configure advanced options:**
- Load balancing: Skip for now (configure separately)
- Health checks: EC2 (default)

**Step 4 — Configure group size:**

| Setting | Value |
|---|---|
| Desired capacity | 2 |
| Minimum capacity | 1 |
| Maximum capacity | 4 |

**Step 5 — Skip notifications, tags are optional**

**Step 6 — Review and Create**

---

## Verifying the Instances

After creation, go to **EC2 → Instances**. You should see 2 new instances running in private subnets. Notice:
- ✅ They have a **Private IP** (e.g., `10.0.2.x`)
- ❌ They have **No Public IP** — you cannot SSH directly

> This is intentional. Instances in private subnets are protected from direct internet access.

---

## Next Step

➡️ [Step 3: Access Instances via Bastion Host](03-bastion-host-access.md)
