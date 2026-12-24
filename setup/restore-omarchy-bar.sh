#!/usr/bin/env bash
# Restore the committed Omarchy shell configuration, keeping a backup.
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
target="$HOME/.config/omarchy/shell.json"
backup_dir="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles"

if [[ -L $target ]]; then
  printf 'Refusing to replace symlink: %s\n' "$target" >&2
  exit 1
fi
mkdir -p -- "${target%/*}" "$backup_dir"
tmp=$(mktemp "${target}.restore.XXXXXXXX")
trap 'rm -f -- "$tmp"' EXIT
git -C "$repo" show HEAD:.config/omarchy/shell.json > "$tmp"
jq -e 'type == "object" and .version == 1' "$tmp" >/dev/null
if [[ -e $target ]]; then
  backup=$(mktemp "$backup_dir/shell.json.XXXXXXXX")
  cp -p -- "$target" "$backup"
  printf 'Backup: %s\n' "$backup"
fi
chmod 600 "$tmp"
mv -f -- "$tmp" "$target"
printf 'Restored committed Omarchy shell configuration: %s\n' "$target"
