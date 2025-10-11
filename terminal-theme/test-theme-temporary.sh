#!/bin/bash
# Test Flashy Terminal Theme temporarily without committing to it
# This creates a temporary theme that only lasts for this terminal session

echo "╔═══════════════════════════════════════════╗"
echo "║   FLASHY TERMINAL THEME - TEST MODE      ║"
echo "║   (Temporary - won't modify your files)  ║"
echo "╚═══════════════════════════════════════════╝"
echo ""

# Colors for the theme
FLASHY_GREEN='\033[1;32m'
FLASHY_AMBER='\033[1;33m'
FLASHY_CYAN='\033[1;36m'
FLASHY_DIM='\033[2;32m'
FLASHY_RESET='\033[0m'

# Set terminal colors (ANSI escape sequences)
echo -ne "\033]10;#00cc33\007"  # Foreground (green)
echo -ne "\033]11;#000000\007"  # Background (OLED black - true black)
echo -ne "\033]12;#00ff41\007"  # Cursor (bright green)

# Export the Fallout-style prompt for this session only
export PS1="${FLASHY_GREEN}[${FLASHY_AMBER}\u${FLASHY_GREEN}@${FLASHY_CYAN}\h ${FLASHY_AMBER}\W${FLASHY_GREEN}]\$${FLASHY_RESET} "

# Show banner
cat << 'BANNER'

    ███████╗██╗      █████╗ ███████╗██╗  ██╗██╗   ██╗
    ██╔════╝██║     ██╔══██╗██╔════╝██║  ██║╚██╗ ██╔╝
    █████╗  ██║     ███████║███████╗███████║ ╚████╔╝ 
    ██╔══╝  ██║     ██╔══██║╚════██║██╔══██║  ╚██╔╝  
    ██║     ███████╗██║  ██║███████║██║  ██║   ██║   
    ╚═╝     ╚══════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝   ╚═╝   
    
    ╔═══════════════════════════════════════════╗
    ║    WELCOME TO THE DIGITAL WASTELAND      ║
    ║         Flashy OS Terminal v1.0          ║
    ╚═══════════════════════════════════════════╝

BANNER

echo -e "${FLASHY_DIM}[Terminal Status]${FLASHY_RESET}"
echo -e "${FLASHY_DIM}  Uptime: $(uptime -p 2>/dev/null || echo "Unknown")${FLASHY_RESET}"
echo -e "${FLASHY_DIM}  User: $USER@$(hostname)${FLASHY_RESET}"
echo -e "${FLASHY_DIM}  Shell: $SHELL${FLASHY_RESET}"
echo ""
echo -e "${FLASHY_GREEN}[◉◉] Flashy:${FLASHY_RESET} \"Theme activated! This is just a preview.\""
echo -e "${FLASHY_DIM}             When you close this terminal, everything goes back to normal.${FLASHY_RESET}"
echo ""

# Create temporary aliases for this session
alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias neo='neofetch 2>/dev/null || echo "Install neofetch to see system info!"'
alias vault='echo "🔒 Vault-Tec Systems Online - All systems nominal"'
alias flashy='echo "[◉◉] Flashy: \"You called?\""'
alias theme-off='echo "Restoring terminal..." && unset PS1 && exec bash'

echo -e "${FLASHY_AMBER}Try these commands:${FLASHY_RESET}"
echo -e "  ${FLASHY_GREEN}ls${FLASHY_RESET}       - List files with color"
echo -e "  ${FLASHY_GREEN}ll${FLASHY_RESET}       - Detailed file list"
echo -e "  ${FLASHY_GREEN}vault${FLASHY_RESET}    - Check Vault-Tec systems"
echo -e "  ${FLASHY_GREEN}flashy${FLASHY_RESET}   - Talk to Flashy"
echo -e "  ${FLASHY_GREEN}[as]${FLASHY_RESET}     - Launch screensaver (if in repo dir)"
echo -e "  ${FLASHY_GREEN}theme-off${FLASHY_RESET} - Restore normal terminal"
echo ""
echo -e "${FLASHY_DIM}To exit test mode: just type 'exit' or close this terminal${FLASHY_RESET}"
echo ""

# Start a new bash session with this theme
# When you exit, you'll be back to normal
exec bash --norc --noprofile -i
