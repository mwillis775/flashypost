#!/bin/bash
# Flashy Terminal Icon Theme - Bootstrap Icons Installer
# Copies and colorizes Bootstrap Icons with terminal green theme

set -e

BOOTSTRAP_ICONS="/tmp/icons/icons"
FLASHY_ICONS="/home/michael/Flashy/build/archiso-configs/flashy-lite/airootfs/usr/share/icons/flashy-terminal"

echo "🎨 Installing Flashy Terminal Icon Theme from Bootstrap Icons..."
echo ""

# Create directory structure
echo "Creating directory structure..."
mkdir -p "$FLASHY_ICONS"/{scalable/{places,apps,devices,mimetypes,categories,actions},24x24/panel,48x48/{places,apps}}

# Function to colorize icon
colorize_icon() {
    local src="$1"
    local dest="$2"
    local brightness="$3"  # "bright" or "dim"
    local icon_name=$(basename "$dest")
    
    if [ ! -f "$src" ]; then
        echo "  ⚠️  Source not found: $(basename $src)"
        return 1
    fi
    
    cp "$src" "$dest"
    
    if [ "$brightness" = "bright" ]; then
        # Bright terminal green #00ff41
        sed -i 's/currentColor/#00ff41/g' "$dest"
        sed -i 's/fill="[^"]*"/fill="#00ff41"/g' "$dest"
        sed -i 's/stroke="[^"]*"/stroke="#00ff41"/g' "$dest"
    else
        # Dim green #007722
        sed -i 's/currentColor/#007722/g' "$dest"
        sed -i 's/fill="[^"]*"/fill="#007722"/g' "$dest"
        sed -i 's/stroke="[^"]*"/stroke="#007722"/g' "$dest"
    fi
    
    echo "  ✓ $icon_name"
}

echo ""
echo "📁 HIGH PRIORITY: Folders & Places..."
colorize_icon "$BOOTSTRAP_ICONS/folder-fill.svg" "$FLASHY_ICONS/scalable/places/folder.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/folder-fill.svg" "$FLASHY_ICONS/48x48/places/folder.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/folder2-open.svg" "$FLASHY_ICONS/scalable/places/folder-open.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/house-fill.svg" "$FLASHY_ICONS/scalable/places/user-home.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/house-door-fill.svg" "$FLASHY_ICONS/scalable/places/user-desktop.svg" "bright"

echo ""
echo "💻 HIGH PRIORITY: Core Applications..."
colorize_icon "$BOOTSTRAP_ICONS/terminal-fill.svg" "$FLASHY_ICONS/scalable/apps/utilities-terminal.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/terminal-fill.svg" "$FLASHY_ICONS/48x48/apps/utilities-terminal.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/files.svg" "$FLASHY_ICONS/scalable/apps/system-file-manager.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/menu-app-fill.svg" "$FLASHY_ICONS/scalable/places/start-here.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/menu-app-fill.svg" "$FLASHY_ICONS/scalable/apps/xfce4-panel-menu.svg" "bright"

echo ""
echo "📝 MEDIUM PRIORITY: Text & Editors..."
colorize_icon "$BOOTSTRAP_ICONS/file-text-fill.svg" "$FLASHY_ICONS/scalable/apps/accessories-text-editor.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/code-slash.svg" "$FLASHY_ICONS/scalable/apps/code.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/code-square.svg" "$FLASHY_ICONS/scalable/apps/visual-studio-code.svg" "bright"

echo ""
echo "🌐 MEDIUM PRIORITY: Browsers..."
colorize_icon "$BOOTSTRAP_ICONS/browser-firefox.svg" "$FLASHY_ICONS/scalable/apps/firefox.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/browser-chrome.svg" "$FLASHY_ICONS/scalable/apps/chromium.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/browser-chrome.svg" "$FLASHY_ICONS/scalable/apps/google-chrome.svg" "dim"

echo ""
echo "⚙️  MEDIUM PRIORITY: Settings..."
colorize_icon "$BOOTSTRAP_ICONS/gear-fill.svg" "$FLASHY_ICONS/scalable/categories/preferences-system.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/gear-wide-connected.svg" "$FLASHY_ICONS/scalable/categories/system-preferences.svg" "dim"

