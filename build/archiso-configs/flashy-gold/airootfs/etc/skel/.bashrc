# Flashy OS Gold - Bash Configuration
# Full-featured environment

# Colors
GREEN='\[\033[0;32m\]'
AMBER='\[\033[0;33m\]'
CYAN='\[\033[0;36m\]'
MAGENTA='\[\033[0;35m\]'
RESET='\[\033[0m\]'

# Fancy prompt
PS1="${GREEN}[${MAGENTA}flashy-gold${GREEN}@${CYAN}\h ${AMBER}\W${GREEN}]\$${RESET} "

# Welcome message
if [ -f ~/.flashy_first_run ]; then
    :
else
    flashy-welcome 2>/dev/null || true
    touch ~/.flashy_first_run
fi

# Aliases
alias ls='ls --color=auto'
alias ll='ls -lah'
alias la='ls -A'
alias l='ls -CF'
alias grep='grep --color=auto'
alias flashy='flashy-welcome'
alias update='sudo pacman -Syu'
alias install='sudo pacman -S'
alias search='pacman -Ss'

# Docker aliases
alias dps='docker ps'
alias dimg='docker images'
alias dc='docker-compose'

# Git aliases
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph'

# System
alias ports='netstat -tulanp'
alias meminfo='free -m -l -t'
alias cpuinfo='lscpu'

# Enable bash completion
if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
fi

# Enable git completion
if [ -f /usr/share/git/completion/git-completion.bash ]; then
    . /usr/share/git/completion/git-completion.bash
fi
