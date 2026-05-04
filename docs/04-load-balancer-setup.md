# Step 4: Configure the Application Load Balancer

## What is an ALB?

An **Application Load Balancer (ALB)** operates at Layer 7 (HTTP/HTTPS) and distributes incoming traffic across multiple EC2 instances in different Availability Zones. It provides:
- **High Availability**: Routes traffic only to healthy instances
- **Scalability**: Works seamlessly with Auto Scaling
- **Flexibility**: Supports path-based and host-based routing

---

## Part A: Create a Target Group

A Target Group tells the load balancer which instances to send traffic to and how to check if they're healthy.

### Navigate to Target Groups
**EC2 Console → Target Groups → Create target group**

### Configuration

| Setting | Value |
|---|---|
| Target type | Instances |
| Target group name | `prod-target-group` |
| Protocol | HTTP |
| Port | **8000** |
| VPC | `my-prod-vpc` |
| Health check protocol | HTTP |
| Health check path | `/` |
| Healthy threshold | 2 |
| Unhealthy threshold | 3 |
| Timeout | 5 seconds |
| Interval | 30 seconds |

### Register Targets

1. Select both private EC2 instances
2. Set port to **8000**
3. Click **Include as pending below**
4. Click **Create target group**

> ⚠️ Targets will show as **Unhealthy** initially — that's normal until the ALB is set up and security groups are configured.

---

## Part B: Create the Application Load Balancer

### Navigate to Load Balancers
**EC2 Console → Load Balancers → Create load balancer → Application Load Balancer**

### Configuration

| Setting | Value |
|---|---|
| Name | `prod-alb` |
| Scheme | **Internet-facing** |
| IP address type | IPv4 |
| VPC | `my-prod-vpc` |
| Availability Zones | Select **both public subnets** |

### Security Group for ALB

Create or attach a security group with:

| Type | Protocol | Port | Source |
|---|---|---|---|
| HTTP | TCP | 80 | `0.0.0.0/0` (internet) |

### Listener Configuration

| Protocol | Port | Default action |
|---|---|---|
| HTTP | 80 | Forward to `prod-target-group` |

Click **Create load balancer**.

---

## Part C: Update EC2 Security Group

Your private EC2 instances must allow traffic from the ALB on port 8000.

1. Go to **EC2 → Security Groups**
2. Find the security group attached to your private EC2 instances
3. Edit **Inbound Rules** → Add rule:

| Type | Protocol | Port | Source |
|---|---|---|---|
| Custom TCP | TCP | 8000 | **ALB Security Group ID** |

Using the ALB's security group as the source (instead of `0.0.0.0/0`) is a security best practice — it ensures only the ALB can reach your servers on port 8000.

---

## Verifying the Setup

1. Go to **EC2 → Load Balancers** → Select your ALB
2. Copy the **DNS name** (e.g., `prod-alb-123456.us-east-1.elb.amazonaws.com`)
3. Paste into your browser
4. You should see your HTML page!

Check target health: **EC2 → Target Groups → prod-target-group → Targets tab**

Both instances should show ✅ **Healthy**.

---

## Next Step

➡️ [Step 5: Verify Traffic Distribution](../README.md#step-5-verify-load-balancer-traffic-distribution)
