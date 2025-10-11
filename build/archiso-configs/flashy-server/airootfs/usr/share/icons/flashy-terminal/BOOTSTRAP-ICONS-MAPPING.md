# Flashy Terminal Icon Theme - Bootstrap Icons Mapping

Using Bootstrap Icons (https://github.com/twbs/icons) for our icon theme.

## Icon Mapping: Bootstrap Icons → Linux Icon Names

This maps Bootstrap Icons to standard Linux/FreeDesktop icon naming conventions.

---

## HIGH PRIORITY Icons

### Folders
| Linux Name | Bootstrap Icon | Terminal Green Color |
|------------|----------------|---------------------|
| `folder.svg` | `folder-fill.svg` | ✅ Apply #00ff41 |
| `folder-open.svg` | `folder2-open.svg` | ✅ Apply #00ff41 |
| `user-home.svg` | `house-fill.svg` | ✅ Apply #00ff41 |

### Applications  
| Linux Name | Bootstrap Icon | Terminal Green Color |
|------------|----------------|---------------------|
| `utilities-terminal.svg` | `terminal-fill.svg` | ✅ BRIGHT #00ff41 |
| `system-file-manager.svg` | `files.svg` | ✅ Apply #00ff41 |
| `start-here.svg` | `menu-app-fill.svg` | ✅ Apply #00ff41 |
| `accessories-text-editor.svg` | `file-text-fill.svg` | ✅ Apply #007722 |

---

## MEDIUM PRIORITY Icons

### Browsers
| Linux Name | Bootstrap Icon |
|------------|----------------|
| `firefox.svg` | `browser-firefox.svg` |
| `chromium.svg` | `browser-chrome.svg` |
| `google-chrome.svg` | `browser-chrome.svg` |

### Development
| Linux Name | Bootstrap Icon |
|------------|----------------|
| `code.svg` | `code-slash.svg` |
| `visual-studio-code.svg` | `code-square.svg` |

### Settings
| Linux Name | Bootstrap Icon |
|------------|----------------|
| `preferences-system.svg` | `gear-fill.svg` |
| `system-preferences.svg` | `gear-wide-connected.svg` |

---

## Panel Icons (24x24)

### Network
| Linux Name | Bootstrap Icon |
|------------|----------------|
| `network-idle.svg` | `hdd-network.svg` |
| `network-transmit-receive.svg` | `hdd-network-fill.svg` |

### Audio
| Linux Name | Bootstrap Icon |
|------------|----------------|
| `audio-volume-high.svg` | `volume-up-fill.svg` |
| `audio-volume-medium.svg` | `volume-down-fill.svg` |
| `audio-volume-low.svg` | `volume-down.svg` |
| `audio-volume-muted.svg` | `volume-mute-fill.svg` |

### Battery
| Linux Name | Bootstrap Icon |
|------------|----------------|
| `battery-full.svg` | `battery-full.svg` |
| `battery-good.svg` | `battery-half.svg` |
| `battery-low.svg` | `battery-low.svg` |
| `battery-charging.svg` | `battery-charging.svg` |

---

## File Type Icons (mimetypes)

### Documents
| Linux Name | Bootstrap Icon |
|------------|----------------|
| `text-x-generic.svg` | `file-text.svg` |
| `application-pdf.svg` | `file-pdf-fill.svg` |
| `application-x-executable.svg` | `file-binary-fill.svg` |

### Media
| Linux Name | Bootstrap Icon |
|------------|----------------|
| `image-x-generic.svg` | `file-image-fill.svg` |
| `video-x-generic.svg` | `file-play-fill.svg` |
| `audio-x-generic.svg` | `file-music-fill.svg` |

### Programming
| Linux Name | Bootstrap Icon |
|------------|----------------|
| `text-x-script.svg` | `file-code-fill.svg` |
| `text-html.svg` | `filetype-html.svg` |
| `text-x-python.svg` | `filetype-py.svg` |
| `text-javascript.svg` | `filetype-js.svg` |
| `text-css.svg` | `filetype-css.svg` |

### Archives
| Linux Name | Bootstrap Icon |
|------------|----------------|
| `package-x-generic.svg` | `file-zip-fill.svg` |

---

## Color Application Strategy

### Method 1: Fill Color Replacement
```bash
# Replace all fill colors with terminal green
sed -i 's/fill="[^"]*"/fill="#00ff41"/g' icon.svg
```

### Method 2: Stroke Color (for outlined icons)
```bash
# For non-fill versions, change stroke
sed -i 's/stroke="[^"]*"/stroke="#00ff41"/g' icon.svg
sed -i 's/fill="none"/fill="none"/g' icon.svg  # Keep transparent
```

### Method 3: Add Green Glow Filter
```xml
<defs>
  <filter id="terminal-glow">
    <feGaussianBlur stdDeviation="2" result="coloredBlur"/>
    <feMerge>
      <feMergeNode in="coloredBlur"/>
      <feMergeNode in="SourceGraphic"/>
    </feMerge>
  </filter>
</defs>
```

---

## Installation Script

```bash
#!/bin/bash
# Copy and colorize Bootstrap Icons for Flashy Terminal theme

BOOTSTRAP_ICONS="/tmp/icons/icons"
FLASHY_ICONS="/home/michael/Flashy/build/archiso-configs/flashy-lite/airootfs/usr/share/icons/flashy-terminal"

# Create directory structure
mkdir -p "$FLASHY_ICONS"/{scalable/{places,apps,devices,mimetypes,categories},24x24/panel}

# Function to colorize icon
colorize_icon() {
    local src="$1"
    local dest="$2"
    local brightness="$3"  # "bright" or "dim"
    
    cp "$src" "$dest"
    
    if [ "$brightness" = "bright" ]; then
        # Bright terminal green
        sed -i 's/fill="[^"]*"/fill="#00ff41"/g' "$dest"
        sed -i 's/stroke="[^"]*"/stroke="#00ff41"/g' "$dest"
    else
        # Dim green
        sed -i 's/fill="[^"]*"/fill="#007722"/g' "$dest"
        sed -i 's/stroke="[^"]*"/stroke="#007722"/g' "$dest"
    fi
}

# HIGH PRIORITY: Folders (bright green)
colorize_icon "$BOOTSTRAP_ICONS/folder-fill.svg" "$FLASHY_ICONS/scalable/places/folder.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/folder2-open.svg" "$FLASHY_ICONS/scalable/places/folder-open.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/house-fill.svg" "$FLASHY_ICONS/scalable/places/user-home.svg" "bright"

# HIGH PRIORITY: Terminal (EXTRA bright)
colorize_icon "$BOOTSTRAP_ICONS/terminal-fill.svg" "$FLASHY_ICONS/scalable/apps/utilities-terminal.svg" "bright"

# HIGH PRIORITY: Apps
colorize_icon "$BOOTSTRAP_ICONS/files.svg" "$FLASHY_ICONS/scalable/apps/system-file-manager.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/menu-app-fill.svg" "$FLASHY_ICONS/scalable/places/start-here.svg" "bright"
colorize_icon "$BOOTSTRAP_ICONS/file-text-fill.svg" "$FLASHY_ICONS/scalable/apps/accessories-text-editor.svg" "dim"

# Settings
colorize_icon "$BOOTSTRAP_ICONS/gear-fill.svg" "$FLASHY_ICONS/scalable/categories/preferences-system.svg" "dim"

# Panel icons (24x24)
colorize_icon "$BOOTSTRAP_ICONS/volume-up-fill.svg" "$FLASHY_ICONS/24x24/panel/audio-volume-high.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/volume-mute-fill.svg" "$FLASHY_ICONS/24x24/panel/audio-volume-muted.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/battery-full.svg" "$FLASHY_ICONS/24x24/panel/battery-full.svg" "dim"
colorize_icon "$BOOTSTRAP_ICONS/battery-charging.svg" "$FLASHY_ICONS/24x24/panel/battery-charging.svg" "bright"

echo "✓ Bootstrap Icons installed to Flashy Terminal theme"
echo "✓ Terminal green colors applied"
```

---

## Advantages of Bootstrap Icons

1. **Consistent style** - All icons match design language
2. **MIT licensed** - Free to use and modify
3. **2000+ icons** - Comprehensive coverage
4. **Clean SVG** - Easy to colorize with sed commands
5. **Already optimized** - Small file sizes

---

## Notes

- Bootstrap Icons use consistent naming (icon-name.svg)
- Most have `-fill` variants (solid) and outline versions
- All are designed on 16x16 grid but scale perfectly
- Pure SVG with no external dependencies
- Terminal icon should use the bright green (#00ff41)
- Folder icons also bright green for visibility
- Panel icons can use dim green (#007722)
