# 🌐 AWS VPC with Servers in Private Subnet

A production-ready AWS architecture demonstrating **VPC setup**, **private subnet deployment**, **Auto Scaling**, **Application Load Balancer**, and **NAT Gateway** — all working together to serve a scalable, secure web application.

> 📖 Based on the Medium article: [Understanding VPC with Servers in Private Subnet](https://medium.com/@khursheed-alam78/understanding-vpc-with-servers-in-private-subnet-853ab27d487f)

---

## 🏗️ Architecture Overview

```
                          Internet
                             │
                    ┌────────▼────────┐
                    │  Internet Gateway│
                    └────────┬────────┘
                             │
              ┌──────────────┼──────────────┐
              │                             │
   ┌──────────▼──────────┐   ┌─────────────▼──────────┐
   │   Public Subnet AZ-1 │   │   Public Subnet AZ-2   │
   │  ┌───────────────┐  │   │  ┌───────────────────┐  │
   │  │  NAT Gateway  │  │   │  │   NAT Gateway     │  │
   │  └───────────────┘  │   │  └───────────────────┘  │
   │  ┌───────────────┐  │   │  ┌───────────────────┐  │
   │  │ Bastion Host  │  │   │  │  Load Balancer    │  │
   │  └───────────────┘  │   │  │      Node         │  │
   └─────────────────────┘   └────────────────────────┘
              │                             │
   ┌──────────▼──────────┐   ┌─────────────▼──────────┐
   │  Private Subnet AZ-1│   │  Private Subnet AZ-2   │
   │  ┌───────────────┐  │   │  ┌───────────────────┐  │
   │  │   EC2 Server  │  │   │  │    EC2 Server     │  │
   │  │  (Auto Scale) │  │   │  │   (Auto Scale)    │  │
   │  └───────────────┘  │   │  └───────────────────┘  │
   └─────────────────────┘   └────────────────────────┘
```

---

## 📋 Table of Contents

- [Prerequisites](#prerequisites)
- [Project Structure](#project-structure)
- [Step-by-Step Setup](#step-by-step-setup)
  - [Step 1: Create the VPC](#step-1-create-the-vpc)
  - [Step 2: Deploy the Application with Auto Scaling](#step-2-deploy-the-application-with-auto-scaling)
  - [Step 3: Access Instances via Bastion Host](#step-3-access-instances-via-bastion-host)
  - [Step 4: Configure the Application Load Balancer](#step-4-configure-the-application-load-balancer)
  - [Step 5: Verify Load Balancer Traffic Distribution](#step-5-verify-load-balancer-traffic-distribution)
- [Security Group Rules](#security-group-rules)
- [Cleanup](#cleanup)
- [Contributing](#contributing)

---

## ✅ Prerequisites

- An active [AWS Account](https://aws.amazon.com/)
- AWS CLI installed and configured (`aws configure`)
- A key pair (`.pem` file) created in your AWS region
- Basic knowledge of AWS Console navigation

---

## 📁 Project Structure

```
aws-vpc-private-subnet/
├── README.md                        # Project overview & step-by-step guide
├── docs/
│   ├── 01-create-vpc.md             # Detailed VPC creation guide
│   ├── 02-auto-scaling-group.md     # Launch template & ASG setup
│   ├── 03-bastion-host-access.md    # SSH via Bastion Host
│   ├── 04-load-balancer-setup.md    # ALB & Target Group configuration
│   └── 05-security-groups.md       # Security group rules reference
├── scripts/
│   ├── setup-server.sh              # Bootstrap script for EC2 instances
│   ├── ssh-bastion.sh               # Helper: SSH through bastion host
│   └── index.html                   # Sample HTML served by Python server
├── terraform/
│   ├── main.tf                      # Terraform: VPC, subnets, gateways
│   ├── variables.tf                 # Input variables
│   ├── outputs.tf                   # Output values (ALB DNS, etc.)
│   └── README.md                    # Terraform usage instructions
├── diagrams/
│   └── architecture.png             # Architecture diagram
└── .github/
    └── ISSUE_TEMPLATE/
        └── bug_report.md            # Issue template
```

---

## 🚀 Step-by-Step Setup

### Step 1: Create the VPC

1. Open the [Amazon VPC Console](https://console.aws.amazon.com/vpc/)
2. On the dashboard, click **Create VPC**
3. For **Resources to create**, choose **VPC and more**
4. Configure the VPC:
   - **Name**: `my-prod-vpc` (or any name you prefer)
   - **IPv4 CIDR**: `10.0.0.0/16` (default is fine)
5. Configure subnets:
   - **Number of Availability Zones**: `2`
   - **Number of public subnets**: `2`
   - **Number of private subnets**: `2`
6. For **NAT gateways**, choose **1 per AZ**
7. For **VPC endpoints**, keep **S3 Gateway** (free, useful for S3 access from private subnets)
8. Click **Create VPC**

> 💡 After creation, click your VPC ID to see the **Resource Map** — it shows all subnets, route tables, and gateways visually.

📄 See [docs/01-create-vpc.md](docs/01-create-vpc.md) for detailed screenshots and tips.

---

### Step 2: Deploy the Application with Auto Scaling

1. **Create a Launch Template**
   - Go to **EC2 → Launch Templates → Create launch template**
   - Choose your AMI (e.g., Amazon Linux 2023 or Ubuntu)
   - Select instance type (e.g., `t2.micro` for free tier)
   - Attach your key pair
   - Place instances in the **private subnets**
   - Attach a security group that allows port `8000` from the ALB

2. **Create an Auto Scaling Group**
   - Go to **EC2 → Auto Scaling Groups → Create**
   - Select your launch template
   - Set **Minimum**: `1`, **Desired**: `2`, **Maximum**: `4`
   - Choose both **private subnets** across 2 AZs
   - Name it (e.g., `aws-prod-example`)

> ⚠️ Instances are in **private subnets** — they have **no public IP**. Direct SSH is not possible.

📄 See [docs/02-auto-scaling-group.md](docs/02-auto-scaling-group.md) for detailed steps.

---

### Step 3: Access Instances via Bastion Host

Since instances are in private subnets, use a **Bastion Host** (jump server) in the public subnet.

**3a. Launch a Bastion Host EC2**
- AMI: Amazon Linux 2023 / Ubuntu
- Subnet: **Public Subnet**
- Assign a **Public IP**
- Security Group: Allow SSH (port 22) from your IP

**3b. Copy key file to Bastion and SSH in**

```bash
# Step 1: Connect to the Bastion Host
ssh -i <your-key.pem> ec2-user@<bastion-public-ip>

# Step 2: Copy your key file to the Bastion Host (run from your local machine)
scp -i <your-key.pem> <your-key.pem> ec2-user@<bastion-public-ip>:~

# Step 3: From the Bastion Host, SSH into a private instance
ssh -i <your-key.pem> ec2-user@<private-instance-ip>

# Step 4: Create a simple HTML file
vi index.html
# (Type your HTML content, press ESC, then :wq to save)

# Step 5: Start a Python HTTP server on port 8000
python3 -m http.server 8000
```

> 💡 A helper script is available at [`scripts/ssh-bastion.sh`](scripts/ssh-bastion.sh)

📄 See [docs/03-bastion-host-access.md](docs/03-bastion-host-access.md) for full walkthrough.

---

### Step 4: Configure the Application Load Balancer

1. **Create a Target Group**
   - Go to **EC2 → Target Groups → Create target group**
   - Target type: **Instances**
   - Protocol: **HTTP**, Port: **8000**
   - Health check path: `/`
   - Register your private EC2 instances as targets

2. **Create an Application Load Balancer**
   - Go to **EC2 → Load Balancers → Create → Application Load Balancer**
   - Scheme: **Internet-facing**
   - Select both **public subnets** (across 2 AZs)
   - Security Group: Allow HTTP (port 80) from `0.0.0.0/0`
   - **Listener**: HTTP on port 80 → forward to your target group

3. **Update Security Groups**
   - On your EC2 instances' security group, add an **Inbound Rule**:
     - Type: Custom TCP
     - Port: `8000`
     - Source: the ALB's security group

📄 See [docs/04-load-balancer-setup.md](docs/04-load-balancer-setup.md) for detailed configuration.

---

### Step 5: Verify Load Balancer Traffic Distribution

1. Go to **EC2 → Load Balancers** and copy the **DNS name** of your ALB
2. Paste it in your browser — the ALB resolves to a public IP and forwards traffic to private instances
3. Refresh the page multiple times to see traffic distributed between both instances
4. Monitor target health in **EC2 → Target Groups → Targets tab**

```
ALB DNS: my-alb-123456789.us-east-1.elb.amazonaws.com
         ↓
   Load Balancer (public subnets)
         ↓
   ┌─────┴─────┐
   ▼           ▼
EC2 AZ-1   EC2 AZ-2
(port 8000) (port 8000)
```

> ✅ Both targets should show **Healthy** status once everything is configured correctly.

---

## 🔒 Security Group Rules

| Resource       | Type       | Port | Source / Destination        |
|----------------|------------|------|-----------------------------|
| Bastion Host   | Inbound    | 22   | Your IP (e.g. x.x.x.x/32)  |
| ALB            | Inbound    | 80   | 0.0.0.0/0 (internet)        |
| EC2 (private)  | Inbound    | 8000 | ALB Security Group          |
| EC2 (private)  | Inbound    | 22   | Bastion Host Security Group |
| EC2 (private)  | Outbound   | All  | 0.0.0.0/0 (via NAT Gateway) |

📄 See [docs/05-security-groups.md](docs/05-security-groups.md) for full reference.

---

## 🧹 Cleanup

To avoid AWS charges, delete resources in this order:

1. Delete the **Auto Scaling Group**
2. Terminate the **Bastion Host** EC2 instance
3. Delete the **Application Load Balancer**
4. Delete the **Target Group**
5. Delete the **NAT Gateways** (these incur hourly costs!)
6. Release **Elastic IPs** associated with NAT Gateways
7. Delete the **VPC**

> ⚠️ NAT Gateways are the most expensive component — always delete them first when done testing.

---

## 🤝 Contributing

Pull requests are welcome! For major changes, please open an issue first.

1. Fork the repo
2. Create your branch: `git checkout -b feature/your-feature`
3. Commit your changes: `git commit -m 'Add some feature'`
4. Push to the branch: `git push origin feature/your-feature`
5. Open a Pull Request

---

## 📬 Author

**Khursheed Alam** — [Medium](https://medium.com/@khursheed-alam78) | Cloud, DevOps & AI learner

---

## 📄 License

This project is licensed under the MIT License.
