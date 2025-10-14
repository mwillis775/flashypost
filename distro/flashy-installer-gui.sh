#!/usr/bin/env bash
#
# Flashy OS GUI Installer
# Terminal-themed graphical installer using YAD
#

set -e

perform_installation() {
    local config_file log_file status_file pipe
    config_file=$(mktemp /tmp/flashy-gui-config.XXXX)
    log_file=$(mktemp /tmp/flashy-gui-install.XXXX)
    status_file=$(mktemp /tmp/flashy-gui-status.XXXX)
    pipe=$(mktemp -u)
    mkfifo "$pipe"

    # Write config file for CLI installer
    {
        printf 'INSTALL_DISK=%q
    done
        printf 'INSTALL_EDITION=%q
    POST_INSTALL_OPTIONS=("${new_opts[@]}")
        printf 'DESKTOP_ENV=%q
}
        printf 'PARTITION_SCHEME=%q

        printf 'BOOTLOADER=%q
describe_post_options() {
        printf 'HOSTNAME=%q
    if [ ${#POST_INSTALL_OPTIONS[@]} -eq 0 ]; then
        printf 'USERNAME=%q
        echo "None"
        printf 'USER_PASSWORD=%q
        return
        printf 'USER_AUTOLOGIN=%q
    fi
        printf 'USER_HAS_SUDO=%q

        printf 'ENABLE_WEB3=%q
    local descriptions=()
        printf 'ENABLE_MINING=%q
    for option in "${POST_INSTALL_OPTIONS[@]}"; do
        printf 'TIMEZONE=%q
        case "$option" in
        printf 'LOCALE=%q
            "aur:yay") descriptions+=("AUR helper (yay)") ;;
        printf 'KEYMAP=%q
            "devenv") descriptions+=("Developer environment") ;;
        printf 'NETWORK_TYPE=%q
            "office") descriptions+=("Office suite") ;;
        printf 'POST_INSTALL_OPTIONS=(
            "media") descriptions+=("Media tools") ;;
        for option in "${POST_INSTALL_OPTIONS[@]}"; do
            printf '  %q
            "gaming") descriptions+=("Gaming optimizations") ;;
        done
        printf ')
            "snapshots") descriptions+=("Automatic snapshots") ;;
    } > "$config_file"

    # Launch CLI installer in background, capturing output
    /usr/local/bin/flashy-installer.sh --config "$config_file" > "$log_file" 2>&1 &
    local installer_pid=$!

    # Monitor progress and stream logs into YAD progress dialog
    (
        local last_line="Preparing installation..."
        while kill -0 $installer_pid 2>/dev/null; do
            if [ -s "$log_file" ]; then
                last_line=$(tail -n1 "$log_file")
            fi
            echo "#${last_line}"
            sleep 1
        done

        wait $installer_pid
        local rc=$?
        echo "$rc" > "$status_file"

        if [ $rc -eq 0 ]; then
            echo 100
            echo "#Installation complete!"
        else
            echo "#Installation failed. Check log: $log_file"
            echo 100
        fi
    ) > "$pipe" &

    yad --progress \
        --title="Installing Flashy OS" \
        --width=600 \
        --pulsate \
        --no-buttons \
        --text="<span color='$FG_COLOR'><b>PLEASE STAND BY...</b></span>

<span color='$DIM_COLOR'>Installing your Flashy OS system</span>" \
        --auto-close \
        --auto-kill \
        --borders=20 \
        --center \
        --color="$BG_COLOR" < "$pipe"

    local progress_status=$?
    local installer_status=1
    if [ -f "$status_file" ]; then
        installer_status=$(cat "$status_file")
    fi

    rm -f "$config_file" "$status_file" "$pipe"

    if [ $progress_status -eq 0 ] && [ $installer_status -eq 0 ]; then
        rm -f "$log_file"
        return 0
    fi

    yad --error \
        --title="Installation Failed" \
        --width=650 --height=300 \
        --text="<span color='#ff0000'><b>Installation failed.</b></span>

<span color='$DIM_COLOR'>Review the log at:</span>
<span color='$FG_COLOR'>$log_file</span>" \
        --button="OK:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR"

    return 1
}
            "bluetooth") descriptions+=("Bluetooth support") ;;
            "printing") descriptions+=("Printer support") ;;
            "firewall") descriptions+=("Firewall (UFW)") ;;
            *) descriptions+=("$option") ;;
        esac
    done
    local IFS=', '
    printf '%s' "${descriptions[*]}"
}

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

    if [ -d /sys/firmware/efi ]; then
        FIRMWARE_TYPE="UEFI"
    else
        FIRMWARE_TYPE="BIOS"
    fi

    get_best_settings
}

