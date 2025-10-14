#!/bin/bash
# flashy-installer.sh - Interactive Flashy OS Installation Script
# Features the Flashy mascot guiding you through setup

set -e

# Colors
GREEN='\033[1;32m'
AMBER='\033[1;33m'
CYAN='\033[1;36m'
RED='\033[1;31m'
DIM='\033[2;32m'
RESET='\033[0m'

# Installation configuration
INSTALL_DISK=""
INSTALL_EDITION=""
DESKTOP_ENV=""
PARTITION_SCHEME=""
BOOTLOADER=""
HOSTNAME="flashy-system"
USERNAME=""
USER_PASSWORD=""
USER_HAS_SUDO=true
USER_AUTOLOGIN=false
ADDITIONAL_USERS=()
ENABLE_WEB3=true
ENABLE_MINING=false

# Automation
AUTO_MODE=false
AUTO_CONFIG=""

# Network configuration
NETWORK_TYPE="dhcp"
STATIC_IP=""
STATIC_MASK=""
STATIC_GATEWAY=""
STATIC_DNS=""
WIFI_SSID=""
WIFI_PASSWORD=""

# Locale configuration
TIMEZONE="UTC"
TIMEZONE_REGION=""
LOCALE="en_US.UTF-8"
KEYMAP="us"

# Post-install configuration
POST_INSTALL_OPTIONS=()

# Hardware detection results
HARDWARE_RAM_MB=0
HARDWARE_CPU_CORES=0
HARDWARE_GPU_TYPE=""
HARDWARE_IS_UEFI=false
BEST_DE_RECOMMENDATION=""
BEST_PARTITION_RECOMMENDATION=""

# ========================================
# UTILITY HELPERS
# ========================================

usage() {
    cat << 'EOF'
Flashy OS Installer

Usage:
  flashy-installer.sh            # Interactive mode
  flashy-installer.sh --config <file>
                                  # Unattended install using config file

Options:
  --config <file>   Path to shell script exporting installer variables
  --help, -h        Show this help message
EOF
}

load_auto_config() {
    local config_path="$1"

    if [[ -z "$config_path" ]]; then
        echo "Error: --config requires a file path" >&2
        exit 1
    fi

    if [[ ! -f "$config_path" ]]; then
        echo "Error: Config file not found: $config_path" >&2
        exit 1
    fi

    # shellcheck source=/dev/null
    source "$config_path"
}

validate_auto_config() {
    local missing=()
    local required_vars=(
        INSTALL_DISK
        INSTALL_EDITION
        DESKTOP_ENV
        PARTITION_SCHEME
        BOOTLOADER
        HOSTNAME
        USERNAME
        USER_PASSWORD
    )

    for var in "${required_vars[@]}"; do
        if [[ -z "${!var:-}" ]]; then
            missing+=("$var")
        fi
    done

    if (( ${#missing[@]} > 0 )); then
        echo "Error: Missing required config values: ${missing[*]}" >&2
        exit 1
    fi

    if [[ ! -b "/dev/$INSTALL_DISK" ]]; then
        echo "Error: Target disk /dev/$INSTALL_DISK not found" >&2
        exit 1
    fi

    case "$INSTALL_EDITION" in
        server|lite|gold) ;;
        *)
            echo "Error: Unsupported edition '$INSTALL_EDITION'" >&2
            exit 1
            ;;
    esac

    case "$PARTITION_SCHEME" in
        auto|btrfs) ;;
        manual)
            echo "Error: Manual partitioning is not supported in unattended mode" >&2
            exit 1
            ;;
        *)
            echo "Error: Unsupported partition scheme '$PARTITION_SCHEME'" >&2
            exit 1
            ;;
    esac

    case "$BOOTLOADER" in
        grub) ;;
        *)
            echo "Warning: Bootloader '$BOOTLOADER' not supported. Falling back to GRUB." >&2
            BOOTLOADER="grub"
            ;;
    esac

    # Default optional values
    if ! declare -p POST_INSTALL_OPTIONS &>/dev/null; then
        POST_INSTALL_OPTIONS=()
    fi

    ENABLE_WEB3=${ENABLE_WEB3:-false}
    if [[ "$ENABLE_WEB3" != "true" ]]; then
        ENABLE_WEB3=false
    fi

    ENABLE_MINING=${ENABLE_MINING:-false}
    if [[ "$ENABLE_MINING" != "true" ]]; then
        ENABLE_MINING=false
    fi
    USER_HAS_SUDO=${USER_HAS_SUDO:-true}
    USER_AUTOLOGIN=${USER_AUTOLOGIN:-false}
    NETWORK_TYPE=${NETWORK_TYPE:-"dhcp"}
    TIMEZONE=${TIMEZONE:-"UTC"}
    LOCALE=${LOCALE:-"en_US.UTF-8"}
    KEYMAP=${KEYMAP:-"us"}
}

# ========================================
# HARDWARE DETECTION
# ========================================

detect_hardware() {
    echo -e "${CYAN}[⚙] Scanning your hardware...${RESET}"
    
    # Detect RAM (in MB)
    HARDWARE_RAM_MB=$(free -m | awk '/^Mem:/{print $2}')
    
    # Detect CPU cores
    HARDWARE_CPU_CORES=$(nproc)
    
    # Detect GPU
    if lspci | grep -i nvidia > /dev/null 2>&1; then
        HARDWARE_GPU_TYPE="nvidia"
    elif lspci | grep -i amd | grep -i vga > /dev/null 2>&1; then
        HARDWARE_GPU_TYPE="amd"
    elif lspci | grep -i intel | grep -i graphics > /dev/null 2>&1; then
        HARDWARE_GPU_TYPE="intel"
    else
        HARDWARE_GPU_TYPE="generic"
    fi
    
    # Detect UEFI
    if [ -d "/sys/firmware/efi" ]; then
        HARDWARE_IS_UEFI=true
    else
        HARDWARE_IS_UEFI=false
    fi
    
    # Determine best DE based on RAM
    if [ $HARDWARE_RAM_MB -lt 1024 ]; then
        BEST_DE_RECOMMENDATION="lxqt"  # <1GB RAM = ultra-lightweight
    elif [ $HARDWARE_RAM_MB -lt 2048 ]; then
        BEST_DE_RECOMMENDATION="xfce"  # 1-2GB RAM = lightweight
    elif [ $HARDWARE_RAM_MB -lt 4096 ]; then
        BEST_DE_RECOMMENDATION="plasma"  # 2-4GB RAM = modern but efficient
    elif [ $HARDWARE_RAM_MB -lt 8192 ]; then
        BEST_DE_RECOMMENDATION="gnome"  # 4-8GB RAM = full-featured
    else
        BEST_DE_RECOMMENDATION="hyprland"  # 8GB+ RAM = modern compositor
    fi
    
    # Determine best partition scheme
    if [ $HARDWARE_RAM_MB -ge 4096 ]; then
        BEST_PARTITION_RECOMMENDATION="btrfs"  # Snapshots for systems with resources
    else
        BEST_PARTITION_RECOMMENDATION="auto"  # Simple for low-end systems
    fi
    
    echo -e "${GREEN}✓ Hardware detection complete${RESET}"
    echo -e "  ${DIM}RAM: ${HARDWARE_RAM_MB}MB | CPU Cores: ${HARDWARE_CPU_CORES} | GPU: ${HARDWARE_GPU_TYPE} | UEFI: ${HARDWARE_IS_UEFI}${RESET}"
    sleep 2
}

show_hardware_summary() {
    echo ""
    echo -e "${CYAN}╔══════════════════════════════════════════╗${RESET}"
    echo -e "${CYAN}║       DETECTED HARDWARE SPECS            ║${RESET}"
    echo -e "${CYAN}╚══════════════════════════════════════════╝${RESET}"
    echo -e "${GREEN}Memory:${RESET}      ${HARDWARE_RAM_MB}MB RAM"
    echo -e "${GREEN}CPU:${RESET}         ${HARDWARE_CPU_CORES} cores"
    echo -e "${GREEN}GPU:${RESET}         ${HARDWARE_GPU_TYPE}"
    echo -e "${GREEN}Firmware:${RESET}    $([ "$HARDWARE_IS_UEFI" = true ] && echo "UEFI" || echo "BIOS")"
    echo ""
}

# ========================================
# FLASHY MASCOT DIALOGUES
# ========================================

