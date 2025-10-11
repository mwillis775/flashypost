#!/bin/bash
# Flashy OS - Login message

GREEN='\033[0;32m'
CYAN='\033[0;36m'
NC='\033[0m'

# Get terminal dimensions
TERM_LINES=$(tput lines 2>/dev/null || echo 24)
TERM_COLS=$(tput cols 2>/dev/null || echo 80)

# Show appropriate ASCII art based on terminal size
if [[ $TERM_LINES -ge 65 ]] && [[ $TERM_COLS -ge 80 ]]; then
    # Show full 58-line version
    if [[ -f "/usr/share/flashy/ascii-art.txt" ]]; then
        echo -e "${GREEN}"
        cat /usr/share/flashy/ascii-art.txt
        echo -e "${NC}"
    fi
else
    # Show compact 30-line version for smaller terminals
    if [[ -f "/usr/share/flashy/ascii-art-compact.txt" ]]; then
        echo -e "${GREEN}"
        cat /usr/share/flashy/ascii-art-compact.txt
        echo -e "${NC}"
    fi
fi

echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}           Welcome to Flashy OS Server Edition${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo "  Headless. Secure. Ready to Serve."
echo ""
echo "  Try typing: ${GREEN}[as]${NC} for a surprise easter egg!"
echo ""