get_best_settings() {
    local cpu_cores=$(nproc)
    local ram_gb=$(free -g | awk '/^Mem:/{print $2}')
    
    # Determine best DE
    if [ $ram_gb -ge 8 ]; then
        INSTALL_DE_KEY="hyprland"
        INSTALL_DE_LABEL="Hyprland (Wayland)"
    elif [ $ram_gb -ge 4 ]; then
        INSTALL_DE_KEY="gnome"
        INSTALL_DE_LABEL="GNOME"
    else
        INSTALL_DE_KEY="xfce"
        INSTALL_DE_LABEL="XFCE"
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

select_edition() {
    local gold_selected=FALSE
    local lite_selected=FALSE
    local server_selected=FALSE

    case "$INSTALL_EDITION" in
        gold) gold_selected=TRUE ;;
        lite) lite_selected=TRUE ;;
        server) server_selected=TRUE ;;
    esac

    local selected=$(yad --list \
        --title="Choose Flashy Edition" \
        --width=700 --height=400 \
        --text="<span color='$FG_COLOR'><b>CHOOSE FLASHY OS EDITION</b></span>" \
        --radiolist \
        --column="Select" \
        --column="Edition" \
        --column="Description" \
        $gold_selected "Flashy Gold" "Full-featured desktop with everything included" \
        $lite_selected "Flashy Lite" "Lightweight daily driver with zero bloat" \
        $server_selected "Flashy Server" "Headless server build with CLI tooling" \
        --print-column=2 \
        --button="Back:1" \
        --button="Next:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR")

    if [ $? -ne 0 ]; then
        return 1
    fi

    case "$selected" in
        "Flashy Gold")
            INSTALL_EDITION="gold"
            INSTALL_EDITION_LABEL="Flashy Gold"
            ;;
        "Flashy Lite")
            INSTALL_EDITION="lite"
            INSTALL_EDITION_LABEL="Flashy Lite"
            ;;
        "Flashy Server")
            INSTALL_EDITION="server"
            INSTALL_EDITION_LABEL="Flashy Server"
            INSTALL_DE_KEY="none"
            INSTALL_DE_LABEL="Headless"
            ;;
    esac

    return 0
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
    if [ "$INSTALL_EDITION" = "server" ]; then
        INSTALL_DE_KEY="none"
        INSTALL_DE_LABEL="Headless"
        return 0
    fi

    get_best_settings
    
    local best_selected=FALSE
    local xfce_selected=FALSE
    local gnome_selected=FALSE
    local plasma_selected=FALSE
    local hyprland_selected=FALSE
    local headless_selected=FALSE

    case "$INSTALL_DE_KEY" in
        xfce) xfce_selected=TRUE ;;
        gnome) gnome_selected=TRUE ;;
        plasma) plasma_selected=TRUE ;;
        hyprland) hyprland_selected=TRUE ;;
        none) headless_selected=TRUE ;;
        *) best_selected=TRUE ;;
    esac

    INSTALL_DE=$(yad --list \
        --title="Select Desktop Environment" \
        --width=700 --height=500 \
    --text="<span color='$FG_COLOR'><b>CHOOSE YOUR DESKTOP ENVIRONMENT</b></span>

<span color='$DIM_COLOR'>Recommended for your hardware: <b>$INSTALL_DE_LABEL</b></span>" \
        --radiolist \
        --column="Select" \
        --column="Desktop" \
        --column="Description" \
        --column="RAM Usage" \
    $best_selected "Best" "Automatically select best DE for your hardware" "Auto" \
    $xfce_selected "XFCE" "Lightweight, traditional desktop (Flashy default)" "~400MB" \
    $gnome_selected "GNOME" "Modern, feature-rich desktop" "~1.2GB" \
    $plasma_selected "Plasma" "Highly customizable, Windows-like" "~600MB" \
    $hyprland_selected "Hyprland" "Modern Wayland compositor with animations" "~300MB" \
    $headless_selected "Headless" "Server mode without GUI" "Minimal" \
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

    case "$INSTALL_DE" in
        "Best")
            get_best_settings
            ;;
        "XFCE")
            INSTALL_DE_KEY="xfce"
            INSTALL_DE_LABEL="XFCE"
            ;;
        "GNOME")
            INSTALL_DE_KEY="gnome"
            INSTALL_DE_LABEL="GNOME"
            ;;
        "Plasma")
            INSTALL_DE_KEY="plasma"
            INSTALL_DE_LABEL="KDE Plasma"
            ;;
        "Hyprland")
            INSTALL_DE_KEY="hyprland"
            INSTALL_DE_LABEL="Hyprland"
            ;;
        "Headless")
            INSTALL_DE_KEY="none"
            INSTALL_DE_LABEL="Headless"
            ;;
    esac

    return 0
}

