# 🖥️ Flashy OS

**A Post-Nuclear Arch Linux Distribution**

Flashy OS is a custom Arch Linux distribution featuring a Fallout-inspired terminal aesthetic with full desktop environment support. Built for vault dwellers who appreciate retro computing with modern functionality.

![Terminal Green](https://img.shields.io/badge/Terminal-00ff41-brightgreen) ![Arch Linux](https://img.shields.io/badge/Based%20On-Arch%20Linux-1793D1) ![License](https://img.shields.io/badge/License-MIT-blue)

## ✨ Features

### 🎨 **Visual Design**
- **Terminal Green Theme** - Classic Fallout aesthetic (#00ff41 on #001100)
- **Custom Boot Experience** - Themed GRUB bootloader and Plymouth splash
- **Complete Icon Set** - 41+ custom terminal green icons (Bootstrap Icons)
- **Window Decorations** - Custom XFWM4 button designs
- **Wallpaper** - Post-nuclear themed desktop background

### 💻 **Three Editions**
- **flashy-lite** - Lightweight XFCE desktop (~2.5GB ISO)
- **flashy-gold** - Full-featured GNOME desktop (~6.9GB ISO)
- **flashy-server** - Minimal server installation (~1.5GB ISO)

### 🛠️ **Installation**
- **CLI Installer** - 1500+ line terminal installer with 12 interactive menus
- **GUI Installer** - YAD-based graphical installer with hardware detection
- **Hardware Auto-Detection** - "Use Best Settings" option scans your system
- **Desktop Environment Options** - XFCE, GNOME, KDE Plasma, i3, Hyprland

### 🎮 **Easter Eggs**
- **`[as]` Command** - Listen to the Fallout opening theme (Ink Spots - "Maybe")
- **Screensaver** - Retro terminal animations
- **MOTD** - Custom message of the day with ASCII art

## 🚀 Quick Start

### Building the ISO

```bash
# Clone the repository
git clone https://github.com/mwillis775/flashy.git
cd flashy

# Setup Docker builder
cd build
./scripts/setup-docker-builder.sh

# Build an edition
./scripts/docker-build-iso.sh flashy-gold    # Full edition
./scripts/docker-build-iso.sh flashy-lite    # Lightweight edition
./scripts/docker-build-iso.sh flashy-server  # Server edition

# ISO will be in build/output/
```

### Testing in VM

```bash
# Create and launch test VM
./scripts/create-test-vm.sh flashy-gold
cd vms/flashy-flashy-gold-test
./launch.sh
```

### Installing to Real Hardware

1. **Flash to USB** using Ventoy or dd:
   ```bash
   # Using dd (⚠️ DANGER: Double-check device name!)
   sudo dd if=output/flashy-gold-*.iso of=/dev/sdX bs=4M status=progress
   
   # Or use Ventoy for multi-boot USB
   ```

2. **Boot from USB** and select "Boot Flashy OS"

3. **Run Installer**:
   - GUI: Click "Install Flashy OS" from desktop
   - CLI: Run `sudo flashy-installer.sh` in terminal
   - Quick download: `curl -O https://raw.githubusercontent.com/mwillis775/flashy/main/distro/flashy-installer.sh`

## 📁 Project Structure

```
flashy/
├── build/
│   ├── archiso-configs/      # ISO configurations for each edition
│   │   ├── flashy-lite/
│   │   ├── flashy-gold/
│   │   └── flashy-server/
│   ├── scripts/              # Build and VM management scripts
│   └── output/               # Built ISO files
├── distro/
│   ├── flashy-installer.sh       # CLI installer
│   ├── flashy-installer-gui.sh   # GUI installer
│   └── *.md                      # Architecture documentation
├── docs/                     # Guides and documentation
├── easter-eggs/              # Fun extras and hidden features
└── terminal-theme/           # Theme customization tools
```

## 🎯 Installation Options

The installer provides comprehensive customization:

- **Disk Selection** - Visual disk picker with size/model info
- **Partition Schemes** - Simple, Standard, LVM, or Manual
- **Desktop Environments** - XFCE, GNOME, KDE, i3, Hyprland
- **Bootloader** - GRUB (UEFI/BIOS), systemd-boot, or rEFInd
- **Package Categories**:
  - 🌐 Browsers (Firefox, Chromium)
  - 💻 Development Tools (VSCode, Docker, Git)
  - 📄 Office Suite (LibreOffice)
  - 🎨 Media Apps (GIMP, VLC, Audacity)
  - 🎮 Gaming (Steam, Lutris, Wine)
  - 🌍 Web3 Tools (IPFS, crypto wallets)
- **Network Setup** - DHCP, Static IP, WiFi, or Manual
- **User Configuration** - Multiple users, auto-login, sudo access
- **Post-Install** - AUR helper, gaming optimizations, firewall

## 🧰 Development

### Requirements
- Docker
- Arch Linux or compatible system
- 20GB+ free disk space
- Good internet connection

### Building Custom Edition

Edit package lists:
```bash
vim build/archiso-configs/flashy-gold/packages.x86_64
```

Customize themes:
```bash
# Icons, wallpapers, themes are in:
build/archiso-configs/*/airootfs/usr/share/
```

### Testing Changes

```bash
# Rebuild ISO
./scripts/docker-build-iso.sh flashy-gold

# Launch VM
./scripts/create-test-vm.sh flashy-gold
cd vms/flashy-flashy-gold-test && ./launch.sh
```

## 📚 Documentation

- [QUICKSTART.md](QUICKSTART.md) - Fast build instructions
- [docs/vm-testing-guide.md](docs/vm-testing-guide.md) - VM testing procedures
- [docs/branding-guide.md](docs/branding-guide.md) - Theme customization
- [distro/architecture.md](distro/architecture.md) - System architecture
- [easter-eggs/README.md](easter-eggs/README.md) - Hidden features guide

## 🤝 Contributing

Contributions welcome! Areas that need work:

- [ ] Additional desktop environment themes (KDE, i3)
- [ ] More icon coverage beyond core 41 icons
- [ ] Installer GUI improvements
- [ ] Additional easter eggs
- [ ] Documentation and screenshots
- [ ] Testing on various hardware

## 📄 License

MIT License - See LICENSE file for details

## 🙏 Acknowledgments

- **Arch Linux** - Base distribution
- **Bootstrap Icons** - Icon theme (MIT License)
- **Fallout Series** - Design inspiration
- **Ventoy** - Multi-boot USB tool
- **GRUB BIOS Theme** - Bootloader aesthetic

## 📞 Contact

- GitHub: [@mwillis775](https://github.com/mwillis775)
- Repository: [github.com/mwillis775/flashy](https://github.com/mwillis775/flashy)

---

**"War. War never changes. But your desktop can."** 🖥️☢️
