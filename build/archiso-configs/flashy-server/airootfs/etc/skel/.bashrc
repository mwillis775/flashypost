# Flashy OS Server - Bash Configuration

# Colors
GREEN='\[\033[0;32m\]'
AMBER='\[\033[0;33m\]'
CYAN='\[\033[0;36m\]'
RESET='\[\033[0m\]'

# Server prompt
PS1="${GREEN}[flashy-server ${CYAN}\W${GREEN}]\$${RESET} "

# Aliases
alias ls='ls --color=auto'
alias ll='ls -lah'
alias dps='docker ps'
alias dc='docker-compose'
alias logs='journalctl -xe'

# Enable bash completion
if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
fi
