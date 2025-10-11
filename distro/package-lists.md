# Flashy OS Package Lists

## Edition Comparison

| Category | Server | Flashy-Lite | Flashy-Gold |
|----------|--------|-------------|-------------|
| Base System | ✓ | ✓ | ✓ |
| Desktop Environment | ✗ | ✓ | ✓ |
| Web3 Core | ✓ | ✓ | ✓ |
| Web3 Full Suite | ✗ | ✗ | ✓ |
| Multimedia | ✗ | Basic | Full |
| Development Tools | CLI only | Basic | Full |
| Gaming | ✗ | ✗ | ✓ |

---

## Base System (All Editions)

### Core
```
base
base-devel
linux
linux-firmware
grub
networkmanager
openssh
vim
nano
git
```

### Flashy Core Components
```
flashy-core           # System integration framework
flashy-config         # Configuration manager
flashy-theme-engine   # Theming system
flashy-update-mgr     # Update manager
flashy-web3-node      # Local blockchain node
flashy-ipfs-daemon    # IPFS for distributed storage
```

### Essential CLI Tools
```
htop
neofetch (flashy-branded)
tmux
zsh
fish
starship (flashy theme)
bat (cat replacement with syntax highlighting)
exa (ls replacement)
ripgrep
fd
```

---

## Server Edition

**Purpose**: Headless servers, mining rigs, Web3 nodes

### Additional Packages
```
# Web3 & Blockchain
bitcoin-core
ethereum-geth
ipfs-go
libp2p

# Server Management
docker
podman
kubernetes-tools
ansible
fail2ban
ufw

# Monitoring
prometheus
grafana
netdata
```

### Mining Tools
```
xmrig              # CPU mining
t-rex              # NVIDIA GPU mining
teamredminer       # AMD GPU mining
flashy-miner-mgr   # Unified mining manager with temps
```

---

## Flashy-Lite Edition

**Purpose**: Fast, clean daily driver - zero bloat

### Desktop Environment (Choose One at Install)
```
# Option 1: XFCE (Recommended for Lite)
xfce4
xfce4-goodies
flashy-xfce-theme

# Option 2: GNOME Minimal
gnome-shell
gnome-control-center
gnome-terminal
flashy-gnome-extensions

# Option 3: i3/Sway
i3-wm (or sway for Wayland)
i3status
dmenu/rofi
flashy-i3-config
```

### Terminal & Shell
```
flashy-terminal        # Custom Fallout-themed terminal
alacritty             # Fallback GPU-accelerated terminal
kitty                 # Alternative terminal
zsh-autosuggestions
zsh-syntax-highlighting
```

### File Management
```
nautilus (or thunar for XFCE)
gvfs                  # Virtual filesystems
flashy-ipfs-mounter   # Mount IPFS as filesystem
```

### Web Browser
```
firefox
flashy-firefox-theme
ublock-origin
metamask (Web3 wallet)
ipfs-companion
```

### Basic Multimedia
```
mpv                   # Video player
vlc                   # Alternative video player
ffmpeg
alsa-utils
pulseaudio (or pipewire)
```

### Document Viewer
```
evince               # PDF viewer
libreoffice-still    # Office suite (optional)
```

### Basic Development
```
vscode-oss
python
nodejs
npm
rust
```

### Communication
```
signal-desktop
element-desktop      # Matrix client
discord (optional)
thunderbird
```

---

## Flashy-Gold Edition

**Purpose**: Full-featured powerhouse with everything

**Includes**: Everything from Flashy-Lite, PLUS:

### Enhanced Desktop
```
# Full GNOME Suite
gnome
gnome-extra
flashy-gnome-gold-theme
```

### Full Web3 Suite
```
# Crypto Wallets
electrum              # Bitcoin
ethereum-wallet
monero-gui
ledger-live           # Hardware wallet

# DeFi Tools
uniswap-interface
metamask-desktop
phantom-wallet

# NFT Tools
opensea-cli
flashy-nft-viewer

# Smart Contract Development
truffle
hardhat
ganache
remix-ide

# Mining (Full Suite)
nicehash-miner
hive-os-client
flashy-mining-dashboard
```

### Full Multimedia Suite
```
# Audio Production
ardour
audacity
lmms
hydrogen

# Video Production
kdenlive
obs-studio
davinci-resolve
blender

# Image Editing
gimp
krita
inkscape
darktable

# 3D & Design
freecad
openscad
meshlab
```

### Gaming
```
# Launchers & Platforms
steam
lutris
heroic-games-launcher

# Emulation
retroarch
dolphin-emu
pcsx2
yuzu

# Wine & Proton
wine-staging
winetricks
proton-ge-custom

# Native Games
0ad
supertuxkart
xonotic
```

### Full Development Suite
```
# IDEs
vscode-oss
jetbrains-toolbox
android-studio
arduino-ide

# Languages & Runtimes
python
python-pip
nodejs
npm
yarn
rust
go
ruby
php
java-openjdk
dotnet-sdk

# Databases
postgresql
mariadb
mongodb
redis

# Containers & VMs
docker-compose
virtualbox
qemu
virt-manager

# Version Control
github-desktop
gitkraken
```

### Graphics & Drivers
```
# NVIDIA
nvidia
nvidia-utils
nvidia-settings
cuda

# AMD
mesa
vulkan-radeon
rocm (for compute)

# Intel
mesa
vulkan-intel
intel-media-driver
```

### Virtualization & Testing
```
wine-staging
virtualbox
qemu-full
virt-manager
vagrant
packer
```

### System Utilities
```
gparted
timeshift
bleachbit
stacer
baobab
```

### Office & Productivity
```
libreoffice-fresh
onlyoffice-bin
obsidian
notion-app
slack-desktop
zoom
```

---

## Optional Add-Ons (All Editions)

Users can install these post-installation:

### Privacy & Security
```
tor-browser
torbrowser-launcher
i2p
veracrypt
keepassxc
```

### Right-to-Repair Tools
```
flashy-repair-toolkit    # Hardware diagnostics
testdisk                # Data recovery
gparted                 # Partition editor
ddrescue                # Disk imaging
smartmontools           # Drive health monitoring
```

### Retro Computing
```
dosbox
scummvm
vice                    # C64 emulator
flashy-retro-terminal   # Extra vintage terminal themes
```

---

## Package Size Estimates

| Edition | Base Install | With Desktop | Full Install |
|---------|--------------|--------------|--------------|
| Server | ~1.5GB | N/A | ~3GB |
| Flashy-Lite | ~2GB | ~4GB | ~6GB |
| Flashy-Gold | ~2GB | ~8GB | ~15GB |

---

## AUR Integration

All editions include AUR helper:
```
yay                     # AUR helper
flashy-aur-browser      # GUI for browsing AUR packages
```

---

*"Everything you need, nothing you don't."*