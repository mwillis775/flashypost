# Flashy OS Build System

This directory contains everything needed to build bootable Flashy OS ISO images.

## Build Architecture

```
build/
├── archiso-configs/          # Custom archiso configurations
│   ├── flashy-server/        # Server edition config
│   ├── flashy-lite/          # Lite edition config
│   └── flashy-gold/          # Gold edition config
├── scripts/
│   ├── build-iso.sh          # Main build script
│   ├── prepare-chroot.sh     # Chroot customization
│   └── package-iso.sh        # Final ISO packaging
├── packages/
│   ├── custom/               # Custom-built packages
│   └── flashy-meta/          # Metapackages for editions
└── hooks/
    ├── pre-build.sh          # Pre-build hooks
    └── post-build.sh         # Post-build hooks
```

## Prerequisites

**Required on build machine:**
- Arch Linux (or Arch-based distro)
- `archiso` package
- `arch-install-scripts`
- At least 20GB free disk space
- Root/sudo access

## Quick Start

```bash
# Install build dependencies
sudo pacman -S archiso arch-install-scripts

# Build all editions
sudo ./scripts/build-all.sh

# Or build specific edition
sudo ./scripts/build-iso.sh flashy-lite

# Output ISOs will be in: ./output/
```

## Editions

### Server Edition (Minimal)
- **Size:** ~1.5GB
- **Target:** Servers, mining nodes, headless systems
- **Build time:** ~15 minutes

### Flashy-Lite Edition
- **Size:** ~3GB
- **Target:** Daily driver, privacy-focused users
- **Build time:** ~25 minutes

### Flashy-Gold Edition
- **Size:** ~6GB
- **Target:** Full-featured workstation
- **Build time:** ~45 minutes

## Build Process

### 1. Prepare Environment

```bash
cd /home/michael/Flashy/build
sudo ./scripts/prepare-build-env.sh
```

This installs dependencies and sets up the build environment.

### 2. Customize Configuration

Edit the archiso profile:
```bash
cd archiso-configs/flashy-lite/
nano packages.x86_64  # Package list
nano profiledef.sh    # Build settings
```

### 3. Build ISO

```bash
sudo ./scripts/build-iso.sh flashy-lite
```

### 4. Test ISO

```bash
# Test in QEMU
./scripts/test-iso.sh output/flashy-lite-2024.01.01-x86_64.iso
```

## Customization

### Adding Packages

Edit `archiso-configs/{edition}/packages.x86_64`:
```
base
linux
networkmanager
flashy-welcome
# Add your packages here
```

### Custom Branding

Files to modify:
- `airootfs/etc/skel/` - Default user files
- `airootfs/root/` - Root user files  
- `airootfs/usr/share/flashy/` - Branding assets

### Boot Configuration

Edit `archiso-configs/{edition}/grub/grub.cfg` or `archiso-configs/{edition}/syslinux/`.

## Automated Builds

### GitHub Actions

We use GitHub Actions for automated builds on every release:

```yaml
# .github/workflows/build-iso.yml
name: Build Flashy ISO

on:
  push:
    tags:
      - 'v*'

jobs:
  build:
    runs-on: ubuntu-latest
    strategy:
      matrix:
        edition: [server, lite, gold]
    
    steps:
      - uses: actions/checkout@v3
      - name: Build ISO
        run: |
          docker run --privileged \
            -v $PWD:/workspace \
            archlinux:latest \
            /workspace/build/scripts/build-iso.sh ${{ matrix.edition }}
      - name: Upload artifacts
        uses: actions/upload-artifact@v3
        with:
          name: flashy-${{ matrix.edition }}-iso
          path: build/output/*.iso
```

## Custom Packages

### Building Flashy-Specific Packages

```bash
cd packages/custom/flashy-welcome/
makepkg -si
```

### Adding to Build

Copy package to `archiso-configs/{edition}/airootfs/root/packages/` and install in `prepare-chroot.sh`.

## Troubleshooting

### Build fails with "No space left"

Increase disk space or clean build cache:
```bash
sudo rm -rf work/
```

### Package not found

Update mirror list:
```bash
sudo pacman -Sy
```

### Permissions errors

Ensure running with sudo:
```bash
sudo ./scripts/build-iso.sh flashy-lite
```

## Release Checklist

- [ ] Update version in `profiledef.sh`
- [ ] Update package lists
- [ ] Test all editions in VM
- [ ] Build all ISOs
- [ ] Calculate checksums
- [ ] Upload to IPFS
- [ ] Create GitHub release
- [ ] Announce on community channels

## Advanced Topics

### Cross-Architecture Builds

Currently supports x86_64. ARM support planned.

### Signed ISOs

Sign releases with GPG:
```bash
gpg --detach-sign --armor output/flashy-lite-*.iso
```

### Torrent Distribution

Create torrent for P2P distribution:
```bash
transmission-create output/flashy-lite-*.iso \
    --tracker udp://tracker.example.com:6969 \
    --comment "Flashy OS - Digital Freedom"
```

---

*"Build your own freedom."*
