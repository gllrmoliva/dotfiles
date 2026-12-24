#!/usr/bin/bash
# Install the prompt and switch the current account once its config is in place.
set -euo pipefail

case ${1:-} in
  --check|--apply) mode=$1 ;;
  *) printf 'Usage: %s --check | --apply\n' "${0##*/}" >&2; exit 2 ;;
esac
if ((EUID == 0)); then
  printf 'Run this as your own user, not with sudo.\n' >&2
  exit 1
fi

account=$(id -un)
passwd=$(getent passwd "$account")
IFS=: read -r _ _ _ _ _ login_home login_shell <<< "$passwd"
omz="$HOME/.oh-my-zsh"
p10k="${ZSH_CUSTOM:-$omz/custom}/themes/powerlevel10k"

check_clone() {
  local name=$1 entry=$2 dir=$3
  [[ ! -r $dir/$entry ]] || return 0
  if [[ -e $dir || -L $dir ]] && { [[ ! -d $dir || -L $dir ]] || [[ -n $(ls -A -- "$dir") ]]; }; then
    printf '%s looks incomplete; move %s aside and try again.\n' "$name" "$dir" >&2
    exit 1
  fi
  printf '  Install %s at %s.\n' "$name" "$dir"
}

zsh_bin=$(type -P zsh || true)
if [[ -z $zsh_bin ]]; then
  printf '  Install the zsh package.\n'
  if ! command -v omarchy >/dev/null && ! command -v pacman >/dev/null; then
    printf 'Automatic Zsh installation requires Omarchy or Arch Linux. Install Zsh, then retry.\n' >&2
    exit 1
  fi
  zsh_bin=/usr/bin/zsh
fi
check_clone 'Oh My Zsh' oh-my-zsh.sh "$omz"
check_clone 'Powerlevel10k' powerlevel10k.zsh-theme "$p10k"

change_shell=false
if [[ $login_shell != "$zsh_bin" && ! $login_shell -ef $zsh_bin ]]; then
  if [[ ! $HOME -ef $login_home ]]; then
    printf 'Refusing to change %s’s login shell outside its home directory.\n' "$account" >&2
    exit 1
  fi
  command -v chsh >/dev/null || { printf 'Required: chsh\n' >&2; exit 1; }
  printf '  Set Zsh as the login shell for %s.\n' "$account"
  change_shell=true
else
  printf '  Zsh is already the login shell.\n'
fi
[[ $mode == --apply ]] || exit 0

if [[ ! -x $zsh_bin ]]; then
  if command -v omarchy >/dev/null; then
    omarchy pkg add zsh
  else
    sudo pacman -S --needed zsh
  fi
fi
[[ -x $zsh_bin ]] || { printf 'Zsh not found at %s after installation.\n' "$zsh_bin" >&2; exit 1; }

if [[ ! -r $omz/oh-my-zsh.sh ]]; then
  git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$omz"
fi
if [[ ! -r $p10k/powerlevel10k.zsh-theme ]]; then
  mkdir -p -- "${p10k%/*}"
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k"
fi
if $change_shell; then
  chsh -s "$zsh_bin" "$account"
  printf 'Log out and back in to start new sessions in Zsh.\n'
fi
