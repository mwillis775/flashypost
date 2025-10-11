#!/bin/bash
# flashy-terminal-theme.sh - Install Fallout-themed terminal configuration

THEME_DIR="$HOME/.config/flashy-terminal"
ALACRITTY_CONFIG="$HOME/.config/alacritty/alacritty.yml"
KITTY_CONFIG="$HOME/.config/kitty/kitty.conf"

echo "Installing Flashy Terminal Theme..."

# Create theme directory
mkdir -p "$THEME_DIR"

# ========================================
# COLORS - Fallout Aesthetic
# ========================================

cat > "$THEME_DIR/colors.conf" << 'EOF'
# Flashy OS - Fallout Terminal Color Scheme
# Based on vintage CRT phosphor displays

# Primary Colors
terminal_green=#00ff41
terminal_amber=#ffb000
terminal_background=#000000
terminal_text=#00cc33
terminal_dim=#008822
terminal_cursor=#00ff41

# Status Colors
error_red=#ff0000
warning_yellow=#ffff00
success_green=#00ff00
info_cyan=#00ffff

# 16 Color Palette
color0=#000000    # Black (OLED black background)
color1=#ff0000    # Red
color2=#00ff00    # Green
color3=#ffff00    # Yellow
color4=#0088ff    # Blue
color5=#ff00ff    # Magenta
color6=#00ffff    # Cyan
color7=#00cc33    # White (terminal green)

color8=#004400    # Bright Black
color9=#ff4444    # Bright Red
color10=#00ff41   # Bright Green
color11=#ffff88   # Bright Yellow
color12=#4499ff   # Bright Blue
color13=#ff44ff   # Bright Magenta
color14=#44ffff   # Bright Cyan
color15=#00ff88   # Bright White
EOF

# ========================================
# ALACRITTY Configuration
# ========================================

mkdir -p "$(dirname "$ALACRITTY_CONFIG")"

cat > "$ALACRITTY_CONFIG" << 'EOF'
# Flashy OS Terminal - Alacritty Configuration
# Fallout-inspired retro-futuristic theme

window:
  opacity: 0.95
  padding:
    x: 10
    y: 10
  decorations: full
  title: Flashy Terminal

scrolling:
  history: 10000
  multiplier: 3

font:
  normal:
    family: Courier New
    style: Regular
  bold:
    family: Courier New
    style: Bold
  italic:
    family: Courier New
    style: Italic
  size: 12.0

# Fallout Color Scheme
colors:
  primary:
    background: '#000000'
    foreground: '#00cc33'
    dim_foreground: '#008822'
    bright_foreground: '#00ff41'

  cursor:
    text: '#001100'
    cursor: '#00ff41'

  selection:
    text: '#001100'
    background: '#00cc33'

  normal:
    black:   '#001100'
    red:     '#ff0000'
    green:   '#00ff00'
    yellow:  '#ffff00'
    blue:    '#0088ff'
    magenta: '#ff00ff'
    cyan:    '#00ffff'
    white:   '#00cc33'

  bright:
    black:   '#004400'
    red:     '#ff4444'
    green:   '#00ff41'
    yellow:  '#ffff88'
    blue:    '#4499ff'
    magenta: '#ff44ff'
    cyan:    '#44ffff'
    white:   '#00ff88'

  dim:
    black:   '#000800'
    red:     '#880000'
    green:   '#008800'
    yellow:  '#888800'
    blue:    '#004488'
    magenta: '#880088'
    cyan:    '#008888'
    white:   '#006622'

cursor:
  style:
    shape: Block
    blinking: On
  blink_interval: 750
  unfocused_hollow: true

bell:
  animation: EaseOutExpo
  duration: 0
  color: '#00ff41'

selection:
  semantic_escape_chars: ",│`|:\"' ()[]{}<>\t"
  save_to_clipboard: true

# CRT Effect (subtle scanlines)
visual_bell:
  animation: EaseOutExpo
  duration: 0
  color: '#00ff41'

mouse:
  hide_when_typing: true

# Key bindings
key_bindings:
  - { key: V,        mods: Control|Shift, action: Paste            }
  - { key: C,        mods: Control|Shift, action: Copy             }
  - { key: Plus,     mods: Control,       action: IncreaseFontSize }
  - { key: Minus,    mods: Control,       action: DecreaseFontSize }
  - { key: Key0,     mods: Control,       action: ResetFontSize    }
EOF

echo "✓ Alacritty theme installed"

# ========================================
# KITTY Configuration
# ========================================

mkdir -p "$(dirname "$KITTY_CONFIG")"

cat > "$KITTY_CONFIG" << 'EOF'
# Flashy OS Terminal - Kitty Configuration
# Fallout-inspired retro-futuristic theme

# Font Configuration
font_family      Courier New
bold_font        Courier New Bold
italic_font      Courier New Italic
font_size        12.0

# Cursor
cursor                  #00ff41
cursor_text_color       #001100
cursor_shape            block
cursor_blink_interval   0.75
cursor_stop_blinking_after 15.0

# Scrollback
scrollback_lines 10000

# Mouse
mouse_hide_wait 3.0
copy_on_select yes

# Window Layout
remember_window_size  yes
initial_window_width  1200
initial_window_height 800
window_padding_width  10
window_border_width   1pt
active_border_color   #00ff41
inactive_border_color #008822

# Tab Bar
tab_bar_edge bottom
tab_bar_style powerline
active_tab_foreground   #000000
active_tab_background   #00ff41
inactive_tab_foreground #008822
inactive_tab_background #001100

