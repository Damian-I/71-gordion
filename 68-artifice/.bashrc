#
#~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Add bin to PATH
export PATH="$HOME/.local/bin:$PATH"

export EDITOR=nvim
export VISUAL=nvim
export SYSTEMD_EDITOR=nvim

# Colour enhanced
#alias ls='ls -FN --color=auto --group-directories-first'
#alias ll='ls -la'
#alias l.='ls -d .* --color=auto'
alias ls='eza --classify --group-directories-first --color=auto --icons=always'
alias lt='eza --classify --tree --group-directories-first --color=auto --icons=always'
alias ll='eza -la --classify --group-directories-first --color=auto --git'
alias l.='eza -d .* --classify --group-directories-first --color=auto'
alias grep='grep --color=auto'

# Starship prompt
eval "$(starship init bash)"

# Directories
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias mkdir='mkdir -pv'

# Human readable mount
alias mount='mount |column -t'

# Trash #MAKE A TUI
alias rrm='/bin/rm'
alias rm='trash -v'
alias rml='trash-list'
alias rme='trash-empty'
alias rmr='trash-restore'

alias h='history'
alias c='clear'

# Nvim
alias vim='nvim'
alias vi='nvim'
alias v='nvim'

# Bashrc
alias brc='nvim ~/.bashrc'
alias sbrc='source ~/.bashrc'

# Snapper

# Package/Repo
alias pacup='sudo pacman -Syu'
alias pacin='sudo pacman -S --needed'
alias pacrm='sudo pacman -Rns'
alias pacse='pacman -Ss'
alias pacor='pacman -Qdt'
alias pacsc='sudo pacman -Sc'
alias pacorm="pacrm \$(pacor | awk '{print \$1}')"

alias aurin='yay -S --needed'
alias aurup='yay -Sua'
alias aurse='yay -Ss'

alias sysup='sudo pacman -Syu && yay -Sua'

# Lazy
alias lg='lazygit'
alias ld="cd ~/docker && lazydocker"

# Zoxide
eval "$(zoxide init bash)"
alias zl='zoxide query -l -s'

bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'

# fzf: ignore Steam compatdata and other junk (find-based)
export FZF_DEFAULT_COMMAND='find . \
  -path "./.git" -prune -o \
  -path "./.steam" -prune -o \
  -path "./.cache" -prune -o \
  -type f -print'

export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

export FZF_ALT_C_COMMAND='find . \
  -path "./.git" -prune -o \
  -path "./.steam" -prune -o \
  -path "./.cache" -prune -o \
  -type d -print'
# fzf completion and bindings
eval "$(fzf --bash)"

# Shell history
shopt -s histappend
shopt -s cmdhist
HISTCONTROL=ignoreboth:erasedups

function y() {
  local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

if [ -f /usr/share/bash-completion/bash_completion ]; then
  . /usr/share/bash-completion/bash_completion
fi