show_flashy() {
    local message="$1"
    if [ "$AUTO_MODE" = true ] || [ ! -t 1 ]; then
        echo ""
    else
        clear
    fi
    
    # Animated border effect
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════════════════╗${RESET}"
    
    # Show full ASCII art if available
    if [[ -f "/usr/share/flashy/ascii-art.txt" ]]; then
        echo -e "${GREEN}"
        cat /usr/share/flashy/ascii-art.txt
        echo -e "${RESET}"
        echo ""
    else
        # Fallback to animated mascot
        echo -e "${GREEN}"
        cat << 'EOF'
        ┌──────────────────────┐
        │   [◉◉]  FLASHY      │
        │    │╲╱│             │
        │   ╱│ │╲            │
        └──────────────────────┘
EOF
        echo -e "${RESET}"
    fi
    
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════════════════╝${RESET}"
    echo ""
    echo -e "${AMBER}[◉◉] Flashy says:${RESET}"
    echo -e "    ${GREEN}\"$message\"${RESET}"
    echo ""
}

flashy_welcome() {
    clear
    echo -e "${GREEN}"
    echo "╔═══════════════════════════════════════════════════════════════════════════╗"
    echo "║                                                                           ║"
    echo "║   ███████╗██╗      █████╗ ███████╗██╗  ██╗██╗   ██╗     ██████╗ ███████╗║"
    echo "║   ██╔════╝██║     ██╔══██╗██╔════╝██║  ██║╚██╗ ██╔╝    ██╔═══██╗██╔════╝║"
    echo "║   █████╗  ██║     ███████║███████╗███████║ ╚████╔╝     ██║   ██║███████╗║"
    echo "║   ██╔══╝  ██║     ██╔══██║╚════██║██╔══██║  ╚██╔╝      ██║   ██║╚════██║║"
    echo "║   ██║     ███████╗██║  ██║███████║██║  ██║   ██║       ╚██████╔╝███████║║"
    echo "║   ╚═╝     ╚══════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝   ╚═╝        ╚═════╝ ╚══════╝║"
    echo "║                                                                           ║"
    echo "║               ${AMBER}YOUR RIGHT TO REPAIR. YOUR RIGHT TO OWN.${GREEN}                ║"
    echo "║                                                                           ║"
    echo "╚═══════════════════════════════════════════════════════════════════════════╝"
    echo -e "${RESET}"
    sleep 1
    
    show_flashy "Hey there! I'm Flashy - your friendly neighborhood USB drive! 
Ready to help you install an OS that's ACTUALLY yours?"
    sleep 2
    
    show_flashy "Listen, I'm passionate about consumer rights and spreading bloat-free code!
No corporate tracking, no planned obsolescence, no proprietary nonsense.
Just pure, open-source freedom - and I get off on that! 😏"
    echo ""
    echo -e "${CYAN}💾 Let's install an OS that respects YOU! 💾${RESET}"
    echo ""
    echo -e "${DIM}Press Enter to get started...${RESET}"
    read
}

flashy_disk_select() {
    show_flashy "First, let's pick where to install Flashy OS. I'll scan for available disks..."
    sleep 1
    
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo -e "${CYAN}         DISK SELECTION INTERFACE${RESET}"
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo ""
    
    # Get list of disks with details
    mapfile -t DISKS < <(lsblk -d -n -o NAME,SIZE,MODEL | grep -E '(sd|nvme|vd|hd)')
    
    if [ ${#DISKS[@]} -eq 0 ]; then
        show_flashy "No disks found! Are you running in a simulation?"
        exit 1
    fi
    
    # Build selection menu
    echo -e "${AMBER}Available disks:${RESET}"
    echo ""
    
    local disk_names=()
    local i=1
    for disk_info in "${DISKS[@]}"; do
        disk_name=$(echo "$disk_info" | awk '{print $1}')
        disk_size=$(echo "$disk_info" | awk '{print $2}')
        disk_model=$(echo "$disk_info" | cut -d' ' -f3- || echo "Unknown")
        
        echo -e "  ${GREEN}$i)${RESET} /dev/${disk_name} - ${CYAN}${disk_size}${RESET} - ${DIM}${disk_model}${RESET}"
        disk_names+=("$disk_name")
        ((i++))
    done
    
    echo ""
    show_flashy "⚠️  WARNING: The selected disk will be COMPLETELY ERASED!"
    echo ""
    echo -n -e "${AMBER}Select disk number (1-${#DISKS[@]}): ${RESET}"
    read disk_choice
    
    # Validate choice
    if ! [[ "$disk_choice" =~ ^[0-9]+$ ]] || [ "$disk_choice" -lt 1 ] || [ "$disk_choice" -gt ${#DISKS[@]} ]; then
        show_flashy "Invalid choice. Let's try that again, wastelander."
        sleep 2
        flashy_disk_select
        return
    fi
    
    INSTALL_DISK="${disk_names[$((disk_choice-1))]}"
    
    if [ ! -b "/dev/$INSTALL_DISK" ]; then
        show_flashy "Hmm, that disk doesn't exist. Temporal anomaly detected!"
        sleep 2
        flashy_disk_select
        return
    fi
    
    show_flashy "You selected /dev/$INSTALL_DISK. This is your last chance to back out!
Are you ABSOLUTELY sure? (yes/no)"
    
    echo -n "Confirm: "
    read confirm
    
    if [ "$confirm" != "yes" ]; then
        show_flashy "Smart move. Let's pick a different disk."
        sleep 1
        flashy_disk_select
    fi
}

flashy_edition_select() {
    show_flashy "Now, which edition of Flashy OS fits your survival needs?"
    echo ""
    echo -e "${CYAN}1)${RESET} Server - Headless, minimal, for servers and mining rigs"
    echo -e "${CYAN}2)${RESET} Flashy-Lite - Fast daily driver, zero bloat"
    echo -e "${CYAN}3)${RESET} Flashy-Gold - Full-featured powerhouse with everything"
    echo ""
    echo -n "Edition (1-3): "
    read edition_choice
    
    case $edition_choice in
        1)
            INSTALL_EDITION="server"
            show_flashy "Server edition - efficient and lean. Perfect for the wasteland infrastructure!"
            ;;
        2)
            INSTALL_EDITION="lite"
            show_flashy "Flashy-Lite - the sweet spot. Fast, clean, and respects your hardware!"
            ;;
        3)
            INSTALL_EDITION="gold"
            show_flashy "Flashy-Gold - the full arsenal! Everything we've got in one package!"
            ;;
        *)
            show_flashy "That's not a valid choice, friend. Let's try that again."
            sleep 1
            flashy_edition_select
            return
            ;;
    esac
    sleep 2
}

flashy_de_select() {
    # Skip DE selection for server edition
    if [ "$INSTALL_EDITION" = "server" ]; then
        DESKTOP_ENV="none"
        return
    fi
    
    show_flashy "Time to pick your desktop environment! Think of it like choosing your power armor..."
    show_hardware_summary
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo -e "${CYAN}      DESKTOP ENVIRONMENT SELECTION${RESET}"
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo ""
    echo -e "${GREEN}0) Use Best Settings${RESET} ${AMBER}⭐ RECOMMENDED${RESET}"
    echo -e "   ${AMBER}Auto-detect:${RESET} ${BEST_DE_RECOMMENDATION}"
    echo -e "   Let Flashy choose the optimal DE for your hardware."
    echo -e "   Based on your ${HARDWARE_RAM_MB}MB RAM, we recommend ${BEST_DE_RECOMMENDATION^^}."
    echo ""
    echo -e "${GREEN}1) XFCE${RESET} ${DIM}(Classic)${RESET}"
    echo -e "   ${AMBER}RAM:${RESET} 512MB+  ${AMBER}Type:${RESET} Traditional"
    echo -e "   Lightweight, classic, rock-solid. Perfect for older hardware"
    echo -e "   or if you just want a snappy, no-nonsense experience."
    echo ""
    echo -e "${GREEN}2) KDE Plasma${RESET}"
    echo -e "   ${AMBER}RAM:${RESET} 2GB+    ${AMBER}Type:${RESET} Modern, Customizable"
    echo -e "   Beautiful and endlessly customizable. Needs decent hardware"
    echo -e "   but gives you full control over every pixel."
    echo ""
    echo -e "${GREEN}3) GNOME${RESET}"
    echo -e "   ${AMBER}RAM:${RESET} 4GB+    ${AMBER}Type:${RESET} Modern, Touch-friendly"
    echo -e "   Sleek, modern interface with great touchpad gestures."
    echo -e "   Resource-hungry but polished. Think pre-war luxury."
    echo ""
    echo -e "${GREEN}4) Hyprland${RESET} ${AMBER}✨ NEW${RESET}"
    echo -e "   ${AMBER}RAM:${RESET} 4GB+    ${AMBER}Type:${RESET} Wayland Compositor"
    echo -e "   Modern, smooth animations, tiling WM. GPU-accelerated"
    echo -e "   eye-candy with incredible performance. The future is now."
    echo ""
    echo -e "${GREEN}5) LXQt${RESET}"
    echo -e "   ${AMBER}RAM:${RESET} 256MB+  ${AMBER}Type:${RESET} Ultra-lightweight"
    echo -e "   Even lighter than XFCE. Great for toasters and ancient"
    echo -e "   hardware that refuses to die."
    echo ""
    echo -e "${GREEN}6) i3 Window Manager${RESET} ${DIM}(Advanced)${RESET}"
    echo -e "   ${AMBER}RAM:${RESET} 128MB+  ${AMBER}Type:${RESET} Tiling WM"
    echo -e "   Keyboard-driven tiling window manager. Maximum efficiency,"
    echo -e "   steep learning curve. For terminal warriors only."
    echo ""
    echo -n -e "${AMBER}Select desktop environment (0-6, default=0): ${RESET}"
    read de_choice
    
    # Default to auto-detect (option 0)
    if [ -z "$de_choice" ]; then
        de_choice=0
    fi
    
    case $de_choice in
        0)
            DESKTOP_ENV="$BEST_DE_RECOMMENDATION"
            show_flashy "Smart choice! Based on your hardware, I'm setting you up with ${BEST_DE_RECOMMENDATION^^}. This will run like a dream!"
            ;;
        1)
            DESKTOP_ENV="xfce"
            show_flashy "XFCE - excellent choice! Reliable like a well-maintained laser rifle."
            ;;
        2)
            DESKTOP_ENV="plasma"
            show_flashy "KDE Plasma - fancy! Your desktop will be prettier than a Sunset Sarsaparilla ad."
            ;;
        3)
            DESKTOP_ENV="gnome"
            show_flashy "GNOME - living large! Just make sure you've got the hardware to back it up."
            ;;
        4)
            DESKTOP_ENV="hyprland"
            show_flashy "Hyprland - cutting edge! Smooth as butter, looks incredible. You're gonna love this."
            ;;
        5)
            DESKTOP_ENV="lxqt"
            show_flashy "LXQt - ultra-efficient! This baby will run on a Pip-Boy."
            ;;
        6)
            DESKTOP_ENV="i3"
            show_flashy "i3 WM - a fellow keyboard warrior! Welcome to the elite."
            ;;
        *)
            show_flashy "Invalid choice. Let me auto-detect the best option for you..."
            DESKTOP_ENV="$BEST_DE_RECOMMENDATION"
            ;;
    esac
    sleep 2
}

