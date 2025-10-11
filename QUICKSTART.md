# Flashy OS - Quick Start Guide

Get Flashy OS up and running in a virtual machine for testing!

## Prerequisites

Install QEMU (virtualization):
```bash
sudo pacman -S qemu-full
```

## Option 1: Interactive VM Manager (Easiest)

```bash
cd /home/michael/Flashy/build/scripts
./vm-manager.sh
```

This launches an interactive menu where you can:
- Create VMs with a few keystrokes
- Launch VMs
- Manage snapshots
- View VM info

## Option 2: Command Line (Quick)

### Step 1: Build an ISO (if not already built)

```bash
cd /home/michael/Flashy/build
sudo ./scripts/build-iso.sh flashy-lite
```

This creates the bootable ISO (~3GB, takes ~25 minutes).

### Step 2: Create a Test VM

```bash
./scripts/create-test-vm.sh flashy-lite
```

This creates:
- 30GB virtual disk
- Launch scripts
- Snapshot utilities

### Step 3: Launch and Install

```bash
cd vms/flashy-lite-test
./launch.sh
```

Follow the installer prompts. Flashy will guide you!

### Step 4: Boot from Installed System

After installation completes:
```bash
./boot-from-disk.sh
```

## VM Tips

### Create Snapshot Before Testing

```bash
cd vms/flashy-lite-test
./snapshot.sh create fresh-install
```

### Restore Snapshot Later

```bash
./snapshot.sh restore fresh-install
```

### SSH into VM

After installation and enabling SSH:
```bash
ssh -p 2222 user@localhost
```

## Testing All Editions

Build and test all three editions:

```bash
# Build all ISOs
sudo ./scripts/build-all.sh

# Create VMs for each
./scripts/create-test-vm.sh flashy-server
./scripts/create-test-vm.sh flashy-lite
./scripts/create-test-vm.sh flashy-gold
```

## Keyboard Shortcuts in VM

- **Ctrl+Alt+G** - Release mouse from VM
- **Ctrl+Alt+F** - Toggle fullscreen
- **Ctrl+Alt+1** - Switch to VM display
- **Ctrl+Alt+2** - Switch to QEMU monitor

## Quick VM Specs

| Edition | RAM | CPUs | Disk | Build Time |
|---------|-----|------|------|------------|
| Server  | 2GB | 2    | 20GB | ~15 min    |
| Lite    | 4GB | 4    | 30GB | ~25 min    |
| Gold    | 4GB | 4    | 30GB | ~45 min    |

## Directory Structure

```
Flashy/
└── build/
    ├── scripts/
    │   ├── vm-manager.sh          # Interactive VM manager
    │   ├── create-test-vm.sh      # Create test VM
    │   ├── build-iso.sh           # Build ISO
    │   ├── build-all.sh           # Build all editions
    │   └── test-iso.sh            # Quick ISO test
    ├── output/                     # Built ISOs
    └── vms/                        # Test VMs
        └── flashy-lite-test/
            ├── disk.qcow2          # Virtual disk
            ├── launch.sh           # Launch with ISO
            ├── boot-from-disk.sh   # Boot installed system
            └── snapshot.sh         # Manage snapshots
```

## Troubleshooting

**"KVM not available"**
- Check virtualization enabled in BIOS
- Install kernel modules: `sudo pacman -S linux-headers`

**"ISO not found"**
- Build ISO first: `sudo ./scripts/build-iso.sh flashy-lite`

**VM runs slow**
- Enable KVM acceleration (automatic if available)
- Increase RAM/CPU in `create-test-vm.sh`

**Can't release mouse**
- Press Ctrl+Alt+G

## Next Steps

After successful VM test:
1. Test all features (Web3, mining, etc.)
2. Create snapshots at key points
3. Flash to USB for real hardware: `sudo dd if=output/flashy-lite.iso of=/dev/sdX bs=4M`

---

**[◉◉] Flashy: "Ready to reclaim your digital freedom? Let's go!"**
