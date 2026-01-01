#!/bin/bash

set -e

echo "=== Creating Ubuntu 22.04 Cloud-Init Template ==="
echo ""

TEMPLATE_ID=9000
TEMPLATE_NAME="ubuntu-22.04-template"
STORAGE="local-lvm"
BRIDGE="vmbr0"

echo "1. Downloading Ubuntu 22.04 cloud image..."
cd /tmp
wget -O jammy-server-cloudimg-amd64.img https://cloud-images.ubuntu.com/jammy/current/jammy-server-cloudimg-amd64.img

echo "2. Creating VM $TEMPLATE_ID..."
qm create $TEMPLATE_ID --name $TEMPLATE_NAME --memory 2048 --cores 2 --net0 virtio,bridge=$BRIDGE

echo "3. Importing disk image..."
qm importdisk $TEMPLATE_ID jammy-server-cloudimg-amd64.img $STORAGE

echo "4. Configuring VM..."
qm set $TEMPLATE_ID --scsihw virtio-scsi-pci --scsi0 $STORAGE:vm-$TEMPLATE_ID-disk-0
qm set $TEMPLATE_ID --boot c --bootdisk scsi0
qm set $TEMPLATE_ID --ide2 $STORAGE:cloudinit
qm set $TEMPLATE_ID --serial0 socket --vga serial0
qm set $TEMPLATE_ID --agent enabled=1

echo "5. Setting up cloud-init..."
qm set $TEMPLATE_ID --ciuser root
qm set $TEMPLATE_ID --sshkeys ~/.ssh/authorized_keys
qm set $TEMPLATE_ID --ipconfig0 ip=dhcp

echo "6. Resizing disk to 50G..."
qm resize $TEMPLATE_ID scsi0 +48G

echo "7. Converting to template..."
qm template $TEMPLATE_ID

echo "8. Cleaning up..."
rm -f /tmp/jammy-server-cloudimg-amd64.img

echo ""
echo "✅ Ubuntu template created successfully!"
echo "   Template ID: $TEMPLATE_ID"
echo "   Template Name: $TEMPLATE_NAME"
echo ""
echo "To test the template:"
echo "  qm clone $TEMPLATE_ID 999 --name test-ubuntu"
echo "  qm start 999"
echo ""