flashy_partition_select() {
    show_flashy "Now, let's talk about how to partition your disk. This is important!"
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo -e "${CYAN}        PARTITIONING SCHEME SELECTION${RESET}"
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo ""
    echo -e "${GREEN}0) Use Best Settings${RESET} ${AMBER}⭐ RECOMMENDED${RESET}"
    echo -e "   ${AMBER}Auto-detect:${RESET} ${BEST_PARTITION_RECOMMENDATION}"
    echo -e "   Optimal partition scheme for your ${HARDWARE_RAM_MB}MB system."
    echo -e "   $([ "$BEST_PARTITION_RECOMMENDATION" = "btrfs" ] && echo "With snapshots for easy rollback!" || echo "Simple and reliable ext4 setup.")"
    echo ""
    echo -e "${GREEN}1) Auto${RESET}"
    echo -e "   ${AMBER}Difficulty:${RESET} Easy  ${AMBER}Flexibility:${RESET} Low"
    echo -e "   Simple single ext4 partition + EFI. Just works."
    echo -e "   Perfect for most users who want zero hassle."
    echo ""
    echo -e "${GREEN}2) BTRFS with Snapshots${RESET}"
    echo -e "   ${AMBER}Difficulty:${RESET} Easy  ${AMBER}Flexibility:${RESET} High"
    echo -e "   Modern filesystem with rollback capability. Made a"
    echo -e "   mistake? Just roll back to a snapshot. Like quicksave!"
    echo ""
    echo -e "${GREEN}3) LVM${RESET}"
    echo -e "   ${AMBER}Difficulty:${RESET} Medium  ${AMBER}Flexibility:${RESET} Very High"
    echo -e "   Logical Volume Manager. Resize partitions on the fly,"
    echo -e "   add more disks later. Enterprise-grade flexibility."
    echo ""
    echo -e "${GREEN}4) Manual${RESET} ${DIM}(Advanced)${RESET}"
    echo -e "   ${AMBER}Difficulty:${RESET} Hard  ${AMBER}Flexibility:${RESET} Total Control"
    echo -e "   You partition the disk yourself. For veterans who"
    echo -e "   know exactly what they want. No hand-holding."
    echo ""
    echo -n -e "${AMBER}Select partitioning scheme (0-4, default=0): ${RESET}"
    read part_choice
    
    if [ -z "$part_choice" ]; then
        part_choice=0
    fi
    
    case $part_choice in
        0)
            PARTITION_SCHEME="$BEST_PARTITION_RECOMMENDATION"
            show_flashy "Optimal choice! Setting up ${BEST_PARTITION_RECOMMENDATION^^} for your system specs. This will work perfectly!"
            ;;
        1)
            PARTITION_SCHEME="auto"
            show_flashy "Auto partitioning - the wasteland classic! Simple and reliable."
            ;;
        2)
            PARTITION_SCHEME="btrfs"
            show_flashy "BTRFS with snapshots - smart choice! You'll love the rollback feature."
            ;;
        3)
            PARTITION_SCHEME="lvm"
            show_flashy "LVM - maximum flexibility! You're thinking ahead, survivor."
            ;;
        4)
            PARTITION_SCHEME="manual"
            show_flashy "Manual mode - respect! Hope you know your fdisk from your parted."
            ;;
        *)
            show_flashy "Invalid choice. Let me auto-detect the best option..."
            PARTITION_SCHEME="$BEST_PARTITION_RECOMMENDATION"
            ;;
    esac
    sleep 2
}

flashy_bootloader_select() {
    # Detect UEFI vs BIOS
    if [ -d /sys/firmware/efi ]; then
        FIRMWARE="UEFI"
        show_flashy "Detected UEFI firmware - you've got all the modern options!"
    else
        FIRMWARE="BIOS"
        show_flashy "Detected BIOS firmware - old school! GRUB it is."
    fi
    
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo -e "${CYAN}         BOOTLOADER SELECTION${RESET}"
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo ""
    
    if [ "$FIRMWARE" = "UEFI" ]; then
        echo -e "${GREEN}1) GRUB (Recommended)${RESET}"
        echo -e "   ${AMBER}Compatibility:${RESET} Universal  ${AMBER}Features:${RESET} Extensive"
        echo -e "   The classic. Works everywhere, highly customizable,"
        echo -e "   supports everything from themes to custom scripts."
        echo ""
        echo -e "${GREEN}2) systemd-boot${RESET}"
        echo -e "   ${AMBER}Compatibility:${RESET} UEFI only  ${AMBER}Features:${RESET} Minimal"
        echo -e "   Simple, fast, and integrated with systemd. No frills,"
        echo -e "   just clean boot entries. Perfect for single-OS setups."
        echo ""
        echo -e "${GREEN}3) rEFInd${RESET}"
        echo -e "   ${AMBER}Compatibility:${RESET} UEFI only  ${AMBER}Features:${RESET} Auto-detect"
        echo -e "   Beautiful and smart. Auto-detects all OSes on your"
        echo -e "   system. Great for multi-boot setups with a nice UI."
        echo ""
        echo -n -e "${AMBER}Select bootloader (1-3, default=1): ${RESET}"
        read boot_choice
        
        if [ -z "$boot_choice" ]; then
            boot_choice=1
        fi
        
        case $boot_choice in
            1)
                BOOTLOADER="grub"
                show_flashy "GRUB - the reliable workhorse! Can't go wrong with this one."
                ;;
            2)
                BOOTLOADER="systemd-boot"
                show_flashy "systemd-boot - keeping it simple and fast! I like your style."
                ;;
            3)
                BOOTLOADER="refind"
                show_flashy "rEFInd - fancy! Your boot menu will look gorgeous."
                ;;
            *)
                show_flashy "Invalid choice. GRUB it is - always a safe bet."
                BOOTLOADER="grub"
                ;;
        esac
    else
        echo -e "${GREEN}1) GRUB${RESET} ${DIM}(Only option for BIOS)${RESET}"
        echo -e "   ${AMBER}Compatibility:${RESET} Universal  ${AMBER}Features:${RESET} Extensive"
        echo -e "   BIOS systems require GRUB. But hey, it's battle-tested"
        echo -e "   and reliable. Been around since before the Great War!"
        echo ""
        echo -n -e "${AMBER}Press Enter to continue with GRUB: ${RESET}"
        read
        BOOTLOADER="grub"
        show_flashy "GRUB selected. It's your only option with BIOS, but it's a good one!"
    fi
    
    sleep 2
}

