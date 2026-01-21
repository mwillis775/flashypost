#!/bin/bash
#
# ╔═══════════════════════════════════════════════════════════════════════════╗
# ║                                                                           ║
# ║   FLASHY OS GOLD EDITION - POST-INSTALL SETUP                             ║
# ║                                                                           ║
# ║   Transforms a fresh Arch Linux install into a fully-loaded               ║
# ║   gaming, audio production, and development powerhouse.                   ║
# ║                                                                           ║
# ║   Run after: archinstall or manual Arch installation                      ║
# ║   Usage: sudo ./flashy-gold-setup.sh                                      ║
# ║                                                                           ║
# ╚═══════════════════════════════════════════════════════════════════════════╝
#

set -e

# ═══════════════════════════════════════════════════════════════════════════
# COLORS AND FORMATTING
# ═══════════════════════════════════════════════════════════════════════════
GREEN='\033[0;32m'
BRIGHT_GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'
BOLD='\033[1m'

# ═══════════════════════════════════════════════════════════════════════════
# HELPER FUNCTIONS
# ═══════════════════════════════════════════════════════════════════════════
print_banner() {
    clear
    echo -e "${BRIGHT_GREEN}"
    cat << "EOF"

    ███████╗██╗      █████╗ ███████╗██╗  ██╗██╗   ██╗
    ██╔════╝██║     ██╔══██╗██╔════╝██║  ██║╚██╗ ██╔╝
    █████╗  ██║     ███████║███████╗███████║ ╚████╔╝ 
    ██╔══╝  ██║     ██╔══██║╚════██║██╔══██║  ╚██╔╝  
    ██║     ███████╗██║  ██║███████║██║  ██║   ██║   
    ╚═╝     ╚══════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝   ╚═╝   
                                                      
             ██████╗  ██████╗ ██╗     ██████╗         
            ██╔════╝ ██╔═══██╗██║     ██╔══██╗        
            ██║  ███╗██║   ██║██║     ██║  ██║        
            ██║   ██║██║   ██║██║     ██║  ██║        
            ╚██████╔╝╚██████╔╝███████╗██████╔╝        
             ╚═════╝  ╚═════╝ ╚══════╝╚═════╝         

EOF
    echo -e "${NC}"
    echo -e "${CYAN}══════════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}  Gaming • Audio Production • Development • Ready to Roll${NC}"
    echo -e "${CYAN}══════════════════════════════════════════════════════════════${NC}"
    echo ""
}

log() {
    echo -e "${GREEN}[✓]${NC} $1"
}

step() {
    echo ""
    echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BOLD}${CYAN}  $1${NC}"
    echo -e "${MAGENTA}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
}

warn() {
    echo -e "${YELLOW}[!]${NC} $1"
}

error() {
    echo -e "${RED}[✗]${NC} $1"
    exit 1
}

ask() {
    echo -e "${CYAN}[?]${NC} $1"
}

# ═══════════════════════════════════════════════════════════════════════════
# SYSTEM CHECKS
# ═══════════════════════════════════════════════════════════════════════════
check_root() {
    if [[ $EUID -ne 0 ]]; then
        error "This script must be run as root. Try: sudo $0"
    fi
}

check_arch() {
    if [[ ! -f /etc/arch-release ]]; then
        error "This script is for Arch Linux only."
    fi
    log "Arch Linux detected"
}

check_internet() {
    if ! ping -c 1 archlinux.org &> /dev/null; then
        error "No internet connection. Please connect and try again."
    fi
    log "Internet connection OK"
}

get_username() {
    if [[ -n "$SUDO_USER" ]]; then
        TARGET_USER="$SUDO_USER"
    else
        TARGET_USER=$(who | head -1 | awk '{print $1}')
    fi
    
    if [[ -z "$TARGET_USER" ]] || [[ "$TARGET_USER" == "root" ]]; then
        ask "Enter your username: "
        read -r TARGET_USER
    fi
    
    USER_HOME=$(getent passwd "$TARGET_USER" | cut -d: -f6)
    log "Setting up for user: $TARGET_USER ($USER_HOME)"
}

detect_gpu() {
    step "Detecting GPU"
    
    if lspci | grep -i "nvidia" > /dev/null 2>&1; then
        GPU="nvidia"
        GPU_NAME=$(lspci | grep -i nvidia | head -1 | cut -d: -f3)
        log "NVIDIA GPU detected: $GPU_NAME"
    elif lspci | grep -iE "amd.*(radeon|graphics)|radeon" > /dev/null 2>&1; then
        GPU="amd"
        GPU_NAME=$(lspci | grep -iE "amd.*(radeon|graphics)|radeon" | head -1 | cut -d: -f3)
        log "AMD GPU detected: $GPU_NAME"
    elif lspci | grep -i "intel.*graphics" > /dev/null 2>&1; then
        GPU="intel"
        GPU_NAME=$(lspci | grep -i "intel.*graphics" | head -1 | cut -d: -f3)
        log "Intel GPU detected: $GPU_NAME"
    else
        GPU="unknown"
        warn "Could not detect GPU - will install basic drivers"
    fi
}

