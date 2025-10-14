#!/usr/bin/env bash
#
# Flashy OS Live System Customization
# This script runs in the chroot environment during ISO build
#

set -e -u

# Set locale
sed -i 's/#en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf

# Set timezone
ln -sf /usr/share/zoneinfo/UTC /etc/localtime

# Set hostname
echo "flashy-live" > /etc/hostname

# CRITICAL: Configure pacman mirrors for live environment
# This is needed for the installer to work!
cat > /etc/pacman.d/mirrorlist << 'MIRROREOF'
##
## Arch Linux repository mirrorlist for Flashy OS
##

## Arizona (Primary)
Server = https://mirror.arizona.edu/archlinux/$repo/os/$arch

## United States
Server = https://mirrors.kernel.org/archlinux/$repo/os/$arch
Server = https://mirror.rackspace.com/archlinux/$repo/os/$arch
Server = https://mirrors.mit.edu/archlinux/$repo/os/$arch
Server = https://mirrors.ocf.berkeley.edu/archlinux/$repo/os/$arch

## Worldwide
Server = https://geo.mirror.pkgbuild.com/$repo/os/$arch
MIRROREOF

# Initialize pacman keyring (CRITICAL for package installation)
pacman-key --init
pacman-key --populate archlinux

# Enable services
systemctl enable NetworkManager
systemctl enable bluetooth
systemctl enable gdm

# Enable PipeWire audio (replaces PulseAudio)
systemctl --global enable pipewire.socket
systemctl --global enable pipewire-pulse.socket
systemctl --global enable wireplumber.service

# Configure skeleton files BEFORE creating the user
# Add bash aliases for easy access
mkdir -p /etc/skel
cat >> /etc/skel/.bashrc << 'BASHEOF'

# Flashy OS Aliases
alias flashy-install='sudo flashy-installer.sh'
alias install-flashy='sudo flashy-installer.sh'
BASHEOF

# Configure terminal colors (Alacritty TOML format)
mkdir -p /etc/skel/.config/alacritty
cat > /etc/skel/.config/alacritty/alacritty.toml << 'EOF'
# Flashy OS Terminal Theme - Green CRT Aesthetic

[colors.primary]
background = "#001100"
foreground = "#00ff41"

[colors.normal]
black   = "#001100"
red     = "#ff0000"
green   = "#00ff41"
yellow  = "#ffb000"
blue    = "#0088ff"
magenta = "#bb00ff"
cyan    = "#00ffff"
white   = "#00cc33"

[colors.bright]
black   = "#008822"
red     = "#ff5555"
green   = "#00ff41"
yellow  = "#ffcc00"
blue    = "#4488ff"
magenta = "#dd44ff"
cyan    = "#88ffff"
white   = "#00ff41"

[font]
size = 12.0

[font.normal]
family = "Share Tech Mono"
style = "Regular"

[window]
opacity = 0.95
EOF

# Set up XFCE with Flashy theme
mkdir -p /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml

# XFCE Terminal config
cat > /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-terminal.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-terminal" version="1.0">
  <property name="color-background" type="string" value="#001100"/>
  <property name="color-foreground" type="string" value="#00ff41"/>
  <property name="font-name" type="string" value="JetBrains Mono 11"/>
  <property name="background-darkness" type="double" value="0.95"/>
</channel>
EOF

# XFCE Desktop and Wallpaper config
cat > /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-desktop.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-desktop" version="1.0">
  <property name="backdrop" type="empty">
    <property name="screen0" type="empty">
      <property name="monitorVirtual1" type="empty">
        <property name="workspace0" type="empty">
          <property name="color-style" type="int" value="0"/>
          <property name="color1" type="array">
            <value type="uint" value="0"/>
            <value type="uint" value="4369"/>
            <value type="uint" value="0"/>
            <value type="uint" value="65535"/>
          </property>
          <property name="image-style" type="int" value="5"/>
          <property name="last-image" type="string" value="/usr/share/backgrounds/flashy/flashy-terminal.png"/>
        </property>
      </property>
    </property>
  </property>
</channel>
EOF

