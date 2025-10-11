#!/bin/bash
#
# Flashy OS VM Manager - Interactive menu for managing test VMs
#

GREEN='\033[0;32m'
AMBER='\033[0;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$(dirname "$SCRIPT_DIR")"
VM_DIR="$BUILD_DIR/vms"

print_header() {
    clear
    echo -e "${GREEN}"
    cat << "EOF"
╔════════════════════════════════════════════════════════════════╗
║                                                                ║
║              ┌──────────────┐                                 ║
║              │   [◉◉]       │                                 ║
║              │    │╲╱│      │                                 ║
║              │   ╱│ │╲     │                                 ║
║              └──────────────┘                                 ║
║             F L A S H Y  O S                                  ║
║                                                                ║
║                  VM Manager                                    ║
║                                                                ║
╚════════════════════════════════════════════════════════════════╝
EOF
    echo -e "${NC}"
}

print_menu() {
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "${GREEN}[◉◉] Flashy: \"What would you like to do?\"${NC}"
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo "  1) Create new test VM"
    echo "  2) List existing VMs"
    echo "  3) Launch VM"
    echo "  4) Delete VM"
    echo "  5) Manage snapshots"
    echo "  6) View VM info"
    echo ""
    echo "  0) Exit"
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
    echo -n "Select option: "
}

