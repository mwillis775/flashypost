#!/bin/bash
#
# Create Test VM for Flashy OS
#

set -e

GREEN='\033[0;32m'
AMBER='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m'

EDITION="${1:-flashy-lite}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$(dirname "$SCRIPT_DIR")"
VM_DIR="$BUILD_DIR/vms"
OUTPUT_DIR="$BUILD_DIR/output"

# VM Configuration
VM_NAME="flashy-${EDITION}-test"
DISK_SIZE="30G"
RAM="4096"
CPUS="4"
VNC_PORT="5900"

print_flashy() {
    echo -e "${GREEN}"
    cat << "EOF"
     ┌──────────────┐
     │   [◉◉]       │
     │    │╲╱│      │
     │   ╱│ │╲     │
     └──────────────┘
    F L A S H Y  O S
    VM Test Environment
EOF
    echo -e "${NC}"
}

print_section() {
    echo -e "\n${GREEN}[◉◉] Flashy: $1${NC}\n"
}

print_status() {
    echo -e "${AMBER}[>]${NC} $1"
}

print_error() {
    echo -e "${RED}[!]${NC} Error: $1"
}

# Check dependencies
check_deps() {
    print_section "Checking dependencies..."
    
    if ! command -v qemu-system-x86_64 &>/dev/null; then
        print_error "QEMU not installed"
        echo "Install with: sudo pacman -S qemu-full"
        exit 1
    fi
    
    print_status "QEMU installed ✓"
}

# Find ISO file
find_iso() {
    print_section "Looking for ISO file..."
    
    # Try different naming patterns
    ISO_FILE=$(ls "$OUTPUT_DIR"/${EDITION}*.iso 2>/dev/null | head -1)
    if [[ -z "$ISO_FILE" ]]; then
        ISO_FILE=$(ls "$OUTPUT_DIR"/flashy-${EDITION}*.iso 2>/dev/null | head -1)
    fi
    
    if [[ -z "$ISO_FILE" ]]; then
        print_error "ISO not found for $EDITION"
        echo "Build it first: ./scripts/docker-build-iso.sh $EDITION"
        exit 1
    fi
    
    print_status "Found: $ISO_FILE"
}

# Create VM directory
create_vm_dir() {
    print_section "Creating VM environment..."
    
    mkdir -p "$VM_DIR/$VM_NAME"
    cd "$VM_DIR/$VM_NAME"
    
    print_status "VM directory: $VM_DIR/$VM_NAME"
}

# Create disk image
create_disk() {
    print_section "Creating virtual disk..."
    
    DISK_FILE="$VM_DIR/$VM_NAME/disk.qcow2"
    
    if [[ -f "$DISK_FILE" ]]; then
        print_status "Disk already exists, backing it up..."
        mv "$DISK_FILE" "$DISK_FILE.backup.$(date +%s)"
    fi
    
    qemu-img create -f qcow2 "$DISK_FILE" "$DISK_SIZE"
    
    print_status "Created $DISK_SIZE disk ✓"
}

# Create launch script
create_launch_script() {
    print_section "Creating launch script..."
    
    LAUNCH_SCRIPT="$VM_DIR/$VM_NAME/launch.sh"
    
    cat > "$LAUNCH_SCRIPT" << EOF
#!/bin/bash
#
# Launch Flashy OS Test VM: $VM_NAME
#

DISK="\$(dirname "\$0")/disk.qcow2"
ISO="$ISO_FILE"

echo "Starting $VM_NAME..."
echo ""
echo "Keyboard shortcuts:"
echo "  Ctrl+Alt+G - Release mouse"
echo "  Ctrl+Alt+F - Toggle fullscreen"
echo "  Ctrl+Alt+1 - Switch to VM display"
echo "  Ctrl+Alt+2 - Switch to QEMU monitor"
echo ""

qemu-system-x86_64 \\
    -enable-kvm \\
    -name "$VM_NAME" \\
    -m $RAM \\
    -smp $CPUS \\
    -drive file="\$DISK",format=qcow2,if=virtio \\
    -cdrom "\$ISO" \\
    -boot order=d \\
    -vga virtio \\
    -display gtk,gl=on \\
    -device intel-hda \\
    -device hda-duplex \\
    -nic user,model=virtio-net-pci,hostfwd=tcp::2222-:22 \\
    -monitor stdio
EOF

    chmod +x "$LAUNCH_SCRIPT"
    
    print_status "Launch script created ✓"
}

