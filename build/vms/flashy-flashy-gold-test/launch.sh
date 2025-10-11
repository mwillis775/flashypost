#!/bin/bash
#
# Launch Flashy OS Test VM: flashy-flashy-gold-test
#

DISK="$(dirname "$0")/disk.qcow2"
ISO="/home/michael/Flashy/build/output/flashy-gold-2025.10.11-x86_64.iso"

echo "Starting flashy-flashy-gold-test..."
echo ""
echo "Keyboard shortcuts:"
echo "  Ctrl+Alt+G - Release mouse"
echo "  Ctrl+Alt+F - Toggle fullscreen"
echo "  Ctrl+Alt+1 - Switch to VM display"
echo "  Ctrl+Alt+2 - Switch to QEMU monitor"
echo ""

qemu-system-x86_64 \
    -enable-kvm \
    -name "flashy-flashy-gold-test" \
    -m 4096 \
    -smp 4 \
    -drive file="$DISK",format=qcow2,if=virtio \
    -cdrom "$ISO" \
    -boot order=d \
    -vga virtio \
    -display gtk,gl=on \
    -device intel-hda \
    -device hda-duplex \
    -nic user,model=virtio-net-pci,hostfwd=tcp::2222-:22 \
    -monitor stdio
