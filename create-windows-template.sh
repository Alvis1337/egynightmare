#!/bin/bash
# Create Windows 10 Template for Proxmox
# This script creates the VM - you'll need to install Windows manually
# Run this script on your Proxmox host as root

set -e

echo "=== Creating Windows 10 Template ==="
echo ""

# Configuration
TEMPLATE_ID=9001
TEMPLATE_NAME="win10-q35-template"
STORAGE="local-lvm"
BRIDGE="vmbr0"
ISO_STORAGE="local"
WIN_ISO="26100.1_PROFESSIONAL_X64_EN-US.ISO"  # Change to your Windows ISO filename
VIRTIO_ISO="virtio-win.iso"

# Check if ISOs exist
echo "1. Checking for required ISOs..."
if ! pvesm list $ISO_STORAGE | grep -q "$WIN_ISO"; then
    echo "⚠️  WARNING: Windows ISO '$WIN_ISO' not found in $ISO_STORAGE:iso/"
    echo "   Please upload your Windows 10 ISO to Proxmox first"
    echo "   Upload via: Datacenter → Storage → $ISO_STORAGE → ISO Images → Upload"
fi

if ! pvesm list $ISO_STORAGE | grep -q "$VIRTIO_ISO"; then
    echo "⚠️  WARNING: VirtIO drivers ISO '$VIRTIO_ISO' not found"
    echo "   Downloading VirtIO drivers..."
    cd /var/lib/vz/template/iso/
    wget https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/virtio-win.iso
fi

# Create VM with Q35 machine type and OVMF (UEFI)
echo ""
echo "2. Creating VM $TEMPLATE_ID with Q35 and UEFI..."
qm create $TEMPLATE_ID \
    --name $TEMPLATE_NAME \
    --memory 8192 \
    --cores 4 \
    --sockets 1 \
    --cpu host \
    --machine q35 \
    --bios ovmf \
    --scsihw virtio-scsi-pci \
    --net0 virtio,bridge=$BRIDGE \
    --ostype win10

echo "3. Adding EFI disk..."
qm set $TEMPLATE_ID --efidisk0 $STORAGE:1,format=raw,efitype=4m,pre-enrolled-keys=1

echo "4. Adding main disk (100GB)..."
qm set $TEMPLATE_ID --scsi0 $STORAGE:100,format=raw

echo "5. Mounting Windows installation ISO..."
qm set $TEMPLATE_ID --ide0 $ISO_STORAGE:iso/$WIN_ISO,media=cdrom

echo "6. Mounting VirtIO drivers ISO..."
qm set $TEMPLATE_ID --ide2 $ISO_STORAGE:iso/$VIRTIO_ISO,media=cdrom

qm set $TEMPLATE_ID --boot order=scsi0\;ide0\;ide2

qm set $TEMPLATE_ID --agent enabled=1


echo ""
echo "✅ Windows 10 VM created successfully!"
echo "   VM ID: $TEMPLATE_ID"
echo "   VM Name: $TEMPLATE_NAME"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "⚠️  IMPORTANT: Manual steps required!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "NEXT STEPS:"
echo ""
echo "1. Start the VM and install Windows:"
echo "   qm start $TEMPLATE_ID"
echo ""
echo "2. Open VM console in Proxmox UI:"
echo "   https://192.168.5.121:8006"
echo ""
echo "3. During Windows installation:"
echo "   - Press 'Load driver' when you see disk selection"
echo "   - Browse to E:\\ (VirtIO ISO)"
echo "   - Install drivers from: E:\\viostor\\w10\\amd64"
echo "   - Complete Windows installation"
echo ""
echo "4. After Windows boots:"
echo "   - Install VirtIO drivers: E:\\virtio-win-guest-tools.exe"
echo "   - Install QEMU Guest Agent (included in above)"
echo "   - Run Windows Update"
echo "   - Install any additional software you need"
echo "   - Enable RDP (optional but recommended)"
echo "   - Create/configure user account"
echo ""
echo "5. Prepare for template conversion:"
echo "   - Run: C:\\Windows\\System32\\Sysprep\\sysprep.exe"
echo "   - Select: 'Enter System Out-of-Box Experience (OOBE)'"
echo "   - Check: 'Generalize'"
echo "   - Select: 'Shutdown'"
echo "   - Click OK and wait for VM to shutdown"
echo ""
echo "6. After sysprep shutdown, convert to template:"
echo "   qm template $TEMPLATE_ID"
echo ""
echo "7. Eject ISOs from template (optional):"
echo "   qm set $TEMPLATE_ID --ide0 none"
echo "   qm set $TEMPLATE_ID --ide2 none"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Estimated time: 30-45 minutes for full installation"
echo ""

