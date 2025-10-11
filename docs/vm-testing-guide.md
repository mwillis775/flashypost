# Testing Flashy OS in a Virtual Machine

This guide covers testing Flashy OS installations in virtual machines before deploying to real hardware.

## Quick Start

```bash
# Install QEMU/KVM
sudo pacman -S qemu-full virt-manager libvirt

# Create a test VM
cd /home/michael/Flashy/build/scripts
./create-test-vm.sh flashy-lite

# Or use the interactive VM manager
./vm-manager.sh
```

---

## Virtual Machine Platforms

### QEMU/KVM (Recommended)

**Pros:**
- Native on Linux
- Best performance with KVM
- Command-line scriptable
- Free and open source

**Cons:**
- Slightly complex setup

### VirtualBox

**Pros:**
- User-friendly GUI
- Cross-platform
- Easy snapshots

**Cons:**
- Slower than KVM
- Proprietary extensions

### VMware Workstation

**Pros:**
- Professional features
- Good performance
- Easy to use

**Cons:**
- Commercial software
- Not fully open source

---

## QEMU/KVM Setup

### Install Dependencies

```bash
sudo pacman -S qemu-full virt-manager libvirt dnsmasq bridge-utils ebtables

# Enable libvirt service
sudo systemctl enable --now libvirtd

# Add your user to libvirt group
sudo usermod -aG libvirt $USER

# Re-login for group changes to take effect
```

### Create Virtual Machine

**Automatic (recommended):**
```bash
./scripts/create-test-vm.sh flashy-lite
```

**Manual:**
```bash
# Create disk image (20GB)
qemu-img create -f qcow2 flashy-test.qcow2 20G

# Boot from ISO
qemu-system-x86_64 \
    -enable-kvm \
    -m 4096 \
    -smp 4 \
    -drive file=flashy-test.qcow2,format=qcow2 \
    -cdrom output/flashy-lite-2024.01.01-x86_64.iso \
    -boot order=d \
    -vga virtio \
    -display gtk,gl=on \
    -device intel-hda \
    -device hda-duplex \
    -nic user,model=virtio-net-pci,hostfwd=tcp::2222-:22
```

### VM Specifications

**Minimum:**
- RAM: 2GB
- CPU: 2 cores
- Disk: 15GB

**Recommended:**
- RAM: 4GB
- CPU: 4 cores
- Disk: 30GB

**For Testing Mining:**
- RAM: 8GB
- CPU: 8 cores
- Disk: 50GB

---

## VirtualBox Setup

### Install VirtualBox

```bash
sudo pacman -S virtualbox virtualbox-host-modules-arch
sudo modprobe vboxdrv
```

### Create VM

1. **Open VirtualBox**
2. **New VM:**
   - Name: Flashy OS Test
   - Type: Linux
   - Version: Arch Linux (64-bit)
   - RAM: 4096 MB
   - Disk: 30 GB (VDI, dynamically allocated)

3. **Settings:**
   - System → Processor: 4 CPUs
   - System → Enable EFI
   - Display → Video Memory: 128 MB
   - Display → Graphics Controller: VBoxVGA or VMSVGA
   - Storage → Add ISO to optical drive
   - Network → Adapter 1: NAT or Bridged

4. **Start and Install**

---

## Virt-Manager (GUI for QEMU/KVM)

### Install and Launch

```bash
sudo pacman -S virt-manager
virt-manager
```

### Create VM via GUI

1. **File → New Virtual Machine**
2. **Local install media → Browse to ISO**
3. **Choose OS:**
   - Type: Linux
   - Version: Arch Linux
4. **Memory & CPU:**
   - RAM: 4096 MB
   - CPUs: 4
5. **Storage:**
   - Create disk: 30 GB
6. **Network:**
   - Virtual network 'default': NAT
7. **Finish and begin installation**

---

## Testing Checklist

### 1. Boot Test
- [ ] ISO boots successfully
- [ ] GRUB menu appears
- [ ] Flashy boot splash displays
- [ ] Reaches live environment

### 2. Live Environment Test
- [ ] Desktop loads (for Lite/Gold editions)
- [ ] Terminal works
- [ ] Network connectivity
- [ ] Flashy mascot appears
- [ ] [as] command works

### 3. Installation Test
- [ ] Installer launches (`flashy-installer.sh`)
- [ ] Disk partitioning works
- [ ] Base system installs
- [ ] Bootloader installs
- [ ] User account created
- [ ] Web3 components optional install

### 4. First Boot Test
- [ ] System boots from disk
- [ ] GRUB works
- [ ] Boot splash appears
- [ ] Login prompt appears
- [ ] User can log in

### 5. Post-Install Test
- [ ] Network works
- [ ] Package manager (pacman) works
- [ ] Terminal theme applied
- [ ] Flashy mascot accessible
- [ ] Web3 services running (if enabled)

### 6. Desktop Test (Lite/Gold)
- [ ] Desktop environment loads
- [ ] Flashy themes applied
- [ ] Icons and wallpapers present
- [ ] Applications launch
- [ ] Settings work

### 7. Web3 Test (Optional)
- [ ] IPFS daemon starts
- [ ] Can connect to IPFS network
- [ ] Flashy Vault accessible
- [ ] Mining works (if enabled)

---

## Automated Testing

### Run Full Test Suite

```bash
./scripts/run-vm-tests.sh flashy-lite
```

This script:
1. Creates fresh VM
2. Boots ISO
3. Runs automated installation
4. Reboots
5. Runs post-install checks
6. Generates test report

### Test Report Example

