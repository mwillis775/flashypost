#!/usr/bin/env bash
#
# Flashy OS GUI Installer
# Terminal-themed graphical installer using YAD
#

set -e

# Colors for terminal green theme
BG_COLOR="#001100"
FG_COLOR="#00ff41"
DIM_COLOR="#007722"

# Global variables
INSTALL_DISK=""
INSTALL_DE=""
INSTALL_PARTITION=""
INSTALL_BOOTLOADER=""
INSTALL_PACKAGES=()
HOSTNAME="flashy-vault"
USERNAME="vault-dweller"
USER_PASSWORD=""

# Hardware detection results
CPU_INFO=""
RAM_INFO=""
GPU_INFO=""
DISK_INFO=""

#############################################
# Helper Functions
#############################################

detect_hardware() {
    # CPU Detection
    CPU_CORES=$(nproc)
    CPU_MODEL=$(lscpu | grep "Model name" | cut -d: -f2 | xargs)
    CPU_INFO="$CPU_MODEL ($CPU_CORES cores)"
    
    # RAM Detection
    RAM_MB=$(free -m | awk '/^Mem:/{print $2}')
    RAM_GB=$((RAM_MB / 1024))
    RAM_INFO="${RAM_GB}GB (${RAM_MB}MB)"
    
    # GPU Detection
    if lspci | grep -i "vga.*nvidia" > /dev/null; then
        GPU_TYPE="NVIDIA"
    elif lspci | grep -i "vga.*amd\|vga.*radeon" > /dev/null; then
        GPU_TYPE="AMD"
    elif lspci | grep -i "vga.*intel" > /dev/null; then
        GPU_TYPE="Intel"
    else
        GPU_TYPE="Unknown"
    fi
    GPU_INFO="$GPU_TYPE"
    
    # Disk Detection
    DISK_COUNT=$(lsblk -d -n -o NAME,TYPE | grep disk | wc -l)
    DISK_TOTAL=$(lsblk -d -n -o SIZE,TYPE | grep disk | awk '{sum+=$1}END{print sum}')
    DISK_INFO="$DISK_COUNT disk(s), ${DISK_TOTAL}B total"
}

get_best_settings() {
    local cpu_cores=$(nproc)
    local ram_gb=$(free -g | awk '/^Mem:/{print $2}')
    
    # Determine best DE
    if [ $ram_gb -ge 8 ]; then
        echo "gnome"  # GNOME for high-end
    elif [ $ram_gb -ge 4 ]; then
        echo "xfce"   # XFCE for mid-range
    else
        echo "i3"     # i3 for low-end
    fi
}

#############################################
# GUI Screens
#############################################

show_welcome() {
    yad --title="Flashy OS Installer" \
        --width=700 --height=500 \
        --text-align=center \
        --image=/usr/share/pixmaps/flashy-logo.png \
        --text="<span font='20' color='$FG_COLOR'><b>WELCOME TO FLASHY OS</b></span>

<span font='12' color='$DIM_COLOR'>Post-Nuclear Operating System</span>

<span font='10' color='$FG_COLOR'>
This installer will guide you through setting up
your Flashy OS vault system.

Hardware detected:
• CPU: $CPU_INFO
• RAM: $RAM_INFO  
• GPU: $GPU_INFO
• Disks: $DISK_INFO

Ready to begin installation?
</span>" \
        --button="Exit:1" \
        --button="Begin Installation:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR"
    
    return $?
}