# ═══════════════════════════════════════════════════════════════════════════
# PACMAN SETUP
# ═══════════════════════════════════════════════════════════════════════════
setup_pacman() {
    step "Configuring Pacman"
    
    # Enable parallel downloads and colors
    sed -i 's/#ParallelDownloads/ParallelDownloads/' /etc/pacman.conf
    sed -i 's/#Color/Color/' /etc/pacman.conf
    sed -i 's/#VerbosePkgLists/VerbosePkgLists/' /etc/pacman.conf
    
    # Add ILoveCandy easter egg
    if ! grep -q "ILoveCandy" /etc/pacman.conf; then
        sed -i '/^Color/a ILoveCandy' /etc/pacman.conf
    fi
    
    # Enable multilib
    if ! grep -q "^\[multilib\]" /etc/pacman.conf; then
        cat >> /etc/pacman.conf << 'EOF'

[multilib]
Include = /etc/pacman.d/mirrorlist
EOF
        log "Multilib repository enabled"
    fi
    
    # Update package database
    pacman -Sy --noconfirm
    log "Pacman configured"
}

# ═══════════════════════════════════════════════════════════════════════════
# AUR HELPER
# ═══════════════════════════════════════════════════════════════════════════
install_yay() {
    step "Installing YAY (AUR Helper)"
    
    if command -v yay &> /dev/null; then
        log "yay already installed"
        return
    fi
    
    pacman -S --needed --noconfirm git base-devel
    
    cd /tmp
    rm -rf yay-bin
    sudo -u "$TARGET_USER" git clone https://aur.archlinux.org/yay-bin.git
    cd yay-bin
    sudo -u "$TARGET_USER" makepkg -si --noconfirm
    cd /
    rm -rf /tmp/yay-bin
    
    log "yay installed successfully"
}

# ═══════════════════════════════════════════════════════════════════════════
# PACKAGE INSTALLATION FUNCTIONS
# ═══════════════════════════════════════════════════════════════════════════
install_base() {
    step "Installing Base System Packages"
    
    pacman -S --needed --noconfirm \
        base-devel linux-headers dkms \
        git wget curl rsync aria2 \
        unzip zip p7zip unrar \
        htop btop fastfetch tmux screen \
        vim neovim nano \
        man-db man-pages texinfo \
        sudo openssh \
        bash-completion \
        reflector \
        pacman-contrib
    
    log "Base packages installed"
}

install_kde() {
    step "Installing KDE Plasma Desktop Environment"
    
    pacman -S --needed --noconfirm \
        plasma-meta plasma-desktop plasma-wayland-session \
        sddm sddm-kcm \
        konsole yakuake \
        dolphin dolphin-plugins \
        ark unrar p7zip \
        kate kwrite \
        spectacle \
        gwenview okular \
        kcalc \
        partitionmanager \
        plasma-systemmonitor ksysguard \
        kscreen \
        kde-gtk-config breeze-gtk \
        kdeplasma-addons \
        kinfocenter kmenuedit \
        powerdevil power-profiles-daemon \
        bluedevil \
        plasma-nm plasma-pa plasma-firewall \
        kpipewire \
        kwallet kwalletmanager kwallet-pam \
        gvfs gvfs-mtp gvfs-gphoto2 gvfs-smb gvfs-nfs \
        xdg-user-dirs xdg-utils \
        xdg-desktop-portal xdg-desktop-portal-kde xdg-desktop-portal-gtk \
        polkit-kde-agent \
        kde-applications-meta \
        phonon-qt6-vlc phonon-qt6-gstreamer \
        ffmpegthumbs kdegraphics-thumbnailers \
        kimageformats qt6-imageformats
    
    systemctl enable sddm
    log "KDE Plasma installed and SDDM enabled"
}

install_hyprland() {
    step "Installing Hyprland (Wayland Compositor)"
    
    pacman -S --needed --noconfirm \
        hyprland hyprpaper hyprlock hypridle hyprpicker \
        xdg-desktop-portal-hyprland \
        waybar wofi fuzzel rofi-wayland \
        dunst libnotify \
        kitty alacritty foot \
        grim slurp swappy \
        wl-clipboard cliphist \
        brightnessctl playerctl \
        swww hyprshade \
        qt5-wayland qt6-wayland
    
    log "Hyprland and tools installed"
}

install_networking() {
    step "Installing Networking"
    
    pacman -S --needed --noconfirm \
        networkmanager network-manager-applet \
        nm-connection-editor \
        wpa_supplicant wireless_tools iw \
        dhcpcd \
        bluez bluez-utils blueman \
        firewalld \
        wireguard-tools openvpn \
        nmap traceroute mtr bind \
        wget curl rsync \
        openssh
    
    systemctl enable NetworkManager
    systemctl enable bluetooth
    log "Networking configured"
}

install_audio() {
    step "Installing PipeWire Audio Stack"
    
    # Remove pulseaudio if present
    pacman -Rdd --noconfirm pulseaudio pulseaudio-alsa 2>/dev/null || true
    
    pacman -S --needed --noconfirm \
        pipewire pipewire-alsa pipewire-pulse pipewire-jack \
        lib32-pipewire lib32-pipewire-jack \
        wireplumber \
        pavucontrol helvum qpwgraph \
        rtkit \
        alsa-utils alsa-plugins alsa-firmware \
        sof-firmware
    
    log "PipeWire audio stack installed"
}

install_audio_production() {
    step "Installing Audio Production Suite"
    
    pacman -S --needed --noconfirm \
        ardour audacity \
        lmms hydrogen qtractor \
        carla \
        jalv lv2 lilv suil serd sord sratom \
        ladspa \
        calf x42-plugins zam-plugins \
        lsp-plugins-lv2 dragonfly-reverb \
        yoshimi zynaddsubfx \
        sfizz \
        fluidsynth qsynth soundfont-fluid \
        timidity++ \
        sox lame vorbis-tools opus-tools flac \
        rubberband fftw aubio libsamplerate \
        a2jmidid
    
    log "Audio production suite installed"
}

