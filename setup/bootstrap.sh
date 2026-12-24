#!/usr/bin/bash
# Restore dotfiles without adopting or overwriting local edits.
set -euo pipefail

usage() {
  printf 'Usage: %s [--check | --apply] [--skip-desktop]\n' "${0##*/}"
}

mode=--check
skip_desktop=false
case ${1:-} in
  --check|--apply) mode=$1; shift ;;
  -h|--help) usage; exit 0 ;;
esac
if [[ ${1:-} == --skip-desktop ]]; then
  skip_desktop=true
  shift
fi
if (($#)); then
  usage >&2
  exit 2
fi

for cmd in git stow jq; do
  command -v "$cmd" >/dev/null || { printf 'Required: %s\n' "$cmd" >&2; exit 1; }
done

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
cd -- "$repo"
omarchy_config=.config/omarchy
stock=${OMARCHY_PATH:-/usr/share/omarchy}/config
plugin_name=superwhisper-panel
plugin_source=/opt/superwhisper/assets/omarchy-plugin/$plugin_name
plugin_dir="$HOME/$omarchy_config/plugins"

if [[ -L "$HOME/$omarchy_config" && $(realpath -m -- "$HOME/$omarchy_config") != "$repo/$omarchy_config" ]]; then
  printf 'Refusing to follow an unrelated symlink: %s\n' "$HOME/$omarchy_config" >&2
  exit 1
fi

# If this machine was installed with plain `stow .`, these mutable files
# currently live in the repository. After unfolding, seed independent copies.
legacy_omarchy=false
[[ ! -L "$HOME/$omarchy_config" ]] || legacy_omarchy=true
seeds=(shell.json shell.toml defaults/agent)
if command -v superwhisper >/dev/null || [[ -x $HOME/.local/bin/superwhisper ]]; then
  seeds+=(defaults/dictation)
fi
submodule=.config/omarchy/plugins/io.github.mattwolfgang.clock
managed_dirs=(plugins/gllrm.agents plugins/io.github.mattwolfgang.clock themes/gllrm-custom)
for dir in plugins themes; do
  target="$HOME/$omarchy_config/$dir"
  if [[ -L $target || ( -e $target && ! -d $target ) ]]; then
    printf 'Expected a real directory: %s\n' "$target" >&2
    exit 1
  fi
done
for dir in "${managed_dirs[@]}"; do
  path="$omarchy_config/$dir"
  target="$HOME/$path"
  if [[ -e $target || -L $target ]] && [[ $(realpath -m -- "$target") != "$repo/$path" ]]; then
    printf 'Already exists and is not managed by these dotfiles: %s\n' "$target" >&2
    exit 1
  fi
done

backup_paths=()
preview_ignores=()
add_replaceable() {
  local path=$1 target="$HOME/$1" source="$repo/$1" template="$stock/${1#.config/}"
  [[ -f $source && -f $target && ! -L $target ]] || return 0
  [[ ! $source -ef $target ]] || return 0
  if cmp -s -- "$source" "$target" || { [[ $path == .config/* ]] && cmp -s -- "$template" "$target"; }; then
    backup_paths+=("$path")
    # Escape Perl regex metacharacters in the path sent to Stow.
    local literal
    literal=$(printf '%s\n' "$path" | sed 's/[][\\.^$*+?(){}|]/\\&/g')
    preview_ignores+=("--ignore=^${literal}$")
  fi
}

# The NUL-separated index avoids treating untracked runtime state as dotfiles.
while IFS= read -r -d '' path; do
  case $path in
    .config/omarchy/plugins/*|.config/omarchy/themes/*|.config/omarchy/shell*|.config/omarchy/defaults/*|.config/starship.toml|*/.gitignore|*/.gitmodules) continue ;;
    .config/*|.zshrc|.zsh_secrets_example) add_replaceable "$path" ;;
  esac
done < <(git ls-files -z -- .config .zshrc .zsh_secrets_example)
add_replaceable .config/starship.toml

# Offer the checked-in desktop defaults on first setup, but never replace a
# customized live copy. A byte-identical distro default may be backed up.
seed_paths=()
for seed in "${seeds[@]}"; do
  path="$omarchy_config/$seed"
  target="$HOME/$path"
  if $legacy_omarchy || [[ ! -e $target && ! -L $target ]]; then
    seed_paths+=("$seed")
  elif [[ -f $target && ! -L $target ]] && ! cmp -s -- "$repo/$path" "$target" \
    && cmp -s -- "$stock/omarchy/$seed" "$target"; then
    seed_paths+=("$seed")
    backup_paths+=("$path")
  fi
done

jq -e 'type == "object"' "$repo/$omarchy_config/shell.json" >/dev/null
stow_args=(--dir="$repo" --target="$HOME" --no-folding --restow)
preview() {
  stow --simulate --verbose "${stow_args[@]}" "${preview_ignores[@]}" .
}

printf 'Preflight (no changes):\n'
bash "$repo/setup/zsh.sh" --check
for path in "${backup_paths[@]}"; do
  printf '  Back up matching or stock file: ~/%s\n' "$path"
done
for seed in "${seed_paths[@]}"; do
  printf '  Seed local Omarchy config: ~/%s/%s\n' "$omarchy_config" "$seed"
done
init_submodule=false
if [[ ! -e $submodule/.git ]]; then
  printf '  Initialize the clock plugin submodule.\n'
  init_submodule=true
fi
if [[ -r $plugin_source/manifest.json ]]; then
  printf '  Superwhisper panel: available.\n'
else
  printf '  Superwhisper panel: skipped (package not installed).\n'
fi
if ! preview; then
  printf 'Resolve the Stow conflicts above before applying. No files changed.\n' >&2
  exit 1
fi
[[ $mode == --apply ]] || exit 0

if $init_submodule; then
  git submodule update --init --recursive -- "$submodule"
  preview
fi

if ((${#backup_paths[@]})); then
  backup_root=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles
  mkdir -p -- "$backup_root"
  backup=$(mktemp -d "$backup_root/bootstrap.XXXXXXXX")
  printf 'Keeping existing files in %s\n' "$backup"
  for path in "${backup_paths[@]}"; do
    mkdir -p -- "$(dirname -- "$backup/$path")"
    mv -- "$HOME/$path" "$backup/$path"
  done
fi

stow "${stow_args[@]}" .

# Link each owned theme/plugin directory as a unit. Omarchy copies the contents
# of themes; symlinking the individual assets would break those copies.
for dir in "${managed_dirs[@]}"; do
  path="$omarchy_config/$dir"
  target="$HOME/$path"
  if [[ ! -L $target ]]; then
    mkdir -p -- "${target%/*}"
    ln -sT -- "$repo/$path" "$target"
  fi
done

panel_available=false
if [[ -r $plugin_source/manifest.json ]]; then
  if [[ ! -e $plugin_dir/$plugin_name && ! -L $plugin_dir/$plugin_name ]]; then
    mkdir -p -- "$plugin_dir"
    ln -s -- "$plugin_source" "$plugin_dir/$plugin_name"
  fi
fi
if [[ -r $plugin_dir/$plugin_name/manifest.json || -r $plugin_dir/superwhisper/manifest.json ]]; then
  panel_available=true
fi

for seed in "${seed_paths[@]}"; do
  source="$repo/$omarchy_config/$seed"
  target="$HOME/$omarchy_config/$seed"
  mkdir -p -- "${target%/*}"
  if [[ $seed == shell.json ]] && ! $panel_available; then
    (umask 077; set -o noclobber; jq 'del(.bar.layout.tray[] | select(.id == "superwhisper.panel"))' "$source" > "$target")
  else
    (umask 077; set -o noclobber; dd if="$source" status=none > "$target")
  fi
done

bash "$repo/setup/zsh.sh" --apply

if ! $skip_desktop && command -v omarchy >/dev/null; then
  bash "$repo/setup/default-apps.sh"
fi
printf 'Dotfiles installed.\n'
