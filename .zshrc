# Keep user-installed tools on PATH without duplicating entries.
typeset -U path
path=("$HOME/.local/bin" "${path[@]}")

# Local environment variables and secrets are not tracked.
[[ ! -r "$HOME/.zsh_secrets" ]] || source "$HOME/.zsh_secrets"

# Use Neovim locally and over SSH when available, with a portable fallback.
if (( $+commands[nvim] )); then
  export EDITOR=nvim
elif (( $+commands[vi] )); then
  export EDITOR=vi
fi
[[ -z ${EDITOR:-} ]] || export VISUAL="$EDITOR"

# Prefer Powerlevel10k in Zsh when installed; keep Starship as a fallback.
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
if [[ -r "$ZSH/oh-my-zsh.sh" ]]; then
  zsh_custom=${ZSH_CUSTOM:-$ZSH/custom}
  if [[ -r "$zsh_custom/themes/powerlevel10k/powerlevel10k.zsh-theme" ]]; then
    ZSH_THEME="powerlevel10k/powerlevel10k"
    typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet
    typeset -g POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
    p10k_cache="${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
    [[ ! -r "$p10k_cache" ]] || source "$p10k_cache"
    unset p10k_cache
  fi
  plugins=(git)
  if [[ -r "$zsh_custom/plugins/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh" ||
        -r "$ZSH/plugins/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh" ]]; then
    plugins+=(zsh-autosuggestions)
  fi
  unset zsh_custom
  source "$ZSH/oh-my-zsh.sh"
fi

if (( $+functions[p10k] )); then
  p10k_config="${ZDOTDIR:-$HOME}/.p10k.zsh"
  [[ ! -r "$p10k_config" ]] || source "$p10k_config"
  unset p10k_config
  # Show only the username in the local prompt; keep the hostname over SSH.
  typeset -g POWERLEVEL9K_CONTEXT_DEFAULT_TEMPLATE='%n'
elif (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# Syntax highlighting must load after other widgets and plugins.
highlighting=/usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
[[ ! -r "$highlighting" ]] || source "$highlighting"
unset highlighting
