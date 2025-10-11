# Flashy OS Lite - archiso Configuration

This directory contains the archiso configuration for building Flashy OS Lite edition.

## What's Included

- **XFCE Desktop** - Lightweight and customizable
- **~100 packages** - Zero bloat, everything you need
- **Web3 Ready** - IPFS pre-installed
- **Fallout Aesthetic** - Green phosphor terminal theme
- **Auto-login live user** - Username: `flashy`, Password: `flashy`

## Build the ISO

```bash
cd /home/michael/Flashy/build
sudo ./scripts/build-iso.sh flashy-lite
```

Output ISO will be in: `build/output/`

## Structure

```
flashy-lite/
├── profiledef.sh                    # Build configuration
├── packages.x86_64                  # Package list
├── pacman.conf                      # Pacman configuration
├── grub/
│   └── grub.cfg                     # GRUB boot menu
└── airootfs/                        # Live system files
    ├── root/
    │   └── customize_airootfs.sh    # Customization script
    ├── etc/
    │   └── skel/                    # Default user files
    │       └── .bashrc              # Bash configuration
    └── usr/
        └── local/
            └── bin/
                └── flashy-welcome   # Welcome script
```

## Live Environment

**Default User:**
- Username: `flashy`
- Password: `flashy`
- Auto-login enabled
- Sudo without password

**Features:**
- NetworkManager for WiFi
- Firewall enabled (UFW)
- Power management (TLP)
- Bluetooth support
- Green terminal theme pre-configured

## Testing

After building:

```bash
# Quick test in QEMU
./scripts/test-iso.sh output/flashy-lite-*.iso

# Or create a full test VM
./scripts/create-test-vm.sh flashy-lite
cd vms/flashy-lite-test
./launch.sh
```

## Customization

### Add Packages

Edit `packages.x86_64` and add package names (one per line).

### Change Theme

Edit `airootfs/root/customize_airootfs.sh` to modify colors and themes.

### Modify Boot Menu

Edit `grub/grub.cfg` for boot options.

### Add Custom Files

Place files in `airootfs/` - they'll be copied to the live system.

---

**[◉◉] Flashy: "This is where the magic happens! Let's build something awesome."**
