# My dotfiles

Requires Git and GNU Stow. If you don't have a checkout yet, run `git clone https://github.com/gllrmoliva/dotfiles.git ~/dotfiles`.

## Stow

```bash
cd ~/dotfiles &&
git submodule update --init &&
mkdir -p ~/.config/herdr ~/.pi/agent &&
stow .
```

Put local secrets in `~/.zsh_secrets`, not the repository.
