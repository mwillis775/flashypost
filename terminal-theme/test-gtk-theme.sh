#!/bin/bash
# Test Flashy GTK Theme - Temporary installation you can easily remove
# This lets you preview the full system theme before committing

echo "╔═══════════════════════════════════════════╗"
echo "║   FLASHY GTK THEME - TEST MODE           ║"
echo "║   (Easy to remove, won't mess up system) ║"
echo "╚═══════════════════════════════════════════╝"
echo ""

THEME_NAME="Flashy-Fallout-TEST"
THEME_DIR="$HOME/.themes/$THEME_NAME"
BACKUP_DIR="$HOME/.flashy-theme-backup"

# Create backup directory
mkdir -p "$BACKUP_DIR"

echo "[1/5] Creating test theme files..."

# Create theme directories
mkdir -p "$THEME_DIR"/{gtk-3.0,gtk-4.0}

# ========================================
# GTK3 Theme - Simplified for testing
# ========================================

cat > "$THEME_DIR/gtk-3.0/gtk.css" << 'EOF'
/* Flashy OS - TEST Theme */

@define-color flashy_green #00ff41;
@define-color flashy_bg #001100;
@define-color flashy_text #00cc33;
@define-color flashy_dim #008822;
@define-color flashy_dark #000800;
@define-color flashy_border #004400;

/* Window background */
window {
    background-color: @flashy_bg;
    color: @flashy_text;
}

/* Minimize titlebars */
headerbar {
    min-height: 32px;
    background-color: @flashy_dark;
    border-bottom: 2px solid @flashy_green;
    color: @flashy_text;
}

headerbar button {
    background-color: @flashy_dark;
    color: @flashy_green;
    border: 1px solid @flashy_border;
}

/* Thin green scrollbars */
scrollbar {
    background-color: @flashy_dark;
    border: 1px solid @flashy_border;
}

scrollbar slider {
    min-width: 10px;
    min-height: 10px;
    background-color: @flashy_dim;
    border: 1px solid @flashy_green;
    border-radius: 0px;
}

scrollbar slider:hover {
    background-color: @flashy_text;
}

scrollbar slider:active {
    background-color: @flashy_green;
}

/* Hide scrollbar buttons */
scrollbar button {
    min-width: 0;
    min-height: 0;
    opacity: 0;
}

/* Nautilus sidebar */
.sidebar {
    background-color: @flashy_dark;
    color: @flashy_text;
    border-right: 1px solid @flashy_border;
}

/* File lists */
treeview {
    background-color: @flashy_bg;
    color: @flashy_text;
}

treeview:selected {
    background-color: @flashy_dim;
    color: @flashy_green;
}

/* Selections */
*:selected {
    background-color: @flashy_dim;
    color: @flashy_green;
}

/* Buttons */
button {
    background-color: @flashy_dark;
    color: @flashy_text;
    border: 1px solid @flashy_border;
    border-radius: 0px;
}

button:hover {
    border-color: @flashy_green;
}

/* Text entries */
entry {
    background-color: @flashy_dark;
    color: @flashy_text;
    border: 1px solid @flashy_border;
}

entry:focus {
    border-color: @flashy_green;
}

/* Window edges - green glow */
window {
    border: 1px solid @flashy_green;
}
EOF

cat > "$THEME_DIR/gtk-4.0/gtk.css" << 'EOF'
/* GTK4 version - same colors */
@define-color flashy_green #00ff41;
@define-color flashy_bg #001100;
@define-color flashy_text #00cc33;
@define-color flashy_dim #008822;
@define-color flashy_dark #000800;

window {
    background-color: @flashy_bg;
    color: @flashy_text;
    border: 1px solid @flashy_green;
}

scrollbar slider {
    background-color: @flashy_dim;
    border: 1px solid @flashy_green;
}
EOF

echo "✓ Theme files created"

# ========================================
# Backup Current Settings
# ========================================

echo "[2/5] Backing up current theme settings..."

# Backup gsettings
if command -v gsettings &> /dev/null; then
    gsettings get org.gnome.desktop.interface gtk-theme > "$BACKUP_DIR/gtk-theme.txt"
    gsettings get org.gnome.desktop.wm.preferences theme > "$BACKUP_DIR/wm-theme.txt"
    echo "✓ Current GNOME settings backed up"
