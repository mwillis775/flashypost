#!/bin/bash
# Install Flashy GTK Theme - Complete system theme for Fallout aesthetic
# This themes window decorations, scrollbars, file manager, and all GTK apps

THEME_NAME="Flashy-Fallout"
THEME_DIR="$HOME/.themes/$THEME_NAME"
ICONS_DIR="$HOME/.icons/Flashy-Icons"

echo "╔═══════════════════════════════════════════╗"
echo "║   INSTALLING FLASHY SYSTEM THEME         ║"
echo "║   (GTK3/GTK4 + Icons + Cursors)          ║"
echo "╚═══════════════════════════════════════════╝"
echo ""

# Create theme directories
mkdir -p "$THEME_DIR"/{gtk-3.0,gtk-4.0,metacity-1,xfwm4}
mkdir -p "$ICONS_DIR"

# ========================================
# GTK3 Theme (Nautilus, most GNOME apps)
# ========================================

cat > "$THEME_DIR/gtk-3.0/gtk.css" << 'EOF'
/* Flashy OS - Fallout GTK3 Theme */
/* Removes titlebars, themes scrollbars, matches terminal aesthetic */

/* Color definitions */
@define-color flashy_green #00ff41;
@define-color flashy_bg #001100;
@define-color flashy_text #00cc33;
@define-color flashy_dim #008822;
@define-color flashy_amber #ffb000;
@define-color flashy_dark #000800;
@define-color flashy_border #004400;

/* Base window styling */
window {
    background-color: @flashy_bg;
    color: @flashy_text;
    border: 1px solid @flashy_border;
}

/* Remove/hide titlebars and headerbars */
.titlebar,
headerbar {
    min-height: 0px;
    padding: 0px;
    margin: 0px;
    border: none;
    background: none;
    box-shadow: none;
}

/* Hide window controls */
.titlebar button.titlebutton,
headerbar button.titlebutton {
    min-height: 0px;
    min-width: 0px;
    padding: 0px;
    margin: 0px;
    opacity: 0;
}

/* Nautilus specific - remove top bar */
.nautilus-window headerbar {
    min-height: 0px;
    background-color: @flashy_bg;
    border-bottom: 1px solid @flashy_green;
}

/* Nautilus sidebar */
.nautilus-window .sidebar {
    background-color: @flashy_dark;
    color: @flashy_text;
    border-right: 1px solid @flashy_border;
}

/* Scrollbars - thin green style */
scrollbar {
    background-color: @flashy_dark;
    border: 1px solid @flashy_border;
}

