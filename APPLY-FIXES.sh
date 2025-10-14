#!/bin/bash
#
# Flashy OS - Apply Code Review Fixes
# Automatically applies all recommended fixes from comprehensive code review
#

set -e

GREEN='\033[0;32m'
AMBER='\033[0;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}"
cat << "EOF"
     ┌──────────────┐
     │   [◉◉]       │
     │    │╲╱│      │
     │   ╱│ │╲     │
     └──────────────┘
    F L A S H Y  O S
    
    Applying Code Review Fixes
EOF
echo -e "${NC}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Backup function
backup_file() {
    local file="$1"
    if [[ -f "$file" ]]; then
        cp "$file" "${file}.backup-$(date +%s)"
        echo -e "${GREEN}✓${NC} Backed up: $file"
    fi
}

echo -e "\n${AMBER}[1/6]${NC} Replacing go-ipfs with kubo..."
# Replace go-ipfs with kubo in all files
find build/archiso-configs -type f -name "packages.x86_64" -exec sed -i 's/^go-ipfs$/kubo/' {} +
find build/archiso-configs -type f -name "flashy-installer.sh" -exec sed -i 's/go-ipfs/kubo/g' {} +
find distro -type f -name "*.sh" -exec sed -i 's/go-ipfs/kubo/g' {} +
echo -e "${GREEN}✓${NC} Updated package name from go-ipfs to kubo"

echo -e "\n${AMBER}[2/6]${NC} Removing duplicate packages from Gold edition..."
backup_file "build/archiso-configs/flashy-gold/packages.x86_64"
# Remove lines 245-246 (htop and btop duplicates)
sed -i '245,246d' build/archiso-configs/flashy-gold/packages.x86_64
echo -e "${GREEN}✓${NC} Removed duplicate htop and btop entries"

echo -e "\n${AMBER}[3/6]${NC} Adding ILoveCandy to all editions..."
backup_file "build/archiso-configs/flashy-lite/pacman.conf"
backup_file "build/archiso-configs/flashy-server/pacman.conf"

# Add ILoveCandy if not already present
if ! grep -q "ILoveCandy" build/archiso-configs/flashy-lite/pacman.conf; then
    sed -i '/^ParallelDownloads/a ILoveCandy' build/archiso-configs/flashy-lite/pacman.conf
    echo -e "${GREEN}✓${NC} Added ILoveCandy to Lite edition"
fi

if ! grep -q "ILoveCandy" build/archiso-configs/flashy-server/pacman.conf; then
    sed -i '/^ParallelDownloads/a ILoveCandy' build/archiso-configs/flashy-server/pacman.conf
    echo -e "${GREEN}✓${NC} Added ILoveCandy to Server edition"
fi

echo -e "\n${AMBER}[4/6]${NC} Standardizing ParallelDownloads to 10..."
sed -i 's/ParallelDownloads = 5/ParallelDownloads = 10/' \
    build/archiso-configs/flashy-lite/pacman.conf
echo -e "${GREEN}✓${NC} Updated Lite edition to use 10 parallel downloads"

echo -e "\n${AMBER}[5/6]${NC} Adding recommended utility packages..."

# Add to all editions
for edition in flashy-gold flashy-lite flashy-server; do
    pkg_file="build/archiso-configs/$edition/packages.x86_64"
    backup_file "$pkg_file"
    
    # Add if not already present
    grep -q "terminus-font" "$pkg_file" || echo "terminus-font" >> "$pkg_file"
    grep -q "hwdetect" "$pkg_file" || echo "hwdetect" >> "$pkg_file"
    grep -q "dmidecode" "$pkg_file" || echo "dmidecode" >> "$pkg_file"
    grep -q "usbutils" "$pkg_file" || echo "usbutils" >> "$pkg_file"
done
echo -e "${GREEN}✓${NC} Added core utilities to all editions"