fi

# Backup GTK3 config if it exists
if [ -f "$HOME/.config/gtk-3.0/settings.ini" ]; then
    cp "$HOME/.config/gtk-3.0/settings.ini" "$BACKUP_DIR/settings.ini.backup"
    echo "✓ GTK3 settings backed up"
fi

# ========================================
# Apply Test Theme
# ========================================

echo "[3/5] Applying test theme..."

if command -v gsettings &> /dev/null; then
    gsettings set org.gnome.desktop.interface gtk-theme "$THEME_NAME"
    gsettings set org.gnome.desktop.wm.preferences theme "$THEME_NAME"
    echo "✓ Theme applied via gsettings"
fi

# Update GTK3 settings
mkdir -p "$HOME/.config/gtk-3.0"
cat > "$HOME/.config/gtk-3.0/settings.ini" << EOF
[Settings]
gtk-theme-name=$THEME_NAME
gtk-application-prefer-dark-theme=1
EOF

echo "✓ GTK3 settings updated"

# ========================================
# Restart Applications
# ========================================

echo "[4/5] Restarting applications to apply theme..."

# Restart Nautilus if running
if pgrep -x "nautilus" > /dev/null; then
    nautilus -q 2>/dev/null
    sleep 1
    echo "✓ Nautilus restarted"
fi

# ========================================
# Create Restore Script
# ========================================

echo "[5/5] Creating restore script..."

cat > "$BACKUP_DIR/restore-original-theme.sh" << 'RESTORE_SCRIPT'
#!/bin/bash
echo "Restoring original theme..."

BACKUP_DIR="$HOME/.flashy-theme-backup"

# Restore gsettings
if [ -f "$BACKUP_DIR/gtk-theme.txt" ]; then
    ORIGINAL_THEME=$(cat "$BACKUP_DIR/gtk-theme.txt" | tr -d "'")
    gsettings set org.gnome.desktop.interface gtk-theme "$ORIGINAL_THEME"
    echo "✓ GTK theme restored to: $ORIGINAL_THEME"
fi

if [ -f "$BACKUP_DIR/wm-theme.txt" ]; then
    ORIGINAL_WM=$(cat "$BACKUP_DIR/wm-theme.txt" | tr -d "'")
    gsettings set org.gnome.desktop.wm.preferences theme "$ORIGINAL_WM"
    echo "✓ WM theme restored to: $ORIGINAL_WM"
fi

# Restore GTK3 settings
if [ -f "$BACKUP_DIR/settings.ini.backup" ]; then
    cp "$BACKUP_DIR/settings.ini.backup" "$HOME/.config/gtk-3.0/settings.ini"
    echo "✓ GTK3 settings restored"
fi

# Restart Nautilus
if pgrep -x "nautilus" > /dev/null; then
    nautilus -q 2>/dev/null
    sleep 1
fi

echo ""
echo "Original theme restored! You can close this window."
echo "To remove backup files: rm -rf ~/.flashy-theme-backup ~/.themes/Flashy-Fallout-TEST"
RESTORE_SCRIPT

chmod +x "$BACKUP_DIR/restore-original-theme.sh"

echo "✓ Restore script created at: $BACKUP_DIR/restore-original-theme.sh"

# ========================================
# Done!
# ========================================

echo ""
echo "╔═══════════════════════════════════════════╗"
echo "║   TEST THEME APPLIED! 🎨                 ║"
echo "╚═══════════════════════════════════════════╝"
echo ""
echo "What changed:"
echo "  • Window backgrounds → Dark green (#001100)"
echo "  • Text → Green (#00cc33)"
echo "  • Scrollbars → Thin green bars"
echo "  • Window borders → Green edges"
echo "  • Nautilus sidebar → Dark themed"
echo ""
echo "Look around at:"
echo "  • Nautilus file manager"
echo "  • System settings"
echo "  • Any GTK apps"
echo ""
echo "TO RESTORE YOUR ORIGINAL THEME:"
echo "  $BACKUP_DIR/restore-original-theme.sh"
echo ""
echo "Or manually:"
echo "  gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita'"
echo ""
echo "[◉◉] Flashy: \"Test it out! If you hate it, just run the restore script!\""
echo ""
