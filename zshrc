[[ ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

source ~/.commonprofile
source ~/.functions

[[ -f ~/.zsh-completion ]] && source ~/.zsh-completion