install_nvidia() {
    step "Installing NVIDIA Drivers"
    
    pacman -S --needed --noconfirm \
        nvidia-dkms nvidia-utils nvidia-settings \
        lib32-nvidia-utils \
        nvidia-prime \
        opencl-nvidia cuda \
        libva-nvidia-driver \
        egl-wayland
    
    # NVIDIA kernel parameters
    mkdir -p /etc/modprobe.d
    cat > /etc/modprobe.d/nvidia.conf << 'EOF'
# Enable DRM kernel mode setting for Wayland
options nvidia-drm modeset=1 fbdev=1

# Preserve video memory on suspend/resume  
options nvidia NVreg_PreserveVideoMemoryAllocations=1

# Threaded optimizations
options nvidia NVreg_ThreadedOptimization=1

# Use 256MB for GSP firmware heap (helps with some issues)
options nvidia NVreg_EnableGpuFirmware=0
EOF

    # NVIDIA environment variables
    mkdir -p /etc/profile.d
    cat > /etc/profile.d/nvidia.sh << 'EOF'
#!/bin/bash
# NVIDIA Wayland and performance settings

export GBM_BACKEND=nvidia-drm
export __GLX_VENDOR_LIBRARY_NAME=nvidia
export LIBVA_DRIVER_NAME=nvidia
export __GL_GSYNC_ALLOWED=1
export __GL_VRR_ALLOWED=1
export WLR_NO_HARDWARE_CURSORS=0
export XWAYLAND_NO_GLAMOR=0

# CUDA
export CUDA_CACHE_PATH="$HOME/.cache/nv"

# Vulkan
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json
EOF
    chmod +x /etc/profile.d/nvidia.sh

    # mkinitcpio modules
    mkdir -p /etc/mkinitcpio.conf.d
    cat > /etc/mkinitcpio.conf.d/nvidia.conf << 'EOF'
MODULES=(nvidia nvidia_modeset nvidia_uvm nvidia_drm)
EOF

    # Enable suspend/hibernate services
    systemctl enable nvidia-suspend.service 2>/dev/null || true
    systemctl enable nvidia-hibernate.service 2>/dev/null || true
    systemctl enable nvidia-resume.service 2>/dev/null || true
    
    # Rebuild initramfs
    mkinitcpio -P
    
    log "NVIDIA drivers installed and configured"
}

install_amd_gpu() {
    step "Installing AMD GPU Drivers"
    
    pacman -S --needed --noconfirm \
        mesa lib32-mesa \
        vulkan-radeon lib32-vulkan-radeon \
        libva-mesa-driver lib32-libva-mesa-driver \
        mesa-vdpau lib32-mesa-vdpau \
        xf86-video-amdgpu \
        rocm-opencl-runtime rocm-hip-runtime
    
    log "AMD GPU drivers installed"
}

install_intel_gpu() {
    step "Installing Intel GPU Drivers"
    
    pacman -S --needed --noconfirm \
        mesa lib32-mesa \
        vulkan-intel lib32-vulkan-intel \
        intel-media-driver libva-intel-driver \
        intel-compute-runtime
    
    log "Intel GPU drivers installed"
}

install_gaming() {
    step "Installing Gaming Stack"
    
    pacman -S --needed --noconfirm \
        steam \
        gamescope \
        gamemode lib32-gamemode \
        mangohud lib32-mangohud \
        goverlay \
        wine-staging wine-mono wine-gecko \
        winetricks protontricks \
        vulkan-icd-loader lib32-vulkan-icd-loader \
        vulkan-tools vulkan-headers \
        vkd3d lib32-vkd3d \
        lutris \
        retroarch retroarch-assets-ozone retroarch-assets-xmb \
        libretro-core-info \
        discord
    
    # Create gaming environment script
    cat > /etc/profile.d/gaming.sh << 'EOF'
#!/bin/bash
# Gaming optimizations

# Steam
export STEAM_RUNTIME_PREFER_HOST_LIBRARIES=0
export STEAM_FRAME_FORCE_CLOSE=1

# Proton
export PROTON_ENABLE_NVAPI=1
export PROTON_HIDE_NVIDIA_GPU=0
export DXVK_ASYNC=1
export RADV_PERFTEST=gpl

# Wine
export WINE_FULLSCREEN_FSR=1
export WINE_FULLSCREEN_FSR_STRENGTH=2

# MangoHud
export MANGOHUD_CONFIG="toggle_hud=F12"
EOF
    chmod +x /etc/profile.d/gaming.sh
    
    # GameMode config
    cat > /etc/gamemode.ini << 'EOF'
[general]
renice = 10
softrealtime = auto
inhibit_screensaver = 1
desiredgov = performance

[gpu]
apply_gpu_optimisations = accept-responsibility
gpu_device = 0
nv_powermizer_mode = 1

[custom]
start = notify-send "GameMode" "Performance mode enabled 🎮"
end = notify-send "GameMode" "Performance mode disabled"
EOF

    # MangoHud config for users
    mkdir -p /etc/skel/.config/MangoHud
    cat > /etc/skel/.config/MangoHud/MangoHud.conf << 'EOF'
### Flashy OS MangoHud Config ###

legacy_layout=false
horizontal
hud_compact
table_columns=3

# Stats to show
gpu_stats
gpu_temp
gpu_core_clock
gpu_power
cpu_stats
cpu_temp
cpu_power
ram
vram
fps
frametime
frame_timing

# Flashy green theme
gpu_color=00ff41
cpu_color=00ff41
vram_color=00aa00
ram_color=00aa00
frametime_color=00ff41
background_color=001100
text_color=00ff41

font_size=18
background_alpha=0.4
round_corners=5
toggle_hud=F12
toggle_logging=F11
position=top-left
EOF

    log "Gaming stack installed"
}

