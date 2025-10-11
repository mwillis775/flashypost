#!/bin/bash
#
# Build All Flashy OS Editions
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${GREEN}"
cat << "EOF"
     ┌──────────────┐
     │   [◉◉]       │
     │    │╲╱│      │
     │   ╱│ │╲     │
     └──────────────┘
    F L A S H Y  O S
    Building ALL Editions
EOF
echo -e "${NC}"

editions=(flashy-server flashy-lite flashy-gold)

for edition in "${editions[@]}"; do
    echo -e "\n${GREEN}[◉◉] Building $edition...${NC}\n"
    "$SCRIPT_DIR/build-iso.sh" "$edition"
    
    if [[ $? -ne 0 ]]; then
        echo -e "\n${RED}[!] Build failed for $edition${NC}"
        exit 1
    fi
done

echo -e "\n${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║              ALL EDITIONS BUILT SUCCESSFULLY                   ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}[◉◉] Flashy: \"All ISOs ready! The wasteland is yours!\"${NC}"
echo ""
