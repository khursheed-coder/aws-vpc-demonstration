# Step 1: Create the VPC

## What is a VPC?

A **Virtual Private Cloud (VPC)** is a logically isolated section of AWS Cloud where you can launch resources in a virtual network you define. Think of it as your own private data center within AWS.

---

## VPC Configuration

### 1. Open the VPC Console
Navigate to: https://console.aws.amazon.com/vpc/

### 2. Click "Create VPC"
On the dashboard, click the **Create VPC** button.

### 3. Choose "VPC and more"
This option automatically creates:
- The VPC
- Subnets (public + private)
- Route tables
- Internet Gateway
- NAT Gateways

### 4. Configure the VPC Settings

| Setting | Recommended Value |
|---|---|
| Name tag | `my-prod-vpc` |
| IPv4 CIDR | `10.0.0.0/16` |
| IPv6 CIDR | No IPv6 CIDR block |
| Tenancy | Default |

### 5. Configure Subnets

| Setting | Value |
|---|---|
| Number of Availability Zones | **2** |
| Number of public subnets | **2** |
| Number of private subnets | **2** |
| Public subnet CIDR AZ1 | `10.0.0.0/24` |
| Public subnet CIDR AZ2 | `10.0.1.0/24` |
| Private subnet CIDR AZ1 | `10.0.2.0/24` |
| Private subnet CIDR AZ2 | `10.0.3.0/24` |

> 💡 Using **2 Availability Zones** ensures high availability. If one AZ goes down, your app keeps running in the other.

### 6. NAT Gateway Configuration

Select **1 per AZ** — this ensures each private subnet in each AZ has its own NAT gateway for outbound internet access (e.g., package installs, updates).

> ⚠️ NAT Gateways cost ~$0.045/hr each. For cost savings in dev/test, you can choose "In 1 AZ" instead.

### 7. VPC Endpoints

Keep the **S3 Gateway** endpoint selected (it's free). This allows instances in private subnets to reach S3 without going through the NAT Gateway, saving costs.

### 8. Create the VPC

Click **Create VPC** and wait ~2 minutes for all resources to provision.

---

## Verifying the Resource Map

After creation:
1. Go to **VPC Dashboard → Your VPCs**
2. Click on your new VPC ID
3. Click the **Resource Map** tab

You'll see a visual map showing:
- 2 public subnets → connected to Internet Gateway
- 2 private subnets → connected to NAT Gateways
- Route tables for each subnet type

---

## What Was Created

| Resource | Count | Purpose |
|---|---|---|
| VPC | 1 | Isolated network |
| Public Subnets | 2 | For load balancer & NAT gateway |
| Private Subnets | 2 | For EC2 application servers |
| Internet Gateway | 1 | Inbound internet for public subnets |
| NAT Gateways | 2 | Outbound internet for private subnets |
| Route Tables | 4 | Traffic routing per subnet |

---

## Next Step

➡️ [Step 2: Deploy the Application with Auto Scaling](02-auto-scaling-group.md)