install_development() {
    step "Installing Development Tools"
    
    pacman -S --needed --noconfirm \
        python python-pip python-virtualenv python-pipx \
        nodejs npm yarn pnpm \
        rust cargo \
        go \
        jdk-openjdk openjdk-doc openjdk-src \
        gcc clang llvm lld \
        cmake make meson ninja \
        gdb valgrind strace ltrace \
        git git-lfs github-cli \
        docker docker-compose docker-buildx \
        podman podman-compose buildah skopeo \
        distrobox \
        lazygit tig \
        jq yq ripgrep fd bat eza fzf \
        shellcheck shfmt
    
    systemctl enable docker
    
    # Add user to docker group
    usermod -aG docker "$TARGET_USER" 2>/dev/null || true
    
    log "Development tools installed"
}

install_virtualization() {
    step "Installing Virtualization"
    
    pacman -S --needed --noconfirm \
        qemu-full \
        libvirt virt-manager virt-viewer \
        dnsmasq bridge-utils openbsd-netcat \
        ebtables iptables-nft \
        dmidecode \
        edk2-ovmf swtpm
    
    systemctl enable libvirtd
    usermod -aG libvirt "$TARGET_USER" 2>/dev/null || true
    
    log "Virtualization installed"
}

install_apps() {
    step "Installing Applications"
    
    pacman -S --needed --noconfirm \
        firefox chromium \
        vlc mpv celluloid \
        rhythmbox lollypop \
        libreoffice-fresh \
        thunderbird \
        gimp inkscape krita \
        blender \
        darktable rawtherapee \
        obs-studio \
        kdenlive shotcut \
        handbrake ffmpeg ffmpegthumbnailer \
        transmission-gtk qbittorrent \
        yt-dlp \
        keepassxc \
        telegram-desktop \
        foliate \
        xournalpp
    
    log "Applications installed"
}

install_fonts() {
    step "Installing Fonts"
    
    pacman -S --needed --noconfirm \
        ttf-dejavu ttf-liberation \
        ttf-hack ttf-hack-nerd \
        ttf-fira-code ttf-firacode-nerd \
        ttf-jetbrains-mono ttf-jetbrains-mono-nerd \
        noto-fonts noto-fonts-emoji noto-fonts-cjk noto-fonts-extra \
        ttf-cascadia-code ttf-cascadia-mono-nerd \
        ttf-ubuntu-font-family \
        ttf-roboto ttf-roboto-mono ttf-roboto-mono-nerd \
        ttf-opensans \
        adobe-source-code-pro-fonts \
        adobe-source-sans-fonts \
        adobe-source-serif-fonts \
        inter-font \
        cantarell-fonts \
        ttf-font-awesome otf-font-awesome \
        ttf-nerd-fonts-symbols ttf-nerd-fonts-symbols-mono \
        nerd-fonts
    
    # Rebuild font cache
    fc-cache -fv
    
    log "Fonts installed"
}

install_themes() {
    step "Installing Themes & Icons"
    
    pacman -S --needed --noconfirm \
        papirus-icon-theme \
        breeze-icons breeze-gtk breeze \
        adwaita-icon-theme \
        hicolor-icon-theme \
        materia-gtk-theme \
        arc-gtk-theme \
        qt5ct qt6ct \
        kvantum
    
    log "Themes installed"
}

install_utilities() {
    step "Installing System Utilities"
    
    pacman -S --needed --noconfirm \
        cups cups-pdf system-config-printer \
        hplip gutenprint \
        sane sane-airscan simple-scan \
        gparted gnome-disk-utility parted \
        dosfstools ntfs-3g exfatprogs btrfs-progs xfsprogs \
        timeshift \
        snapper snap-pac grub-btrfs \
        rclone syncthing borgbackup \
        flatpak \
        ufw gufw \
        power-profiles-daemon \
        tlp tlp-rdw powertop \
        acpi acpid \
        thermald \
        lm_sensors \
        smartmontools \
        udisks2 udiskie \
        fwupd \
        mesa-utils \
        inxi \
        neofetch fastfetch
    
    systemctl enable cups
    systemctl enable tlp 2>/dev/null || true
    
    log "Utilities installed"
}

