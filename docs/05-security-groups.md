# Security Groups Reference

## Overview

Security Groups act as virtual firewalls for your AWS resources. This document lists all security group configurations needed for this architecture.

---

## 1. ALB Security Group (`sg-alb`)

Allows HTTP traffic from the internet to the load balancer.

| Direction | Type | Protocol | Port | Source/Dest |
|---|---|---|---|---|
| Inbound | HTTP | TCP | 80 | `0.0.0.0/0` |
| Outbound | All traffic | All | All | `0.0.0.0/0` |

---

## 2. Bastion Host Security Group (`sg-bastion`)

Allows SSH only from your trusted IP address.

| Direction | Type | Protocol | Port | Source/Dest |
|---|---|---|---|---|
| Inbound | SSH | TCP | 22 | `<your-ip>/32` |
| Outbound | All traffic | All | All | `0.0.0.0/0` |

> 🔐 Replace `<your-ip>` with your actual public IP. Find it at https://checkip.amazonaws.com

---

## 3. Private EC2 Security Group (`sg-private-ec2`)

Allows SSH from bastion and HTTP from ALB only.

| Direction | Type | Protocol | Port | Source/Dest |
|---|---|---|---|---|
| Inbound | SSH | TCP | 22 | `sg-bastion` (SG reference) |
| Inbound | Custom TCP | TCP | 8000 | `sg-alb` (SG reference) |
| Outbound | All traffic | All | All | `0.0.0.0/0` |

> ✅ Using security group references (instead of CIDR ranges) means rules update automatically if IPs change.

---

## Security Best Practices Applied

- **Least privilege**: Each resource only allows the minimum required ports
- **SG chaining**: EC2s only accept traffic from the ALB's SG, not the open internet
- **Bastion restriction**: SSH is locked to a single trusted IP
- **No direct internet access**: Private EC2s have outbound internet via NAT Gateway only (no inbound)