select_partition_scheme() {
    local simple_selected=FALSE
    local btrfs_selected=FALSE

    case "$INSTALL_PARTITION_KEY" in
        auto) simple_selected=TRUE ;;
        btrfs) btrfs_selected=TRUE ;;
    esac

    INSTALL_PARTITION=$(yad --list \
        --title="Select Partition Scheme" \
        --width=700 --height=400 \
        --text="<span color='$FG_COLOR'><b>CHOOSE PARTITION LAYOUT</b></span>" \
        --radiolist \
        --column="Select" \
    --column="Scheme" \
        --column="Description" \
        $simple_selected "Simple (ext4)" "Single partition layout" \
        $btrfs_selected "BTRFS (Snapshots)" "Subvolumes with automatic snapshots" \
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

    case "$INSTALL_PARTITION" in
        "Simple (ext4)")
            INSTALL_PARTITION_KEY="auto"
            INSTALL_PARTITION_LABEL="Simple (ext4)"
            remove_post_option "snapshots"
            ;;
        "BTRFS (Snapshots)")
            INSTALL_PARTITION_KEY="btrfs"
            INSTALL_PARTITION_LABEL="BTRFS with snapshots"
            add_post_option "snapshots"
            ;;
        *)
            yad --error \
                --title="Manual Partitioning" \
                --text="<span color='#ff0000'><b>Manual partitioning is not yet supported in the GUI installer.</b></span>

<span color='$DIM_COLOR'>Please choose one of the automatic layout options.</span>" \
                --button="OK:0" \
                --borders=20 \
                --center \
                --color="$BG_COLOR"
            return 1
            ;;
    esac
    return 0
}

select_bootloader() {
    INSTALL_BOOTLOADER_KEY="grub"
    INSTALL_BOOTLOADER_LABEL="GRUB"

    local firmware_note
    if [ "$FIRMWARE_TYPE" = "UEFI" ]; then
        firmware_note="UEFI firmware detected. GRUB will be installed with EFI support."
    else
        firmware_note="BIOS firmware detected. GRUB (legacy) will be installed."
    fi

    yad --info \
        --title="Bootloader" \
        --width=500 --height=220 \
        --text="<span color='$FG_COLOR'><b>BOOTLOADER</b></span>

<span color='$DIM_COLOR'>$firmware_note</span>" \
        --button="Continue:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR"
}