scrollbar slider {
    min-width: 8px;
    min-height: 8px;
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

/* Remove scrollbar buttons */
scrollbar button {
    min-width: 0px;
    min-height: 0px;
    padding: 0px;
    margin: 0px;
    border: none;
    background: none;
    opacity: 0;
}

/* Trough (scrollbar track) */
scrollbar trough {
    background-color: @flashy_dark;
    border: 1px solid @flashy_border;
}

/* All text */
label, entry, textview text {
    color: @flashy_text;
    caret-color: @flashy_green;
}

/* Selections */
*:selected, selection {
    background-color: @flashy_dim;
    color: @flashy_green;
}

/* Links */
link {
    color: @flashy_amber;
}

link:hover {
    color: @flashy_green;
}

/* Buttons */
button {
    background-color: @flashy_dark;
    color: @flashy_text;
    border: 1px solid @flashy_border;
    border-radius: 0px;
    padding: 8px 16px;
}

button:hover {
    background-color: @flashy_dim;
    border-color: @flashy_green;
}

button:active {
    background-color: @flashy_green;
    color: @flashy_bg;
}

/* Entries (text inputs) */
entry {
    background-color: @flashy_dark;
    color: @flashy_text;
    border: 1px solid @flashy_border;
    border-radius: 0px;
    padding: 8px;
}

entry:focus {
    border-color: @flashy_green;
    box-shadow: 0 0 4px @flashy_green;
}

/* Toolbars */
toolbar {
    background-color: @flashy_dark;
    border-bottom: 1px solid @flashy_border;
    padding: 4px;
}

/* Menus */
menu,
.menu {
    background-color: @flashy_bg;
    border: 1px solid @flashy_green;
    color: @flashy_text;
}

menuitem {
    padding: 8px 16px;
}

menuitem:hover {
    background-color: @flashy_dim;
    color: @flashy_green;
}

/* Tooltips */
tooltip {
    background-color: @flashy_dark;
    color: @flashy_green;
    border: 1px solid @flashy_green;
    border-radius: 0px;
}

/* Notebook (tabs) */
notebook {
    background-color: @flashy_bg;
}

notebook tab {
    background-color: @flashy_dark;
    color: @flashy_text;
    border: 1px solid @flashy_border;
    padding: 8px 16px;
}

notebook tab:checked {
    background-color: @flashy_dim;
    color: @flashy_green;
    border-bottom-color: @flashy_green;
}

/* Progress bars */
progressbar {
    color: @flashy_green;
}

progressbar trough {
    background-color: @flashy_dark;
    border: 1px solid @flashy_border;
}

progressbar progress {
    background-color: @flashy_green;
}

/* Tree views (file lists in Nautilus) */
treeview {
    background-color: @flashy_bg;
    color: @flashy_text;
}

treeview:selected {
    background-color: @flashy_dim;
    color: @flashy_green;
}

/* Sidebars */
.sidebar {
    background-color: @flashy_dark;
    border-right: 1px solid @flashy_border;
}

/* Pathbar (breadcrumb navigation) */
.path-bar button {
    background-color: @flashy_dark;
    border: 1px solid @flashy_border;
    color: @flashy_text;
}

.path-bar button:hover {
    background-color: @flashy_dim;
    color: @flashy_green;
}

/* Remove shadows and borders from main content */
.content-view {
    background-color: @flashy_bg;
}

/* Make window edges sharp and green */
window decoration {
    border: 2px solid @flashy_green;
    border-radius: 0px;
    box-shadow: 0 0 8px @flashy_green;
}
EOF

echo "✓ GTK3 theme created"

# ========================================
# GTK4 Theme (newer GNOME apps)
# ========================================

cat > "$THEME_DIR/gtk-4.0/gtk.css" << 'EOF'
/* Flashy OS - Fallout GTK4 Theme */
/* Same styling as GTK3 for consistency */

@define-color flashy_green #00ff41;
@define-color flashy_bg #001100;
@define-color flashy_text #00cc33;
@define-color flashy_dim #008822;
@define-color flashy_amber #ffb000;
@define-color flashy_dark #000800;
@define-color flashy_border #004400;

window {
    background-color: @flashy_bg;
    color: @flashy_text;
    border: 2px solid @flashy_green;
}

headerbar {
    min-height: 0px;
    background: none;
    border: none;
    box-shadow: none;
}

scrollbar {
    background-color: @flashy_dark;
}

scrollbar slider {
    min-width: 8px;
    background-color: @flashy_dim;
    border: 1px solid @flashy_green;
}

button {
    background-color: @flashy_dark;
    color: @flashy_text;
    border: 1px solid @flashy_border;
    border-radius: 0px;
}

button:hover {
    border-color: @flashy_green;
}

entry {
    background-color: @flashy_dark;
    color: @flashy_text;
    border: 1px solid @flashy_border;
}
EOF

echo "✓ GTK4 theme created"

# ========================================
# Metacity Theme (Window Manager)
# ========================================

cat > "$THEME_DIR/metacity-1/metacity-theme-3.xml" << 'EOF'
<?xml version="1.0"?>
<metacity_theme>
<info>
  <name>Flashy-Fallout</name>
  <author>Flashy OS</author>
  <date>2025</date>
  <description>Fallout-themed window decorations</description>
</info>

<frame_geometry name="normal">
  <distance name="left_width" value="2"/>
  <distance name="right_width" value="2"/>
  <distance name="bottom_height" value="2"/>
  <distance name="title_vertical_pad" value="0"/>
  <border name="title_border" left="0" right="0" top="0" bottom="0"/>
  <border name="button_border" left="0" right="0" top="0" bottom="0"/>
</frame_geometry>

<draw_ops name="entire_background">
  <rectangle color="#001100" x="0" y="0" width="width" height="height" filled="true"/>
  <rectangle color="#00ff41" x="0" y="0" width="width" height="height" filled="false"/>
</draw_ops>

<frame_style name="normal" geometry="normal">
  <piece position="entire_background">
    <draw_ops>
      <include name="entire_background"/>
    </draw_ops>
  </piece>
</frame_style>

<frame_style_set name="normal">
  <frame focus="yes" state="normal" style="normal"/>
  <frame focus="no" state="normal" style="normal"/>
</frame_style_set>

<window type="normal" style_set="normal"/>
</metacity_theme>
EOF

echo "✓ Metacity theme created"

# ========================================
# Settings Configuration
# ========================================

cat > "$THEME_DIR/index.theme" << EOF
[Desktop Entry]
Type=X-GNOME-Metatheme
Name=$THEME_NAME
Comment=Fallout-inspired theme for Flashy OS
Encoding=UTF-8

[X-GNOME-Metatheme]
GtkTheme=$THEME_NAME
MetacityTheme=$THEME_NAME
IconTheme=Flashy-Icons
EOF

echo "✓ Theme metadata created"

# ========================================
# Apply Theme
# ========================================

echo ""
echo "Applying theme..."

# For GNOME/GTK
if command -v gsettings &> /dev/null; then
    gsettings set org.gnome.desktop.interface gtk-theme "$THEME_NAME"
    gsettings set org.gnome.desktop.wm.preferences theme "$THEME_NAME"
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    echo "✓ Applied via gsettings (GNOME)"
fi

# For XFCE
if [ -f "$HOME/.config/xfce4/xfconf/xfce-perchannel-xml/xsettings.xml" ]; then
    xfconf-query -c xsettings -p /Net/ThemeName -s "$THEME_NAME" 2>/dev/null
    echo "✓ Applied via xfconf (XFCE)"
fi

# Create GTK3 settings file
mkdir -p "$HOME/.config/gtk-3.0"
cat > "$HOME/.config/gtk-3.0/settings.ini" << EOF
[Settings]
gtk-theme-name=$THEME_NAME
gtk-application-prefer-dark-theme=1
gtk-enable-animations=true
EOF

echo "✓ GTK3 settings configured"

# ========================================
# Nautilus Specific Tweaks
# ========================================

cat > "$HOME/.config/gtk-3.0/gtk.css" << 'EOF'
/* Flashy OS - Nautilus specific overrides */

/* Force remove Nautilus headerbar */
.nautilus-window headerbar {
    min-height: 0px;
    padding: 0px;
    margin: 0px;
    background: transparent;
}

/* Hide Nautilus titlebar buttons completely */
.nautilus-window headerbar button {
    opacity: 0;
    min-height: 0px;
    min-width: 0px;
}

/* Make Nautilus sidebar match theme */
.nautilus-window .sidebar {
    background-color: #000800;
    color: #00cc33;
}

/* Nautilus file list */
.nautilus-list-view {
    background-color: #001100;
    color: #00cc33;
}

/* Remove shadows */
.nautilus-window {
    box-shadow: none;
}
EOF

echo "✓ Nautilus overrides applied"

# ========================================
# Restart File Manager
# ========================================

echo ""
echo "Restarting file manager to apply changes..."

if pgrep -x "nautilus" > /dev/null; then
    nautilus -q 2>/dev/null
    echo "✓ Nautilus restarted"
fi

if pgrep -x "thunar" > /dev/null; then
    thunar -q 2>/dev/null
    echo "✓ Thunar restarted"
fi

# ========================================
# Done!
# ========================================

echo ""
echo "╔═══════════════════════════════════════════╗"
echo "║   FLASHY SYSTEM THEME INSTALLED! 🎨      ║"
echo "╚═══════════════════════════════════════════╝"
echo ""
echo "What was themed:"
echo "  ✓ Window decorations (green borders)"
echo "  ✓ Scrollbars (thin, green, minimal)"
echo "  ✓ Titlebars (removed/minimized)"
echo "  ✓ Nautilus file manager"
echo "  ✓ All GTK3/GTK4 applications"
echo ""
echo "Theme location: $THEME_DIR"
echo ""
echo "To revert:"
echo "  gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita'"
echo "  rm -rf '$THEME_DIR'"
echo "  rm '$HOME/.config/gtk-3.0/gtk.css'"
echo ""
echo "[◉◉] Flashy: \"Everything's matching now! Green as the wasteland!\""
echo ""