# ═══════════════════════════════════════════════════════════════════════════
# PERFORMANCE OPTIMIZATIONS
# ═══════════════════════════════════════════════════════════════════════════
setup_performance() {
    step "Configuring Performance Optimizations"
    
    # Sysctl optimizations
    cat > /etc/sysctl.d/99-flashy.conf << 'EOF'
# Flashy OS Performance Tuning

# Virtual memory - reduce swappiness, optimize caching
vm.swappiness = 10
vm.vfs_cache_pressure = 50
vm.dirty_ratio = 10
vm.dirty_background_ratio = 5
vm.dirty_expire_centisecs = 3000
vm.dirty_writeback_centisecs = 1500

# Gaming - HUGE max_map_count for modern games
vm.max_map_count = 2147483642

# Network performance
net.core.netdev_max_backlog = 16384
net.core.somaxconn = 8192
net.core.rmem_default = 1048576
net.core.rmem_max = 16777216
net.core.wmem_default = 1048576
net.core.wmem_max = 16777216
net.core.optmem_max = 65536
net.ipv4.tcp_rmem = 4096 1048576 2097152
net.ipv4.tcp_wmem = 4096 65536 16777216
net.ipv4.tcp_fastopen = 3
net.ipv4.tcp_max_syn_backlog = 8192
net.ipv4.tcp_tw_reuse = 1
net.ipv4.tcp_fin_timeout = 10
net.ipv4.tcp_slow_start_after_idle = 0
net.ipv4.tcp_mtu_probing = 1

# Kernel
kernel.nmi_watchdog = 0
kernel.sched_autogroup_enabled = 1
kernel.unprivileged_userns_clone = 1

# Enable SysRq for debugging
kernel.sysrq = 1

# Increase inotify limits (for IDEs)
fs.inotify.max_user_watches = 524288
fs.inotify.max_user_instances = 1024
fs.inotify.max_queued_events = 32768
EOF

    # ZRAM for better memory management
    pacman -S --needed --noconfirm zram-generator
    cat > /etc/systemd/zram-generator.conf << 'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
swap-priority = 100
fs-type = swap
EOF

    # Early OOM killer
    pacman -S --needed --noconfirm earlyoom
    mkdir -p /etc/default
    cat > /etc/default/earlyoom << 'EOF'
EARLYOOM_ARGS="-r 60 -m 5 -s 90 --avoid '(^|/)(gnome-shell|Xorg|Hyprland|gamescope|steam|pipewire|wireplumber)$' --prefer '(^|/)(Web Content|firefox|chromium|electron)$' -n"
EOF
    systemctl enable earlyoom

    # Ananicy-cpp for process scheduling
    pacman -S --needed --noconfirm ananicy-cpp
    mkdir -p /etc/ananicy.d
    cat > /etc/ananicy.d/flashy.rules << 'EOF'
# Flashy OS - Custom Process Rules

# Gaming - Maximum priority
{"name": "gamescope", "type": "Game"}
{"name": "steam", "type": "Game"}
{"name": "steamwebhelper", "type": "LowLatency_RT"}
{"name": "lutris", "type": "Game"}
{"name": "wine", "type": "Game"}
{"name": "wine64", "type": "Game"}
{"name": "wine-preloader", "type": "Game"}
{"name": "wineserver", "type": "Game"}
{"name": "proton", "type": "Game"}
{"name": "heroic", "type": "Game"}
{"name": "retroarch", "type": "Game"}

# Audio - Real-time priority
{"name": "pipewire", "type": "LowLatency_RT"}
{"name": "pipewire-pulse", "type": "LowLatency_RT"}
{"name": "wireplumber", "type": "LowLatency_RT"}
{"name": "jackd", "type": "LowLatency_RT"}
{"name": "jackdbus", "type": "LowLatency_RT"}
{"name": "ardour", "type": "LowLatency_RT"}
{"name": "audacity", "type": "LowLatency_RT"}
{"name": "lmms", "type": "LowLatency_RT"}
{"name": "carla", "type": "LowLatency_RT"}
{"name": "hydrogen", "type": "LowLatency_RT"}
{"name": "qtractor", "type": "LowLatency_RT"}
{"name": "zynaddsubfx", "type": "LowLatency_RT"}

# Video editing
{"name": "kdenlive", "type": "Player_Video"}
{"name": "shotcut", "type": "Player_Video"}
{"name": "obs", "type": "Player_Video"}
{"name": "obs-ffmpeg-mux", "type": "Player_Video"}
{"name": "blender", "type": "Heavy_3D"}

# Browsers - Slightly lower
{"name": "firefox", "type": "Web-Browser"}
{"name": "firefox-esr", "type": "Web-Browser"}
{"name": "chromium", "type": "Web-Browser"}
{"name": "brave", "type": "Web-Browser"}

# Development
{"name": "code", "type": "Document_Editor"}
{"name": "code-oss", "type": "Document_Editor"}
EOF
    systemctl enable ananicy-cpp

    log "Performance optimizations configured"
}

setup_audio_production() {
    step "Configuring Audio for Low-Latency Production"
    
    # PipeWire low-latency config
    mkdir -p /etc/pipewire/pipewire.conf.d
    cat > /etc/pipewire/pipewire.conf.d/99-lowlatency.conf << 'EOF'
# Flashy OS - Low Latency Audio
context.properties = {
    default.clock.rate = 48000
    default.clock.allowed-rates = [ 44100 48000 88200 96000 192000 ]
    default.clock.quantum = 256
    default.clock.min-quantum = 32
    default.clock.max-quantum = 2048
}

context.modules = [
    { name = libpipewire-module-rt
      args = {
        nice.level = -11
        rt.prio = 88
        rt.time.soft = -1
        rt.time.hard = -1
      }
      flags = [ ifexists nofail ]
    }
]
EOF

    # JACK compatibility
    mkdir -p /etc/pipewire/jack.conf.d
    cat > /etc/pipewire/jack.conf.d/99-lowlatency.conf << 'EOF'
jack.properties = {
    node.latency = 256/48000
    node.lock-quantum = true
    node.force-quantum = 256
}
EOF

    # Real-time audio scheduling
    cat > /etc/security/limits.d/99-realtime-audio.conf << 'EOF'
# Real-time audio scheduling for audio group
@audio - rtprio 99
@audio - memlock unlimited
@audio - nice -20
EOF

    # USB audio optimization
    cat > /etc/udev/rules.d/90-usb-audio.rules << 'EOF'
# USB audio devices - reduce latency
ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="*", ATTR{idProduct}=="*", TEST=="power/control", ATTR{power/control}="on"
ACTION=="add", SUBSYSTEM=="sound", ATTR{id}=="*", GROUP="audio", MODE="0660"
EOF

    # Add user to audio group
    usermod -aG audio "$TARGET_USER" 2>/dev/null || true
    
    log "Low-latency audio configured"
}

