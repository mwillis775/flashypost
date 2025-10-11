# Flashy Installer Enhancements - Hardware Auto-Detection

## Overview
The Flashy installer now includes intelligent hardware detection that automatically recommends the best settings for your system. Users can choose "Use Best Settings" (option 0) in both Desktop Environment and Partitioning selections.

## New Features

### 1. Hardware Detection System
**Location:** `detect_hardware()` function in `flashy-installer.sh`

**What it detects:**
- **RAM**: Total system memory in MB
- **CPU**: Number of processor cores
- **GPU**: Type (NVIDIA, AMD, Intel, or generic)
- **Firmware**: UEFI vs BIOS mode

**When it runs:** Automatically at installer startup, right after the welcome screen.

### 2. Desktop Environment Auto-Selection

**Recommendations based on RAM:**
```
< 1GB RAM   → LXQt         (ultra-lightweight)
1-2GB RAM   → XFCE         (lightweight, classic)
2-4GB RAM   → KDE Plasma   (modern, efficient)
4-8GB RAM   → GNOME        (full-featured)
8GB+ RAM    → Hyprland     (cutting-edge Wayland)
```

**Available Desktop Environments:**
- **Option 0**: Use Best Settings ⭐ (Auto-detect based on hardware)
- **Option 1**: XFCE (512MB+ RAM, traditional)
- **Option 2**: KDE Plasma (2GB+ RAM, customizable)
- **Option 3**: GNOME (4GB+ RAM, modern)
- **Option 4**: Hyprland ✨ NEW (4GB+ RAM, Wayland compositor)
- **Option 5**: LXQt (256MB+ RAM, ultra-lightweight)
- **Option 6**: i3 Window Manager (128MB+ RAM, tiling WM)

### 3. Partition Scheme Auto-Selection

**Recommendations based on RAM:**
```
< 4GB RAM   → Auto (ext4)      (simple, reliable)
4GB+ RAM    → BTRFS            (snapshots for rollback)
```

**Available Partition Schemes:**
- **Option 0**: Use Best Settings ⭐ (Auto-detect optimal scheme)
- **Option 1**: Auto (ext4, simple single partition)
- **Option 2**: BTRFS with Snapshots (rollback capability)
- **Option 3**: LVM (flexible, resizable volumes)
- **Option 4**: Manual (full control for experts)

### 4. Hyprland Window Manager Support

**What is Hyprland?**
- Modern Wayland compositor with smooth animations
- GPU-accelerated for incredible performance
- Tiling window manager with beautiful eye-candy
- Perfect for systems with 4GB+ RAM and decent GPU

**Hyprland Packages Added:**
```
hyprland              # Main compositor
hyprpaper             # Wallpaper daemon
hyprlock              # Screen locker
hypridle              # Idle daemon
xdg-desktop-portal-hyprland  # Portal for apps
waybar                # Status bar
wofi                  # Application launcher
dunst                 # Notification daemon
kitty                 # GPU-accelerated terminal
swayidle/swaylock     # Additional idle/lock tools
grim/slurp            # Screenshot tools
wl-clipboard          # Clipboard manager
brightnessctl         # Brightness control
playerctl             # Media control
pavucontrol           # Audio control
qt5-wayland/qt6-wayland  # Qt Wayland support
```

### 5. Hardware Summary Display

Users now see their hardware specs before making decisions:

```
╔══════════════════════════════════════════╗
║       DETECTED HARDWARE SPECS            ║
╚══════════════════════════════════════════╝
Memory:      8192MB RAM
CPU:         8 cores
GPU:         nvidia
Firmware:    UEFI
```

## User Experience Improvements

### Before Enhancement:
- User had to guess which DE would run well
- No indication of system capabilities
- Default was always XFCE regardless of hardware

### After Enhancement:
- System automatically detects hardware at startup
- Recommendations shown with ⭐ star indicator
- "Use Best Settings" is default (option 0)
- Users can still override if they want different settings
- Hardware specs displayed so users understand the reasoning

## Technical Implementation

### Key Variables:
```bash
HARDWARE_RAM_MB=0                    # Detected RAM in MB
HARDWARE_CPU_CORES=0                 # Number of CPU cores
HARDWARE_GPU_TYPE=""                 # nvidia/amd/intel/generic
HARDWARE_IS_UEFI=false              # UEFI vs BIOS
BEST_DE_RECOMMENDATION=""           # Recommended desktop
BEST_PARTITION_RECOMMENDATION=""    # Recommended partition scheme
```

### Detection Commands:
- RAM: `free -m | awk '/^Mem:/{print $2}'`
- CPU: `nproc`
- GPU: `lspci | grep -i nvidia/amd/intel`
- UEFI: Check for `/sys/firmware/efi` directory

### Installer Flow:
```
1. flashy_welcome()          # Show ASCII art
2. detect_hardware()         # NEW: Scan system
3. flashy_disk_select()      # Choose disk
4. flashy_edition_select()   # Choose edition
5. flashy_de_select()        # DE with auto-detection
6. flashy_partition_select() # Partitioning with auto-detection
7. ... (rest of installer)
```

## Files Modified

### Main Files:
- **`/home/michael/Flashy/distro/flashy-installer.sh`**
  - Added hardware detection system
  - Updated DE selector with Hyprland + auto-detect
  - Updated partition selector with auto-detect
  - Added hardware summary display

### Package Lists:
- **`/home/michael/Flashy/build/archiso-configs/flashy-gold/packages.x86_64`**
  - Added Hyprland and all dependencies (20 packages)

### Synced To:
- All three editions (flashy-lite, flashy-gold, flashy-server)
- Installer placed in `/usr/local/bin/flashy-installer.sh`

## Testing Recommendations

When you boot the ISO:

1. **Watch for hardware detection**
   - Should show RAM, CPU, GPU, firmware detection
   - Check if recommendations make sense for your system

2. **Test "Use Best Settings" option**
   - Press 0 (or just Enter) at DE selection
   - Should auto-select based on detected RAM
   - Same for partition selection

3. **Test Hyprland installation** (if you have 4GB+ RAM)
   - Select option 4 at DE selection
   - After install, it should boot into Hyprland compositor
   - Test animations, wofi launcher, waybar

4. **Verify hardware-appropriate defaults**
   - Low RAM system should recommend LXQt/XFCE
   - High RAM system should recommend Hyprland/GNOME
   - BTRFS only recommended on 4GB+ systems

## Future Enhancement Ideas

- **GPU-specific drivers**: Auto-detect and offer NVIDIA/AMD driver installation
- **Thermal detection**: Detect laptops and offer power management
- **Storage detection**: Recommend partition schemes based on SSD vs HDD
- **Network detection**: Pre-configure WiFi if adapter detected
- **Gaming optimization**: Auto-detect gaming hardware and suggest performance tweaks
- **Server optimization**: Detect server hardware and adjust accordingly

## Benefits

✅ **Easier for beginners**: Just press 0 and get optimal settings
✅ **Smarter defaults**: Recommendations based on actual hardware
✅ **Better performance**: Users get DE that matches their system
✅ **Still flexible**: Advanced users can override any recommendation
✅ **Modern support**: Hyprland brings cutting-edge Wayland experience
✅ **Visual feedback**: Hardware summary shows what was detected

---

**Status**: ✅ COMPLETE and synced to all editions
**Ready for**: flashy-gold build and testing