# GTK Theme Settings (Flashy terminal aesthetic)
mkdir -p /etc/skel/.config/gtk-3.0
cat > /etc/skel/.config/gtk-3.0/settings.ini << 'EOF'
[Settings]
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=Share Tech Mono 10
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-toolbar-style=GTK_TOOLBAR_ICONS
gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR
gtk-button-images=1
gtk-menu-images=1
gtk-enable-event-sounds=0
gtk-enable-input-feedback-sounds=0
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintfull
gtk-xft-rgba=rgb
gtk-application-prefer-dark-theme=1
EOF

# Custom GTK3 CSS for Flashy green theme
mkdir -p /etc/skel/.config/gtk-3.0
cat > /etc/skel/.config/gtk-3.0/gtk.css << 'EOF'
/* Flashy OS - Terminal Green Theme */
@define-color theme_fg_color #00ff41;
@define-color theme_bg_color #001100;
@define-color theme_selected_bg_color #00cc33;
@define-color theme_selected_fg_color #000000;

/* Terminal green accents for buttons and selections */
button:hover {
    background-color: #00331100;
    border-color: #00ff41;
}

selection {
    background-color: #00cc33;
    color: #000000;
}

/* Scrollbars in green */
scrollbar slider {
    background-color: #00cc33;
}

scrollbar slider:hover {
    background-color: #00ff41;
}
EOF

# GTK4 Settings
mkdir -p /etc/skel/.config/gtk-4.0
cat > /etc/skel/.config/gtk-4.0/settings.ini << 'EOF'
[Settings]
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=Share Tech Mono 10
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-application-prefer-dark-theme=1
EOF

# Custom GTK4 CSS for Flashy green theme
cat > /etc/skel/.config/gtk-4.0/gtk.css << 'EOF'
/* Flashy OS - Terminal Green Theme for GTK4 */
@define-color accent_bg_color #00cc33;
@define-color accent_fg_color #000000;
@define-color accent_color #00ff41;

window {
    font-family: "Share Tech Mono";
}
EOF

# XFCE Window Manager theme (for window borders)
cat > /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Flashy-Terminal"/>
    <property name="title_font" type="string" value="Share Tech Mono Bold 10"/>
    <property name="button_layout" type="string" value="O|SHMC"/>
    <property name="cycle_minimum" type="bool" value="true"/>
    <property name="click_to_focus" type="bool" value="true"/>
    <property name="focus_delay" type="int" value="250"/>
    <property name="raise_delay" type="int" value="250"/>
    <property name="show_frame_shadow" type="bool" value="true"/>
    <property name="show_popup_shadow" type="bool" value="true"/>
  </property>
</channel>
EOF

# Create Thunar configuration (file manager)
mkdir -p /etc/skel/.config/Thunar
cat > /etc/skel/.config/Thunar/thunarrc << 'THUNAR_EOF'
[Configuration]
LastView=ThunarIconView
LastIconView=ThunarIconView
LastDetailsViewColumnWidths=50,147,50,50,299,50,50,73,50

# Terminal colors theme
MiscVolumeManagementEnabled=TRUE
MiscCaseSensitive=FALSE
MiscDateStyle=THUNAR_DATE_STYLE_SIMPLE
MiscFoldersFirst=TRUE
MiscHorizontalWheelNavigates=FALSE
MiscRecursivePermissions=THUNAR_RECURSIVE_PERMISSIONS_ASK
MiscRememberGeometry=TRUE
MiscShowAboutTemplates=TRUE
MiscShowThumbnails=TRUE
MiscSingleClick=FALSE
MiscSingleClickTimeout=500
MiscTextBesideIcons=FALSE

# Use monospace font via GTK settings
LastLocationBar=ThunarLocationButtons
LastSidePane=ThunarShortcutsPane
LastSortColumn=THUNAR_COLUMN_NAME
LastSortOrder=GTK_SORT_ASCENDING
LastStatusbarVisible=TRUE
LastWindowHeight=520
LastWindowWidth=820
LastWindowMaximized=FALSE

# Icon display
ShortcutsIconEmblems=TRUE
ShortcutsIconSize=THUNAR_ICON_SIZE_SMALLER
TreeIconEmblems=TRUE
TreeIconSize=THUNAR_ICON_SIZE_SMALLER
THUNAR_EOF

