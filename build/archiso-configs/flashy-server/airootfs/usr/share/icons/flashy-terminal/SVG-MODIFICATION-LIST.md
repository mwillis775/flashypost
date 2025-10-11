# Flashy Terminal Icon Theme - SVG Modification List

This document lists all the SVG icons that should be modified from Papirus-Dark to create the Flashy Terminal icon theme with terminal green accents.

## Color Palette
- **Bright Green** (primary accent): `#00ff41`
- **Dim Green** (secondary): `#007722`
- **Dark Green** (background): `#001100`

## Modification Technique
```bash
# Replace blue accent colors with terminal green
sed -i 's/#5294e2/#00ff41/g' icon.svg
sed -i 's/#4877b1/#007722/g' icon.svg
sed -i 's/#5c616c/#007722/g' icon.svg
```

---

## HIGH PRIORITY (Most Visible - Do First)
These icons appear constantly and should be modified first for maximum visual impact.

### Folders (Places)
- [ ] `places/folder.svg` - Default folder icon
- [ ] `places/folder-open.svg` - Open folder state
- [ ] `places/user-home.svg` - Home folder (~)
- [ ] `places/user-desktop.svg` - Desktop folder
- [ ] `places/folder-documents.svg` - Documents folder
- [ ] `places/folder-download.svg` - Downloads folder
- [ ] `places/folder-downloads.svg` - Downloads (alternate name)
- [ ] `places/folder-music.svg` - Music folder
- [ ] `places/folder-pictures.svg` - Pictures folder
- [ ] `places/folder-videos.svg` - Videos folder
- [ ] `places/folder-templates.svg` - Templates folder
- [ ] `places/folder-publicshare.svg` - Public folder

### Core Applications
- [ ] `apps/utilities-terminal.svg` - **Terminal (make BRIGHT GREEN)**
- [ ] `apps/system-file-manager.svg` - File manager (Thunar)
- [ ] `places/start-here.svg` - Application menu launcher
- [ ] `apps/xfce4-panel-menu.svg` - XFCE menu icon

---

## MEDIUM PRIORITY (Common Apps)
Icons for frequently used applications.

### Browsers & Internet
- [ ] `apps/web-browser.svg` - Generic web browser
- [ ] `apps/firefox.svg` - Firefox browser
- [ ] `apps/chromium.svg` - Chromium browser
- [ ] `apps/google-chrome.svg` - Chrome browser
- [ ] `apps/brave.svg` - Brave browser

### Development Tools
- [ ] `apps/code.svg` - VS Code
- [ ] `apps/visual-studio-code.svg` - VS Code (alternate)
- [ ] `apps/accessories-text-editor.svg` - Text editor
- [ ] `apps/text-editor.svg` - Text editor (alternate)
- [ ] `apps/vim.svg` - Vim editor
- [ ] `apps/emacs.svg` - Emacs editor

### System & Settings
- [ ] `categories/preferences-system.svg` - System settings
- [ ] `categories/system-preferences.svg` - Preferences (alternate)
- [ ] `apps/system-software-install.svg` - Software installer
- [ ] `apps/system-software-update.svg` - System updates
- [ ] `devices/computer.svg` - Computer/system

### Media Applications
- [ ] `apps/multimedia-video-player.svg` - Video player
- [ ] `apps/vlc.svg` - VLC media player
- [ ] `apps/spotify.svg` - Spotify
- [ ] `apps/audacity.svg` - Audacity

### Office & Productivity
- [ ] `apps/libreoffice-writer.svg` - LibreOffice Writer
- [ ] `apps/libreoffice-calc.svg` - LibreOffice Calc
- [ ] `apps/libreoffice-impress.svg` - LibreOffice Impress
- [ ] `apps/gimp.svg` - GIMP image editor
- [ ] `apps/inkscape.svg` - Inkscape vector editor

---

## LOW PRIORITY (System Tray & Panel)
Small icons that appear in the system tray and panel.

### Network Icons (24x24/panel/)
- [ ] `panel/network-idle.svg` - Network disconnected
- [ ] `panel/network-transmit.svg` - Network sending
- [ ] `panel/network-receive.svg` - Network receiving
- [ ] `panel/network-transmit-receive.svg` - Network active
- [ ] `panel/network-wired.svg` - Wired connection
- [ ] `panel/network-wireless-signal-good.svg` - WiFi strong
- [ ] `panel/network-wireless-signal-ok.svg` - WiFi medium
- [ ] `panel/network-wireless-signal-weak.svg` - WiFi weak

### Audio Icons (24x24/panel/)
- [ ] `panel/audio-volume-high.svg` - Volume high
- [ ] `panel/audio-volume-medium.svg` - Volume medium
- [ ] `panel/audio-volume-low.svg` - Volume low
- [ ] `panel/audio-volume-muted.svg` - Volume muted

### Battery Icons (24x24/panel/)
- [ ] `panel/battery-full.svg` - Battery full
- [ ] `panel/battery-good.svg` - Battery good
- [ ] `panel/battery-low.svg` - Battery low
- [ ] `panel/battery-caution.svg` - Battery critical
- [ ] `panel/battery-charging.svg` - Battery charging
- [ ] `panel/battery-full-charging.svg` - Charging full

### System Panel Icons
- [ ] `panel/notification-active.svg` - Notifications available
- [ ] `panel/notification-inactive.svg` - No notifications
- [ ] `panel/bluetooth-active.svg` - Bluetooth on
- [ ] `panel/bluetooth-inactive.svg` - Bluetooth off

---

## OPTIONAL (Completion)
Additional icons for full theme coverage.