flashy_package_select() {
    show_flashy "Time to pick some extra goodies! I'll show you packages by category."
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo -e "${CYAN}          PACKAGE SELECTION${RESET}"
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo ""
    echo -e "${DIM}(Select items to install, press SPACE to toggle, ENTER when done)${RESET}"
    echo ""
    
    # Initialize arrays for selected packages
    EXTRA_PACKAGES=()
    
    # Browsers
    echo -e "${GREEN}━━━ WEB BROWSERS ━━━${RESET}"
    echo -e "1) ${AMBER}Firefox${RESET} - Full-featured, privacy-focused browser"
    echo -e "2) ${AMBER}Chromium${RESET} - Open-source Chrome, fast and compatible"
    echo -e "3) ${AMBER}Brave${RESET} - Privacy browser with built-in ad blocker"
    echo ""
    echo -n -e "${AMBER}Select browsers (e.g., 1 3 or press Enter to skip): ${RESET}"
    read browser_choice
    [[ "$browser_choice" =~ "1" ]] && EXTRA_PACKAGES+=("firefox")
    [[ "$browser_choice" =~ "2" ]] && EXTRA_PACKAGES+=("chromium")
    [[ "$browser_choice" =~ "3" ]] && EXTRA_PACKAGES+=("brave-bin")
    
    echo ""
    echo -e "${GREEN}━━━ DEVELOPMENT TOOLS ━━━${RESET}"
    echo -e "1) ${AMBER}VS Code${RESET} - Popular code editor from Microsoft"
    echo -e "2) ${AMBER}Git + GitHub CLI${RESET} - Version control essentials"
    echo -e "3) ${AMBER}Docker${RESET} - Container platform for development"
    echo -e "4) ${AMBER}Node.js + npm${RESET} - JavaScript runtime"
    echo -e "5) ${AMBER}Python tools${RESET} - pip, virtualenv, development headers"
    echo ""
    echo -n -e "${AMBER}Select dev tools (e.g., 1 2 5 or Enter to skip): ${RESET}"
    read dev_choice
    [[ "$dev_choice" =~ "1" ]] && EXTRA_PACKAGES+=("code")
    [[ "$dev_choice" =~ "2" ]] && EXTRA_PACKAGES+=("git" "github-cli")
    [[ "$dev_choice" =~ "3" ]] && EXTRA_PACKAGES+=("docker" "docker-compose")
    [[ "$dev_choice" =~ "4" ]] && EXTRA_PACKAGES+=("nodejs" "npm")
    [[ "$dev_choice" =~ "5" ]] && EXTRA_PACKAGES+=("python-pip" "python-virtualenv")
    
    echo ""
    echo -e "${GREEN}━━━ OFFICE & PRODUCTIVITY ━━━${RESET}"
    echo -e "1) ${AMBER}LibreOffice${RESET} - Full office suite (Writer, Calc, Impress)"
    echo -e "2) ${AMBER}GIMP${RESET} - Image editor (like Photoshop)"
    echo -e "3) ${AMBER}Inkscape${RESET} - Vector graphics editor"
    echo -e "4) ${AMBER}Thunderbird${RESET} - Email client"
    echo ""
    echo -n -e "${AMBER}Select productivity apps (or Enter to skip): ${RESET}"
    read office_choice
    [[ "$office_choice" =~ "1" ]] && EXTRA_PACKAGES+=("libreoffice-fresh")
    [[ "$office_choice" =~ "2" ]] && EXTRA_PACKAGES+=("gimp")
    [[ "$office_choice" =~ "3" ]] && EXTRA_PACKAGES+=("inkscape")
    [[ "$office_choice" =~ "4" ]] && EXTRA_PACKAGES+=("thunderbird")
    
    echo ""
    echo -e "${GREEN}━━━ MEDIA & ENTERTAINMENT ━━━${RESET}"
    echo -e "1) ${AMBER}VLC${RESET} - Universal media player"
    echo -e "2) ${AMBER}Spotify${RESET} - Music streaming"
    echo -e "3) ${AMBER}OBS Studio${RESET} - Screen recording/streaming"
    echo -e "4) ${AMBER}Audacity${RESET} - Audio editor"
    echo ""
    echo -n -e "${AMBER}Select media apps (or Enter to skip): ${RESET}"
    read media_choice
    [[ "$media_choice" =~ "1" ]] && EXTRA_PACKAGES+=("vlc")
    [[ "$media_choice" =~ "2" ]] && EXTRA_PACKAGES+=("spotify")
    [[ "$media_choice" =~ "3" ]] && EXTRA_PACKAGES+=("obs-studio")
    [[ "$media_choice" =~ "4" ]] && EXTRA_PACKAGES+=("audacity")
    
    echo ""
    echo -e "${GREEN}━━━ GAMING ━━━${RESET}"
    echo -e "1) ${AMBER}Steam${RESET} - Game platform and launcher"
    echo -e "2) ${AMBER}Lutris${RESET} - Open gaming platform (Wine, emulators)"
    echo -e "3) ${AMBER}GameMode${RESET} - Performance optimization for games"
    echo -e "4) ${AMBER}Discord${RESET} - Voice/chat for gamers"
    echo ""
    echo -n -e "${AMBER}Select gaming packages (or Enter to skip): ${RESET}"
    read gaming_choice
    [[ "$gaming_choice" =~ "1" ]] && EXTRA_PACKAGES+=("steam")
    [[ "$gaming_choice" =~ "2" ]] && EXTRA_PACKAGES+=("lutris")
    [[ "$gaming_choice" =~ "3" ]] && EXTRA_PACKAGES+=("gamemode")
    [[ "$gaming_choice" =~ "4" ]] && EXTRA_PACKAGES+=("discord")
    
    echo ""
    echo -e "${GREEN}━━━ WEB3 & CRYPTO ━━━${RESET}"
    echo -e "1) ${AMBER}Monero GUI${RESET} - Monero wallet with graphical interface"
    echo -e "2) ${AMBER}Electrum${RESET} - Bitcoin wallet"
    echo -e "3) ${AMBER}IPFS${RESET} - InterPlanetary File System daemon"
    echo ""
    echo -n -e "${AMBER}Select Web3 tools (or Enter to skip): ${RESET}"
    read web3_choice
    [[ "$web3_choice" =~ "1" ]] && EXTRA_PACKAGES+=("monero-gui")
    [[ "$web3_choice" =~ "2" ]] && EXTRA_PACKAGES+=("electrum")
    [[ "$web3_choice" =~ "3" ]] && EXTRA_PACKAGES+=("go-ipfs")
    
    echo ""
    if [ ${#EXTRA_PACKAGES[@]} -gt 0 ]; then
        show_flashy "Nice selections! I'll install these extras during setup:"
        echo -e "${DIM}${EXTRA_PACKAGES[*]}${RESET}"
    else
        show_flashy "No extra packages? Keeping it minimal - I respect that!"
    fi
    sleep 2
}

flashy_network_select() {
    show_flashy "Let's configure your network connection for the installed system."
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo -e "${CYAN}        NETWORK CONFIGURATION${RESET}"
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo ""
    
    # Show available network interfaces
    echo -e "${DIM}Detected network interfaces:${RESET}"
    ip link show | grep -E '^[0-9]+:' | awk '{print "  " $2}' | sed 's/:$//'
    echo ""
    
    echo -e "${GREEN}1) DHCP (Automatic)${RESET} ${AMBER}[Recommended]${RESET}"
    echo -e "   Automatically get IP from your router/DHCP server."
    echo -e "   Works for most home and office networks."
    echo ""
    echo -e "${GREEN}2) Static IP${RESET}"
    echo -e "   Manually configure IP address, gateway, DNS."
    echo -e "   For servers or networks requiring fixed IPs."
    echo ""
    echo -e "${GREEN}3) WiFi Setup${RESET}"
    echo -e "   Configure wireless network with SSID and password."
    echo -e "   Will use NetworkManager for easy management."
    echo ""
    echo -e "${GREEN}4) Skip${RESET}"
    echo -e "   Configure network manually after installation."
    echo ""
    echo -n -e "${AMBER}Select network configuration (1-4, default=1): ${RESET}"
    read net_choice
    
    if [ -z "$net_choice" ]; then
        net_choice=1
    fi
    
    case $net_choice in
        1)
            NETWORK_TYPE="dhcp"
            show_flashy "DHCP it is! Easy and automatic. I like it."
            ;;
        2)
            NETWORK_TYPE="static"
            show_flashy "Static IP - you must know what you're doing!"
            echo ""
            echo -n -e "${AMBER}Enter IP address (e.g., 192.168.1.100): ${RESET}"
            read STATIC_IP
            echo -n -e "${AMBER}Enter subnet mask (e.g., 255.255.255.0 or /24): ${RESET}"
            read STATIC_MASK
            echo -n -e "${AMBER}Enter gateway (e.g., 192.168.1.1): ${RESET}"
            read STATIC_GATEWAY
            echo -n -e "${AMBER}Enter DNS server (e.g., 8.8.8.8): ${RESET}"
            read STATIC_DNS
            show_flashy "Static configuration saved. I'll set that up for you."
            ;;
        3)
            NETWORK_TYPE="wifi"
            show_flashy "WiFi setup - going wireless!"
            echo ""
            echo -n -e "${AMBER}Enter WiFi SSID (network name): ${RESET}"
            read WIFI_SSID
            echo -n -e "${AMBER}Enter WiFi password: ${RESET}"
            read -s WIFI_PASSWORD
            echo ""
            show_flashy "WiFi credentials saved. I'll configure NetworkManager."
            ;;
        4)
            NETWORK_TYPE="skip"
            show_flashy "No problem! You can configure networking after install."
            ;;
        *)
            show_flashy "Invalid choice. Defaulting to DHCP - can't go wrong!"
            NETWORK_TYPE="dhcp"
            ;;
    esac
    sleep 2
}

