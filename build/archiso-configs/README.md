# Flashy OS - archiso Configurations

Complete build configurations for all three Flashy OS editions.

## Editions

### 🖥️ Flashy Server
**For:** Servers, mining nodes, headless systems  
**Size:** ~1.5GB ISO  
**Desktop:** None (headless)  
**Packages:** ~60  

### 💻 Flashy Lite  
**For:** Daily driver, privacy-focused users  
**Size:** ~3GB ISO  
**Desktop:** XFCE  
**Packages:** ~100  

### 🌟 Flashy Gold
**For:** Full-featured workstation  
**Size:** ~6GB ISO  
**Desktop:** GNOME  
**Packages:** ~250+  

## Quick Build

```bash
cd /home/michael/Flashy/build

# Build specific edition
sudo ./scripts/build-iso.sh flashy-lite

# Or build all editions
sudo ./scripts/build-all.sh
```

Output ISOs: `build/output/`

## Configuration Structure

Each edition has:

```
flashy-{edition}/
├── profiledef.sh              # Build metadata
├── packages.x86_64            # Package list
├── pacman.conf                # Pacman configuration
├── grub/
│   └── grub.cfg              # Boot menu
└── airootfs/                  # Live system files
    ├── root/
    │   └── customize_airootfs.sh   # Customization script
    ├── etc/
    │   └── skel/              # Default user files
    │       └── .bashrc
    └── usr/
        └── local/
            └── bin/
                └── flashy-welcome  # Welcome script (Lite/Gold)
```

## Requirements

**Build machine:**
- Arch Linux (or Arch-based)
- `archiso` package installed
- `arch-install-scripts` installed
- 20GB+ free disk space
- Root/sudo access

```bash
sudo pacman -S archiso arch-install-scripts
```

## Build Process

The build script:
1. Validates configuration
2. Downloads packages
3. Creates squashfs filesystem
4. Runs `customize_airootfs.sh`
5. Configures bootloader
6. Generates ISO image
7. Creates checksums

## Testing

### Quick test in QEMU:
```bash
./scripts/test-iso.sh output/flashy-lite-*.iso
```

### Full VM test:
```bash
./scripts/create-test-vm.sh flashy-lite
cd vms/flashy-lite-test
./launch.sh
```

## Customization

### Add Packages

Edit `packages.x86_64` in the edition folder:
```
firefox
vim
htop
```

### Modify Live System

Edit `airootfs/root/customize_airootfs.sh`:
- Enable/disable services
- Configure users
- Set defaults
- Install custom packages

### Change Bootloader

Edit `grub/grub.cfg`:
- Boot options
- Kernel parameters
- Theme/colors

### Add Files to Live System

Place files in `airootfs/` directory structure:
```
airootfs/
├── etc/
│   └── hosts              # Custom hosts file
└── usr/
    └── share/
        └── wallpapers/    # Custom wallpapers
```

## Common Build Issues

**Problem:** Package not found  
**Solution:** Update mirrors: `sudo pacman -Sy`

**Problem:** No space left  
**Solution:** Clean work dir: `sudo rm -rf build/work/`

**Problem:** Permission denied  
**Solution:** Run with sudo: `sudo ./scripts/build-iso.sh`

**Problem:** Checksum mismatch  
**Solution:** Update archiso: `sudo pacman -S archiso`

## Features by Edition

| Feature | Server | Lite | Gold |
|---------|--------|------|------|
| Desktop | ❌ | ✅ XFCE | ✅ GNOME |
| Gaming | ❌ | ❌ | ✅ |
| Development | Basic | Basic | Full |
| Office Suite | ❌ | ❌ | ✅ |
| Content Creation | ❌ | ❌ | ✅ |
| Docker | ✅ | ❌ | ✅ |
| IPFS | ✅ | ✅ | ✅ |
| Mining Tools | ✅ | ❌ | ✅ |
| Web Browser | ❌ | Firefox | Firefox + Chromium |
| Auto-login | ❌ | ✅ | ✅ |

## Default Credentials

All editions (live environment):
- **Username:** `flashy`
- **Password:** `flashy`
- **Sudo:** No password required

## Post-Build

After successful build:

1. **Test ISO** in VM
2. **Generate checksums** (automatic)
3. **Create torrent** (optional)
4. **Upload to IPFS** (optional)
5. **Create GitHub release**

## Building for Different Architectures

Currently supports: `x86_64` only

Future: ARM64 support planned

## CI/CD Integration

See `.github/workflows/` for automated builds on:
- Every release tag
- Pull requests (test builds)
- Monthly scheduled builds

## Contributing

To add packages or modify configs:
1. Test locally first
2. Update appropriate `packages.x86_64`
3. Test build
4. Commit changes

---

**[◉◉] Flashy: "These configs are ready to build! Pick your edition and let's go!"**