# XFCE Panel config (terminal-style panel)
cat > /etc/skel/.config/xfce4/xfconf/xfce-perchannel-xml/xfce4-panel.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-panel" version="1.0">
  <property name="panels" type="array">
    <value type="int" value="1"/>
    <property name="panel-1" type="empty">
      <property name="position" type="string" value="p=8;x=0;y=0"/>
      <property name="size" type="uint" value="28"/>
      <property name="background-style" type="uint" value="1"/>
      <property name="background-rgba" type="array">
        <value type="double" value="0.00"/>
        <value type="double" value="0.07"/>
        <value type="double" value="0.00"/>
        <value type="double" value="0.95"/>
      </property>
    </property>
  </property>
</channel>
EOF

# Configure UFW firewall (don't enable in chroot, will enable on boot)
# Create a systemd service to enable UFW on first boot
mkdir -p /etc/systemd/system
cat > /etc/systemd/system/flashy-firewall-setup.service << 'FWEOF'
[Unit]
Description=Flashy OS Firewall Setup
After=network-pre.target
Before=network.target

[Service]
Type=oneshot
ExecStart=/usr/bin/ufw --force enable
ExecStartPost=/usr/bin/ufw default deny incoming
ExecStartPost=/usr/bin/ufw default allow outgoing
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
FWEOF

systemctl enable flashy-firewall-setup.service

# Configure TLP for power management
systemctl enable tlp

# Set up neofetch with Flashy branding
mkdir -p /etc/skel/.config/neofetch
cat > /etc/skel/.config/neofetch/config.conf << 'EOF'
print_info() {
    prin "$(color 2)     ┌──────────────┐"
    prin "$(color 2)     │   [◉◉]       │"
    prin "$(color 2)     │    │╲╱│      │"
    prin "$(color 2)     │   ╱│ │╲     │"
    prin "$(color 2)     └──────────────┘"
    prin "$(color 2)    F L A S H Y  O S"
    prin
    info "OS" distro
    info "Kernel" kernel
    info "Uptime" uptime
    info "Packages" packages
    info "Shell" shell
    info "DE" de
    info "WM" wm
    info "Terminal" term
    info "CPU" cpu
    info "Memory" memory
}

# Colors
colors=(2 2 2 2 2 7)
EOF

# Copy installer script
cp /root/flashy-installer.sh /usr/local/bin/flashy-installer 2>/dev/null || true
chmod +x /usr/local/bin/flashy-installer 2>/dev/null || true

# Make flashy-installer-gui executable
chmod +x /usr/local/bin/flashy-installer-gui 2>/dev/null || true

# Make flashy-welcome executable
chmod +x /usr/local/bin/flashy-welcome

# Set up message of the day
cat > /etc/motd << 'EOF'

     ┌──────────────┐
     │   [◉◉]       │
     │    │╲╱│      │
     │   ╱│ │╲     │
     └──────────────┘
    F L A S H Y  O S
    
Welcome to Flashy OS Gold!
Type 'flashy-welcome' to begin.

EOF

# NOW create the user (after all /etc/skel configs are ready)
useradd -m -G wheel,audio,video,optical,storage,power -s /bin/bash flashy
echo "flashy:flashy" | chpasswd

# Add desktop shortcut for installer
mkdir -p /home/flashy/Desktop
cp /usr/share/applications/flashy-installer.desktop /home/flashy/Desktop/
chmod +x /home/flashy/Desktop/flashy-installer.desktop
chown -R flashy:flashy /home/flashy/Desktop

# Auto-launch GUI installer on first login (Gold edition only)
mkdir -p /home/flashy/.config/autostart
cat > /home/flashy/.config/autostart/flashy-installer.desktop << 'AUTOSTART_EOF'
[Desktop Entry]
Type=Application
Name=Flashy Installer
Comment=Launch the Flashy OS installer GUI
Exec=/usr/local/bin/flashy-installer-gui
Terminal=false
Hidden=false
NoDisplay=false
X-GNOME-Autostart-enabled=true
AUTOSTART_EOF
chown -R flashy:flashy /home/flashy/.config

# Allow wheel group to sudo without password (for live environment)
echo "%wheel ALL=(ALL:ALL) NOPASSWD: ALL" >> /etc/sudoers

# Auto-login for live environment (disabled for debugging)
# mkdir -p /etc/lightdm
# cat > /etc/lightdm/lightdm.conf << 'LDMEOF'
# [Seat:*]
# autologin-user=flashy
# autologin-user-timeout=0
# LDMEOF

echo "Flashy OS customization complete!"