flashy_user_setup() {
    show_flashy "Let's set up your survivor profile. Time to create your wasteland identity!"
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo -e "${CYAN}            USER CONFIGURATION${RESET}"
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo ""
    
    # Username
    echo -n -e "${AMBER}Username: ${RESET}"
    read USERNAME
    
    if [ -z "$USERNAME" ]; then
        show_flashy "You need a name, wastelander! Even in the digital wasteland."
        sleep 1
        flashy_user_setup
        return
    fi
    
    echo ""
    
    # Password with strength check
    while true; do
        echo -n -e "${AMBER}Password for $USERNAME: ${RESET}"
        read -s USER_PASSWORD
        echo ""
        
        if [ -z "$USER_PASSWORD" ]; then
            show_flashy "No password? That's... brave. But not recommended!"
            echo -n -e "${AMBER}Press Enter to try again or type 'skip' for no password: ${RESET}"
            read skip_choice
            if [ "$skip_choice" = "skip" ]; then
                USER_PASSWORD=""
                show_flashy "No password set. You're living dangerously!"
                break
            fi
            continue
        fi
        
        # Password strength indicator
        local pw_len=${#USER_PASSWORD}
        local strength="WEAK"
        local color="${RED}"
        
        if [ $pw_len -ge 12 ]; then
            strength="STRONG"
            color="${GREEN}"
        elif [ $pw_len -ge 8 ]; then
            strength="MODERATE"
            color="${AMBER}"
        fi
        
        echo -n -e "${AMBER}Confirm password: ${RESET}"
        read -s USER_PASSWORD_CONFIRM
        echo ""
        
        if [ "$USER_PASSWORD" != "$USER_PASSWORD_CONFIRM" ]; then
            show_flashy "Passwords don't match! Try again, vault dweller."
            echo ""
            continue
        fi
        
        echo -e "  Password strength: ${color}${strength}${RESET}"
        echo ""
        break
    done
    
    # Sudo privileges
    echo -e "${AMBER}Grant sudo privileges to $USERNAME?${RESET}"
    echo -e "  ${GREEN}yes${RESET} - User can run commands as root (recommended)"
    echo -e "  ${DIM}no${RESET}  - Limited user account"
    echo -n -e "${AMBER}Choice (yes/no, default=yes): ${RESET}"
    read sudo_choice
    
    if [ -z "$sudo_choice" ] || [ "$sudo_choice" = "yes" ]; then
        USER_HAS_SUDO=true
        show_flashy "Sudo access granted! With great power comes great responsibility."
    else
        USER_HAS_SUDO=false
        show_flashy "Limited user account. Playing it safe - I like it!"
    fi
    
    echo ""
    
    # Auto-login option
    echo -e "${AMBER}Enable auto-login for $USERNAME?${RESET}"
    echo -e "  ${GREEN}yes${RESET} - Boots straight to desktop (convenient)"
    echo -e "  ${DIM}no${RESET}  - Requires login at boot (more secure)"
    echo -n -e "${AMBER}Choice (yes/no, default=no): ${RESET}"
    read autologin_choice
    
    if [ "$autologin_choice" = "yes" ]; then
        USER_AUTOLOGIN=true
        show_flashy "Auto-login enabled! Fast boot, but less secure on shared machines."
    else
        USER_AUTOLOGIN=false
        show_flashy "Manual login required. Security-minded - I approve!"
    fi
    
    echo ""
    
    # Additional user option
    echo -e "${AMBER}Create additional user accounts?${RESET}"
    echo -n -e "${AMBER}Choice (yes/no, default=no): ${RESET}"
    read additional_choice
    
    if [ "$additional_choice" = "yes" ]; then
        ADDITIONAL_USERS=()
        while true; do
            echo ""
            echo -n -e "${AMBER}Additional username (or Enter to finish): ${RESET}"
            read extra_user
            
            if [ -z "$extra_user" ]; then
                break
            fi
            
            echo -n -e "${AMBER}Sudo privileges for $extra_user? (yes/no): ${RESET}"
            read extra_sudo
            
            ADDITIONAL_USERS+=("$extra_user:$extra_sudo")
            show_flashy "Added $extra_user to the list!"
        done
        
        if [ ${#ADDITIONAL_USERS[@]} -gt 0 ]; then
            show_flashy "Multiple users configured. This vault is getting crowded!"
        fi
    fi
    
    sleep 1
}

flashy_locale_setup() {
    show_flashy "Let's configure your locale and timezone - keeps your clock right and dates pretty!"
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo -e "${CYAN}         LOCALE & TIMEZONE SETUP${RESET}"
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo ""
    
    # Timezone selection
    echo -e "${GREEN}━━━ TIMEZONE SELECTION ━━━${RESET}"
    echo -e "${DIM}Choose your region:${RESET}"
    echo ""
    echo -e "1) ${AMBER}America${RESET}"
    echo -e "2) ${AMBER}Europe${RESET}"
    echo -e "3) ${AMBER}Asia${RESET}"
    echo -e "4) ${AMBER}Africa${RESET}"
    echo -e "5) ${AMBER}Australia${RESET}"
    echo -e "6) ${AMBER}UTC${RESET} (Coordinated Universal Time)"
    echo ""
    echo -n -e "${AMBER}Select region (1-6): ${RESET}"
    read region_choice
    
    case $region_choice in
        1) TIMEZONE_REGION="America" ;;
        2) TIMEZONE_REGION="Europe" ;;
        3) TIMEZONE_REGION="Asia" ;;
        4) TIMEZONE_REGION="Africa" ;;
        5) TIMEZONE_REGION="Australia" ;;
        6) TIMEZONE="UTC" ;;
        *) TIMEZONE_REGION="America" ;;
    esac
    
    if [ "$TIMEZONE" != "UTC" ]; then
        echo ""
        echo -e "${DIM}Common cities in $TIMEZONE_REGION:${RESET}"
        
        case $TIMEZONE_REGION in
            "America")
                echo "  1) New_York    2) Chicago      3) Denver"
                echo "  4) Los_Angeles 5) Toronto      6) Mexico_City"
                echo "  7) Sao_Paulo   8) Buenos_Aires"
                ;;
            "Europe")
                echo "  1) London      2) Paris        3) Berlin"
                echo "  4) Rome        5) Madrid       6) Stockholm"
                echo "  7) Moscow      8) Istanbul"
                ;;
            "Asia")
                echo "  1) Tokyo       2) Shanghai     3) Hong_Kong"
                echo "  4) Singapore   5) Dubai        6) Kolkata"
                echo "  7) Bangkok     8) Seoul"
                ;;
            "Africa")
                echo "  1) Cairo       2) Johannesburg 3) Lagos"
                echo "  4) Nairobi     5) Casablanca"
                ;;
            "Australia")
                echo "  1) Sydney      2) Melbourne    3) Brisbane"
                echo "  4) Perth       5) Adelaide"
                ;;
        esac
        
        echo ""
        echo -n -e "${AMBER}Enter city name (or full timezone like Europe/Berlin): ${RESET}"
        read city_choice
        
        if [ -n "$city_choice" ]; then
            # Check if it's a full path or just a city
            if [[ "$city_choice" == *"/"* ]]; then
                TIMEZONE="$city_choice"
            else
                TIMEZONE="$TIMEZONE_REGION/$city_choice"
            fi
        else
            TIMEZONE="UTC"
        fi
    fi
    
    show_flashy "Timezone set to: $TIMEZONE"
    echo ""
    
    # Locale selection
    echo -e "${GREEN}━━━ LOCALE SELECTION ━━━${RESET}"
    echo -e "${DIM}This affects language, date format, currency, etc.${RESET}"
    echo ""
    echo -e "1) ${AMBER}en_US.UTF-8${RESET} - English (United States)"
    echo -e "2) ${AMBER}en_GB.UTF-8${RESET} - English (United Kingdom)"
    echo -e "3) ${AMBER}de_DE.UTF-8${RESET} - German (Germany)"
    echo -e "4) ${AMBER}fr_FR.UTF-8${RESET} - French (France)"
    echo -e "5) ${AMBER}es_ES.UTF-8${RESET} - Spanish (Spain)"
    echo -e "6) ${AMBER}ja_JP.UTF-8${RESET} - Japanese (Japan)"
    echo -e "7) ${AMBER}zh_CN.UTF-8${RESET} - Chinese (China)"
    echo -e "8) ${AMBER}Custom${RESET} - Enter your own locale"
    echo ""
    echo -n -e "${AMBER}Select locale (1-8, default=1): ${RESET}"
    read locale_choice
    
    case $locale_choice in
        1|"") LOCALE="en_US.UTF-8" ;;
        2) LOCALE="en_GB.UTF-8" ;;
        3) LOCALE="de_DE.UTF-8" ;;
        4) LOCALE="fr_FR.UTF-8" ;;
        5) LOCALE="es_ES.UTF-8" ;;
        6) LOCALE="ja_JP.UTF-8" ;;
        7) LOCALE="zh_CN.UTF-8" ;;
        8)
            echo -n -e "${AMBER}Enter locale (e.g., pt_BR.UTF-8): ${RESET}"
            read custom_locale
            LOCALE="${custom_locale:-en_US.UTF-8}"
            ;;
        *) LOCALE="en_US.UTF-8" ;;
    esac
    
    show_flashy "Locale set to: $LOCALE"
    echo ""
    
    # Keyboard layout
    echo -e "${GREEN}━━━ KEYBOARD LAYOUT ━━━${RESET}"
    echo -e "1) ${AMBER}us${RESET}    - US English (QWERTY)"
    echo -e "2) ${AMBER}gb${RESET}    - UK English"
    echo -e "3) ${AMBER}de${RESET}    - German (QWERTZ)"
    echo -e "4) ${AMBER}fr${RESET}    - French (AZERTY)"
    echo -e "5) ${AMBER}es${RESET}    - Spanish"
    echo -e "6) ${AMBER}jp${RESET}    - Japanese"
    echo -e "7) ${AMBER}dvorak${RESET} - Dvorak layout"
    echo ""
    echo -n -e "${AMBER}Select keyboard layout (1-7, default=1): ${RESET}"
    read kb_choice
    
    case $kb_choice in
        1|"") KEYMAP="us" ;;
        2) KEYMAP="gb" ;;
        3) KEYMAP="de" ;;
        4) KEYMAP="fr" ;;
        5) KEYMAP="es" ;;
        6) KEYMAP="jp" ;;
        7) KEYMAP="dvorak" ;;
        *) KEYMAP="us" ;;
    esac
    
    show_flashy "Keyboard layout: $KEYMAP. All set for comfortable typing!"
    sleep 2
}

