# My dotfiles
This directory contrains the dotfiles for my system

## Requirements
Ensure you have the following installed on your system

- Git
- Stow

## Installation
1. Create the file `.zsh_secrets` and add the global variables.

2. Check out the dotfiles repo in your $HOME directory using git

```bash
git clone https://github.com/gllrmoliva/dotfiles.git
cd dotfiles
git submodule update --init -- .config/omarchy/plugins/io.github.mattwolfgang.clock
```

The clock uses the pinned submodule revision. The custom agents widget ships in
the dotfiles and uses the installed Omarchy shell and its agent usage service.

3. Use GNU Stow to create symlinks. Create Herdr's directory first so Stow
   links `config.toml` without sending sockets, logs, and session state into the
   repository.

```bash
mkdir -p ~/.config/herdr
stow .
```