echo ""
echo "💾 MEDIUM PRIORITY: Devices..."
colorize_icon "$BOOTSTRAP_ICONS/hdd-fill.svg" "$FLASHY_ICONS/scalable/devices/drive-harddisk.svg" "dim" 2>/dev/null || echo "  ⚠️  hdd-fill.svg not found"
colorize_icon "$BOOTSTRAP_ICONS/usb-fill.svg" "$FLASHY_ICONS/scalable/devices/drive-removable-media.svg" "bright" 2>/dev/null || echo "  ⚠️  usb-fill.svg not found"

echo ""
echo "🔊 PANEL ICONS: Audio..."
colorize_icon "$BOOTSTRAP_ICONS/volume-up-fill.svg" "$FLASHY_ICONS/24x24/panel/audio-volume-high.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/volume-down-fill.svg" "$FLASHY_ICONS/24x24/panel/audio-volume-medium.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/volume-down.svg" "$FLASHY_ICONS/24x24/panel/audio-volume-low.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/volume-mute-fill.svg" "$FLASHY_ICONS/24x24/panel/audio-volume-muted.svg" "dim"

echo ""
echo "🔋 PANEL ICONS: Battery..."
colorize_icon "$BOOTSTRAP_ICONS/battery-full.svg" "$FLASHY_ICONS/24x24/panel/battery-full.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/battery-half.svg" "$FLASHY_ICONS/24x24/panel/battery-good.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/battery-low.svg" "$FLASHY_ICONS/24x24/panel/battery-low.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/battery-charging.svg" "$FLASHY_ICONS/24x24/panel/battery-charging.svg" "bright"

echo ""
echo "🌐 PANEL ICONS: Network..."
colorize_icon "$BOOTSTRAP_ICONS/hdd-network.svg" "$FLASHY_ICONS/24x24/panel/network-idle.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/hdd-network-fill.svg" "$FLASHY_ICONS/24x24/panel/network-transmit-receive.svg" "bright"

echo ""
echo "📄 FILE TYPE ICONS: Documents..."
colorize_icon "$BOOTSTRAP_ICONS/file-text.svg" "$FLASHY_ICONS/scalable/mimetypes/text-x-generic.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/file-pdf-fill.svg" "$FLASHY_ICONS/scalable/mimetypes/application-pdf.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/file-binary-fill.svg" "$FLASHY_ICONS/scalable/mimetypes/application-x-executable.svg" "bright"

echo ""
echo "🎨 FILE TYPE ICONS: Media..."
colorize_icon "$BOOTSTRAP_ICONS/file-image-fill.svg" "$FLASHY_ICONS/scalable/mimetypes/image-x-generic.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/file-play-fill.svg" "$FLASHY_ICONS/scalable/mimetypes/video-x-generic.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/file-music-fill.svg" "$FLASHY_ICONS/scalable/mimetypes/audio-x-generic.svg" "dim"

echo ""
echo "💻 FILE TYPE ICONS: Programming..."
colorize_icon "$BOOTSTRAP_ICONS/file-code-fill.svg" "$FLASHY_ICONS/scalable/mimetypes/text-x-script.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/filetype-html.svg" "$FLASHY_ICONS/scalable/mimetypes/text-html.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/filetype-py.svg" "$FLASHY_ICONS/scalable/mimetypes/text-x-python.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/filetype-js.svg" "$FLASHY_ICONS/scalable/mimetypes/text-javascript.svg" "bright"

echo ""
echo "📦 FILE TYPE ICONS: Archives..."
colorize_icon "$BOOTSTRAP_ICONS/file-zip-fill.svg" "$FLASHY_ICONS/scalable/mimetypes/package-x-generic.svg" "dim"

echo ""
echo "✅ Icon installation complete!"
echo ""
echo "📊 Statistics:"
echo "  Scalable icons: $(find "$FLASHY_ICONS/scalable" -name "*.svg" 2>/dev/null | wc -l)"
echo "  Panel icons (24x24): $(find "$FLASHY_ICONS/24x24" -name "*.svg" 2>/dev/null | wc -l)"
echo "  48x48 icons: $(find "$FLASHY_ICONS/48x48" -name "*.svg" 2>/dev/null | wc -l)"
echo "  Total: $(find "$FLASHY_ICONS" -name "*.svg" 2>/dev/null | wc -l) icons"
echo ""
echo "🎨 Colors applied:"
echo "  Bright green (#00ff41): Terminal, folders, active states"
echo "  Dim green (#007722): General UI, panel icons"
echo ""
echo "📁 Location: $FLASHY_ICONS"