setup_notifications() {
    step "Configuring Notification System"
    
    # Dunst config with gaming-friendly fullscreen behavior
    mkdir -p /etc/skel/.config/dunst
    cat > /etc/skel/.config/dunst/dunstrc << 'EOF'
[global]
monitor = 0
follow = mouse
width = (200, 400)
height = 100
origin = top-right
offset = 10x50
scale = 0
notification_limit = 5

progress_bar = true
progress_bar_height = 10
progress_bar_frame_width = 1
progress_bar_min_width = 150
progress_bar_max_width = 300

indicate_hidden = yes
transparency = 10
separator_height = 2
padding = 12
horizontal_padding = 12
text_icon_padding = 12
frame_width = 2
frame_color = "#00ff41"
gap_size = 5
separator_color = frame
sort = yes
idle_threshold = 120

font = JetBrains Mono 10
line_height = 0
markup = full
format = "<b>%s</b>\n%b"
alignment = left
vertical_alignment = center
show_age_threshold = 60
ellipsize = middle
ignore_newline = no
stack_duplicates = true
hide_duplicate_count = false
show_indicators = yes

icon_position = left
min_icon_size = 32
max_icon_size = 64

corner_radius = 8

mouse_left_click = close_current
mouse_middle_click = do_action, close_current
mouse_right_click = close_all

[urgency_low]
background = "#001100"
foreground = "#00ff41"
timeout = 5
highlight = "#00ff41"

[urgency_normal]
background = "#001100"
foreground = "#00ff41"
timeout = 10
highlight = "#00ff41"

[urgency_critical]
background = "#330000"
foreground = "#ff4141"
frame_color = "#ff4141"
timeout = 0

# Gaming: Queue notifications during fullscreen
[fullscreen_delay]
fullscreen = pushback

# But still show critical ones
[fullscreen_critical]
msg_urgency = critical
fullscreen = show
EOF

    log "Notifications configured"
}

# ═══════════════════════════════════════════════════════════════════════════
# HELPER SCRIPTS
# ═══════════════════════════════════════════════════════════════════════════
create_scripts() {
    step "Creating Flashy Helper Scripts"
    
    # flashy-welcome
    cat > /usr/local/bin/flashy-welcome << 'SCRIPT'
#!/bin/bash
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
MAGENTA='\033[0;35m'
NC='\033[0m'
BOLD='\033[1m'

clear
echo -e "${GREEN}"
cat << "BANNER"

    ███████╗██╗      █████╗ ███████╗██╗  ██╗██╗   ██╗
    ██╔════╝██║     ██╔══██╗██╔════╝██║  ██║╚██╗ ██╔╝
    █████╗  ██║     ███████║███████╗███████║ ╚████╔╝ 
    ██╔══╝  ██║     ██╔══██║╚════██║██╔══██║  ╚██╔╝  
    ██║     ███████╗██║  ██║███████║██║  ██║   ██║   
    ╚═╝     ╚══════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝   ╚═╝   
    
              G O L D   E D I T I O N

BANNER
echo -e "${NC}"
echo -e "${CYAN}════════════════════════════════════════════════════════${NC}"
echo -e "${BOLD}  Welcome! What would you like to do?${NC}"
echo -e "${CYAN}════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  ${GREEN}1)${NC} 🎮 Launch Gaming Mode (GameScope + Steam)"
echo -e "  ${GREEN}2)${NC} 🎵 Open Audio Production Tools"
echo -e "  ${GREEN}3)${NC} ⚙️  System Settings"
echo -e "  ${GREEN}4)${NC} 📦 Install AUR Package"
echo -e "  ${GREEN}5)${NC} 🔄 Update System"
echo -e "  ${GREEN}6)${NC} 📊 Show System Info"
echo -e "  ${GREEN}7)${NC} 🖥️  Open Terminal"
echo -e "  ${GREEN}8)${NC} ❌ Exit"
echo ""
echo -en "${CYAN}Enter choice [1-8]: ${NC}"
read -r choice

case $choice in
    1)
        echo "Launching Gaming Mode..."
        flashy-gaming-session
        ;;
    2)
        echo ""
        echo -e "${MAGENTA}Audio Production Tools:${NC}"
        echo "  • ardour      - Professional DAW"
        echo "  • lmms        - Music production"
        echo "  • audacity    - Audio editor"
        echo "  • carla       - Plugin host"
        echo "  • qpwgraph    - PipeWire patchbay"
        echo "  • hydrogen    - Drum machine"
        echo ""
        read -p "Press Enter to continue..."
        ;;
    3)
        systemsettings 2>/dev/null || echo "Run: systemsettings"
        ;;
    4)
        echo -n "Package name: "
        read -r pkg
        yay -S "$pkg"
        ;;
    5)
        echo "Updating system..."
        sudo pacman -Syu
        ;;
    6)
        fastfetch
        echo ""
        read -p "Press Enter to continue..."
        ;;
    7)
        exec $SHELL
        ;;
    8)
        exit 0
        ;;
    *)
        echo "Invalid choice"
        ;;