# Create boot-from-disk script
create_disk_boot_script() {
    print_section "Creating disk boot script..."
    
    BOOT_SCRIPT="$VM_DIR/$VM_NAME/boot-from-disk.sh"
    
    cat > "$BOOT_SCRIPT" << EOF
#!/bin/bash
#
# Boot $VM_NAME from installed disk (no ISO)
#

DISK="\$(dirname "\$0")/disk.qcow2"

if [[ ! -f "\$DISK" ]]; then
    echo "Error: Disk not found: \$DISK"
    exit 1
fi

echo "Booting $VM_NAME from disk..."
echo ""

qemu-system-x86_64 \\
    -enable-kvm \\
    -name "$VM_NAME" \\
    -m $RAM \\
    -smp $CPUS \\
    -drive file="\$DISK",format=qcow2,if=virtio \\
    -boot order=c \\
    -vga virtio \\
    -display gtk,gl=on \\
    -device intel-hda \\
    -device hda-duplex \\
    -nic user,model=virtio-net-pci,hostfwd=tcp::2222-:22 \\
    -monitor stdio
EOF

    chmod +x "$BOOT_SCRIPT"
    
    print_status "Disk boot script created ✓"
}

# Create snapshot helper
create_snapshot_script() {
    SNAPSHOT_SCRIPT="$VM_DIR/$VM_NAME/snapshot.sh"
    
    cat > "$SNAPSHOT_SCRIPT" << 'EOF'
#!/bin/bash
#
# Manage VM snapshots
#

DISK="$(dirname "$0")/disk.qcow2"
ACTION="$1"
SNAPSHOT_NAME="${2:-snapshot-$(date +%Y%m%d-%H%M%S)}"

case "$ACTION" in
    create|c)
        echo "Creating snapshot: $SNAPSHOT_NAME"
        qemu-img snapshot -c "$SNAPSHOT_NAME" "$DISK"
        echo "Snapshot created ✓"
        ;;
    list|l)
        echo "Snapshots in $DISK:"
        qemu-img snapshot -l "$DISK"
        ;;
    restore|r)
        if [[ -z "$2" ]]; then
            echo "Error: Snapshot name required"
            echo "Usage: $0 restore <snapshot-name>"
            exit 1
        fi
        echo "Restoring snapshot: $SNAPSHOT_NAME"
        qemu-img snapshot -a "$SNAPSHOT_NAME" "$DISK"
        echo "Snapshot restored ✓"
        ;;
    delete|d)
        if [[ -z "$2" ]]; then
            echo "Error: Snapshot name required"
            echo "Usage: $0 delete <snapshot-name>"
            exit 1
        fi
        echo "Deleting snapshot: $SNAPSHOT_NAME"
        qemu-img snapshot -d "$SNAPSHOT_NAME" "$DISK"
        echo "Snapshot deleted ✓"
        ;;
    *)
        echo "Usage: $0 {create|list|restore|delete} [snapshot-name]"
        echo ""
        echo "Examples:"
        echo "  $0 create fresh-install"
        echo "  $0 list"
        echo "  $0 restore fresh-install"
        echo "  $0 delete old-snapshot"
        exit 1
        ;;
esac
EOF

    chmod +x "$SNAPSHOT_SCRIPT"
}

# Print summary
print_summary() {
    print_section "VM Ready!"
    
    echo -e "${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                 TEST VM CREATED                                ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "  VM Name:    ${AMBER}$VM_NAME${NC}"
    echo -e "  Edition:    ${AMBER}$EDITION${NC}"
    echo -e "  RAM:        ${AMBER}$RAM MB${NC}"
    echo -e "  CPUs:       ${AMBER}$CPUS${NC}"
    echo -e "  Disk:       ${AMBER}$DISK_SIZE${NC}"
    echo -e "  Location:   ${AMBER}$VM_DIR/$VM_NAME${NC}"
    echo ""
    echo -e "${GREEN}[◉◉] Flashy: \"Your test VM is ready! Let's install!\"${NC}"
    echo ""
    echo "Next steps:"
    echo ""
    echo "  1. Launch VM and install:"
    echo -e "     ${AMBER}cd $VM_DIR/$VM_NAME${NC}"
    echo -e "     ${AMBER}./launch.sh${NC}"
    echo ""
    echo "  2. After installation, boot from disk:"
    echo -e "     ${AMBER}./boot-from-disk.sh${NC}"
    echo ""
    echo "  3. Manage snapshots:"
    echo -e "     ${AMBER}./snapshot.sh create fresh-install${NC}"
    echo -e "     ${AMBER}./snapshot.sh list${NC}"
    echo -e "     ${AMBER}./snapshot.sh restore fresh-install${NC}"
    echo ""
    echo "  4. SSH access (after installation):"
    echo -e "     ${AMBER}ssh -p 2222 user@localhost${NC}"
    echo ""
}

# Main
main() {
    print_flashy
    
    check_deps
    find_iso
    create_vm_dir
    create_disk
    create_launch_script
    create_disk_boot_script
    create_snapshot_script
    print_summary
}

main