flashy_postinstall_select() {
    show_flashy "Let's pick some post-install optimizations! These run after your system is installed."
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo -e "${CYAN}       POST-INSTALL CONFIGURATION${RESET}"
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo ""
    
    POST_INSTALL_OPTIONS=()
    
    # AUR Helper
    echo -e "${GREEN}━━━ AUR HELPER ━━━${RESET}"
    echo -e "${DIM}Access 70,000+ packages from Arch User Repository${RESET}"
    echo ""
    echo -e "1) ${AMBER}yay${RESET}  - Popular, Go-based, easy to use"
    echo -e "2) ${AMBER}paru${RESET} - Feature-rich, Rust-based, modern"
    echo -e "3) ${AMBER}Skip${RESET} - Install manually later"
    echo ""
    echo -n -e "${AMBER}Select AUR helper (1-3, default=1): ${RESET}"
    read aur_choice
    
    case $aur_choice in
        1|"") 
            POST_INSTALL_OPTIONS+=("aur:yay")
            show_flashy "yay selected! You'll be able to install AUR packages easily."
            ;;
        2)
            POST_INSTALL_OPTIONS+=("aur:paru")
            show_flashy "paru chosen! Rust-powered package management coming right up."
            ;;
        3)
            show_flashy "No AUR helper - you're a purist! Respect."
            ;;
    esac
    
    echo ""
    
    # Gaming optimizations
    if [ "$DESKTOP_ENV" != "i3" ]; then
        echo -e "${GREEN}━━━ GAMING OPTIMIZATIONS ━━━${RESET}"
        echo -e "${DIM}Performance tweaks for gaming${RESET}"
        echo ""
        echo -e "  • GameMode (CPU governor optimization)"
        echo -e "  • Improved kernel scheduler for gaming"
        echo -e "  • Proton/Wine performance tweaks"
        echo ""
        echo -n -e "${AMBER}Enable gaming optimizations? (yes/no, default=no): ${RESET}"
        read gaming_opt
        
        if [ "$gaming_opt" = "yes" ]; then
            POST_INSTALL_OPTIONS+=("gaming")
            show_flashy "Gaming optimizations enabled! Get ready for better framerates."
        fi
        echo ""
    fi
    
    # Development environment
    echo -e "${GREEN}━━━ DEVELOPMENT ENVIRONMENT ━━━${RESET}"
    echo -e "${DIM}Optional developer tools and configurations${RESET}"
    echo ""
    echo -e "  • zsh with oh-my-zsh framework"
    echo -e "  • Modern CLI tools (bat, exa, ripgrep, fd)"
    echo -e "  • tmux with custom config"
    echo -e "  • Dev-friendly git aliases"
    echo ""
    echo -n -e "${AMBER}Install dev environment? (yes/no, default=no): ${RESET}"
    read dev_env
    
    if [ "$dev_env" = "yes" ]; then
        POST_INSTALL_OPTIONS+=("devenv")
        show_flashy "Dev tools selected! Your terminal will be supercharged."
    fi
    echo ""
    
    # Firewall setup
    echo -e "${GREEN}━━━ FIREWALL ${RESET}"
    echo -e "${DIM}Security first - enable UFW (Uncomplicated Firewall)${RESET}"
    echo ""
    echo -n -e "${AMBER}Enable firewall? (yes/no, default=yes): ${RESET}"
    read firewall_choice
    
    if [ -z "$firewall_choice" ] || [ "$firewall_choice" = "yes" ]; then
        POST_INSTALL_OPTIONS+=("firewall")
        show_flashy "Firewall enabled! Your wasteland fortress just got more secure."
    else
        show_flashy "No firewall - living dangerously! Make sure you know what you're doing."
    fi
    echo ""
    
    # Snapshot setup (if BTRFS)
    if [ "$PARTITION_SCHEME" = "btrfs" ]; then
        echo -e "${GREEN}━━━ BTRFS SNAPSHOTS ━━━${RESET}"
        echo -e "${DIM}Automatic snapshots before system upgrades${RESET}"
        echo ""
        echo -e "  • Snapper with timeline snapshots"
        echo -e "  • Pre/post upgrade snapshots"
        echo -e "  • Easy system rollback capability"
        echo ""
        echo -n -e "${AMBER}Configure automatic snapshots? (yes/no, default=yes): ${RESET}"
        read snapshot_choice
        
        if [ -z "$snapshot_choice" ] || [ "$snapshot_choice" = "yes" ]; then
            POST_INSTALL_OPTIONS+=("snapshots")
            show_flashy "Snapshots enabled! Time-machine-like backups activated."
        fi
        echo ""
    fi
    
    # Bluetooth (if desktop)
    if [ "$DESKTOP_ENV" != "i3" ]; then
        echo -e "${GREEN}━━━ BLUETOOTH ━━━${RESET}"
        echo -e "${DIM}Enable Bluetooth support for wireless devices${RESET}"
        echo ""
        echo -n -e "${AMBER}Enable Bluetooth? (yes/no, default=no): ${RESET}"
        read bt_choice
        
        if [ "$bt_choice" = "yes" ]; then
            POST_INSTALL_OPTIONS+=("bluetooth")
            show_flashy "Bluetooth enabled! Pair those wireless devices."
        fi
        echo ""
    fi
    
    # Printer support
    echo -e "${GREEN}━━━ PRINTING ━━━${RESET}"
    echo -e "${DIM}CUPS printing system${RESET}"
    echo ""
    echo -n -e "${AMBER}Enable printer support? (yes/no, default=no): ${RESET}"
    read print_choice
    
    if [ "$print_choice" = "yes" ]; then
        POST_INSTALL_OPTIONS+=("printing")
        show_flashy "Printing support enabled! Old school, I like it."
    fi
    
    echo ""
    if [ ${#POST_INSTALL_OPTIONS[@]} -gt 0 ]; then
        show_flashy "Post-install tasks configured! These will run after base installation."
        echo -e "${DIM}Selected: ${POST_INSTALL_OPTIONS[*]}${RESET}"
    else
        show_flashy "No post-install tasks - keeping it vanilla!"
    fi
    sleep 2
}

flashy_hostname() {
    show_flashy "What should we name this machine? (default: flashy-system)"
    echo -n "Hostname: "
    read input_hostname
    
    if [ -n "$input_hostname" ]; then
        HOSTNAME="$input_hostname"
    fi
    
    show_flashy "Alright, this machine will be known as '$HOSTNAME' across the wasteland network!"
    sleep 1
}

flashy_web3_setup() {
    show_flashy "Flashy OS uses Web3 for distributed cloud storage. Your device contributes storage
to our decentralized network, and you get access to the shared vault.

This is how we fight back against corporate cloud monopolies! Enable Web3? (y/n)"
    
    echo -n "Enable Web3: "
    read web3_choice
    
    if [[ "$web3_choice" =~ ^[Yy]$ ]]; then
        ENABLE_WEB3=true
        show_flashy "Excellent! You're part of the resistance now. Storage freedom for all!"
        
        if [ "$INSTALL_EDITION" != "server" ]; then
            show_flashy "Want to enable GPU mining to earn crypto while idle? (y/n)"
            echo -n "Enable mining: "
            read mining_choice
            
            if [[ "$mining_choice" =~ ^[Yy]$ ]]; then
                ENABLE_MINING=true
                show_flashy "Mining enabled! Your spare cycles will earn you crypto. Power to the people!"
            fi
        fi
    else
        ENABLE_WEB3=false
        show_flashy "No Web3 for now - but you can always enable it later from the settings!"
    fi
    sleep 2
}

flashy_confirm_install() {
    show_flashy "Let me recap your choices before we start building your digital fortress:"
    echo ""
    echo -e "${CYAN}Installation Summary:${RESET}"
    echo -e "  Disk:       ${AMBER}/dev/$INSTALL_DISK${RESET}"
    echo -e "  Edition:    ${AMBER}$INSTALL_EDITION${RESET}"
    echo -e "  Desktop:    ${AMBER}${DESKTOP_ENV}${RESET}"
    echo -e "  Partitions: ${AMBER}${PARTITION_SCHEME}${RESET}"
    echo -e "  Bootloader: ${AMBER}${BOOTLOADER}${RESET}"
    echo -e "  User:       ${AMBER}$USERNAME${RESET}"
    echo -e "  Hostname:   ${AMBER}$HOSTNAME${RESET}"
    echo -e "  Web3:       ${AMBER}$([ "$ENABLE_WEB3" = true ] && echo "Enabled" || echo "Disabled")${RESET}"
    echo -e "  Mining:     ${AMBER}$([ "$ENABLE_MINING" = true ] && echo "Enabled" || echo "Disabled")${RESET}"
    echo ""
    show_flashy "Ready to install? This is the point of no return! (yes/no)"
    
    echo -n "Proceed: "
    read final_confirm
    
    if [ "$final_confirm" != "yes" ]; then
        show_flashy "Installation cancelled. Feel free to start over when you're ready, survivor!"
        exit 0
    fi
}

# ========================================
# INSTALLATION FUNCTIONS
# ========================================

partition_disk() {
    show_flashy "Partitioning /dev/$INSTALL_DISK... Stand by!"

    # Ensure previous mounts are clean
    umount -R /mnt 2>/dev/null || true

    if [ "$PARTITION_SCHEME" = "manual" ]; then
        show_flashy "Manual partitioning selected. Please prepare /mnt manually and then rerun the installer."
        echo "Manual mode is not automated yet. Aborting to keep your data safe."
        exit 1
    fi
    
    # Create GPT partition table
    parted -s /dev/$INSTALL_DISK mklabel gpt
    
    # EFI partition (512MB)
    parted -s /dev/$INSTALL_DISK mkpart primary fat32 1MiB 513MiB
    parted -s /dev/$INSTALL_DISK set 1 esp on
    
    # Root partition (remaining space)
    parted -s /dev/$INSTALL_DISK mkpart primary ext4 513MiB 100%
    
    sleep 2
    show_flashy "Disk partitioned! Creating filesystems..."

    if [[ "$INSTALL_DISK" =~ "nvme" ]]; then
        BOOT_PART="/dev/${INSTALL_DISK}p1"
        ROOT_PART="/dev/${INSTALL_DISK}p2"
    else
        BOOT_PART="/dev/${INSTALL_DISK}1"
        ROOT_PART="/dev/${INSTALL_DISK}2"
    fi

    mkfs.fat -F32 "$BOOT_PART"

    if [ "$PARTITION_SCHEME" = "btrfs" ]; then
        mkfs.btrfs -f "$ROOT_PART"
        mount "$ROOT_PART" /mnt
        btrfs subvolume create /mnt/@
        btrfs subvolume create /mnt/@home
        btrfs subvolume create /mnt/@snapshots
        btrfs subvolume create /mnt/@log
        btrfs subvolume create /mnt/@cache
        umount /mnt

        local btrfs_opts="compress=zstd,noatime"
        mount -o subvol=@,$btrfs_opts "$ROOT_PART" /mnt
        mkdir -p /mnt/home /mnt/.snapshots /mnt/var/log /mnt/var/cache/pacman/pkg
        mount -o subvol=@home,$btrfs_opts "$ROOT_PART" /mnt/home
        mount -o subvol=@snapshots,$btrfs_opts "$ROOT_PART" /mnt/.snapshots
        mount -o subvol=@log,$btrfs_opts "$ROOT_PART" /mnt/var/log
        mount -o subvol=@cache,$btrfs_opts "$ROOT_PART" /mnt/var/cache/pacman/pkg
    else
        mkfs.ext4 -F "$ROOT_PART"
        mount "$ROOT_PART" /mnt
    fi

    mkdir -p /mnt/boot
    mount "$BOOT_PART" /mnt/boot

    show_flashy "Filesystems ready! Your vault is taking shape!"
    sleep 1
}

install_base_system() {
    show_flashy "Installing base system... This might take a few minutes. Time for a coffee break!"
    
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo -e "${CYAN}        BASE SYSTEM INSTALLATION${RESET}"
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo ""
    
    # Track progress
    local total_steps=5
    local current_step=0
    
    # Step 1: Install base packages
    current_step=$((current_step + 1))
    echo -e "${AMBER}[$current_step/$total_steps]${RESET} Installing base packages..."
    echo ""
    echo -e "${DIM}This may take several minutes. Downloading packages...${RESET}"
    echo ""
    
    # Run pacstrap with visible output (don't hide errors!)
    if ! pacstrap -K /mnt base base-devel linux linux-firmware linux-headers \
        grub efibootmgr networkmanager \
        vim nano git wget curl \
        sudo man-db man-pages \
        amd-ucode intel-ucode \
        btrfs-progs dosfstools e2fsprogs ntfs-3g; then
        echo ""
        echo -e "${RED}✗ ERROR: pacstrap failed!${RESET}"
        echo "The base system installation did not complete."
        echo ""
        echo "Common causes:"
        echo "  - Network connection timeout or failure"
        echo "  - Package mirror is down or unreachable"
        echo "  - Insufficient disk space on /mnt"
        echo "  - Corrupted package database"
        echo ""
        echo "Suggestions:"
        echo "  1. Check internet: ping -c 3 archlinux.org"
        echo "  2. Update mirrors: reflector --latest 5 --sort rate --save /etc/pacman.d/mirrorlist"
        echo "  3. Check disk space: df -h /mnt"
        echo ""
        read -p "Press Enter to return to main menu..."
        return 1
    fi
    
    echo ""
    echo -e "${GREEN}✓${RESET} Base packages installed successfully"
    echo ""
    
    # Verify base system was installed
    if [ ! -f /mnt/bin/bash ] && [ ! -f /mnt/usr/bin/bash ]; then
        echo ""
        echo -e "${RED}✗ ERROR: Base system verification failed!${RESET}"
        echo "Bash is missing from /mnt - installation incomplete"
        echo ""
        read -p "Press Enter to return to main menu..."
        return 1
    fi
    
    echo -e "${GREEN}✓${RESET} Base packages installed"
    echo ""
    
    # Generate fstab
    genfstab -U /mnt >> /mnt/etc/fstab
    
    show_flashy "Base system installed! Looking good so far, survivor!"
    sleep 1
}

configure_system() {
    show_flashy "Configuring your system..."
    
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo -e "${CYAN}         SYSTEM CONFIGURATION${RESET}"
    echo -e "${CYAN}═══════════════════════════════════════════${RESET}"
    echo ""
    
    local config_steps=7
    local config_step=0
    
    # Chroot and configure
    echo -e "${AMBER}[1/$config_steps]${RESET} Setting timezone and locale..."
    arch-chroot /mnt /usr/bin/bash << CHROOT_EOF
# Set timezone
if [ -f "/usr/share/zoneinfo/$TIMEZONE" ]; then
    ln -sf "/usr/share/zoneinfo/$TIMEZONE" /etc/localtime
else
    ln -sf /usr/share/zoneinfo/UTC /etc/localtime
fi
hwclock --systohc

# Set locale
cat > /etc/locale.gen << LOCALE_EOF
$LOCALE UTF-8
LOCALE_EOF
locale-gen
echo "LANG=$LOCALE" > /etc/locale.conf
echo "LC_ALL=$LOCALE" > /etc/default/locale

# Console keymap
echo "KEYMAP=$KEYMAP" > /etc/vconsole.conf

# Set hostname
echo "$HOSTNAME" > /etc/hostname
cat > /etc/hosts << HOSTS_EOF
127.0.0.1   localhost
::1         localhost
127.0.1.1   $HOSTNAME.localdomain $HOSTNAME
HOSTS_EOF

# Create user
useradd -m -G wheel,audio,video,storage -s /bin/bash $USERNAME
echo "$USERNAME:$USER_PASSWORD" | chpasswd
echo "root:$USER_PASSWORD" | chpasswd

# Enable sudo for wheel group
sed -i 's/# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers

# Install and configure GRUB
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=Flashy
grub-mkconfig -o /boot/grub/grub.cfg

# Enable NetworkManager
systemctl enable NetworkManager

# mkinitcpio adjustments for special filesystems
if [ "$PARTITION_SCHEME" = "btrfs" ] && ! grep -q "btrfs" /etc/mkinitcpio.conf; then
    sed -i 's/filesystems/btrfs filesystems/' /etc/mkinitcpio.conf
fi

mkinitcpio -P
CHROOT_EOF
    
    show_flashy "System configured! Almost there!"
    sleep 1
}

install_flashy_components() {
    show_flashy "Installing Flashy-specific components and themes..."
    
    arch-chroot /mnt /usr/bin/bash << CHROOT_EOF
# Install yay (AUR helper)
cd /tmp
git clone https://aur.archlinux.org/yay.git
cd yay
chown -R $USERNAME:$USERNAME .
sudo -u $USERNAME makepkg -si --noconfirm
cd ..
rm -rf yay

# Install desktop environment based on edition
case "$INSTALL_EDITION" in
    lite)
        pacman -S --noconfirm xfce4 xfce4-goodies lightdm lightdm-gtk-greeter \
            firefox alacritty kitty thunar-archive-plugin file-roller \
            papirus-icon-theme arc-gtk-theme \
            pipewire pipewire-alsa pipewire-pulse wireplumber pavucontrol \
            mpv ffmpeg
        systemctl enable lightdm
        ;;
    gold)
        pacman -S --noconfirm gnome gnome-extra gdm \
            firefox alacritty \
            papirus-icon-theme \
            pipewire pipewire-alsa pipewire-pulse wireplumber \
            mpv ffmpeg
        systemctl enable gdm
        ;;
    server)
        # Server: no desktop, just essentials
        pacman -S --noconfirm openssh tmux htop fastfetch
        systemctl enable sshd
        ;;
