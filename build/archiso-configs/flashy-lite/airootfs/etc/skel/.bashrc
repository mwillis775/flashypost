# Flashy OS - Bash Configuration
# Green phosphor terminal aesthetic

# Colors
GREEN='\[\033[0;32m\]'
AMBER='\[\033[0;33m\]'
CYAN='\[\033[0;36m\]'
RESET='\[\033[0m\]'

# Prompt: [flashy@wasteland ~]$
PS1="${GREEN}[flashy@wasteland ${CYAN}\W${GREEN}]\$${RESET} "

# Welcome message on first login
if [ -f ~/.flashy_first_run ]; then
    :
else
    flashy-welcome
    touch ~/.flashy_first_run
fi

# Aliases
alias ls='ls --color=auto'
alias ll='ls -lah'
alias grep='grep --color=auto'
alias flashy='flashy-welcome'

# Enable bash completion
if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
fi