esac
SCRIPT
    chmod +x /usr/local/bin/flashy-welcome

    # flashy-gaming-session
    cat > /usr/local/bin/flashy-gaming-session << 'SCRIPT'
#!/bin/bash
# Launch Steam in GameScope session with optimizations

GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${GREEN}[Flashy]${NC} Preparing gaming session..."

# Kill any existing Steam
pkill -9 steam 2>/dev/null
sleep 1

# Enable GameMode
export GAMEMODE=1

# Enable MangoHud
export MANGOHUD=1

# Detect resolution
if command -v xrandr &>/dev/null; then
    RES=$(xrandr 2>/dev/null | grep '\*' | head -1 | awk '{print $1}')
fi
if [[ -z "$RES" ]] && command -v wlr-randr &>/dev/null; then
    RES=$(wlr-randr 2>/dev/null | grep 'current' | head -1 | grep -oE '[0-9]+x[0-9]+')
fi

WIDTH=$(echo ${RES:-1920x1080} | cut -d'x' -f1)
HEIGHT=$(echo ${RES:-1920x1080} | cut -d'x' -f2)

echo -e "${GREEN}[Flashy]${NC} Starting GameScope at ${WIDTH}x${HEIGHT}..."

# Launch with gamescope
exec gamemoded gamescope \
    -W "$WIDTH" -H "$HEIGHT" \
    -w "$WIDTH" -h "$HEIGHT" \
    -f \
    -r 144 \
    --adaptive-sync \
    --expose-wayland \
    -- steam -gamepadui -steamos
SCRIPT
    chmod +x /usr/local/bin/flashy-gaming-session

    # flashy-update
    cat > /usr/local/bin/flashy-update << 'SCRIPT'
#!/bin/bash
GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${GREEN}[Flashy]${NC} Starting system update..."
echo ""

# Update official repos
echo -e "${CYAN}Updating official packages...${NC}"
sudo pacman -Syu

# Update AUR if yay is installed
if command -v yay &>/dev/null; then
    echo ""
    echo -e "${CYAN}Updating AUR packages...${NC}"
    yay -Sua
fi

# Update Flatpak if installed
if command -v flatpak &>/dev/null; then
    echo ""
    echo -e "${CYAN}Updating Flatpak packages...${NC}"
    flatpak update -y
fi

echo ""
echo -e "${GREEN}[Flashy]${NC} Update complete!"
SCRIPT
    chmod +x /usr/local/bin/flashy-update

    log "Helper scripts created"
}

# ═══════════════════════════════════════════════════════════════════════════
# FLATPAK SETUP
# ═══════════════════════════════════════════════════════════════════════════
setup_flatpak() {
    step "Setting Up Flatpak"
    
    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    
    log "Flathub repository added"
}

# ═══════════════════════════════════════════════════════════════════════════
# USER GROUPS
# ═══════════════════════════════════════════════════════════════════════════
setup_groups() {
    step "Adding User to Groups"
    
    usermod -aG wheel,audio,video,input,storage,optical,scanner,lp,gamemode,docker,libvirt "$TARGET_USER" 2>/dev/null || true
    
    log "User added to necessary groups"
}

# ═══════════════════════════════════════════════════════════════════════════
# OPTIONAL AUR PACKAGES
# ═══════════════════════════════════════════════════════════════════════════
install_aur_extras() {
    step "Optional AUR Packages"
    
    echo "The following popular AUR packages are available:"
    echo ""
    echo "  1) proton-ge-custom  - Better Proton for gaming"
    echo "  2) visual-studio-code-bin"
    echo "  3) brave-bin         - Privacy-focused browser"
    echo "  4) spotify"
    echo "  5) zen-browser-bin   - Firefox fork"
    echo "  6) All of the above"
    echo "  7) Skip"
    echo ""
    ask "Enter choice [1-7]: "
    read -r aur_choice
    
    case $aur_choice in
        1) sudo -u "$TARGET_USER" yay -S --noconfirm proton-ge-custom-bin ;;
        2) sudo -u "$TARGET_USER" yay -S --noconfirm visual-studio-code-bin ;;
        3) sudo -u "$TARGET_USER" yay -S --noconfirm brave-bin ;;
        4) sudo -u "$TARGET_USER" yay -S --noconfirm spotify ;;
        5) sudo -u "$TARGET_USER" yay -S --noconfirm zen-browser-bin ;;
        6) sudo -u "$TARGET_USER" yay -S --noconfirm proton-ge-custom-bin visual-studio-code-bin brave-bin spotify zen-browser-bin ;;
        7) log "Skipping AUR packages" ;;
        *) log "Skipping AUR packages" ;;
    esac
}

# ═══════════════════════════════════════════════════════════════════════════
# FINAL SETUP
# ═══════════════════════════════════════════════════════════════════════════
finalize() {
    step "Finalizing Setup"
    
    # Create user directories
    sudo -u "$TARGET_USER" xdg-user-dirs-update 2>/dev/null || true
    
    # Copy skel configs to user home
    if [[ -d /etc/skel/.config ]]; then
        cp -rn /etc/skel/.config "$USER_HOME/" 2>/dev/null || true
        chown -R "$TARGET_USER:$TARGET_USER" "$USER_HOME/.config" 2>/dev/null || true
    fi
    
    # Enable fstrim for SSD
    systemctl enable fstrim.timer
    
    # Detect sensors
    sensors-detect --auto 2>/dev/null || true
    
    log "Finalization complete"
}

