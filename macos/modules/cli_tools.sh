write_step "Installing CLI tools..."

cli_formulas=(
  git-delta
  hyperfine
  just
  tokei
  lazygit
  dust
  difftastic
)

for formula in "${cli_formulas[@]}"; do
  install_brew_formula "$formula"
done

if command_exists watchexec; then
  write_skip "watchexec already available"
else
  install_brew_formula watchexec
fi
