#!/bin/bash
#
# Boot flashy-flashy-lite-test from installed disk (no ISO)
#

DISK="$(dirname "$0")/disk.qcow2"

if [[ ! -f "$DISK" ]]; then
    echo "Error: Disk not found: $DISK"
    exit 1
fi

echo "Booting flashy-flashy-lite-test from disk..."
echo ""

qemu-system-x86_64 \
    -enable-kvm \
    -name "flashy-flashy-lite-test" \
    -m 4096 \
    -smp 4 \
    -drive file="$DISK",format=qcow2,if=virtio \
    -boot order=c \
    -vga virtio \
    -display gtk,gl=on \
    -device intel-hda \
    -device hda-duplex \
    -nic user,model=virtio-net-pci,hostfwd=tcp::2222-:22 \
    -monitor stdio