list_vms() {
    echo -e "\n${GREEN}Existing VMs:${NC}\n"
    
    if [[ ! -d "$VM_DIR" ]] || [[ -z "$(ls -A "$VM_DIR" 2>/dev/null)" ]]; then
        echo "  No VMs found"
        return
    fi
    
    for vm in "$VM_DIR"/*; do
        if [[ -d "$vm" ]]; then
            vm_name=$(basename "$vm")
            disk_size=$(du -h "$vm/disk.qcow2" 2>/dev/null | cut -f1 || echo "N/A")
            echo -e "  ${AMBER}→${NC} $vm_name (Disk: $disk_size)"
        fi
    done
    echo ""
}

create_vm() {
    echo -e "\n${GREEN}Create New Test VM${NC}\n"
    echo "Available editions:"
    echo "  1) flashy-server"
    echo "  2) flashy-lite"
    echo "  3) flashy-gold"
    echo ""
    echo -n "Select edition (1-3): "
    read -r edition_choice
    
    case $edition_choice in
        1) edition="flashy-server" ;;
        2) edition="flashy-lite" ;;
        3) edition="flashy-gold" ;;
        *)
            echo -e "${RED}Invalid choice${NC}"
            return
            ;;
    esac
    
    echo ""
    "$SCRIPT_DIR/create-test-vm.sh" "$edition"
    
    echo ""
    echo -n "Press Enter to continue..."
    read
}

launch_vm() {
    echo -e "\n${GREEN}Launch VM${NC}\n"
    
    list_vms
    
    echo -n "Enter VM name: "
    read -r vm_name
    
    if [[ ! -d "$VM_DIR/$vm_name" ]]; then
        echo -e "${RED}VM not found: $vm_name${NC}"
        sleep 2
        return
    fi
    
    echo ""
    echo "Launch options:"
    echo "  1) Launch with ISO (fresh install)"
    echo "  2) Boot from disk (already installed)"
    echo ""
    echo -n "Select (1-2): "
    read -r boot_choice
    
    cd "$VM_DIR/$vm_name"
    
    case $boot_choice in
        1)
            if [[ -f "launch.sh" ]]; then
                ./launch.sh
            else
                echo -e "${RED}Launch script not found${NC}"
            fi
            ;;
        2)
            if [[ -f "boot-from-disk.sh" ]]; then
                ./boot-from-disk.sh
            else
                echo -e "${RED}Boot script not found${NC}"
            fi
            ;;
        *)
            echo -e "${RED}Invalid choice${NC}"
            ;;
    esac
}

delete_vm() {
    echo -e "\n${GREEN}Delete VM${NC}\n"
    
    list_vms
    
    echo -n "Enter VM name to delete: "
    read -r vm_name
    
    if [[ ! -d "$VM_DIR/$vm_name" ]]; then
        echo -e "${RED}VM not found: $vm_name${NC}"
        sleep 2
        return
    fi
    
    echo -e "${RED}WARNING: This will permanently delete $vm_name${NC}"
    echo -n "Are you sure? (yes/no): "
    read -r confirm
    
    if [[ "$confirm" == "yes" ]]; then
        rm -rf "$VM_DIR/$vm_name"
        echo -e "${GREEN}VM deleted ✓${NC}"
    else
        echo "Cancelled"
    fi
    
    sleep 2
}

manage_snapshots() {
    echo -e "\n${GREEN}Manage Snapshots${NC}\n"
    
    list_vms
    
    echo -n "Enter VM name: "
    read -r vm_name
    
    if [[ ! -d "$VM_DIR/$vm_name" ]]; then
        echo -e "${RED}VM not found: $vm_name${NC}"
        sleep 2
        return
    fi
    
    if [[ ! -f "$VM_DIR/$vm_name/snapshot.sh" ]]; then
        echo -e "${RED}Snapshot script not found${NC}"
        sleep 2
        return
    fi
    
    echo ""
    echo "Snapshot operations:"
    echo "  1) List snapshots"
    echo "  2) Create snapshot"
    echo "  3) Restore snapshot"
    echo "  4) Delete snapshot"
    echo ""
    echo -n "Select (1-4): "
    read -r snap_choice
    
    cd "$VM_DIR/$vm_name"
    
    case $snap_choice in
        1)
            ./snapshot.sh list
            ;;
        2)
            echo -n "Snapshot name: "
            read -r snap_name
            ./snapshot.sh create "$snap_name"
            ;;
        3)
            ./snapshot.sh list
            echo -n "Snapshot name to restore: "
            read -r snap_name
            ./snapshot.sh restore "$snap_name"
            ;;
        4)
            ./snapshot.sh list
            echo -n "Snapshot name to delete: "
            read -r snap_name
            ./snapshot.sh delete "$snap_name"
            ;;
        *)
            echo -e "${RED}Invalid choice${NC}"
            ;;
    esac
    
    echo ""
    echo -n "Press Enter to continue..."
    read
}

view_vm_info() {
    echo -e "\n${GREEN}VM Information${NC}\n"
    
    list_vms
    
    echo -n "Enter VM name: "
    read -r vm_name
    
    if [[ ! -d "$VM_DIR/$vm_name" ]]; then
        echo -e "${RED}VM not found: $vm_name${NC}"
        sleep 2
        return
    fi
    
    vm_path="$VM_DIR/$vm_name"
    disk_file="$vm_path/disk.qcow2"
    
    echo ""
    echo -e "${AMBER}═══════════════════════════════════════════════════════════════${NC}"
    echo -e "VM: ${GREEN}$vm_name${NC}"
    echo -e "${AMBER}═══════════════════════════════════════════════════════════════${NC}"
    echo ""
    
    if [[ -f "$disk_file" ]]; then
        echo "Disk Information:"
        qemu-img info "$disk_file"
        echo ""
        echo "Snapshots:"
        qemu-img snapshot -l "$disk_file" 2>/dev/null || echo "  No snapshots"
    else
        echo "  No disk found"
    fi
    
    echo ""
    echo "Available scripts:"
    for script in "$vm_path"/*.sh; do
        if [[ -f "$script" ]]; then
            echo "  → $(basename "$script")"
        fi
    done
    
    echo ""
    echo -n "Press Enter to continue..."
    read
}

# Main loop
main() {
    while true; do
        print_header
        print_menu
        
        read -r choice
        
        case $choice in
            1) create_vm ;;
            2) list_vms; echo -n "Press Enter to continue..."; read ;;
            3) launch_vm ;;
            4) delete_vm ;;
            5) manage_snapshots ;;
            6) view_vm_info ;;
            0)
                echo -e "\n${GREEN}[◉◉] Flashy: \"Happy testing!\"${NC}\n"
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid option${NC}"
                sleep 1
                ;;
        esac
    done
}

main
