# ~/.config/zsh/conf.d/10-plugins.zsh

# Load system-wide Arch Linux Zsh plugins (guarded if not installed)
if [[ -f /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi
if [[ -f /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# --- Atuin + FZF Integration ---
if command -v atuin >/dev/null 2>&1 && command -v fzf >/dev/null 2>&1; then
  export ATUIN_NOBIND="true"

  _atuin_bin=$(command -v atuin)
  _atuin_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/atuin.zsh"
  if [[ ! -s "$_atuin_cache" || "$_atuin_bin" -nt "$_atuin_cache" ]]; then
    mkdir -p "${_atuin_cache:h}"
    atuin init zsh > "$_atuin_cache" 2>/dev/null
  fi
  source "$_atuin_cache"
  unset _atuin_bin _atuin_cache

  _fzf_atuin_search() {
    local selected
    selected=$(atuin history list --cmd-only | tac | awk '!seen[$0]++' | \
      fzf --height=15 --layout=reverse --query="$LBUFFER" --prompt="History > ")

    if [[ -n "$selected" ]]; then
      BUFFER="$selected"
      CURSOR=$#BUFFER
    fi
    zle reset-prompt
  }

  zle -N _fzf_atuin_search
  bindkey -M viins '^R' _fzf_atuin_search
  bindkey -M vicmd '^R' _fzf_atuin_search
elif command -v atuin >/dev/null 2>&1; then
  _atuin_bin=$(command -v atuin)
  _atuin_cache="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/atuin.zsh"
  if [[ ! -s "$_atuin_cache" || "$_atuin_bin" -nt "$_atuin_cache" ]]; then
    mkdir -p "${_atuin_cache:h}"
    atuin init zsh > "$_atuin_cache" 2>/dev/null
  fi
  source "$_atuin_cache"
  unset _atuin_bin _atuin_cache
fi
