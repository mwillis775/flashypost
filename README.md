# Flashy Gold Post-Install Script

Transform a fresh **Arch Linux** installation into **Flashy Gold** - a fully-loaded gaming, audio production, and development powerhouse.

## Quick Start

```bash
# After installing Arch Linux, run:
curl -LO https://raw.githubusercontent.com/mwillis775/flashypost/main/flashy-gold-setup.sh
chmod +x flashy-gold-setup.sh
sudo ./flashy-gold-setup.sh
```

## What's Included

### 🖥️ Desktop Environment
- **KDE Plasma** with SDDM display manager
- **Hyprland** as alternative Wayland compositor
- Full Qt/GTK integration

### 🎮 Gaming
- Steam with Proton support
- GameScope (Steam Deck-like gaming mode)
- MangoHud performance overlay
- GameMode optimizations
- Wine-staging + Lutris
- RetroArch emulation

### 🎵 Audio Production
- PipeWire (low-latency configured)
- JACK compatibility
- Ardour, LMMS, Audacity
- Carla plugin host
- Full LV2/LADSPA plugin suite
- Real-time audio scheduling

### 🖥️ GPU Auto-Detection
- **NVIDIA**: nvidia-dkms with DRM, Wayland support, suspend/resume
- **AMD**: Mesa with Vulkan + ROCm
- **Intel**: Mesa with Vulkan + compute runtime

### ⚡ Performance
- ZRAM compression
- earlyoom (prevents freezes)
- ananicy-cpp (process scheduling)
- Optimized sysctl settings
- TLP power management

### 🛠️ Development
- Docker + Podman + Distrobox
- Python, Node.js, Rust, Go, Java
- Git with GitHub CLI
- Full build toolchain

## Helper Commands

After installation:
- `flashy-welcome` - Interactive help menu
- `flashy-gaming-session` - Launch Steam in GameScope
- `flashy-update` - Update everything (pacman + AUR + flatpak)
- `yay <package>` - Install from AUR

## Requirements

- Fresh Arch Linux installation
- Internet connection
- Root access

## License

MIT
