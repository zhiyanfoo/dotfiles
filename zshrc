[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

source ~/.commonprofile
source ~/.functions

fpath=(~/.zsh-completion $fpath)

# fzf
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
command -v fzf >/dev/null && eval "$(fzf --zsh)"

# Add Lean toolchain (elan) binaries to PATH
[[ ":$PATH:" != *":$HOME/.elan/bin:"* ]] && export PATH="$HOME/.elan/bin:$PATH"

if [ -r "$HOME/.config/dotfiles/local/env.zsh" ]; then
    source "$HOME/.config/dotfiles/local/env.zsh"
fi

# Initialize zsh completion (must run after fpath additions from brew, etc.)
# Keep the dump — and compinit's atomic-write temp files — out of $HOME.
ZSH_COMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"
mkdir -p "${ZSH_COMPDUMP:h}"
autoload -Uz compinit && compinit -d "$ZSH_COMPDUMP"

PROMPT='> '
alias vim="nvim"

if [ -r "$HOME/.zshrc.local" ]; then source "$HOME/.zshrc.local"; fi
if [ -r "$HOME/.config/dotfiles/local/zshrc" ]; then
    source "$HOME/.config/dotfiles/local/zshrc"
fi