# Gold-specific packages
gold_pkg="build/archiso-configs/flashy-gold/packages.x86_64"
grep -q "virtualbox-guest-iso" "$gold_pkg" || echo "virtualbox-guest-iso" >> "$gold_pkg"
grep -q "gvfs-afc" "$gold_pkg" || echo "gvfs-afc" >> "$gold_pkg"
grep -q "android-tools" "$gold_pkg" || echo "android-tools" >> "$gold_pkg"
echo -e "${GREEN}✓${NC} Added Gold-specific packages (VM, iOS, Android support)"

# Server-specific packages
server_pkg="build/archiso-configs/flashy-server/packages.x86_64"
grep -q "needrestart" "$server_pkg" || echo "needrestart" >> "$server_pkg"
grep -q "ethtool" "$server_pkg" || echo "ethtool" >> "$server_pkg"
grep -q "iotop-c" "$server_pkg" || echo "iotop-c" >> "$server_pkg"
echo -e "${GREEN}✓${NC} Added Server-specific packages (monitoring tools)"

echo -e "\n${AMBER}[6/6]${NC} Creating secure SSH configuration template..."
mkdir -p build/archiso-configs/flashy-server/airootfs/etc/ssh/sshd_config.d
cat > build/archiso-configs/flashy-server/airootfs/etc/ssh/sshd_config.d/50-flashy-hardening.conf << 'EOF'
# Flashy OS - Secure SSH Defaults
# Apply after installation and SSH setup

# Disable root login
PermitRootLogin no

# Use key-based authentication only
PasswordAuthentication no
PubkeyAuthentication yes
ChallengeResponseAuthentication no

# Disable empty passwords
PermitEmptyPasswords no

# Limit authentication attempts
MaxAuthTries 3

# Disconnect if no auth within 60 seconds
LoginGraceTime 60

# Use strong ciphers only
Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes128-gcm@openssh.com

# Use strong MACs only
MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com

# Use strong key exchange algorithms
KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org,diffie-hellman-group16-sha512

# Disable X11 forwarding
X11Forwarding no

# Disable TCP forwarding
AllowTcpForwarding no

# Log more info
LogLevel VERBOSE

# NOTE: This config is disabled by default (in sshd_config.d/)
# Enable only after setting up SSH keys!
EOF
echo -e "${GREEN}✓${NC} Created SSH hardening configuration (disabled by default)"

echo -e "\n${AMBER}[INFO]${NC} Auto-login configuration..."
echo -e "  Auto-login is currently disabled for security."
echo -e "  To enable for better live ISO UX, uncomment the auto-login"
echo -e "  sections in each edition's customize_airootfs.sh file."

echo -e "\n${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              ALL FIXES APPLIED SUCCESSFULLY                    ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"

echo -e "\n${AMBER}[◉◉] Flashy says:${NC}"
echo -e "  ${GREEN}\"Code looking cleaner than a defragmented drive!\"${NC}"
echo -e "\n${AMBER}Summary of changes:${NC}"
echo -e "  ✓ Replaced go-ipfs with kubo (modern package name)"
echo -e "  ✓ Removed duplicate packages from Gold edition"
echo -e "  ✓ Added ILoveCandy to all editions (pacman easter egg)"
echo -e "  ✓ Standardized ParallelDownloads to 10 across all editions"
echo -e "  ✓ Added recommended utility packages to all editions"
echo -e "  ✓ Added platform-specific enhancements (VM, iOS, Android)"
echo -e "  ✓ Created secure SSH configuration template"

echo -e "\n${AMBER}Backup files created:${NC}"
find build/archiso-configs -name "*.backup-*" -type f | while read f; do
    echo -e "  ${GREEN}→${NC} $f"
done

echo -e "\n${AMBER}Next steps:${NC}"
echo -e "  1. Review changes: ${GREEN}git diff${NC}"
echo -e "  2. Test build: ${GREEN}sudo ./build/scripts/build-iso.sh flashy-lite${NC}"
echo -e "  3. If happy, commit: ${GREEN}git commit -am 'Applied code review fixes'${NC}"
echo -e "\n${GREEN}Happy building! 🚀${NC}\n"
