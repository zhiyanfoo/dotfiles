[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

source ~/.commonprofile
source ~/.functions

fpath=(~/.zsh-completion $fpath)

# fzf
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
command -v fzf >/dev/null && eval "$(fzf --zsh)"

# Initialize zsh completion (must run after fpath additions from brew, etc.)
autoload -Uz compinit && compinit

PROMPT='> '

alias vim="nvim"
