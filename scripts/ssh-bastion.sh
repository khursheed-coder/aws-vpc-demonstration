#!/bin/bash
# ssh-bastion.sh — Helper script to SSH into a private EC2 instance via Bastion Host
# Usage: ./ssh-bastion.sh <key-file.pem> <bastion-public-ip> <private-instance-ip>

KEY_FILE=$1
BASTION_IP=$2
PRIVATE_IP=$3
USER="ec2-user"  # Change to "ubuntu" if using Ubuntu AMI

if [ -z "$KEY_FILE" ] || [ -z "$BASTION_IP" ] || [ -z "$PRIVATE_IP" ]; then
  echo "Usage: $0 <key-file.pem> <bastion-public-ip> <private-instance-ip>"
  echo "Example: $0 my-key.pem 54.123.45.67 10.0.2.45"
  exit 1
fi

echo "========================================"
echo "  AWS VPC — Bastion Host SSH Helper"
echo "========================================"
echo ""
echo "Step 1: Copying key file to Bastion Host..."
scp -i "$KEY_FILE" -o StrictHostKeyChecking=no "$KEY_FILE" "$USER@$BASTION_IP:~"

echo ""
echo "Step 2: Connecting to Bastion Host, then jumping to private instance..."
echo "        Run the following command from the Bastion Host:"
echo ""
echo "        ssh -i $(basename $KEY_FILE) $USER@$PRIVATE_IP"
echo ""

ssh -i "$KEY_FILE" -o StrictHostKeyChecking=no "$USER@$BASTION_IP"