# Colors - Fallout Theme
foreground            #00cc33
background            #000000
background_opacity    1.0
selection_foreground  #000000
selection_background  #00cc33

# Black
color0   #000000
color8   #004400

# Red
color1   #ff0000
color9   #ff4444

# Green
color2   #00ff00
color10  #00ff41

# Yellow
color3   #ffff00
color11  #ffff88

# Blue
color4   #0088ff
color12  #4499ff

# Magenta
color5   #ff00ff
color13  #ff44ff

# Cyan
color6   #00ffff
color14  #44ffff

# White
color7   #00cc33
color15  #00ff88

# Bell
enable_audio_bell no
visual_bell_duration 0.0
window_alert_on_bell yes
bell_on_tab yes

# Advanced
shell .
editor .
allow_remote_control yes
clipboard_control write-clipboard write-primary
EOF

echo "✓ Kitty theme installed"

# ========================================
# BASH/ZSH Prompt Configuration
# ========================================

cat > "$THEME_DIR/prompt.sh" << 'EOF'
# Flashy OS Terminal Prompt
# Fallout-style command prompt

# Set terminal colors (like the test script does)
echo -ne "\033]10;#00cc33\007"  # Foreground (green text)
echo -ne "\033]11;#000000\007"  # Background (OLED black)
echo -ne "\033]12;#00ff41\007"  # Cursor (bright green)

# Colors for prompt
FLASHY_GREEN='\[\033[1;32m\]'
FLASHY_AMBER='\[\033[1;33m\]'
FLASHY_CYAN='\[\033[1;36m\]'
FLASHY_DIM='\[\033[2;32m\]'
FLASHY_RESET='\[\033[0m\]'

# Prompt style: [flashy@wasteland ~]$
export PS1="${FLASHY_GREEN}[${FLASHY_AMBER}\u${FLASHY_GREEN}@${FLASHY_CYAN}\h ${FLASHY_AMBER}\W${FLASHY_GREEN}]\$${FLASHY_RESET} "

# ASCII Art Banner (optional - shown on new terminal)
if [ -n "$FLASHY_SHOW_BANNER" ]; then
    cat << 'BANNER'
╔═══════════════════════════════════════════╗
║      FLASHY OS - TERMINAL INTERFACE       ║
╚═══════════════════════════════════════════╝
BANNER
fi

# Custom aliases with Fallout theme (only if commands exist)
if command -v exa &> /dev/null; then
    alias ls='exa --icons --color=always'
    alias ll='exa -la --icons --color=always'
else
    alias ls='ls --color=auto'
    alias ll='ls -lah --color=auto'
fi

if command -v bat &> /dev/null; then
    alias cat='bat --theme="TwoDark"'
fi

if command -v neofetch &> /dev/null; then
    alias neo='neofetch --ascii_distro arch_small'
fi

alias update='sudo pacman -Syu'
alias vault='echo "🔒 Vault-Tec Systems Online"'

# Show system status on terminal open (disabled by default - you have your own ASCII art)
if [ -n "$FLASHY_SHOW_STATUS" ]; then
    echo -e "${FLASHY_DIM}System Status: $(uptime -p) | Load: $(cat /proc/loadavg | awk '{print $1}')${FLASHY_RESET}"
fi
EOF

# Add to bashrc if not already there
if ! grep -q "flashy-terminal/prompt.sh" "$HOME/.bashrc" 2>/dev/null; then
    echo "" >> "$HOME/.bashrc"
    echo "# Flashy Terminal Theme" >> "$HOME/.bashrc"
    echo "# export FLASHY_SHOW_BANNER=1  # Disabled - you have your own ASCII art" >> "$HOME/.bashrc"
    echo "# export FLASHY_SHOW_STATUS=1  # Uncomment to show system status" >> "$HOME/.bashrc"
    echo "source $THEME_DIR/prompt.sh" >> "$HOME/.bashrc"
    echo "✓ Added Flashy theme to .bashrc"
fi

# Add to zshrc if it exists
if [ -f "$HOME/.zshrc" ]; then
    if ! grep -q "flashy-terminal/prompt.sh" "$HOME/.zshrc"; then
        echo "" >> "$HOME/.zshrc"
        echo "# Flashy Terminal Theme" >> "$HOME/.zshrc"
        echo "# export FLASHY_SHOW_BANNER=1  # Disabled - you have your own ASCII art" >> "$HOME/.zshrc"
        echo "# export FLASHY_SHOW_STATUS=1  # Uncomment to show system status" >> "$HOME/.zshrc"
        echo "source $THEME_DIR/prompt.sh" >> "$HOME/.zshrc"
        echo "✓ Added Flashy theme to .zshrc"
    fi
fi

echo ""
echo "╔═══════════════════════════════════════════╗"
echo "║   FLASHY TERMINAL THEME INSTALLED! 🎨    ║"
echo "╚═══════════════════════════════════════════╝"
echo ""
echo "Configured terminals:"
echo "  • Alacritty: $ALACRITTY_CONFIG"
echo "  • Kitty: $KITTY_CONFIG"
echo "  • Shell prompt: $THEME_DIR/prompt.sh"
echo ""
echo "To apply changes:"
echo "  • Restart your terminal"
echo "  • Or run: source ~/.bashrc"
echo ""
echo "Recommended fonts (install if needed):"
echo "  • Courier New"
echo "  • JetBrains Mono Nerd Font"
echo "  • Fira Code"