esac

# Copy Flashy ASCII art and scripts
mkdir -p /usr/share/flashy
mkdir -p /usr/local/bin
mkdir -p /etc/profile.d

# Create MOTD script
cat > /etc/profile.d/flashy-motd.sh << 'MOTD_EOF'
#!/bin/bash
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

TERM_LINES=\$(tput lines 2>/dev/null || echo 24)
TERM_COLS=\$(tput cols 2>/dev/null || echo 80)

if [[ \$TERM_LINES -ge 65 ]] && [[ \$TERM_COLS -ge 80 ]]; then
    if [[ -f "/usr/share/flashy/ascii-art.txt" ]]; then
        echo -e "\${GREEN}"
        cat /usr/share/flashy/ascii-art.txt
        echo -e "\${NC}"
    fi
else
    if [[ -f "/usr/share/flashy/ascii-art-compact.txt" ]]; then
        echo -e "\${GREEN}"
        cat /usr/share/flashy/ascii-art-compact.txt
        echo -e "\${NC}"
    fi
fi

echo -e "\${CYAN}Welcome to Flashy OS - Your Digital Wasteland Sanctuary\${NC}"
echo ""
MOTD_EOF

chmod +x /etc/profile.d/flashy-motd.sh

# Install [as] easter egg command
cat > /usr/local/bin/[as] << 'AS_EOF'
#!/bin/bash
FLAG_FILE="\$HOME/.config/flashy/aur-apps-installed"
if [[ ! -f "\$FLAG_FILE" ]]; then
    mkdir -p "\$HOME/.config/flashy"
    clear
    if [[ -f "/usr/share/flashy/ascii-art.txt" ]]; then
        cat /usr/share/flashy/ascii-art.txt
    fi
    echo ""
    echo "[◉◉] Flashy: \"First time running [as]? Let me install some extras for you!\""
    echo ""
    /usr/local/bin/install-aur-apps
    touch "\$FLAG_FILE"
    echo ""
    echo "[◉◉] Flashy: \"All done! Run [as] again to launch the screensaver.\""
    exit 0
