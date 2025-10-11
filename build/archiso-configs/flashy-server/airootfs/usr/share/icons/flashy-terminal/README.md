# Flashy Terminal Icon Theme

A custom icon theme for Flashy OS based on Papirus-Dark with terminal green accents.

## Overview
This theme modifies Papirus-Dark icons to match the Fallout terminal aesthetic:
- Base: Papirus-Dark
- Accent color: #00ff41 (terminal green)
- Optional: CRT-style glow effects
- Style: Minimal modifications to maintain consistency

## Installation
The theme inherits from Papirus-Dark, so only modified icons need to be included.

### Structure
```
/usr/share/icons/flashy-terminal/
├── index.theme
├── 16x16/
├── 22x22/
├── 24x24/
├── 32x32/
├── 48x48/
├── 64x64/
└── scalable/
```

## Key Icons to Modify

### Priority 1 (Most Visible)
- **Folder icons**: Add green accent/glow
  - `places/folder.svg`
  - `places/folder-open.svg`
  - `places/user-home.svg`
  - `places/user-desktop.svg`

- **Application launcher**: 
  - `places/start-here.svg` (XFCE menu)
  - `apps/xfce4-panel-menu.svg`

- **Terminal icon**:
  - `apps/utilities-terminal.svg` (bright green)

### Priority 2 (Common Apps)
- **File manager**: `apps/system-file-manager.svg`
- **Web browser**: `apps/web-browser.svg`
- **Text editor**: `apps/accessories-text-editor.svg`
- **Settings**: `categories/preferences-system.svg`

### Priority 3 (System Tray)
- **Network**: `panel/network-*.svg` (add green indicator)
- **Volume**: `panel/audio-*.svg`
- **Battery**: `panel/battery-*.svg` (green charge indicator)

## Modification Technique

### SVG Color Replacement
```bash
# Replace accent colors in SVG files
sed -i 's/#5294e2/#00ff41/g' icon.svg  # Replace blue with green
sed -i 's/#4877b1/#007722/g' icon.svg  # Replace dark blue with dim green
```

### Adding Glow Effect
Add filter to SVG:
```xml
<defs>
  <filter id="glow">
    <feGaussianBlur stdDeviation="2" result="coloredBlur"/>
    <feMerge>
      <feMergeNode in="coloredBlur"/>
      <feMergeNode in="SourceGraphic"/>
    </feMerge>
  </filter>
</defs>
```

Apply to elements:
```xml
<path fill="#00ff41" filter="url(#glow)" ... />
```

## Index Theme File

Create `/usr/share/icons/flashy-terminal/index.theme`:
```ini
[Icon Theme]
Name=Flashy Terminal
Comment=Fallout-style terminal icons for Flashy OS
Inherits=Papirus-Dark,hicolor
Example=folder

# Directories
Directories=16x16/places,22x22/places,24x24/places,32x32/places,48x48/places,scalable/places

[16x16/places]
Size=16
Context=Places
Type=Fixed

[22x22/places]
Size=22
Context=Places
Type=Fixed

[24x24/places]
Size=24
Context=Places
Type=Fixed

[32x32/places]
Size=32
Context=Places
Type=Fixed

[48x48/places]
Size=48
Context=Places
Type=Fixed

[scalable/places]
Size=64
Context=Places
Type=Scalable
MinSize=16
MaxSize=512
```

## Quick Start Script

```bash
#!/bin/bash
# Script to create Flashy Terminal icon theme

THEME_DIR="/usr/share/icons/flashy-terminal"
PAPIRUS="/usr/share/icons/Papirus-Dark"

# Create directories
mkdir -p "$THEME_DIR"/{16x16,22x22,24x24,32x32,48x48,scalable}/{places,apps,panel}

# Copy and modify key folder icons
for size in 16x16 22x22 24x24 32x32 48x48; do
    cp "$PAPIRUS/$size/places/folder.svg" "$THEME_DIR/$size/places/"
    # Add green tint
    sed -i 's/#5c616c/#00ff41/g' "$THEME_DIR/$size/places/folder.svg"
done

# Copy terminal icon and make it bright green
cp "$PAPIRUS/48x48/apps/utilities-terminal.svg" "$THEME_DIR/48x48/apps/"
sed -i 's/#[0-9a-fA-F]\{6\}/#00ff41/g' "$THEME_DIR/48x48/apps/utilities-terminal.svg"

# Create index.theme
cat > "$THEME_DIR/index.theme" << 'EOF'
[Icon Theme]
Name=Flashy Terminal
Comment=Terminal green icon theme for Flashy OS
Inherits=Papirus-Dark,hicolor
EOF

# Update icon cache
gtk-update-icon-cache -f "$THEME_DIR"
```

## Notes
- Full icon theme creation requires SVG editing skills
- Papirus has 4000+ icons - modify only the most visible ones
- Test theme by setting in GTK settings: `gtk-icon-theme-name=flashy-terminal`
- For production: Use Inkscape or GIMP to batch process icons
- Alternative: Use imagemagick to add green tint filter to PNGs

## Current Status
**Placeholder**: Theme structure created, awaiting icon modifications.
Users will see Papirus-Dark icons until custom icons are added.