select_packages() {
    local browsers_default=$(has_post_option "aur:yay" && echo TRUE || echo FALSE)
    local dev_default=$(has_post_option "devenv" && echo TRUE || echo FALSE)
    local office_default=$(has_post_option "office" && echo TRUE || echo FALSE)
    local media_default=$(has_post_option "media" && echo TRUE || echo FALSE)
    local gaming_default=$(has_post_option "gaming" && echo TRUE || echo FALSE)
    local web3_default=$([ "$ENABLE_WEB3" = true ] && echo TRUE || echo FALSE)

    local selections=$(yad --form \
        --title="Select Additional Packages" \
        --width=700 --height=600 \
        --text="<span color='$FG_COLOR'><b>SELECT ADDITIONAL SOFTWARE</b></span>

<span color='$DIM_COLOR'>Choose software categories to install</span>" \
        --field="Browsers:CHK" "$browsers_default" \
        --field="  Firefox, Chromium:LBL" \
        --field="Development Tools:CHK" "$dev_default" \
        --field="  VSCode, Git, Docker, Python, Node.js:LBL" \
        --field="Office Suite:CHK" "$office_default" \
        --field="  LibreOffice, PDF viewers:LBL" \
        --field="Media Applications:CHK" "$media_default" \
        --field="  VLC, GIMP, Inkscape, Audacity:LBL" \
        --field="Gaming:CHK" "$gaming_default" \
        --field="  Steam, Lutris, Wine, RetroArch:LBL" \
        --field="Web3 Tools:CHK" "$web3_default" \
        --field="  IPFS, MetaMask, Web3 libraries:LBL" \
        --button="Back:1" \
        --button="Next:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR")
    
    if [ $? -ne 0 ]; then
        return 1
    fi
    
    POST_INSTALL_OPTIONS=("firewall")

    IFS='|' read -r browsers _ dev _ office _ media _ gaming _ web3 _ <<< "$selections"

    if [[ "$browsers" == TRUE ]]; then
        add_post_option "aur:yay"
    else
        remove_post_option "aur:yay"
    fi
    if [[ "$dev" == TRUE ]]; then
        add_post_option "devenv"
    else
        remove_post_option "devenv"
    fi
    if [[ "$office" == TRUE ]]; then
        add_post_option "office"
    else
        remove_post_option "office"
    fi
    if [[ "$media" == TRUE ]]; then
        add_post_option "media"
    else
        remove_post_option "media"
    fi
    if [[ "$gaming" == TRUE ]]; then
        add_post_option "gaming"
    else
        remove_post_option "gaming"
    fi
    if [[ "$web3" == TRUE ]]; then
        ENABLE_WEB3=true
    else
        ENABLE_WEB3=false
    fi
    
    return 0
}

configure_services() {
    local firewall_default=$(has_post_option "firewall" && echo TRUE || echo TRUE)
    local snapshots_default
    if has_post_option "snapshots"; then
        snapshots_default=TRUE
    elif [ "$INSTALL_PARTITION_KEY" = "btrfs" ]; then
        snapshots_default=TRUE
    else
        snapshots_default=FALSE
    fi
    local bluetooth_default=$(has_post_option "bluetooth" && echo TRUE || echo FALSE)
    local printing_default=$(has_post_option "printing" && echo TRUE || echo FALSE)

    local prompt_text="<span color='$FG_COLOR'><b>SYSTEM SERVICES</b></span>

<span color='$DIM_COLOR'>Enable optional services and integrations</span>"

    local form_args=(
        --title="System Services"
        --width=600 --height=400
        --text="$prompt_text"
        --field="Firewall (UFW):CHK" "$firewall_default"
    )

    if [ "$INSTALL_PARTITION_KEY" = "btrfs" ]; then
        form_args+=(--field="Automatic Snapshots (Btrfs):CHK" "$snapshots_default")
    else
        form_args+=(--field="Automatic Snapshots (requires Btrfs):LBL" "")
    fi

    if [ "$INSTALL_DE_KEY" != "none" ]; then
        form_args+=(--field="Bluetooth Support:CHK" "$bluetooth_default")
    else
        form_args+=(--field="Bluetooth Support:LBL" "Not available in headless mode")
    fi

    form_args+=(--field="Printer Support (CUPS):CHK" "$printing_default")
    form_args+=(--button="Back:1" --button="Next:0" --borders=20 --center --color="$BG_COLOR")

    local selections
    selections=$(yad --form "${form_args[@]}") || return 1

    IFS='|' read -r firewall_choice snapshots_field bluetooth_field printing_choice <<< "$selections"

    if [[ "$firewall_choice" == TRUE ]]; then
        add_post_option "firewall"
    else
        remove_post_option "firewall"
    fi

    if [ "$INSTALL_PARTITION_KEY" = "btrfs" ]; then
        if [[ "$snapshots_field" == TRUE ]]; then
            add_post_option "snapshots"
        else
            remove_post_option "snapshots"
        fi
    fi

    if [ "$INSTALL_DE_KEY" != "none" ]; then
        if [[ "$bluetooth_field" == TRUE ]]; then
            add_post_option "bluetooth"
        else
            remove_post_option "bluetooth"
        fi
    fi

    if [[ "$printing_choice" == TRUE ]]; then
        add_post_option "printing"
    else
        remove_post_option "printing"
    fi

    return 0
}

configure_web3() {
    local initial_choice=$([ "$ENABLE_WEB3" = true ] && echo TRUE || echo FALSE)

    local choice
    choice=$(yad --form \
        --title="Web3 Options" \
        --width=600 --height=300 \
        --text="<span color='$FG_COLOR'><b>WEB3 & MINING</b></span>

<span color='$DIM_COLOR'>Opt into decentralized storage and optional mining rewards</span>" \
        --field="Enable Web3 Decentralized Storage:CHK" "$initial_choice" \
        --field="Enable GPU Mining (optional):CHK" "$([ "$ENABLE_MINING" = true ] && echo TRUE || echo FALSE)" \
        --button="Back:1" \
        --button="Next:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR") || return 1

    IFS='|' read -r web3 mining <<< "$choice"

    if [[ "$web3" == TRUE ]]; then
        ENABLE_WEB3=true
        ENABLE_MINING=$([[ "$mining" == TRUE ]] && echo true || echo false)
    else
        ENABLE_WEB3=false
        ENABLE_MINING=false
    fi

    return 0
}

configure_locale() {
    local guidance="<span color='$FG_COLOR'><b>LOCALE & TIMEZONE</b></span>

<span color='$DIM_COLOR'>Enter timezone in Region/City format (e.g. America/New_York)</span>"

    local locale_choices="en_US.UTF-8!en_GB.UTF-8!de_DE.UTF-8!fr_FR.UTF-8!es_ES.UTF-8!ja_JP.UTF-8!zh_CN.UTF-8"
    local keymap_choices="us!gb!de!fr!es!jp!dvorak"

    # Ensure defaults head of combo lists
    locale_choices="$LOCALE!${locale_choices//${LOCALE}!/}"
    keymap_choices="$KEYMAP!${keymap_choices//${KEYMAP}!/}"

    local response
    response=$(yad --form \
        --title="Locale Settings" \
        --width=650 --height=350 \
        --text="$guidance" \
        --field="Locale:CB" "$locale_choices" \
        --field="Timezone:" "$TIMEZONE" \
        --field="Keyboard Layout:CB" "$keymap_choices" \
        --button="Back:1" \
        --button="Next:0" \
        --borders=20 \
        --center \
        --color="$BG_COLOR") || return 1

    IFS='|' read -r new_locale new_timezone new_keymap <<< "$response"

    LOCALE=$new_locale
    TIMEZONE=${new_timezone:-UTC}
    KEYMAP=$new_keymap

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
    local autologin=$(echo "$user_info" | cut -d'|' -f5)

    if [ -z "$USERNAME" ]; then
        yad --error \
            --title="Invalid Username" \
            --text="<span color='#ff0000'>Username cannot be empty.</span>" \
            --button="OK:0" \
            --borders=20 \
            --center \
            --color="$BG_COLOR"
        return 2
    fi

    if [ -z "$pass1" ]; then
        yad --error \
            --title="Invalid Password" \
            --text="<span color='#ff0000'>Password cannot be empty.</span>" \
            --button="OK:0" \
            --borders=20 \
            --center \
            --color="$BG_COLOR"
        return 2
    fi
    
    if [ "$pass1" != "$pass2" ]; then
        yad --error \
            --title="Password Mismatch" \
            --text="<span color='#ff0000'>Passwords do not match! Try again.</span>" \
            --button="OK:0" \
            --borders=20 \
            --center \
            --color="$BG_COLOR"
        return 2
    fi
    
    USER_PASSWORD="$pass1"
    USER_AUTOLOGIN=$([[ "$autologin" == TRUE ]] && echo true || echo false)
    USER_HAS_SUDO=true
    return 0
}

show_summary() {
    local extras=$(describe_post_options)
    local web3_status=$([ "$ENABLE_WEB3" = true ] && echo "Enabled" || echo "Disabled")
    local mining_status=$([ "$ENABLE_MINING" = true ] && echo "Enabled" || echo "Disabled")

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
    Edition:          $INSTALL_EDITION_LABEL
    Target Disk:      /dev/$INSTALL_DISK
    Desktop:          $INSTALL_DE_LABEL
    Partition Scheme: $INSTALL_PARTITION_LABEL
    Bootloader:       $INSTALL_BOOTLOADER_LABEL
  Hostname:         $HOSTNAME
  Username:         $USERNAME
    Locale:           $LOCALE
    Timezone:         $TIMEZONE
    Keyboard:         $KEYMAP
    Web3:             $web3_status
    Mining:           $mining_status
    Post Tasks:       $extras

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
    
    if ! select_edition; then
        exit 0
    fi

    while ! select_disk; do
        if ! select_edition; then
            exit 0
        fi
    done

    while ! select_partition_scheme; do
        if ! select_disk; then
            exit 0
        fi
    done

    select_bootloader

    if ! select_desktop_environment; then
        while ! select_partition_scheme; do
            :
        done
    fi

    if ! select_packages; then
        select_desktop_environment || exit 0
    fi

    if ! configure_services; then
        select_packages || exit 0
    fi

    if ! configure_web3; then
        configure_services || exit 0
    fi

    while true; do
        setup_user
        case $? in
            0)
                if configure_locale; then
                    break
                fi
                ;;
            1)
                if ! configure_web3; then
                    configure_services || exit 0
                fi
                ;;
            2)
                ;; # validation error, re-prompt
        esac
    done

    if ! show_summary; then
        configure_locale || exit 0
    fi

    if ! perform_installation; then
        exit 1
    fi

    show_completion
}

# Run main function
main "$@"