### Additional Places
- [ ] `places/user-bookmarks.svg` - Bookmarks
- [ ] `places/user-trash.svg` - Trash can
- [ ] `places/user-trash-full.svg` - Trash with items
- [ ] `places/folder-remote.svg` - Network folder
- [ ] `places/network-server.svg` - Network server
- [ ] `places/network-workgroup.svg` - Workgroup

### Device Icons
- [ ] `devices/drive-harddisk.svg` - Hard disk
- [ ] `devices/drive-removable-media.svg` - USB drive
- [ ] `devices/media-optical.svg` - CD/DVD
- [ ] `devices/phone.svg` - Mobile phone
- [ ] `devices/printer.svg` - Printer

### Action Icons
- [ ] `actions/document-open.svg` - Open file
- [ ] `actions/document-save.svg` - Save file
- [ ] `actions/edit-copy.svg` - Copy
- [ ] `actions/edit-paste.svg` - Paste
- [ ] `actions/edit-delete.svg` - Delete
- [ ] `actions/system-shutdown.svg` - Shutdown
- [ ] `actions/system-reboot.svg` - Reboot
- [ ] `actions/system-log-out.svg` - Logout

### Mimetypes (File Type Icons)
- [ ] `mimetypes/text-x-generic.svg` - Text file
- [ ] `mimetypes/image-x-generic.svg` - Image file
- [ ] `mimetypes/video-x-generic.svg` - Video file
- [ ] `mimetypes/audio-x-generic.svg` - Audio file
- [ ] `mimetypes/application-x-executable.svg` - Executable
- [ ] `mimetypes/package-x-generic.svg` - Archive/package

---

## Source & Destination Paths

### Source (Papirus-Dark on host system)
```
/usr/share/icons/Papirus-Dark/48x48/places/
/usr/share/icons/Papirus-Dark/48x48/apps/
/usr/share/icons/Papirus-Dark/24x24/panel/
/usr/share/icons/Papirus-Dark/48x48/devices/
/usr/share/icons/Papirus-Dark/48x48/mimetypes/
```

### Destination (Flashy Terminal theme)
```
/home/michael/Flashy/build/archiso-configs/flashy-lite/airootfs/usr/share/icons/flashy-terminal/scalable/places/
/home/michael/Flashy/build/archiso-configs/flashy-lite/airootfs/usr/share/icons/flashy-terminal/scalable/apps/
/home/michael/Flashy/build/archiso-configs/flashy-lite/airootfs/usr/share/icons/flashy-terminal/24x24/panel/
```

---

## Batch Processing Script

Create this script to automate the color replacement:

```bash
#!/bin/bash
# Flashy Terminal Icon Modifier
# Usage: ./modify-icons.sh <source-dir> <dest-dir>

SOURCE_ICON_DIR="${1:-/usr/share/icons/Papirus-Dark}"
DEST_ICON_DIR="${2:-./flashy-terminal}"

# Create directory structure
mkdir -p "$DEST_ICON_DIR"/{scalable/{places,apps,devices},24x24/panel}

# Function to modify SVG colors
modify_svg() {
    local src="$1"
    local dest="$2"
    
    cp "$src" "$dest"
    
    # Replace blue colors with terminal green
    sed -i 's/#5294e2/#00ff41/g' "$dest"  # Primary blue -> bright green
    sed -i 's/#4877b1/#007722/g' "$dest"  # Dark blue -> dim green
    sed -i 's/#5c616c/#007722/g' "$dest"  # Gray -> dim green
}

# Process HIGH PRIORITY icons
echo "Processing HIGH PRIORITY icons..."

# Folders
for icon in folder.svg folder-open.svg user-home.svg user-desktop.svg \
            folder-documents.svg folder-download.svg folder-music.svg \
            folder-pictures.svg folder-videos.svg; do
    if [ -f "$SOURCE_ICON_DIR/48x48/places/$icon" ]; then
        modify_svg "$SOURCE_ICON_DIR/48x48/places/$icon" \
                   "$DEST_ICON_DIR/scalable/places/$icon"
        echo "  ✓ $icon"
    fi
done

# Core apps
for icon in utilities-terminal.svg system-file-manager.svg; do
    if [ -f "$SOURCE_ICON_DIR/48x48/apps/$icon" ]; then
        modify_svg "$SOURCE_ICON_DIR/48x48/apps/$icon" \
                   "$DEST_ICON_DIR/scalable/apps/$icon"
        echo "  ✓ $icon"
    fi
done

echo "✓ Icon modification complete!"
echo "Modified icons saved to: $DEST_ICON_DIR"
```

---

## Progress Tracking

**HIGH PRIORITY**: 0/16 completed  
**MEDIUM PRIORITY**: 0/30 completed  
**LOW PRIORITY**: 0/22 completed  
**OPTIONAL**: 0/30 completed  

**TOTAL**: 0/98 icons

---

## Notes

1. **Start with HIGH PRIORITY** - These 16 icons give 80% of the visual impact
2. **Terminal icon** should be extra bright (#00ff41) for maximum visibility
3. **Folder icons** are seen constantly in Thunar file manager
4. After modifying, copy to all three editions (lite, gold, server)
5. Test in live environment to verify colors look good
6. Panel icons (24x24) may need different treatment than larger icons
7. Consider adding glow effect to terminal icon for extra flair

## Quick Start

To get 80% of the visual impact with minimal work:
1. Modify the 7 HIGH PRIORITY core icons (folders + terminal + file manager + menu)
2. Test in VM
3. Add more as time permits

The theme will inherit all other icons from Papirus-Dark automatically!
