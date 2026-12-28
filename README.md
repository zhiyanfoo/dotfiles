# Personal dotfiles

Clone into `~/dotfiles`. Use `./setup` for macOS or `./setup-ubuntu` for Ubuntu.
Both scripts install packages and link configuration files.

Run `./install-shell` to install only the Bash and Zsh entry files after linking
`~/.commonprofile`, `~/.aliases` and `~/.functions`. It converts existing links
to this checkout into regular files so installers can append settings locally.
It preserves existing regular files.

## Optional local configuration

Keep local files outside this checkout. To share settings across selected
machines, link `~/.config/dotfiles/local` to a separate directory. All of
its files are optional.

| File | When it runs |
| --- | --- |
| `aliases` | After common aliases, before `~/.aliases.local` |
| `env.zsh` | Before Zsh initializes completion |
| `zshrc` | After `~/.zshrc.local` |
| `bash_profile` | After `~/.bash_profile.local` |
| `nvim.lua` | After Neovim loads its base mappings and tools |
| `tmux.conf` | At the end of the tmux configuration |

Set `@screen-command` in the optional tmux file to forward wheel events to
screen when that command is running. To enable it in a single pane, run
`tmux set-option -p @screen-scrollback 1`.
