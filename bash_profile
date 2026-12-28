source ~/.commonprofile
export PATH="$HOME/.elan/bin:$PATH"

if [ -r "$HOME/.bash_profile.local" ]; then source "$HOME/.bash_profile.local"; fi
if [ -r "$HOME/.config/dotfiles/local/bash_profile" ]; then
    source "$HOME/.config/dotfiles/local/bash_profile"
fi