fi
/usr/local/bin/flashy-screensaver
AS_EOF

chmod +x /usr/local/bin/[as]

# Create install-aur-apps script
cat > /usr/local/bin/install-aur-apps << 'INSTALL_EOF'
#!/bin/bash
echo "[>] Installing Brave browser..."
yay -S --noconfirm brave-bin
echo "[>] Installing VS Code..."
yay -S --noconfirm visual-studio-code-bin
echo "[>] Installation complete!"
INSTALL_EOF

chmod +x /usr/local/bin/install-aur-apps

# Web3 components
if [ "$ENABLE_WEB3" = true ]; then
    pacman -S --noconfirm ipfs go-ethereum
fi

# Mining tools
if [ "$ENABLE_MINING" = true ]; then
    sudo -u $USERNAME yay -S --noconfirm xmrig
fi
CHROOT_EOF
    
    show_flashy "Flashy components installed! Your system is armed and ready!"
    sleep 1
}

flashy_complete() {
    show_flashy "Installation complete, survivor! You're ready to explore the digital wasteland!"
    echo ""
    echo -e "${GREEN}╔═══════════════════════════════════════════╗${RESET}"
    echo -e "${GREEN}║    FLASHY OS INSTALLATION COMPLETE!      ║${RESET}"
    echo -e "${GREEN}╚═══════════════════════════════════════════╝${RESET}"
    echo ""
    echo -e "${CYAN}Next steps:${RESET}"
    echo "  1. Reboot your system"
    echo "  2. Remove the installation media"
    echo "  3. Log in as: $USERNAME"
    echo "  4. Type '[as]' for a surprise... 😉"
    echo ""
    show_flashy "Remember: You own this system. It's yours to repair, modify, and share.
Welcome to the resistance!"
    echo ""

    if [ "$AUTO_MODE" = true ]; then
        umount -R /mnt 2>/dev/null || true
        return 0
    fi

    echo -e "${DIM}Press Enter to reboot...${RESET}"
    read
    umount -R /mnt
    reboot
}

# ========================================
# MAIN INSTALLATION FLOW
# ========================================

main() {
    if [ "$AUTO_MODE" = true ]; then
        detect_hardware
        show_flashy "Unattended install initiated for $INSTALL_EDITION on /dev/$INSTALL_DISK."
        partition_disk
        install_base_system
        configure_system
        install_flashy_components
        flashy_complete
        echo "[◉◉] Flashy: unattended installation finished successfully."
        return 0
    fi

    flashy_welcome
    detect_hardware
    flashy_disk_select
    flashy_edition_select
    flashy_de_select
    flashy_partition_select
    flashy_bootloader_select
    flashy_package_select
    flashy_network_select
    flashy_user_setup
    flashy_locale_setup
    flashy_hostname
    flashy_postinstall_select
    flashy_web3_setup
    flashy_confirm_install
    
    partition_disk
    install_base_system
    configure_system
    install_flashy_components

    flashy_complete
    }

    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --config)
                AUTO_MODE=true
                AUTO_CONFIG="$2"
                shift 2
                ;;
            --help|-h)
                usage
                exit 0
                ;;
            *)
                echo "Unknown option: $1" >&2
                usage
                exit 1
                ;;
        esac
    done

    if [ "$AUTO_MODE" = true ]; then
        load_auto_config "$AUTO_CONFIG"
        validate_auto_config
    fi

    # Run installer
    main "$@"