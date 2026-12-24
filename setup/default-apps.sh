#!/usr/bin/bash
# Apply only the defaults owned by these dotfiles. Does not install packages.
set -euo pipefail

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
bin_dir="$HOME/.local/bin"
data_home=${XDG_DATA_HOME:-$HOME/.local/share}
applications="$data_home/applications"
IFS=: read -r -a data_dirs <<< "${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
export PATH="$bin_dir:$PATH"

if ! command -v xdg-mime >/dev/null; then
  printf 'xdg-mime is required.\n' >&2
  exit 1
fi

if command -v omarchy >/dev/null && command -v nvim >/dev/null; then
  if [[ $(omarchy default editor) != nvim ]]; then
    omarchy default editor nvim
  fi
else
  printf 'Skipping editor: Omarchy and Neovim are required.\n' >&2
fi

archive_ready=false
if command -v 7z >/dev/null && command -v less >/dev/null; then
  install -Dm755 "$here/omarchy-7zip-open" "$bin_dir/omarchy-7zip-open"
  install -Dm644 "$here/omarchy-7zip-open.desktop" "$applications/omarchy-7zip-open.desktop"
  if command -v update-desktop-database >/dev/null; then
    update-desktop-database "$applications"
  fi
  archive_ready=true
fi

has_launcher() {
  local dir
  for dir in "$data_home" "${data_dirs[@]}"; do
    [[ -n $dir && -r $dir/applications/$1 ]] && return 0
  done
  return 1
}

while read -r -a row; do
  ((${#row[@]} >= 2)) || continue
  app=${row[0]}
  [[ $app != \#* ]] || continue
  if [[ $app == omarchy-7zip-open.desktop && $archive_ready == false ]]; then
    printf 'Skipping archives: 7-Zip and less are required.\n' >&2
  elif has_launcher "$app"; then
    xdg-mime default "$app" "${row[@]:1}"
    printf 'Set %s for %s file types.\n' "$app" "$((${#row[@]} - 1))"
  else
    printf 'Skipping %s: launcher not installed.\n' "$app" >&2
  fi
done < "$here/file-defaults.list"