print_complete() {
    echo ""
    echo -e "${BRIGHT_GREEN}"
    cat << "EOF"
    
    ╔═══════════════════════════════════════════════════════════════╗
    ║                                                               ║
    ║   ███████╗███████╗████████╗██╗   ██╗██████╗                   ║
    ║   ██╔════╝██╔════╝╚══██╔══╝██║   ██║██╔══██╗                  ║
    ║   ███████╗█████╗     ██║   ██║   ██║██████╔╝                  ║
    ║   ╚════██║██╔══╝     ██║   ██║   ██║██╔═══╝                   ║
    ║   ███████║███████╗   ██║   ╚██████╔╝██║                       ║
    ║   ╚══════╝╚══════╝   ╚═╝    ╚═════╝ ╚═╝                       ║
    ║                                                               ║
    ║              ██████╗ ██████╗ ███╗   ███╗██████╗ ██╗     ║
    ║             ██╔════╝██╔═══██╗████╗ ████║██╔══██╗██║     ║
    ║             ██║     ██║   ██║██╔████╔██║██████╔╝██║     ║
    ║             ██║     ██║   ██║██║╚██╔╝██║██╔═══╝ ██║     ║
    ║             ╚██████╗╚██████╔╝██║ ╚═╝ ██║██║     ███████╗║
    ║              ╚═════╝ ╚═════╝ ╚═╝     ╚═╝╚═╝     ╚══════╝║
    ║                                                               ║
    ╚═══════════════════════════════════════════════════════════════╝

EOF
    echo -e "${NC}"
    
    echo -e "${CYAN}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}  What's Installed:${NC}"
    echo -e "${CYAN}════════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "  ${GREEN}✓${NC} KDE Plasma Desktop + Hyprland"
    echo -e "  ${GREEN}✓${NC} $GPU_NAME drivers"
    echo -e "  ${GREEN}✓${NC} PipeWire audio (low-latency configured)"
    echo -e "  ${GREEN}✓${NC} Audio production suite"
    echo -e "  ${GREEN}✓${NC} Gaming stack (Steam, GameScope, MangoHud)"
    echo -e "  ${GREEN}✓${NC} Development tools"
    echo -e "  ${GREEN}✓${NC} Performance optimizations"
    echo -e "  ${GREEN}✓${NC} yay AUR helper"
    echo ""
    echo -e "${CYAN}════════════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}  Quick Commands:${NC}"
    echo -e "${CYAN}════════════════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "  ${GREEN}flashy-welcome${NC}         - Interactive help menu"
    echo -e "  ${GREEN}flashy-gaming-session${NC}  - Launch Steam in GameScope"
    echo -e "  ${GREEN}flashy-update${NC}          - Update everything"
    echo -e "  ${GREEN}yay <package>${NC}          - Install from AUR"
    echo ""
    echo -e "${YELLOW}══════════════════════════════════════════════════════════════════${NC}"
    echo -e "${BOLD}${YELLOW}  ⚠️  REBOOT REQUIRED to apply all changes!${NC}"
    echo -e "${YELLOW}══════════════════════════════════════════════════════════════════${NC}"
    echo ""
    ask "Reboot now? [Y/n]: "
    read -r reboot_choice
    
    if [[ ! "$reboot_choice" =~ ^[Nn]$ ]]; then
        echo ""
        log "Rebooting in 5 seconds..."
        sleep 5
        reboot
    fi
}

# ═══════════════════════════════════════════════════════════════════════════
# MAIN
# ═══════════════════════════════════════════════════════════════════════════
main() {
    print_banner
    
    check_root
    check_arch
    check_internet
    get_username
    detect_gpu
    
    echo ""
    echo -e "${CYAN}Ready to transform this Arch install into Flashy Gold!${NC}"
    echo ""
    ask "Continue? [Y/n]: "
    read -r confirm
    if [[ "$confirm" =~ ^[Nn]$ ]]; then
        echo "Cancelled."
        exit 0
    fi
    
    # Core setup
    setup_pacman
    install_base
    install_kde
    install_hyprland
    install_networking
    install_audio
    install_fonts
    install_themes
    install_utilities
    
    # GPU-specific
    case $GPU in
        nvidia) install_nvidia ;;
        amd) install_amd_gpu ;;
        intel) install_intel_gpu ;;
        *) install_intel_gpu ;;  # Fallback
    esac
    
    # Features
    install_gaming
    install_development
    install_apps
    
    # Optional audio production
    echo ""
    ask "Install audio production suite? [Y/n]: "
    read -r audio_choice
    if [[ ! "$audio_choice" =~ ^[Nn]$ ]]; then
        install_audio_production
        setup_audio_production
    fi
    
    # Optional virtualization
    echo ""
    ask "Install virtualization (QEMU/KVM)? [y/N]: "
    read -r virt_choice
    if [[ "$virt_choice" =~ ^[Yy]$ ]]; then
        install_virtualization
    fi
    
    # System optimization
    setup_performance
    setup_notifications
    create_scripts
    setup_flatpak
    setup_groups
    
    # AUR helper and optional packages
    install_yay
    
    echo ""
    ask "Install optional AUR packages? [y/N]: "
    read -r aur_choice
    if [[ "$aur_choice" =~ ^[Yy]$ ]]; then
        install_aur_extras
    fi
    
    finalize
    print_complete
}

# Run it!
main "$@"
