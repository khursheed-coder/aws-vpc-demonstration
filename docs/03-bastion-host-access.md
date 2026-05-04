# Step 3: Access Private Instances via Bastion Host

## Why a Bastion Host?

Private subnet instances have **no public IP**, so they're not directly reachable from the internet. A **Bastion Host** (also called a Jump Server) is a special EC2 instance placed in the **public subnet** that acts as a secure gateway to access private instances.

```
Your Machine → (SSH) → Bastion Host (public) → (SSH) → EC2 in Private Subnet
```

---

## Part A: Launch the Bastion Host

### Navigate to EC2
**EC2 Console → Instances → Launch Instances**

### Configuration

| Setting | Value |
|---|---|
| Name | `bastion-host` |
| AMI | Amazon Linux 2023 or Ubuntu 22.04 |
| Instance type | `t2.micro` |
| Key pair | Same `.pem` key as your private instances |
| VPC | `my-prod-vpc` |
| Subnet | **Public Subnet** (either AZ) |
| Auto-assign public IP | **Enable** |

### Security Group for Bastion Host

| Type | Protocol | Port | Source |
|---|---|---|---|
| SSH | TCP | 22 | **Your IP only** (e.g., `x.x.x.x/32`) |

> 🔐 Never open SSH to `0.0.0.0/0` on a bastion host — restrict to your IP only.

---

## Part B: SSH into Private Instances

### 1. Copy your key file to the Bastion Host

Run this from your **local machine**:

```bash
scp -i <your-key.pem> <your-key.pem> ec2-user@<bastion-public-ip>:~
```

For Ubuntu AMI, replace `ec2-user` with `ubuntu`.

### 2. SSH into the Bastion Host

```bash
ssh -i <your-key.pem> ec2-user@<bastion-public-ip>
```

### 3. From the Bastion Host, SSH into a private instance

```bash
ssh -i <your-key.pem> ec2-user@<private-instance-ip>
```

Find the private IP in **EC2 Console → Instances → Private IPv4 address**.

---

## Part C: Deploy a Simple Web Application

Once connected to a private EC2 instance:

### Create an HTML file

```bash
vi index.html
```

Press `i` to enter insert mode, paste this content:

```html
<!DOCTYPE html>
<html>
<head><title>Hello from Private Subnet</title></head>
<body>
  <h1>Hello from EC2 Instance!</h1>
  <p>Server: <strong>Instance 1 (AZ-1)</strong></p>
  <p>This server is running in a private subnet behind an ALB.</p>
</body>
</html>
```

Press `ESC`, then type `:wq` and hit Enter to save.

### Start the Python HTTP Server

```bash
python3 -m http.server 8000
```

The server is now listening on port `8000`. Repeat on the second instance with a different label so you can identify which instance serves each request.

---

## Using the Helper Script

A convenience script is included in this repo:

```bash
chmod +x scripts/ssh-bastion.sh
./scripts/ssh-bastion.sh <your-key.pem> <bastion-ip> <private-ip>
```

---

## Next Step

➡️ [Step 4: Configure the Application Load Balancer](04-load-balancer-setup.md)
