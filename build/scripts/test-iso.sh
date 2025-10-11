#!/bin/bash
#
# Test Flashy OS ISO in QEMU
#

ISO_FILE="$1"

if [[ -z "$ISO_FILE" ]]; then
    echo "Usage: $0 <path-to-iso>"
    exit 1
fi

if [[ ! -f "$ISO_FILE" ]]; then
    echo "Error: ISO file not found: $ISO_FILE"
    exit 1
fi

# Check if QEMU is installed
if ! command -v qemu-system-x86_64 &>/dev/null; then
    echo "Error: QEMU not installed"
    echo "Install with: sudo pacman -S qemu-full"
    exit 1
fi

echo "Starting QEMU with Flashy OS..."
echo "ISO: $ISO_FILE"
echo ""
echo "Press Ctrl+Alt+G to release mouse"
echo "Press Ctrl+Alt+F to toggle fullscreen"
echo ""

# Run QEMU with reasonable defaults
qemu-system-x86_64 \
    -enable-kvm \
    -m 4G \
    -smp 4 \
    -cdrom "$ISO_FILE" \
    -boot d \
    -vga virtio \
    -display gtk,gl=on \
    -device intel-hda \
    -device hda-duplex \
    -nic user,model=virtio-net-pci
