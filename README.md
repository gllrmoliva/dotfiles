# My dotfiles

Requires Git, GNU Stow, and `jq`. If you don't have a checkout yet, run `git clone https://github.com/gllrmoliva/dotfiles.git ~/dotfiles`.

## Restore

```bash
cd ~/dotfiles
./setup/bootstrap.sh --check
./setup/bootstrap.sh --apply
```

`--check` previews the install without writing anything. `--apply` initializes
missing submodules, installs the links, installs Zsh, Oh My Zsh, and Powerlevel10k
if missing, and makes Zsh your login shell. Run it from a terminal as your own
user (not with `sudo`); the package manager or `chsh` may ask for your password.
Log out and back in if your login shell changed.

On Omarchy, `--apply` also sets desktop defaults. `--apply --skip-desktop` leaves
file associations and the default editor alone; Zsh is still set up. The
installer backs up byte-identical files and recognized stock configs under
`${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/`. If Stow reports other conflicts,
back up or merge those files before trying again.

`~/.config/omarchy` stays a real directory. Only the owned static files, plugins,
and theme are linked. `shell.json`, `shell.toml` (including shell text size),
and the selected agent/dictation defaults are seeded as local files, so later
changes from the desktop don't write into the
checkout. To save the current bar layout, copy `~/.config/omarchy/shell.json`
to `.config/omarchy/shell.json` in this repository and commit it. To restore
the last committed layout, run:

```bash
bash ~/dotfiles/setup/restore-omarchy-bar.sh
```

This backs up the current shell configuration under `~/.local/state/dotfiles/`
(or `$XDG_STATE_HOME/dotfiles/`) before restoring it. It restores all shell
settings in that file, including dock and idle settings, not only the bar.
The installer also migrates an older install that used plain `stow .`.

The canonical wallpapers are in
`.config/omarchy/themes/gllrm-custom/backgrounds/`. `~/backgrounds` provides
compatibility links to the same files. Hyprland uses Omarchy's per-monitor
workspaces: each screen gets slots 1–10, and occupied external workspaces move
to the remaining display on unplug and return on reconnect.

## Desktop defaults

After installing Neovim, Okular, LibreOffice, 7-Zip, and `less`, run:

```bash
bash ~/dotfiles/setup/default-apps.sh
```

This sets Neovim as Omarchy's editor, applies the file associations in
`setup/file-defaults.list`, and installs a terminal launcher that lists archive
contents without extracting them. It skips missing apps and leaves browser and
email defaults alone. Run it again after installing any skipped apps.

Zsh prefers Powerlevel10k when installed as an Oh My Zsh theme and reads
`~/.p10k.zsh` if present. Run `p10k configure` to create a custom config.
Bash and the Zsh fallback use the tracked `~/.config/starship.toml`.
Git identity and credentials stay local. Put shell secrets in `~/.zsh_secrets`,
not the repository.

Neovim follows the active Omarchy theme when available and falls back to
`habamax` otherwise. The Superwhisper tray widget is included in the initial
bar config only when its plugin is installed. If you install Superwhisper later,
rerun bootstrap to link the plugin, then run
`omarchy bar put superwhisper.panel --section tray` to add it to your existing bar.
