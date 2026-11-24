write_step "Setting up Neovim..."

install_brew_formula neovim

nvim_config="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
nvim_cleanup_paths=(
  "$nvim_config"
  "${XDG_DATA_HOME:-$HOME/.local/share}/nvim"
  "${XDG_STATE_HOME:-$HOME/.local/state}/nvim"
  "${XDG_CACHE_HOME:-$HOME/.cache}/nvim"
)

if [[ "$FORCE_NEOVIM_CLEANUP" -eq 1 ]]; then
  for path in "${nvim_cleanup_paths[@]}"; do
    if [[ -e "$path" || -L "$path" ]]; then
      rm -rf "$path"
      write_ok "Removed stale Neovim path: $path"
    fi
  done
fi

if [[ ! -e "$nvim_config" && ! -L "$nvim_config" ]]; then
  write_step "Cloning AstroNvim config..."
  git clone "$ASTRONVIM_REPO" "$nvim_config"
  write_ok "AstroNvim config cloned to $nvim_config"
elif [[ -e "$nvim_config/.git" ]]; then
  write_step "Updating AstroNvim config..."
  git -C "$nvim_config" pull --ff-only
  write_ok "AstroNvim config updated"
else
  write_warn "$nvim_config exists but is not a git repo. Skipping."
fi