```
╔════════════════════════════════════════════════════════════════╗
║                 FLASHY OS TEST REPORT                          ║
╚════════════════════════════════════════════════════════════════╝

Edition: flashy-lite
ISO: flashy-lite-2024.01.01-x86_64.iso
Date: 2025-10-09 14:30:00

BOOT TESTS:              ✓ PASSED
LIVE ENVIRONMENT:        ✓ PASSED
INSTALLATION:            ✓ PASSED
FIRST BOOT:              ✓ PASSED
PACKAGE MANAGER:         ✓ PASSED
TERMINAL THEME:          ✓ PASSED
DESKTOP ENVIRONMENT:     ✓ PASSED
WEB3 COMPONENTS:         ✓ PASSED

Overall: ✓ ALL TESTS PASSED

[◉◉] Flashy: "Looking good! Ready for release!"
```

---

## Snapshot Management

### QEMU Snapshots

```bash
# Create snapshot
qemu-img snapshot -c "fresh-install" flashy-test.qcow2

# List snapshots
qemu-img snapshot -l flashy-test.qcow2

# Restore snapshot
qemu-img snapshot -a "fresh-install" flashy-test.qcow2

# Delete snapshot
qemu-img snapshot -d "fresh-install" flashy-test.qcow2
```

### VirtualBox Snapshots

Use VirtualBox GUI:
1. VM → Snapshots
2. Take snapshot before installation
3. Restore if needed

---

## Network Configuration

### NAT (Default)
- VM can access internet
- Host cannot access VM (except port forwards)
- Good for basic testing

### Bridged
- VM gets IP on your LAN
- Acts like physical machine
- Good for network testing

### Host-Only
- VM and host can communicate
- No internet access
- Good for isolated testing

### Port Forwarding (NAT)

Forward SSH from host to VM:
```bash
-nic user,hostfwd=tcp::2222-:22
```

Then connect:
```bash
ssh -p 2222 user@localhost
```

---

## Performance Tuning

### Enable KVM Acceleration

```bash
# Check if KVM is available
lsmod | grep kvm

# Should see: kvm_intel or kvm_amd
```

Add to QEMU command:
```bash
-enable-kvm
```

### Allocate More Resources

```bash
-m 8192          # 8GB RAM
-smp 8           # 8 CPU cores
```

### Use virtio Drivers

```bash
-drive file=disk.qcow2,format=qcow2,if=virtio
-nic user,model=virtio-net-pci
-vga virtio
```

### Enable OpenGL

```bash
-display gtk,gl=on
```

---

## Troubleshooting

### VM Won't Boot

**Check:**
- BIOS/UEFI settings
- Boot order
- ISO integrity (verify checksums)
- Virtualization enabled in host BIOS

### Slow Performance

**Solutions:**
- Enable KVM acceleration
- Use virtio drivers
- Allocate more RAM/CPU
- Use SSD for VM disk images

### No Network

**Check:**
- Network adapter enabled in VM settings
- Correct network mode (NAT/Bridged)
- Host firewall not blocking

**Test:**
```bash
ping -c 4 8.8.8.8
```

### Display Issues

**Try:**
- Different graphics controllers (VGA, VMSVGA, virtio)
- Disable 3D acceleration
- Update guest additions/drivers

### Installation Fails

**Debug:**
1. Check VM logs
2. Try manual installation
3. Verify disk space
4. Check RAM allocation

---

## Remote Access

### SSH into VM

```bash
# Start VM with SSH port forward
qemu-system-x86_64 ... -nic user,hostfwd=tcp::2222-:22

# After installation and SSH setup
ssh -p 2222 user@localhost
```

### VNC Access

```bash
# Add to QEMU command
-vnc :1

# Connect with VNC client
vncviewer localhost:5901
```

---

## Multi-VM Testing

### Test All Editions Simultaneously

```bash
./scripts/test-all-editions.sh
```

Creates 3 VMs:
- VM1: flashy-server on :5901
- VM2: flashy-lite on :5902
- VM3: flashy-gold on :5903

### Test Network Between VMs

Create virtual network for VM communication:
```bash
sudo virsh net-define flashy-network.xml
sudo virsh net-start flashy-network
```

---

## Cloud Testing

### Test on Cloud Platforms

**Convert to cloud format:**
```bash
# For AWS (AMI)
qemu-img convert -f qcow2 -O vpc flashy.qcow2 flashy.vpc

# For Azure (VHD)
qemu-img convert -f qcow2 -O vpc flashy.qcow2 flashy.vhd

# For Google Cloud
qemu-img convert -f qcow2 -O raw flashy.qcow2 disk.raw
tar -Sczf flashy-gcp.tar.gz disk.raw
```

---

## Continuous Integration

### Automated VM Testing in CI/CD

```yaml
# .github/workflows/test-vm.yml
name: VM Installation Test

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
      - uses: actions/checkout@v3
      
      - name: Install QEMU
        run: sudo apt-get install -y qemu-system-x86
      
      - name: Download ISO
        run: wget https://releases.flashy-os.org/latest.iso
      
      - name: Run VM Test
        run: ./scripts/automated-vm-test.sh latest.iso
      
      - name: Upload Test Results
        uses: actions/upload-artifact@v3
        with:
          name: test-results
          path: test-results/
```

---

## Tips & Best Practices

1. **Always snapshot before testing**
   - Easy rollback if something breaks

2. **Test each edition separately**
   - Different requirements and features

3. **Use automation scripts**
   - Consistent, repeatable tests

4. **Monitor resource usage**
   - RAM, CPU, disk I/O during installation

5. **Test both BIOS and UEFI**
   - Different boot paths

6. **Verify checksums**
   - Ensure ISO integrity before testing

7. **Keep test VMs separate**
   - Don't mix testing and development

8. **Document all issues**
   - Create bug reports with reproduction steps

---

*"Test in VMs, deploy with confidence."*