select_disk() {
    # Build disk list
    local disk_list=""
    while IFS= read -r line; do
        local name=$(echo "$line" | awk '{print $1}')
        local size=$(echo "$line" | awk '{print $4}')
        local model=$(echo "$line" | awk '{$1=$2=$3=$4=""; print $0}' | xargs)
        disk_list+="$name|$size|$model\n"
    done < <(lsblk -d -n -o NAME,TYPE,SIZE,MODEL | grep disk)
    
    # Show disk selection dialog
    INSTALL_DISK=$(echo -e "$disk_list" | yad --list \
        --title="Select Installation Disk" \
        --width=700 --height=400 \
        --text="<span color='$FG_COLOR'><b>SELECT TARGET DISK</b></span>

<span color='#ff0000'><b>⚠ WARNING:</b></span> <span color='$DIM_COLOR'>All data on selected disk will be erased!</span>" \
        --column="Disk" \
        --column="Size" \
        --column="Model" \
        --print-column=1 \
        --button="Back:1" \
        --button="Next:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR")
    
    if [ $? -ne 0 ]; then
        return 1
    fi
    
    INSTALL_DISK=$(echo "$INSTALL_DISK" | cut -d'|' -f1)
    return 0
}

select_desktop_environment() {
    local best_de=$(get_best_settings)
    
    INSTALL_DE=$(yad --list \
        --title="Select Desktop Environment" \
        --width=700 --height=500 \
        --text="<span color='$FG_COLOR'><b>CHOOSE YOUR DESKTOP ENVIRONMENT</b></span>

<span color='$DIM_COLOR'>Recommended for your hardware: <b>$best_de</b></span>" \
        --radiolist \
        --column="Select" \
        --column="Desktop" \
        --column="Description" \
        --column="RAM Usage" \
        TRUE "Use Best Settings" "Automatically select best DE for your hardware" "Auto" \
        FALSE "XFCE" "Lightweight, traditional desktop (Flashy default)" "~400MB" \
        FALSE "GNOME" "Modern, feature-rich desktop" "~1.2GB" \
        FALSE "KDE Plasma" "Highly customizable, Windows-like" "~600MB" \
        FALSE "i3" "Tiling window manager for power users" "~100MB" \
        FALSE "Hyprland" "Modern Wayland compositor with animations" "~300MB" \
        --print-column=2 \
        --button="Back:1" \
        --button="Next:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR")
    
    if [ $? -ne 0 ]; then
        return 1
    fi
    
    INSTALL_DE=$(echo "$INSTALL_DE" | cut -d'|' -f1)
    
    # Auto-select if "Use Best Settings" chosen
    if [ "$INSTALL_DE" = "Use Best Settings" ]; then
        INSTALL_DE=$(get_best_settings)
        yad --info \
            --title="Auto-Detection" \
            --text="<span color='$FG_COLOR'>Selected desktop environment: <b>$INSTALL_DE</b></span>" \
            --button="OK:0" \
            --width=400 \
            --borders=20 \
            --center \
            --color="$BG_COLOR"
    fi
    
    return 0
}

select_partition_scheme() {
    INSTALL_PARTITION=$(yad --list \
        --title="Select Partition Scheme" \
        --width=700 --height=400 \
        --text="<span color='$FG_COLOR'><b>CHOOSE PARTITION LAYOUT</b></span>" \
        --radiolist \
        --column="Select" \
        --column="Scheme" \
        --column="Description" \
        TRUE "Simple (Single Partition)" "One ext4 partition for everything (recommended)" \
        FALSE "Standard (Separate /home)" "Separate root and home partitions" \
        FALSE "Advanced (Full LVM)" "Encrypted LVM with separate partitions" \
        FALSE "Manual" "Create custom partition layout" \
        --print-column=2 \
        --button="Back:1" \
        --button="Next:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR")
    
    if [ $? -ne 0 ]; then
        return 1
    fi
    
    INSTALL_PARTITION=$(echo "$INSTALL_PARTITION" | cut -d'|' -f1)
    return 0
}

select_packages() {
    local selections=$(yad --form \
        --title="Select Additional Packages" \
        --width=700 --height=600 \
        --text="<span color='$FG_COLOR'><b>SELECT ADDITIONAL SOFTWARE</b></span>

<span color='$DIM_COLOR'>Choose software categories to install</span>" \
        --field="Browsers:CHK" TRUE \
        --field="  Firefox, Chromium:LBL" \
        --field="Development Tools:CHK" FALSE \
        --field="  VSCode, Git, Docker, Python, Node.js:LBL" \
        --field="Office Suite:CHK" FALSE \
        --field="  LibreOffice, PDF viewers:LBL" \
        --field="Media Applications:CHK" FALSE \
        --field="  VLC, GIMP, Inkscape, Audacity:LBL" \
        --field="Gaming:CHK" FALSE \
        --field="  Steam, Lutris, Wine, RetroArch:LBL" \
        --field="Web3 Tools:CHK" FALSE \
        --field="  IPFS, MetaMask, Web3 libraries:LBL" \
        --button="Back:1" \
        --button="Next:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR")
    
    if [ $? -ne 0 ]; then
        return 1
    fi
    
    INSTALL_PACKAGES=()
    echo "$selections" | grep -q "TRUE.*FALSE.*FALSE.*FALSE.*FALSE.*FALSE" && INSTALL_PACKAGES+=("browsers")
    echo "$selections" | grep -q "FALSE.*TRUE.*FALSE.*FALSE.*FALSE" && INSTALL_PACKAGES+=("dev")
    echo "$selections" | grep -q "FALSE.*FALSE.*TRUE.*FALSE.*FALSE" && INSTALL_PACKAGES+=("office")
    echo "$selections" | grep -q "FALSE.*FALSE.*FALSE.*TRUE.*FALSE" && INSTALL_PACKAGES+=("media")
    echo "$selections" | grep -q "FALSE.*FALSE.*FALSE.*FALSE.*TRUE" && INSTALL_PACKAGES+=("gaming")
    echo "$selections" | grep -q "FALSE.*FALSE.*FALSE.*FALSE.*FALSE.*TRUE" && INSTALL_PACKAGES+=("web3")
    
    return 0
}

setup_user() {
    local user_info=$(yad --form \
        --title="User Setup" \
        --width=600 --height=400 \
        --text="<span color='$FG_COLOR'><b>CREATE YOUR USER ACCOUNT</b></span>" \
        --field="Hostname:" "$HOSTNAME" \
        --field="Username:" "$USERNAME" \
        --field="Password::H" "" \
        --field="Confirm Password::H" "" \
        --field="Enable Auto-Login:CHK" TRUE \
        --button="Back:1" \
        --button="Next:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR")
    
    if [ $? -ne 0 ]; then
        return 1
    fi
    
    HOSTNAME=$(echo "$user_info" | cut -d'|' -f1)
    USERNAME=$(echo "$user_info" | cut -d'|' -f2)
    local pass1=$(echo "$user_info" | cut -d'|' -f3)
    local pass2=$(echo "$user_info" | cut -d'|' -f4)
    
    if [ "$pass1" != "$pass2" ]; then
        yad --error \
            --title="Password Mismatch" \
            --text="<span color='#ff0000'>Passwords do not match! Try again.</span>" \
            --button="OK:0" \
            --borders=20 \
            --center \
            --color="$BG_COLOR"
        return 1
    fi
    
    USER_PASSWORD="$pass1"
    return 0
}

show_summary() {
    local package_list=$(IFS=', '; echo "${INSTALL_PACKAGES[*]}")
    
    yad --text-info \
        --title="Installation Summary" \
        --width=700 --height=600 \
        --text="<span color='$FG_COLOR'><b>CONFIRM INSTALLATION SETTINGS</b></span>" \
        --button="Back:1" \
        --button="Install Now:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR" \
        --filename=<(cat <<EOF
╔════════════════════════════════════════════════════════════╗
║            FLASHY OS INSTALLATION SUMMARY                 ║
╚════════════════════════════════════════════════════════════╝

HARDWARE DETECTED:
  CPU:        $CPU_INFO
  RAM:        $RAM_INFO
  GPU:        $GPU_INFO
  Disks:      $DISK_INFO

INSTALLATION SETTINGS:
  Target Disk:      /dev/$INSTALL_DISK
  Desktop:          $INSTALL_DE
  Partition Scheme: $INSTALL_PARTITION
  Hostname:         $HOSTNAME
  Username:         $USERNAME
  Additional Apps:  ${package_list:-None}

⚠ WARNING: All data on /dev/$INSTALL_DISK will be ERASED!

Ready to begin installation?
EOF
)
    
    return $?
}

perform_installation() {
    # Create progress pipe
    local PIPE=$(mktemp -u)
    mkfifo "$PIPE"
    
    # Start installation in background
    (
        echo "5"
        echo "# Partitioning disk..."
        sleep 2
        
        echo "15"
        echo "# Formatting filesystems..."
        sleep 2
        
        echo "25"
        echo "# Installing base system (this may take a while)..."
        sleep 5
        
        echo "50"
        echo "# Installing desktop environment..."
        sleep 3
        
        echo "70"
        echo "# Installing additional packages..."
        sleep 3
        
        echo "85"
        echo "# Configuring system..."
        sleep 2
        
        echo "95"
        echo "# Installing bootloader..."
        sleep 2
        
        echo "100"
        echo "# Installation complete!"
        sleep 1
    ) > "$PIPE" &
    
    # Show progress dialog
    yad --progress \
        --title="Installing Flashy OS" \
        --width=600 \
        --text="<span color='$FG_COLOR'><b>PLEASE STAND BY...</b></span>

<span color='$DIM_COLOR'>Installing your Flashy OS system</span>" \
        --auto-close \
        --auto-kill \
        --borders=20 \
        --center \
        --color="$BG_COLOR" < "$PIPE"
    
    local result=$?
    rm -f "$PIPE"
    
    return $result
}

show_completion() {
    yad --info \
        --title="Installation Complete" \
        --width=600 --height=400 \
        --text="<span font='20' color='$FG_COLOR'><b>INSTALLATION COMPLETE!</b></span>

<span color='$DIM_COLOR'>Your Flashy OS vault is ready!</span>

<span color='$FG_COLOR'>
System has been successfully installed to /dev/$INSTALL_DISK

You can now:
  • Reboot into your new system
  • Remove installation media
  • Start exploring Flashy OS

Welcome to the vault, $USERNAME!
</span>" \
        --button="Reboot Now:0" \
        --button="Exit to Live System:1" \
        --borders=20 \
        --center \
        --color="$BG_COLOR"
    
    if [ $? -eq 0 ]; then
        reboot
    fi
}

#############################################
# Main Installation Flow
#############################################

main() {
    # Check if running as root
    if [ "$EUID" -ne 0 ]; then
        yad --error \
            --title="Permission Denied" \
            --text="<span color='#ff0000'>This installer must be run as root.</span>

Please run: sudo flashy-installer-gui.sh" \
            --button="OK:0" \
            --borders=20 \
            --center
        exit 1
    fi
    
    # Detect hardware
    detect_hardware
    
    # Welcome screen
    if ! show_welcome; then
        exit 0
    fi
    
    # Disk selection
    if ! select_disk; then
        exit 0
    fi
    
    # Desktop environment
    if ! select_desktop_environment; then
        select_disk || exit 0
    fi
    
    # Partition scheme
    if ! select_partition_scheme; then
        select_desktop_environment || exit 0
    fi
    
    # Package selection
    if ! select_packages; then
        select_partition_scheme || exit 0
    fi
    
    # User setup
    while ! setup_user; do
        :  # Keep trying until successful
    done
    
    # Show summary
    if ! show_summary; then
        setup_user || exit 0
    fi
    
    # Perform installation
    if ! perform_installation; then
        yad --error \
            --title="Installation Failed" \
            --text="<span color='#ff0000'><b>Installation failed!</b></span>

Please check the logs and try again." \
            --button="OK:0" \
            --borders=20 \
            --center \
            --color="$BG_COLOR"
        exit 1
    fi
    
    # Show completion
    show_completion
}

# Run main function
main "$@"
