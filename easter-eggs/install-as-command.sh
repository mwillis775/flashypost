#!/bin/bash#!/bin/bash

## install-as-command.sh - Install the secret [as] sleep command

# Install [as] command to user's local bin

# This is the easter egg screensaver commandINSTALL_DIR="/usr/local/bin"

#FLASHY_DIR="/home/michael/Flashy"



set -eecho "Installing Flashy OS Easter Egg: [as] Sleep Command"

echo "=================================================="

GREEN='\033[0;32m'

AMBER='\033[0;33m'# Make scripts executable

NC='\033[0m'chmod +x "${FLASHY_DIR}/easter-eggs/as-sleep-command.sh"

chmod +x "${FLASHY_DIR}/easter-eggs/steam-screensaver.sh"

echo -e "${GREEN}"

cat << "EOF"# Create the [as] command wrapper

     ┌──────────────┐cat > "${INSTALL_DIR}/as" << 'EOF'

     │   [◉◉]       │#!/bin/bash

     │    │╲╱│      │# Secret [as] command - calls the easter egg sleep sequence

     │   ╱│ │╲     │exec /home/michael/Flashy/easter-eggs/as-sleep-command.sh --easter-egg "$@"

     └──────────────┘EOF

EOF

echo -e "${NC}"# Make it executable

chmod +x "${INSTALL_DIR}/as"

echo -e "${GREEN}[◉◉] Flashy: \"Installing the secret [as] command...\"${NC}"

echo ""# Add to shell completion (optional)

if [[ -d "/etc/bash_completion.d" ]]; then

# Create ~/.local/bin if it doesn't exist    cat > "/etc/bash_completion.d/flashy-as" << 'EOF'

mkdir -p ~/.local/bin# Bash completion for the secret [as] command

complete -F _as_completion as

# Copy the screensaver script

cp simple-video-screensaver.sh ~/.local/bin/[as]_as_completion() {

chmod +x ~/.local/bin/[as]    # No completions - keep it mysterious!

    COMPREPLY=()

echo -e "${AMBER}[>]${NC} Installed to: ~/.local/bin/[as]"}

EOF

# Add to PATH if not already therefi

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then

    echo -e "${AMBER}[>]${NC} Adding ~/.local/bin to PATH..."echo "✓ [as] command installed successfully!"

    echo ""

    # Add to bashrcecho "Usage: Just type 'as' in your terminal and watch the magic happen!"

    if [[ -f ~/.bashrc ]]; thenecho "Note: This is a secret easter egg - don't tell everyone! 😉"

        if ! grep -q 'export PATH="$HOME/.local/bin:$PATH"' ~/.bashrc; thenecho ""

            echo '' >> ~/.bashrcecho "The steam screensaver will activate after Flashy's campfire sequence."

            echo '# Added by Flashy OS' >> ~/.bashrcecho "Press any key during the steam animation to wake up."
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
        fi
    fi
    
    # Add to zshrc if using zsh
    if [[ -f ~/.zshrc ]]; then
        if ! grep -q 'export PATH="$HOME/.local/bin:$PATH"' ~/.zshrc; then
            echo '' >> ~/.zshrc
            echo '# Added by Flashy OS' >> ~/.zshrc
            echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc
        fi
    fi
    
    echo -e "${GREEN}✓${NC} PATH updated"
else
    echo -e "${GREEN}✓${NC} ~/.local/bin already in PATH"
fi

# Check for audio file
echo ""
if [[ -f "as.mp3" ]]; then
    echo -e "${GREEN}✓${NC} Audio file found: as.mp3"
else
    echo -e "${AMBER}⚠${NC} Audio file not found: as.mp3"
    echo ""
    echo "To add relaxing audio to your [as] command:"
    echo "  1. Get a relaxing audio file (ambient, lofi, etc.)"
    echo "  2. Convert to MP3 if needed"
    echo "  3. Save as: /home/michael/Flashy/easter-eggs/as.mp3"
    echo ""
    echo "See AUDIO-SETUP.md for details and sources."
    echo ""
    echo "The command will still work without audio (video only)."
fi

echo ""
echo -e "${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║                  INSTALLATION COMPLETE                         ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${GREEN}[◉◉] Flashy: \"All set! Try the [as] command for a relaxing break.\"${NC}"
echo ""
echo "Usage:"
echo "  1. Restart your shell or run: source ~/.bashrc"
echo "  2. Type: [as]"
echo "  3. Press ANY key to exit"
echo ""
echo "What it does:"
echo "  • Mutes all currently playing audio"
echo "  • Sets volume to 25%"
echo "  • Plays relaxing audio (as.mp3) on loop"
echo "  • Shows stream video fullscreen"
echo "  • Restores everything when you exit"
echo ""
