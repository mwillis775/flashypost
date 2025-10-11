# Arch VM Setup Complete! ✅

## What We Just Installed

### 1. **Docker** 🐳
- Container runtime for building Arch ISOs
- Running and accessible
- You're now in the `docker` group (effective after next login)

### 2. **QEMU/KVM Stack** 🖥️
- `qemu-system-x86_64` - Virtual machine emulator
- `libvirt` - VM management library
- `virt-manager` - GUI for managing VMs
- `bridge-utils` - Network bridging for VMs

### 3. **Custom Build Scripts** 🛠️
- `setup-docker-builder.sh` - Sets up Arch Linux container
- `docker-build-iso.sh` - Builds Flashy ISOs in Docker
- Docker image: `flashy-builder` (ready to use!)

---

## Quick Start Guide

### Build Your First Flashy ISO

```bash
cd /home/michael/Flashy/build

# Build Flashy Lite (fastest, ~20-30 min)
sg docker -c './scripts/docker-build-iso.sh flashy-lite'

# Or build other editions:
sg docker -c './scripts/docker-build-iso.sh flashy-server'
sg docker -c './scripts/docker-build-iso.sh flashy-gold'
```

> **Note:** Using `sg docker -c` because group membership requires logout/login.
> After you log out and back in, you can just run: `./scripts/docker-build-iso.sh flashy-lite`

### Test in a VM

After building an ISO:

```bash
# Option 1: Automated script
./scripts/create-test-vm.sh flashy-lite

# Option 2: Interactive VM manager
./scripts/vm-manager.sh

# Option 3: GUI application
virt-manager
```

---

## What Happens During ISO Build

1. **Docker container starts** with Arch Linux
2. **archiso** creates bootable ISO from your configs
3. **Packages are downloaded** from Arch repositories
4. **Custom scripts** run (flashy-welcome, themes, etc.)
5. **ISO is created** in `build/output/` directory

---

## Available Flashy Editions

| Edition | Description | Size | Build Time |
|---------|-------------|------|------------|
| **flashy-server** | Minimal server (no GUI) | ~800MB | ~15 min |
| **flashy-lite** | Lightweight desktop | ~1.5GB | ~25 min |
| **flashy-gold** | Full-featured desktop | ~2.5GB | ~45 min |

---

## Troubleshooting

### "Docker is not running"
```bash
sudo systemctl start docker
sudo systemctl enable docker
```

### "Permission denied" when running Docker
```bash
# Log out and back in, or use:
sg docker -c 'your-command-here'
```

### Build fails with "out of space"
Check disk space:
```bash
df -h
docker system prune -a  # Clean up old images
```

### VM won't start
```bash
# Make sure KVM is available:
lsmod | grep kvm

# Start libvirt:
sudo systemctl start libvirtd
```

---

## Next Steps

1. **Build your first ISO** (see commands above)
2. **Test in VM** to verify everything works
3. **Customize** the archiso configs in `build/archiso-configs/`
4. **Deploy** to real hardware (USB or installation)

---

## System Info

- **Host OS**: Zorin OS 17.3 (Ubuntu 22.04 base)
- **Kernel**: Check with `uname -r`
- **Docker**: Version 28.2.2
- **QEMU**: Installed and ready
- **Build Method**: Docker containers (since not native Arch)

---

## Useful Commands

```bash
# Check Docker images
docker images

# View running containers
docker ps

# List built ISOs
ls -lh build/output/

# Check VM status
virsh list --all

# Monitor disk usage
watch -n 1 df -h
```

---

## Why Docker?

Since you're on **Zorin OS** (Ubuntu-based), you can't natively run Arch's `archiso` tool.
Docker provides an isolated Arch Linux environment where we can build proper Arch ISOs!

The alternative would be:
- Install Arch Linux natively (dual boot)
- Use a separate Arch VM just for building
- Manually set up complex chroot environments

Docker makes this **simple and reproducible**! 🎉
